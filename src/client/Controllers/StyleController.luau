--!strict
-- Par com VFX: VFX.pair deve ser "pulso-clash-5".
-- Gravado junto com VFX.luau. Par pulso-clash-5.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local StyleCatalog = require(Shared.Config.StyleCatalog)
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
local VFX_PAIR = "pulso-clash-5"

local function vfxPaired(): boolean
	return (VFX :: any).pair == VFX_PAIR
end

local equipped = false
local activeStyle: any = StyleConfig
local awakened = false
local charging = false
local attacking = false
local chargeConfirmed = false
local blocking = false
local auras: { [Model]: () -> () } = {}
local serial: { [Model]: number } = {}
local chargeStarted: { [Model]: number } = {}

local function astral(character: Model): boolean
	return character:GetAttribute("FightStyle") == "PulsoAstral"
end

local function chargePower(character: Model): number
	local started = chargeStarted[character]
	if not started then
		return 0.45
	end
	return math.clamp((os.clock() - started) / StyleConfig.ChargeMax, 0.2, 1)
end

local function send(action: string, extra: any?)
	request:FireServer(action, extra)
end

local ATTACK_BRIDGES = {
	Starter = "ComboStarterHUDInput",
	Ender = "ComboEnderHUDInput",
	ComboExtender = "ComboExtenderHUDInput",
	Counter = "ComboCounterHUDInput",
}

local function prepareAttackBridges()
	local playerGui = player:WaitForChild("PlayerGui")
	for _, bridgeName in ATTACK_BRIDGES do
		local old = playerGui:FindFirstChild(bridgeName)
		if old then old:Destroy() end
		local bridge = Instance.new("BindableEvent")
		bridge.Name = bridgeName
		bridge.Parent = playerGui
	end
end

local function sendAttackInput(ability: string, state: Enum.UserInputState)
	local bridgeName = (ATTACK_BRIDGES :: any)[ability]
	local playerGui = player:WaitForChild("PlayerGui")
	local bridge = bridgeName and playerGui:FindFirstChild(bridgeName)
	if bridge and bridge:IsA("BindableEvent") then
		bridge:Fire(state)
	else
		HUD.message(ability .. " ainda não carregou")
	end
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

function events.Equip(character, data, mine)
	bump(character)
	AnimationController.play(character, "Equip")
	local mantle = (data and data.style == "MantoNulo") or character:GetAttribute("FightStyle") == "MantoNulo"
	local marks = AnimationData.Equip.markers
	after(character, marks.ignite, function()
		VFX.ignite(character)
	end)
	after(character, marks.burst, function()
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			if mantle then
				VFX.shockwave(root.Position, 9, 0.6, Color3.fromRGB(112, 52, 176))
				VFX.ring(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), 1, 9, 0.7, Color3.fromRGB(48, 20, 72), 0.3)
			else
				VFX.shockwave(root.Position, 9, 0.6, Color3.fromRGB(150, 90, 255))
				VFX.ring(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), 1, 9, 0.7, Color3.fromRGB(60, 230, 255), 0.3)
			end
		end
		VFX.ignite(character)
	end)
	if mine and not awakened then
		awakened = true
		CutsceneController.play("Despertar")
	end
end

local function impulse(character: Model, velocity: Vector3, duration: number)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end
	local start = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.PreSimulation:Connect(function()
		if os.clock() - start >= duration or not root.Parent then
			conn:Disconnect()
			return
		end
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, root.AssemblyLinearVelocity.Y, velocity.Z)
	end)
end

local function forward(character: Model): Vector3
	return character:GetPivot().LookVector * Vector3.new(1, 0, 1)
end

local function shake(strength: number)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local start = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local left = 1 - (os.clock() - start) / 0.25
		if left <= 0 then
			conn:Disconnect()
			humanoid.CameraOffset = Vector3.zero
			return
		end
		humanoid.CameraOffset = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * strength * left
	end)
end

function events.Unequip(character, _, mine)
	bump(character)
	AnimationController.stop(character)
	if mine then
		charging, attacking, blocking = false, false, false
		HUD.charge(false)
		CutsceneController.stop()
	end
end

function events.Pulse(character, data, mine)
	bump(character)
	local combo = data.combo
	local name = "Pulse" .. combo
	local limbName = if combo == 4 then "RightFoot" elseif combo == 2 then "RightHand" else "LeftHand"
	AnimationController.play(character, name)
	if astral(character) and vfxPaired() and type((VFX :: any).pulseTrail) == "function" then
		VFX.pulseTrail(character, combo, AnimationData[name].length * 0.7)
		after(character, AnimationData[name].markers.impact, function()
			if type((VFX :: any).pulseSwing) == "function" then
				VFX.pulseSwing(character, combo)
			else
				VFX.swing(character, combo)
			end
		end)
	else
		VFX.trail(character, AnimationData[name].length * 0.7, limbName)
		after(character, AnimationData[name].markers.impact, function()
			VFX.swing(character, combo)
		end)
	end
	if mine then
		HUD.flash("Pulse")
		impulse(character, forward(character) * 14, 0.1)
	end
end

function events.ChargeStart(character, _, mine)
	local id = bump(character)
	chargeStarted[character] = os.clock()
	AnimationController.play(character, "Charge", nil, true)
	VFX.gather(function()
		return handPosition(character)
	end, StyleConfig.ChargeMax, function()
		return serial[character] == id and character.Parent ~= nil
	end)
	if mine then
		chargeConfirmed = true
		HUD.flash("Charge")
	end
end

function events.ChargeCancel(character, _, mine)
	bump(character)
	chargeStarted[character] = nil
	AnimationController.play(character, "Recovery")
	if mine then
		charging = false
		HUD.charge(false)
	end
end

local function lunge(character: Model, name: string, mine: boolean)
	bump(character)
	AnimationController.play(character, name)
	if mine then
		charging = false
		HUD.charge(false)
		after(character, 0.1, function()
			impulse(character, forward(character) * 38, 0.12)
		end)
	end
end

function events.Release(character, _, mine)
	local power = chargePower(character)
	chargeStarted[character] = nil
	lunge(character, "Release", mine)
	local marks = AnimationData.Release.markers
	after(character, marks.impact, function()
		if vfxPaired() and type((VFX :: any).releaseShot) == "function" then
			VFX.releaseShot(character, power, math.max(0.12, marks.echo - marks.impact))
		else
			VFX.trail(character, 0.45, "RightHand")
		end
	end)
end

function events.BlackFlash(character, _, mine)
	chargeStarted[character] = nil
	lunge(character, "BlackFlash", mine)
	after(character, AnimationData.BlackFlash.markers.impact, function()
		if vfxPaired() and type((VFX :: any).releaseShot) == "function" then
			VFX.releaseShot(character, 1, 0.26)
		else
			VFX.trail(character, 0.45, "RightHand")
		end
	end)
end

function events.Special(character, _, mine)
	bump(character)
	AnimationController.play(character, "Special")
	local marks = AnimationData.Special.markers
	for i = 1, 8 do
		after(character, marks["h" .. i] - 0.05, function()
			local combo = if i % 2 == 0 then 1 else 2
			VFX.trail(character, 0.12, if combo == 2 then "RightHand" else "LeftHand")
			VFX.swing(character, combo)
		end)
	end
	after(character, marks.rise, function()
		VFX.specialRise(character)
		VFX.trail(character, 0.5, "RightHand")
	end)
	after(character, marks.impact, function()
		VFX.specialImpact(character)
	end)
	if mine then
		HUD.flash("Special")
		CutsceneController.play("Especial")
	end
end

function events.DummyAttack(character, data)
	if not character or not character.Parent then return end
	AnimationController.play(character, if data and data.animation then data.animation else "Pulse1")
end

function events.Arrasto(character, _, mine)
	bump(character)
	AnimationController.play(character, "Arrasto")
	VFX.gravityPull(character)
	if mine then
		HUD.flash("Arrasto")
	end
end

function events.Cratera(character, _, mine)
	bump(character)
	AnimationController.play(character, "Cratera")
	VFX.gravityCrater(character)
	if mine then
		HUD.flash("Cratera")
		shake(1.1)
	end
end

function events.Orbe(character, _, mine)
	bump(character)
	AnimationController.play(character, "Orbe")
	VFX.gravityOrb(character)
	if mine then
		HUD.flash("Orbe")
	end
end

function events.Colapso(character, _, mine)
	bump(character)
	AnimationController.play(character, "Colapso")
	VFX.gravityCollapse(character)
	if mine then
		HUD.flash("Colapso")
		shake(1.4)
	end
end

function events.BlockStart(character, _, mine)
	VFX.blockGuard(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFX.landDust(root.Position - Vector3.new(0, 2.6, 0))
	end
	if mine then
		HUD.flash("Block")
	end
end

function events.BlockEnd(_character, _, _mine)
end

function events.Dash(character, _, mine)
	bump(character)
	AnimationController.play(character, "Dash")
	VFX.trail(character, 0.3, "LeftHand")
	VFX.trail(character, 0.3, "RightHand")
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		VFX.ring(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)), 1, 5, 0.3, Color3.fromRGB(60, 230, 255), 0.25)
		VFX.dashDust(root.Position - Vector3.new(0, 2.4, 0), -root.CFrame.LookVector)
		VFX.scratch(root.Position, -root.CFrame.LookVector)
	end
	if mine then
		HUD.flash("Dash")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local direction = if humanoid and humanoid.MoveDirection.Magnitude > 0.1 then humanoid.MoveDirection else forward(character)
		impulse(character, direction.Unit * 75, 0.2)
	end
end

function events.Hit(victim, data)
	local root = victim:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end
	local mineAttack = data.attacker == player.Character
	local mineVictim = victim == player.Character
	local direction: Vector3? = nil
	local fromAstral = false
	if data.attacker then
		fromAstral = data.attacker:GetAttribute("FightStyle") == "PulsoAstral"
		local attackerRoot = data.attacker:FindFirstChild("HumanoidRootPart")
		if attackerRoot and attackerRoot:IsA("BasePart") then
			direction = attackerRoot.CFrame.LookVector
		end
	end
	VFX.hit(root.Position + Vector3.new(0, 0.6, 0), data.kind, data.damage, data.blocked, direction, fromAstral)
	if not data.blocked then
		local isDummy = CollectionService:HasTag(victim, "PulsoDummy")
		if mineVictim then
			bump(victim)
			charging = false
			HUD.charge(false)
			-- dano, stun e impulso são aplicados uma única vez pelo servidor.
		end
		AnimationController.play(victim, if isDummy then "DummyReact" else "Hit")
	end
	if mineAttack or mineVictim then
		local heavy = data.kind == "Flash" or data.kind == "Upper" or data.kind == "Pulse4" or data.kind == "Echo"
		shake(if heavy then 1.2 else 0.3)
		if data.attacker then
			AnimationController.freeze(data.attacker, if data.kind == "Flash" then 0.18 elseif heavy then 0.09 else 0.04)
		end
	end
end

local function press(ability: string)
	if not equipped then
		return
	end
	if ability == "Pulse" then
		if attacking then
			return
		end
		attacking = true
		task.spawn(function()
			while attacking and equipped do
				send("Pulse")
				task.wait(0.1)
			end
		end)
	elseif ability == "Block" then
		blocking = true
		send("BlockStart")
	elseif (ATTACK_BRIDGES :: any)[ability] then
		if activeStyle.Id ~= "PulsoAstral" then
			return
		end
		local info = (activeStyle.Abilities :: any)[ability]
		if info then HUD.cooldown(ability, info.cooldown) end
		HUD.flash(ability)
		sendAttackInput(ability, Enum.UserInputState.Begin)
	else
		send(ability)
	end
end

local function release(ability: string)
	if ability == "Pulse" then
		attacking = false
	elseif ability == "Block" and blocking then
		blocking = false
		send("BlockEnd")
	elseif ability == "ComboExtender" then
		sendAttackInput(ability, Enum.UserInputState.End)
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
	elseif name == "SelectStyle" then
		if not SelectionScreen.isOpen() then SelectionScreen.show(true) end
	elseif name == "Demo" then
		localScene("Demonstracao", nil)
	elseif name == "Awaken" then
		localScene("Despertar", "Equip")
	elseif name == "Unequip" then
		send("Unequip")
	elseif name == "Quality" then
		VFX.quality = if VFX.quality == "Alta" then "Baixa" else "Alta"
		HUD.setQualityText(VFX.quality)
		resetAuras()
	end
end

function StyleController.start()
	request = Remotes.get("Request")
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		VFX.quality = "Baixa"
	end

	prepareAttackBridges()
	local moveVector = Vector2.zero
	local function setMove(x: number, y: number)
		moveVector = Vector2.new(x, y)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		if x ~= 0 or y ~= 0 then
			hum:Move(moveVector)
		end
	end
	local function jump()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.FloorMaterial ~= Enum.Material.Air then
			hum.Jump = true
		end
	end
	HUD.init({ press = press, release = release, action = action, move = setMove, jump = jump })
	HUD.setQualityText(VFX.quality)
	SelectionScreen.init(function(styleId: string)
		send("Equip", styleId)
	end)
	AnimationController.start()

	Remotes.get("Event").OnClientEvent:Connect(function(kind: string, character: Model?, data: any)
		if kind == "Fracture" then
			if data and typeof(data.position) == "Vector3" then
				VFX.fracture(data.position, data.color)
			end
			return
		end
		if kind == "Crater" then
			if data and typeof(data.position) == "Vector3" then
				VFX.craterDust(data.position)
			end
			return
		end
		local handler = events[kind]
		if handler and character then
			handler(character, data, character == player.Character)
		end
	end)

	Remotes.get("State").OnClientEvent:Connect(function(state)
		equipped = state.equipped
		if state.style then
			activeStyle = StyleCatalog.get(state.style)
		end
		if state.reason and charging and not chargeConfirmed then
			charging = false
			HUD.charge(false)
		end
		HUD.update(state)
		local char = player.Character
		if char then
			HUD.setEquipped(equipped)
			HUD.setBlocking(char:GetAttribute("Blocking") == true)
		end
		if equipped then
			HUD.setCombo(state.combo or 0)
		end
		SelectionScreen.equipped(equipped)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			press("Pulse")
		end
		for _, ability in activeStyle.Order do
			local info = (activeStyle.Abilities :: any)[ability]
			if info and (info.key == input.KeyCode or info.gamepadKey == input.KeyCode) then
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
		elseif input.KeyCode == Enum.KeyCode.Space then
			jump()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			release("Pulse")
		end
		for _, ability in activeStyle.Order do
			local info = (activeStyle.Abilities :: any)[ability]
			if info and (info.key == input.KeyCode or info.gamepadKey == input.KeyCode) then
				release(ability)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		for _, other in Players:GetPlayers() do
			local character = other.Character
			if character and character:GetAttribute("PulsoEquipped") and not auras[character] then
				auras[character] = VFX.aura(character)
			end
		end
		for character, destroy in auras do
			if not character.Parent or not character:GetAttribute("PulsoEquipped")
				or not (character:FindFirstChild("PulsoAstralGlove") or character:FindFirstChild("MantoNuloSkin")) then
				destroy()
				auras[character] = nil
				if not character.Parent then
					serial[character] = nil
				end
			end
		end
	end)

	local function watchLand(character: Model)
		local humanoid = character:WaitForChild("Humanoid", 5)
		if not (humanoid and humanoid:IsA("Humanoid")) then
			return
		end
		humanoid.StateChanged:Connect(function(_, new)
			if new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Jumping then
				local root = character:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					VFX.landDust(root.Position - Vector3.new(0, 2.6, 0))
				end
			end
		end)
	end
	player.CharacterAdded:Connect(watchLand)
	if player.Character then
		task.spawn(watchLand, player.Character)
	end

	send("Sync")
end

return StyleController
