--!strict
-- HUD de combate no padrao da referencia mobile.
-- Joystick, pulo, combate, hotbar e menu ficam aqui; nomes, teclas e habilidades
-- vem de StyleConfig e HudConfig, entao um estilo novo atualiza a HUD automaticamente.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local StyleCatalog = require(Shared.Config.StyleCatalog)
local HudConfig = require(Shared.Config.HudConfig)

local CL = HudConfig.Colors
local L = HudConfig.Layout
local TOUCH = UserInputService.TouchEnabled
local DESIGN_W = if TOUCH then 900 else L.ReferenceWidth
local DESIGN_H = if TOUCH then 400 else L.ReferenceHeight

local HUD = {}
local gui: ScreenGui
local root: Frame
local stage: Frame
local joystick: Frame? = nil
local joyKnob: Frame? = nil
local jumpBtn: TextButton? = nil
local skillSlots: { [string]: any } = {}
local combatRows: { [string]: any } = {}
local menu: Frame? = nil
local menuBtn: TextButton
local toast: Frame
local toastText: TextLabel
local panelEquip: TextButton? = nil
local panelQuality: TextButton? = nil
local panelInfo: TextLabel? = nil
local hintLabel: TextLabel? = nil
local chargeBar: Frame
local chargeFill: Frame
local comboCount: TextLabel
local comboLabel: TextLabel
local callbacks: any = {}
local joyTouchId: InputObject? = nil
local equipped = false
local blocking = false
local messageStamp = 0
local chargeStart: number? = nil
local energy = 100
local energyStamp = 0
local player = Players.LocalPlayer
local activeStyle: any = StyleConfig
local styleLabel: TextLabel? = nil

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local inst = Instance.new(class)
	for k, v in props do
		(inst :: any)[k] = v
	end
	inst.Parent = parent
	return inst
end

local function label(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }): TextLabel
	props.Text = text
	props.TextSize = size
	props.TextColor3 = color
	props.Font = font
	props.BackgroundTransparency = 1
	props.Active = false
	return make("TextLabel", props, parent)
end

local function fit()
	if not gui or not stage or not root then
		return
	end
	local s = L.FallbackScale
	if gui.AbsoluteSize.X > 0 then
		s = math.min(gui.AbsoluteSize.X / DESIGN_W, gui.AbsoluteSize.Y / DESIGN_H)
		s = math.clamp(s, 0.35, 2.2)
	end
	local sc = stage:FindFirstChildOfClass("UIScale") :: UIScale
	sc.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
end

local function bindHold(button: GuiButton, ability: string)
	local held, kind = false, nil
	local function begin(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if held then
			return
		end
		held = true
		kind = input.UserInputType
		callbacks.press(ability)
	end
	local function finish(input: InputObject)
		if not held or not kind then
			return
		end
		if input.UserInputType == kind then
			held = false
			kind = nil
			callbacks.release(ability)
		end
	end
	button.InputBegan:Connect(begin)
	button.InputEnded:Connect(finish)
	UserInputService.InputEnded:Connect(finish)
end

local function keyBadge(parent: Instance, text: string, size: number)
	local badge = make("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 11 }, parent)
	make("UIStroke", { Color = CL.Contorno, Thickness = 2, Transparency = 0.1 }, badge)
	local lbl = label(badge, text, if text == "M1" then 14 else 18, CL.Texto, Enum.Font.GothamBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 12 })
	return badge, lbl
end

local function tintFor(ability: string): Color3
	local info = (activeStyle.Abilities :: any)[ability]
	if info and info.color then
		return info.color
	end
	return CL.Texto
end

local function skillDisplayName(ability: string): string
	local info = (activeStyle.Abilities :: any)[ability]
	if info and info.name then
		local n = info.name
		if TOUCH then
			n = n:gsub("^Combo ", "")
		end
		return n
	end
	return ability
end

local function createSkillSlot(parent: Frame, ability: string, keyName: string, x: number, width: number)
	local info = (activeStyle.Abilities :: any)[ability]
	local btn = make("TextButton", { Name = "Skill_" .. ability, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(width, 56), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, Selectable = false, ZIndex = 10 }, parent)
	local nameColor = if info then tintFor(ability) else CL.Suave
	local nameLabel = label(btn, if info then skillDisplayName(ability) else "livre", if TOUCH then 17 else 21, nameColor, Enum.Font.GothamBold, { Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -48, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 11 })
	local badge, keyLabel = keyBadge(btn, keyName, 40)
	badge.Name = "KeyBadge"
	badge.AnchorPoint = Vector2.new(1, 0)
	badge.Position = UDim2.new(1, -2, 0, 8)
	local color = tintFor(ability)
	local stroke = badge:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = color
	end
	if not info then
		return nil
	end
	local cover = make("Frame", { Name = "CooldownCover", Size = UDim2.fromScale(1, 1), BackgroundColor3 = CL.Escuro, BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 13 }, btn)
	local timer = label(cover, "", 16, CL.Texto, Enum.Font.GothamBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 14 })
	skillSlots[ability] = { button = btn, nameLabel = nameLabel, keyLabel = keyLabel, cover = cover, timer = timer, accent = color, cooldownUntil = 0 }
	if color ~= CL.Texto then
		nameLabel.TextColor3 = color
		keyLabel.TextColor3 = color
	end
	if ability == "ComboExtender" then
		bindHold(btn, ability)
	else
		btn.Activated:Connect(function()
			if callbacks.press then
				callbacks.press(ability)
			end
		end)
	end
	return btn
end

local function createCombatRow(title: string, keyName: string, ability: string, yOffset: number)
	local row = make("TextButton", { Name = "CombatHint_" .. ability, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, yOffset), Size = UDim2.fromOffset(if TOUCH then 200 else 184, if TOUCH then 62 else 46), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, Selectable = false, ZIndex = 10 }, stage)
	local keySize = if TOUCH then 48 else 40
	local nameLabel = label(row, title, if TOUCH then 20 else 22, CL.Texto, Enum.Font.GothamBold, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(keySize + 12), 0.5, 0), Size = UDim2.new(1, -(keySize + 22), 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 11 })
	local badge, keyLabel = keyBadge(row, keyName, keySize)
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, 0, 0.5, 0)
	combatRows[ability] = { button = row, nameLabel = nameLabel, keyLabel = keyLabel }
	if ability == "Pulse" or ability == "Block" then
		bindHold(row, ability)
	else
		row.Activated:Connect(function()
			if callbacks.press then
				callbacks.press(ability)
			end
		end)
	end
	return row
end

local function setMenu(visible: boolean)
	if menu then
		(menu :: Frame).Visible = visible
	end
end

function HUD.message(text: string)
	if not toast then
		return
	end
	messageStamp += 1
	local stamp = messageStamp
	toastText.Text = text
	toast.Visible = text ~= ""
	task.delay(2.2, function()
		if stamp == messageStamp and toast.Parent then
			toast.Visible = false
			toastText.Text = ""
		end
	end)
end

function HUD.flash(ability: string)
	local slot = skillSlots[ability]
	if slot then
		slot.nameLabel.TextColor3 = CL.Foco
		task.delay(0.18, function()
			if slot.nameLabel.Parent then
				slot.nameLabel.TextColor3 = slot.accent
			end
		end)
	end
	local row = combatRows[ability]
	if row then
		row.nameLabel.TextColor3 = CL.Foco
		task.delay(0.18, function()
			if row.nameLabel.Parent then
				row.nameLabel.TextColor3 = CL.Texto
			end
		end)
	end
end

function HUD.update(state: any)
	if state.style then
		HUD.setStyle(state.style)
	end
	if state.equipped ~= nil then
		equipped = state.equipped == true
	end
	if state.energy then
		energy = state.energy
		energyStamp = workspace:GetServerTimeNow()
	end
	if state.cooldowns then
		for ability, expiry in state.cooldowns do
			local slot = skillSlots[ability]
			if slot and type(expiry) == "number" then
				slot.cooldownUntil = math.max(slot.cooldownUntil, expiry)
			end
		end
	end
	if state.combo then
		HUD.setCombo(state.combo)
	end
	if state.reason then
		HUD.message(state.reason)
	end
	if panelEquip then
		(panelEquip :: TextButton).Text = if equipped then "Desequipar" else "Equipar"
	end
	if not equipped then
		HUD.charge(false)
	end
end

function HUD.cooldown(ability: string, duration: number)
	local slot = skillSlots[ability]
	if slot then
		slot.cooldownUntil = workspace:GetServerTimeNow() + duration
	end
end

function HUD.charge(active: boolean)
	chargeStart = if active then os.clock() else nil
	if chargeBar then
		chargeBar.Visible = active
	end
	if not active and chargeFill then
		chargeFill.Size = UDim2.fromScale(0, 1)
	end
end

function HUD.togglePanel()
	setMenu(not (menu and (menu :: Frame).Visible))
end

function HUD.setQualityText(name: string)
	if panelQuality then
		(panelQuality :: TextButton).Text = "Qualidade: " .. name
	end
end

function HUD.setCombo(count: number)
	if not comboCount then
		return
	end
	if count > 0 then
		comboCount.Text = tostring(count)
		comboLabel.Visible = true
		comboCount.Visible = true
	else
		comboCount.Visible = false
		comboLabel.Visible = false
	end
end

function HUD.setEquipped(value: boolean)
	equipped = value
	if panelEquip then
		(panelEquip :: TextButton).Text = if value then "Desequipar" else "Equipar"
	end
end

function HUD.setBlocking(value: boolean)
	if blocking == value then
		return
	end
	blocking = value
	local row = combatRows["Block"]
	if row then
		row.nameLabel.TextColor3 = if value then CL.Foco else CL.Texto
	end
end

function HUD.isMenuOpen(): boolean
	return menu ~= nil and (menu :: Frame).Visible
end

local function refreshStyleText()
	if styleLabel then
		styleLabel.Text = "Estilo: " .. tostring(activeStyle.Name or "Padrão")
	end
	if panelInfo then
		local parts = {}
		for _, key in (activeStyle.Order :: any) do
			local inf = (activeStyle.Abilities :: any)[key]
			if inf then
				table.insert(parts, (if inf.keyName then inf.keyName else "?") .. ": " .. inf.name)
			end
		end
		panelInfo.Text = table.concat(parts, "  -  ")
	end
	if hintLabel then
		local extra = if activeStyle.Id == "MantoNulo" then "E: Orbe" else "E: Extender"
		hintLabel.Text = "F: Defesa   Q: Esquiva   " .. extra .. "   Espaço: Pulo"
	end
end

local function buildMenu(parent: Frame)
	local box = make("Frame", { Name = "Menu", Size = UDim2.fromOffset(380, 330), Position = UDim2.fromOffset(24, 96), BackgroundColor3 = CL.Cartao, BackgroundTransparency = 0.06, BorderSizePixel = 0, Visible = false, ZIndex = 30 }, parent)
	menu = box
	make("UICorner", { CornerRadius = UDim.new(0, 18) }, box)
	make("UIStroke", { Color = CL.Contorno, Thickness = 2, Transparency = 0.35 }, box)
	label(box, "MENU", 20, CL.Texto, Enum.Font.GothamBlack, { Position = UDim2.fromOffset(20, 14), Size = UDim2.fromOffset(200, 30), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 31 })
	local close = make("TextButton", { Name = "Fechar", Position = UDim2.fromOffset(326, 14), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = CL.Escuro, Text = "X", TextColor3 = CL.Texto, TextSize = 26, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 31 }, box)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, close)
	close.Activated:Connect(function()
		setMenu(false)
	end)
	local function item(text: string, y: number, cb: () -> ()): TextButton
		local b = make("TextButton", { Position = UDim2.fromOffset(20, y), Size = UDim2.fromOffset(340, 44), BackgroundColor3 = CL.Cartao, BackgroundTransparency = 0.12, BorderSizePixel = 0, Text = text, TextColor3 = CL.Texto, TextSize = 18, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = true, ZIndex = 31 }, box)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
		make("UIStroke", { Color = CL.Contorno, Thickness = 1, Transparency = 0.7 }, b)
		b.Activated:Connect(cb)
		return b
	end
	item("Estilo de luta", 60, function()
		setMenu(false)
		if callbacks.action then
			callbacks.action("SelectStyle")
		end
	end)
	panelEquip = item("Desequipar", 112, function()
		if callbacks.action then
			callbacks.action("Unequip")
		end
	end)
	panelQuality = item("Qualidade", 164, function()
		if callbacks.action then
			callbacks.action("Quality")
		end
	end)
	item("Demonstracao", 216, function()
		if callbacks.action then
			callbacks.action("Demo")
		end
	end)
	panelInfo = label(box, "", 13, CL.Suave, Enum.Font.Gotham, { Position = UDim2.fromOffset(20, 270), Size = UDim2.fromOffset(340, 46), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 31 })
	refreshStyleText()
end

local function buildJoystick(parent: Frame)
	local size = 200
	local joy = make("Frame", { Name = "Joystick", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 52, 1, -64), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Active = true, ZIndex = 8 }, parent)
	joystick = joy
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, joy)
	local ring = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	make("UIStroke", { Color = CL.Anel, Thickness = 2, Transparency = 0.15 }, ring)
	local inner = make("Frame", { Size = UDim2.fromScale(0.84, 0.84), Position = UDim2.fromScale(0.08, 0.08), BackgroundColor3 = CL.Cartao, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2 }, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, inner)
	local knob = make("Frame", { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.36, 0.36), BackgroundColor3 = CL.Thumb, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 3 }, joy)
	joyKnob = knob
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	make("UIStroke", { Color = CL.Contorno, Thickness = 2, Transparency = 0.4 }, knob)

	local function setJoy(nx: number, ny: number)
		if callbacks.move then
			callbacks.move(nx, ny)
		end
	end

	local function updateKnob(px: number, py: number)
		local half = joy.AbsoluteSize.X * 0.5
		if half <= 0 then
			return
		end
		local cx, cy = joy.AbsolutePosition.X + half, joy.AbsolutePosition.Y + half
		local dx, dy = (px - cx) / half, (py - cy) / half
		local mag = math.sqrt(dx * dx + dy * dy)
		if mag > 1 then
			dx, dy = dx / mag, dy / mag
		end
		knob.Position = UDim2.fromScale(0.5 + dx * 0.34, 0.5 + dy * 0.34)
		setJoy(dx, dy)
	end

	joy.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		if joyTouchId ~= nil then
			return
		end
		joyTouchId = input
		updateKnob(input.Position.X, input.Position.Y)
	end)
	joy.InputChanged:Connect(function(input: InputObject)
		if joyTouchId ~= input then
			return
		end
		updateKnob(input.Position.X, input.Position.Y)
	end)
	joy.InputEnded:Connect(function(input: InputObject)
		if joyTouchId ~= input then
			return
		end
		joyTouchId = nil
		knob.Position = UDim2.fromScale(0.5, 0.5)
		setJoy(0, 0)
	end)
end

local function buildJump(parent: Frame)
	local jump = make("TextButton", { Name = "Jump", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -30, 1, -70), Size = UDim2.fromOffset(170, 170), BackgroundColor3 = CL.Escuro, BackgroundTransparency = 0.18, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 8 }, parent)
	jumpBtn = jump
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, jump)
	make("UIStroke", { Color = CL.Anel, Thickness = 3, Transparency = 0.1 }, jump)
	label(jump, "^", 56, CL.Texto, Enum.Font.GothamBlack, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 9 })
	jump.Activated:Connect(function()
		if callbacks.jump then
			callbacks.jump()
		end
	end)
end

local function build(parent: Frame)
	root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Active = false }, parent)
	stage = make("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Active = false }, root)
	make("UIScale", { Scale = 1 }, stage)

	styleLabel = label(stage, "Estilo: " .. tostring(activeStyle.Name or "Padrão"), 17, CL.Texto, Enum.Font.GothamBold, { Position = UDim2.fromOffset(28, 88), Size = UDim2.fromOffset(320, 30), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 2 })
	menuBtn = make("TextButton", { Name = "MenuBtn", Position = UDim2.fromOffset(22, 22), Size = UDim2.fromOffset(54, 54), BackgroundColor3 = CL.Placa, BackgroundTransparency = 0.05, BorderSizePixel = 0, Text = "MENU", TextColor3 = CL.Texto, TextSize = 18, Font = Enum.Font.GothamBlack, AutoButtonColor = false, ZIndex = 20 }, stage)
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, menuBtn)
	menuBtn.Activated:Connect(function()
		setMenu(not (menu and (menu :: Frame).Visible))
	end)
	buildMenu(stage)

	createCombatRow("Soco", HudConfig.Combat.Soco.keyName, HudConfig.Combat.Soco.ability, -108)
	createCombatRow("Defesa", HudConfig.Combat.Defesa.keyName, HudConfig.Combat.Defesa.ability, 0)
	createCombatRow("Esquiva", HudConfig.Combat.Esquiva.keyName, HudConfig.Combat.Esquiva.ability, 108)

	local slots = HudConfig.buildSlots(activeStyle)
	local hw = if TOUCH then 130 else 185
	local gap = if TOUCH then 10 else 23
	local total = 0
	for i = 1, #slots do
		total += hw
		if i < #slots then
			total += gap
		end
	end
	local bar = make("Frame", { Name = "CombatHotbar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if TOUCH then -128 else -118), Size = UDim2.fromOffset(total, 56), BackgroundTransparency = 1, Active = false, ZIndex = 10 }, stage)
	local x = 0
	for i, slotData in slots do
		createSkillSlot(bar, slotData.ability, slotData.keyName, x, hw)
		x += hw
		if i < #slots then
			make("Frame", { Name = "SlotDivider", Position = UDim2.fromOffset(x + math.floor(gap / 2), 8), Size = UDim2.fromOffset(1, 40), BackgroundColor3 = CL.Suave, BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = false, ZIndex = 11 }, bar)
			x += gap
		end
	end

	comboCount = label(stage, "", 26, CL.Foco, Enum.Font.GothamBlack, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(0.5, 30, 1, if TOUCH then -76 else -64), Size = UDim2.fromOffset(90, 36), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center, Visible = false, ZIndex = 3 })
	comboLabel = label(stage, "COMBO", 16, CL.Texto, Enum.Font.GothamBlack, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.5, 36, 1, if TOUCH then -76 else -64), Size = UDim2.fromOffset(110, 36), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Visible = false, ZIndex = 3 })

	label(stage, if TOUCH then "Clique: combo   Q: esquiva   F: defesa" else "Combo: clique      Esquiva: Q      Defesa: F", if TOUCH then 14 else 17, CL.Texto, Enum.Font.GothamBold, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if TOUCH then -76 else -64), Size = UDim2.fromOffset(if TOUCH then 420 else 600, 28), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 2 })

	chargeBar = make("Frame", { Name = "ChargeBar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if TOUCH then -190 else -174), Size = UDim2.fromOffset(190, 5), BackgroundColor3 = CL.Anel, BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 3 }, stage)
	chargeFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = CL.Foco, BorderSizePixel = 0, Active = false }, chargeBar)

	toast = make("Frame", { Name = "CombatToast", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 28, 1, -38), Size = UDim2.fromOffset(300, 40), BackgroundColor3 = CL.Cartao, BackgroundTransparency = 0.15, BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 5 }, stage)
	make("UICorner", { CornerRadius = UDim.new(0, 20) }, toast)
	local infoIcon = make("TextLabel", { Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = CL.Texto, Text = "i", TextColor3 = CL.Escuro, TextSize = 18, Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Active = false }, toast)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, infoIcon)
	toastText = label(toast, "", 13, CL.Texto, Enum.Font.Gotham, { Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -54, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center })

	if TOUCH then
		buildJoystick(stage)
		buildJump(stage)
	else
		hintLabel = label(stage, "F: Defesa   Q: Esquiva   E: Extender   Espaço: Pulo", 14, CL.Suave, Enum.Font.GothamBold, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -26), Size = UDim2.fromOffset(520, 22), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 2 })
	end
	refreshStyleText()
	fit()
end

function HUD.init(handlers: any)
	callbacks = handlers
	local playerGui = player:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("PulsoHUD")
	if old then
		old:Destroy()
	end
	skillSlots = {}
	combatRows = {}
	joystick = nil
	joyKnob = nil
	jumpBtn = nil
	menu = nil
	panelEquip = nil
	panelQuality = nil
	panelInfo = nil
	hintLabel = nil
	styleLabel = nil
	joyTouchId = nil

	gui = make("ScreenGui", { Name = "PulsoHUD", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 8, Enabled = true }, playerGui)
	build(gui)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	RunService.RenderStepped:Connect(function()
		local ok, err = pcall(function()
			if not gui.Parent then
				return
			end
			local now = workspace:GetServerTimeNow()
			local currentEnergy = math.min(activeStyle.EnergyMax or StyleConfig.EnergyMax, energy + (now - energyStamp) * (activeStyle.EnergyRegen or StyleConfig.EnergyRegen))
			for ability, slot in skillSlots do
				local info = (activeStyle.Abilities :: any)[ability]
				if not info then
					continue
				end
				local remaining = (slot.cooldownUntil or 0) - now
				local cooling = remaining > 0.05
				local hasEnergy = currentEnergy >= (info.cost or 0)
				slot.cover.Visible = cooling or not hasEnergy
				slot.timer.Text = if cooling then string.format("%.1f", remaining) elseif not hasEnergy then "SEM ENERGIA" else ""
				slot.nameLabel.TextColor3 = if cooling or not hasEnergy then CL.Suave else slot.accent
				slot.keyLabel.TextColor3 = if cooling or not hasEnergy then CL.Suave else slot.accent
			end
			if chargeStart then
				chargeFill.Size = UDim2.fromScale(math.clamp((os.clock() - chargeStart) / StyleConfig.ChargeMax, 0, 1), 1)
			end
		end)
		if not ok then
			warn("[PulsoHUD] " .. tostring(err))
		end
	end)
end

function HUD.setStyle(styleId: string?)
	local nextStyle = StyleCatalog.get(styleId)
	if nextStyle == activeStyle and stage and stage:FindFirstChild("CombatHotbar") then
		return
	end
	activeStyle = nextStyle
	refreshStyleText()
	if not stage then
		return
	end
	local old = stage:FindFirstChild("CombatHotbar")
	if old then
		old:Destroy()
	end
	skillSlots = {}
	local slots = HudConfig.buildSlots(activeStyle)
	local hw = if TOUCH then 130 else 185
	local gap = if TOUCH then 10 else 23
	local total = 0
	for i = 1, #slots do
		total += hw
		if i < #slots then
			total += gap
		end
	end
	local bar = make("Frame", { Name = "CombatHotbar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if TOUCH then -128 else -118), Size = UDim2.fromOffset(total, 56), BackgroundTransparency = 1, Active = false, ZIndex = 10 }, stage)
	local x = 0
	for i, slotData in slots do
		createSkillSlot(bar, slotData.ability, slotData.keyName, x, hw)
		x += hw
		if i < #slots then
			make("Frame", { Name = "SlotDivider", Position = UDim2.fromOffset(x + math.floor(gap / 2), 8), Size = UDim2.fromOffset(1, 40), BackgroundColor3 = CL.Suave, BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = false, ZIndex = 11 }, bar)
			x += gap
		end
	end
end

return HUD
