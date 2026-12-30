--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CombatConfig = require(Shared.Config.CombatConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local Client = script.Parent.Parent
local AnimationController = require(Client.Controllers.AnimationController)
local CutsceneController = require(Client.Controllers.CutsceneController)
local VFX = require(Client.Effects.VFX)
local HUD = require(Client.UI.CombatHUD)
local SelectionScreen = require(Client.UI.SelectionScreen)

local StyleController = {}
local player = Players.LocalPlayer
local request: RemoteEvent
local equipped = false
local awakened = false
local blocking = false

local function send(action: string, payload: any?)
	request:FireServer(action, payload)
end

local function dashDirection(): string
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (humanoid and root) then return "Forward" end
	local move = humanoid.MoveDirection
	if move.Magnitude < 0.1 then return "Forward" end
	local localMove = root.CFrame:VectorToObjectSpace(move.Unit)
	if math.abs(localMove.X) > math.abs(localMove.Z) then
		return if localMove.X > 0 then "Right" else "Left"
	end
	return if localMove.Z < 0 then "Forward" else "Back"
end

local function doDash()
	if equipped then send("Dash", { direction = dashDirection() }) end
end

local function doPress(name: string)
	if not equipped then return end
	if name == "M1" then
		send("M1", { jumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space) })
	elseif name == "Block" then
		blocking = true
		send("BlockStart")
	elseif name == "Skill1" or name == "Skill2" or name == "Skill3" or name == "Skill4" then
		send(name)
	end
end

local function doRelease(name: string)
	if name == "Block" and blocking then
		blocking = false
		send("BlockEnd")
	end
end

local function playImpact(character: Model, delayTime: number, combo: number, variant: string)
	task.delay(delayTime, function()
		if character.Parent then VFX.combatImpact(character, combo, variant) end
	end)
end

local events: { [string]: (Model, any, boolean) -> () } = {}

function events.Equip(character, _, mine)
	AnimationController.play(character, "Equip")
	local base = require(Shared.Config.AnimationData)
	task.delay(base.Equip.markers.ignite, function()
		if character.Parent then VFX.ignite(character) end
	end)
	task.delay(base.Equip.markers.burst, function()
		if character.Parent then VFX.ignite(character) end
	end)
	if mine and not awakened then
		awakened = true
		CutsceneController.play("Despertar")
	end
end

function events.Unequip(character)
	AnimationController.stop(character)
	if character == player.Character then
		blocking = false
		CutsceneController.stop()
	end
end

function events.M1(character, data)
	local animation = if type(data.animation) == "string" then data.animation else "M1_1"
	AnimationController.play(character, animation)
	VFX.trail(character, 0.28)
	playImpact(character, data.hitAt or 0.14, data.combo or 1, data.variant or "Normal")
end

function events.BlockStart(character)
	AnimationController.play(character, "Block", "Block")
	if character == player.Character then blocking = true end
	VFX.block(character)
end

function events.BlockEnd(character)
	AnimationController.play(character, "Recovery")
	if character == player.Character then blocking = false end
end

function events.Dash(character, data)
	local direction = data.direction or "Forward"
	AnimationController.play(character, "Dash" .. direction)
	VFX.dash(character, direction)
end

function events.Skill(character, data, mine)
	local skillId = tostring(data.skill or "Skill1")
	local animation = data.animation or skillId
	AnimationController.play(character, animation)
	VFX.trail(character, 0.42)
	VFX.skillStart(character, skillId)
	task.delay(data.hitAt or 0.3, function()
		if character.Parent then VFX.skill(character, skillId) end
	end)
	if mine then
		HUD.flash(skillId)
		if skillId == "Skill4" then CutsceneController.play("Especial") end
	end
end

function events.Hit(character)
	AnimationController.play(character, "HitReact")
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFX.burst(root.Position, Color3.fromRGB(92, 229, 239), 16, 0.45, 10)
	end
end

function events.Blocked(character)
	VFX.block(character)
end

function events.DummyHit(model)
	AnimationController.play(model, "DummyReact")
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFX.combatImpact(model, 1, "Normal")
	end
end

local function action(name: string)
	if name == "Dash" then
		doDash()
	elseif name == "Panel" then
		HUD.togglePanel()
	elseif name == "Demo" then
		CutsceneController.play("Demonstracao")
	elseif name == "Unequip" then
		send("Unequip")
	end
end

function StyleController.start()
	request = Remotes.get("Request")
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then VFX.quality = "Baixa" end

	HUD.init({ press = doPress, release = doRelease, action = action })
	SelectionScreen.init(function() send("Equip") end)
	AnimationController.start()

	Remotes.get("Event").OnClientEvent:Connect(function(kind: string, character: Model?, data: any)
		local handler = events[kind]
		if handler and character then handler(character, data or {}, character == player.Character) end
	end)

	Remotes.get("State").OnClientEvent:Connect(function(state)
		equipped = state.equipped == true
		HUD.update(state)
		SelectionScreen.equipped(equipped)
		if not equipped then blocking = false end
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			doPress("M1")
		elseif input.KeyCode == CombatConfig.Input.Block then
			doPress("Block")
		elseif input.KeyCode == CombatConfig.Input.Dash then
			doDash()
		elseif input.KeyCode == Enum.KeyCode.One then
			doPress("Skill1")
		elseif input.KeyCode == Enum.KeyCode.Two then
			doPress("Skill2")
		elseif input.KeyCode == Enum.KeyCode.Three then
			doPress("Skill3")
		elseif input.KeyCode == Enum.KeyCode.Four then
			doPress("Skill4")
		elseif input.KeyCode == CombatConfig.Gamepad.M1 then
			doPress("M1")
		elseif input.KeyCode == CombatConfig.Gamepad.Block then
			doPress("Block")
		elseif input.KeyCode == CombatConfig.Gamepad.Dash then
			doDash()
		elseif input.KeyCode == CombatConfig.Gamepad.Skill1 then
			doPress("Skill1")
		elseif input.KeyCode == CombatConfig.Gamepad.Skill2 then
			doPress("Skill2")
		elseif input.KeyCode == CombatConfig.Gamepad.Skill3 then
			doPress("Skill3")
		elseif input.KeyCode == CombatConfig.Gamepad.Skill4 then
			doPress("Skill4")
		elseif input.KeyCode == CombatConfig.Input.Equip then
			if equipped then send("Unequip") else SelectionScreen.show(true) end
		elseif input.KeyCode == CombatConfig.Input.Panel and equipped then
			HUD.togglePanel()
		elseif input.KeyCode == StyleConfig.Keys.Demo and equipped then
			CutsceneController.play("Demonstracao")
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == CombatConfig.Input.Block or input.KeyCode == CombatConfig.Gamepad.Block then
			doRelease("Block")
		end
	end)

	player.CharacterAdded:Connect(function()
		blocking = false
		equipped = false
		task.delay(0.4, function() send("Sync") end)
	end)
	send("Sync")
end

return StyleController
