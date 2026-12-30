--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local AnimationData = require(Shared.Config.AnimationData)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local Client = script.Parent.Parent
local AnimationController = require(Client.Controllers.AnimationController)
local CutsceneController = require(Client.Controllers.CutsceneController)
local VFX = require(Client.Effects.VFX)
local HUD = require(Client.UI.HUD)
local SelectionScreen = require(Client.UI.SelectionScreen)

local StyleController = {}
local player = Players.LocalPlayer
local request: RemoteEvent

local equipped = false
local awakened = false
local charging = false
local auras: { [Model]: () -> () } = {}
local serial: { [Model]: number } = {} -- invalida efeitos agendados

local function send(action: string)
	request:FireServer(action)
end

local function bump(character: Model): number
	serial[character] = (serial[character] or 0) + 1
	return serial[character]
end

local function after(character: Model, delayTime: number, fn: () -> ())
	local id = serial[character]
	task.delay(delayTime, function()
		if serial[character] == id and character.Parent and character:GetAttribute("PulsoEquipped") then
			fn()
		end
	end)
end

local function handPosition(character: Model): Vector3
	local hand = character:FindFirstChild("RightHand")
	return if hand and hand:IsA("BasePart") then hand.Position else character:GetPivot().Position
end

local events: { [string]: (Model, any, boolean) -> () } = {}

function events.Equip(character, _, mine)
	bump(character)
	AnimationController.play(character, "Equip")
	local marks = AnimationData.Equip.markers
	after(character, marks.ignite, function()
		VFX.ignite(character)
	end)
	after(character, marks.burst, function()
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			VFX.shockwave(root.Position, 9, 0.6, Color3.fromRGB(150, 90, 255))
			VFX.ring(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), 1, 9, 0.7, Color3.fromRGB(60, 230, 255), 0.3)
		end
		VFX.ignite(character)
	end)
	if mine and not awakened then
		awakened = true
		CutsceneController.play("Despertar")
	end
end

function events.Unequip(character, _, mine)
	bump(character)
	AnimationController.stop(character)
	if mine then
		charging = false
		CutsceneController.stop()
	end
end

function events.Pulse(character, data, mine)
	bump(character)
	local name = "Pulse" .. data.combo
	AnimationController.play(character, name, "Recovery")
	VFX.trail(character, AnimationData[name].length)
	after(character, AnimationData[name].markers.impact, function()
		VFX.pulse(character, data.combo)
	end)
	if mine then
		HUD.flash("Pulse")
	end
end

function events.ChargeStart(character, _, mine)
	local id = bump(character)
	AnimationController.play(character, "Charge", nil, true)
	VFX.gather(function()
		return handPosition(character)
	end, StyleConfig.ChargeMax, function()
		return serial[character] == id and character.Parent ~= nil
	end)
	if mine then
		HUD.flash("Charge")
	end
end

function events.ChargeCancel(character)
	bump(character)
	AnimationController.play(character, "Recovery")
end

function events.Release(character, data)
	bump(character)
	AnimationController.play(character, "Release", "Recovery")
	VFX.trail(character, AnimationData.Release.length)
	after(character, AnimationData.Release.markers.impact, function()
		VFX.release(character, data.power)
	end)
end

function events.Special(character, _, mine)
	local id = bump(character)
	AnimationController.play(character, "Special")
	local marks = AnimationData.Special.markers
	after(character, marks.gather, function()
		VFX.gather(function()
			return handPosition(character)
		end, marks.impact - marks.gather - 0.35, function()
			return serial[character] == id and character.Parent ~= nil
		end)
	end)
	after(character, marks.rise, function()
		VFX.specialRise(character)
	end)
	after(character, marks.impact - 0.25, function()
		VFX.trail(character, 0.5)
	end)
	after(character, marks.impact, function()
		VFX.specialImpact(character)
	end)
	if mine then
		HUD.flash("Special")
		CutsceneController.play("Especial")
	end
end

function events.DummyHit(model)
	AnimationController.play(model, "DummyReact")
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFX.burst(root.Position, Color3.fromRGB(60, 230, 255), 22, 0.6, 12)
		VFX.ring(CFrame.new(root.Position) * CFrame.Angles(math.rad(90), 0, 0), 0.5, 4, 0.4, Color3.fromRGB(222, 184, 105), 0.18)
	end
end

local function press(ability: string)
	if not equipped then
		return
	end
	if ability == "Charge" then
		charging = true
		send("ChargeStart")
	else
		send(ability)
	end
end

local function release(ability: string)
	if ability == "Charge" and charging then
		charging = false
		send("ChargeRelease")
	end
end

local function localScene(scene: string, animation: string?)
	local character = player.Character
	if not (equipped and character) then
		return
	end
	if CutsceneController.play(scene) and animation then
		AnimationController.play(character, animation)
		if animation == "Equip" then
			after(character, AnimationData.Equip.markers.ignite, function()
				VFX.ignite(character)
			end)
		end
	end
end

local function resetAuras()
	for character, destroy in auras do
		destroy()
		auras[character] = nil
	end
end

local function action(name: string)
	if name == "Panel" then
		HUD.togglePanel()
	elseif name == "Demo" then
		localScene("Demonstracao", nil)
	elseif name == "Awaken" then
		localScene("Despertar", "Equip")
	elseif name == "Unequip" then
		send("Unequip")
	elseif name == "Quality" then
		VFX.quality = if VFX.quality == "Alta" then "Baixa" else "Alta"
		HUD.setQualityText(VFX.quality)
		resetAuras() -- recriadas com a nova qualidade
	end
end

function StyleController.start()
	request = Remotes.get("Request")
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		VFX.quality = "Baixa"
	end

	HUD.init({ press = press, release = release, action = action })
	HUD.setQualityText(VFX.quality)
	SelectionScreen.init(function()
		send("Equip")
	end)
	AnimationController.start()

	Remotes.get("Event").OnClientEvent:Connect(function(kind: string, character: Model?, data: any)
		local handler = events[kind]
		if handler and character then
			handler(character, data, character == player.Character)
		end
	end)

	Remotes.get("State").OnClientEvent:Connect(function(state)
		equipped = state.equipped
		HUD.update(state)
		SelectionScreen.equipped(equipped)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		for _, ability in StyleConfig.Order do
			if input.KeyCode == (StyleConfig.Abilities :: any)[ability].key then
				press(ability)
			end
		end
		if input.KeyCode == StyleConfig.Keys.Equip then
			if equipped then
				send("Unequip")
			else
				SelectionScreen.show(not SelectionScreen.isOpen())
			end
		elseif input.KeyCode == StyleConfig.Keys.Panel and equipped then
			action("Panel")
		elseif input.KeyCode == StyleConfig.Keys.Demo then
			action("Demo")
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == StyleConfig.Abilities.Charge.key then
			release("Charge")
		end
	end)

	-- cria/remove auras conforme o atributo replicado (vale para quem entrou depois)
	RunService.Heartbeat:Connect(function()
		for _, other in Players:GetPlayers() do
			local character = other.Character
			if character and character:GetAttribute("PulsoEquipped") and not auras[character] then
				auras[character] = VFX.aura(character)
			end
		end
		for character, destroy in auras do
			if not character.Parent or not character:GetAttribute("PulsoEquipped") or not character:FindFirstChild("PulsoAstralGlove") then
				destroy()
				auras[character] = nil
				if not character.Parent then
					serial[character] = nil
				end
			end
		end
	end)

	send("Sync")
end

return StyleController
