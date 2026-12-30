--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GloveBuilder = require(Shared.Modules.GloveBuilder)

local StyleService = {}

local equipped: { [Player]: boolean } = {}

function StyleService.isEquipped(player: Player): boolean
	return equipped[player] == true
end

function StyleService.alive(player: Player): (Model?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil
	end
	return character, root
end

function StyleService.equip(player: Player): boolean
	local character = StyleService.alive(player)
	if not character or not GloveBuilder.attach(character) then
		return false
	end
	equipped[player] = true
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	if not character:GetAttribute("BaseSpeed") then
		character:SetAttribute("BaseSpeed", humanoid.WalkSpeed)
	end
	character:SetAttribute("PulsoEquipped", true)
	return true
end

function StyleService.unequip(player: Player)
	equipped[player] = nil
	local character = player.Character
	if character then
		character:SetAttribute("PulsoEquipped", false)
		GloveBuilder.detach(character)
		character:SetAttribute("Blocking", false)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local base = character:GetAttribute("BaseSpeed")
		if humanoid and type(base) == "number" then
			humanoid.WalkSpeed = base
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	equipped[player] = nil
end)

return StyleService
