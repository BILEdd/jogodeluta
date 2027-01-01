--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GloveBuilder = require(Shared.Modules.GloveBuilder)
local MantleBuilder = require(Shared.Modules.MantleBuilder)
local StyleCatalog = require(Shared.Config.StyleCatalog)

local StyleService = {}

local equipped: { [Player]: boolean } = {}
local styles: { [Player]: string } = {}
local pending: { [Player]: string } = {}

function StyleService.isEquipped(player: Player): boolean
	return equipped[player] == true
end

function StyleService.styleId(player: Player): string
	return styles[player] or StyleCatalog.Default
end

function StyleService.config(player: Player): any
	return StyleCatalog.get(StyleService.styleId(player))
end

function StyleService.setPendingStyle(player: Player, styleId: string?)
	pending[player] = if styleId and StyleCatalog.has(styleId) then styleId else StyleCatalog.Default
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
	if not character then
		return false
	end
	local styleId = pending[player] or styles[player] or StyleCatalog.Default
	GloveBuilder.detach(character)
	MantleBuilder.detach(character)
	local ok = if styleId == "MantoNulo" then MantleBuilder.attach(character) else GloveBuilder.attach(character)
	if not ok then
		return false
	end
	equipped[player] = true
	styles[player] = styleId
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	if not character:GetAttribute("BaseSpeed") then
		local original = character:GetAttribute("CombatSavedWalkSpeed")
		character:SetAttribute("BaseSpeed", if type(original) == "number" then original else humanoid.WalkSpeed)
	end
	character:SetAttribute("PulsoEquipped", true)
	character:SetAttribute("FightStyle", styleId)
	return true
end

function StyleService.unequip(player: Player)
	equipped[player] = nil
	local character = player.Character
	if character then
		character:SetAttribute("PulsoEquipped", false)
		character:SetAttribute("FightStyle", nil)
		GloveBuilder.detach(character)
		MantleBuilder.detach(character)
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
	styles[player] = nil
	pending[player] = nil
end)

return StyleService
