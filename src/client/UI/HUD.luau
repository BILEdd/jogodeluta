--!strict
-- HUD de combate fosca, com as cores e fontes de Theme.luau.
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
local Theme = require(script.Parent.Theme)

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
local energyFill: Frame? = nil
local energyText: TextLabel? = nil
local comboCount: TextLabel
local comboLabel: TextLabel
local keyHintLabel: TextLabel? = nil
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
	props.TextStrokeColor3 = props.TextStrokeColor3 or Theme.Contorno
	props.TextStrokeTransparency = if props.TextStrokeTransparency ~= nil then props.TextStrokeTransparency else 0.18
	return make("TextLabel", props, parent)
end

local function plate(guiObject: GuiObject, fill: Color3, transparency: number?)
	guiObject.BackgroundColor3 = fill
	guiObject.BackgroundTransparency = transparency or 0.08
	guiObject.BorderSizePixel = 0
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, guiObject)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject)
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
	local badge = make("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Theme.Areia,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 11,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, badge)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.05 }, badge)
	local fontSize = if text == "M1" then (if TOUCH then 13 else 14) else (if TOUCH then 16 else 18)
	local lbl = label(badge, text, fontSize, Theme.Fundo, Theme.Titulo, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextStrokeTransparency = 1,
		ZIndex = 12,
	})
	return badge, lbl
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

local function slotMetrics(): (number, number, number)
	local hw = if TOUCH then 124 else 196
	local hh = if TOUCH then 58 else 60
	local gap = if TOUCH then 8 else 16
	return hw, hh, gap
end

local function createSkillSlot(parent: Frame, ability: string, keyName: string, x: number, width: number, height: number)
	local info = (activeStyle.Abilities :: any)[ability]
	local btn = make("TextButton", {
		Name = "Skill_" .. ability,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.fromOffset(width, height),
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Selectable = false,
		ZIndex = 10,
	}, parent)
	plate(btn, if info then Theme.Placa else Theme.Painel, if info then 0.06 else 0.18)
	local nameColor = if info then Theme.Texto else Theme.Suave
	local nameSize = if TOUCH then 15 else 17
	local nameLabel = label(btn, if info then skillDisplayName(ability) else "livre", nameSize, nameColor, Theme.Forte, {
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -52, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 11,
	})
	local badgeSize = if TOUCH then 36 else 38
	local badge, keyLabel = keyBadge(btn, keyName, badgeSize)
	badge.Name = "KeyBadge"
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -8, 0.5, 0)
	badge.ZIndex = 15
	keyLabel.ZIndex = 16
	if not info then
		return nil
	end
	local cover = make("Frame", {
		Name = "CooldownCover",
		Size = UDim2.new(1, -(badgeSize + 12), 1, 0),
		BackgroundColor3 = Theme.Fundo,
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 13,
	}, btn)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, cover)
	local timer = label(cover, "", if TOUCH then 13 else 16, Theme.Texto, Theme.Titulo, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextScaled = TOUCH,
		ZIndex = 14,
	})
	skillSlots[ability] = {
		button = btn,
		nameLabel = nameLabel,
		keyLabel = keyLabel,
		cover = cover,
		timer = timer,
		accent = Theme.Texto,
		cooldownUntil = 0,
		flashUntil = 0,
	}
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

local function rebuildHotbar()
	if not stage then
		return
	end
	local old = stage:FindFirstChild("CombatHotbar")
	if old then
		old:Destroy()
	end
	skillSlots = {}
	local slots = HudConfig.buildSlots(activeStyle)
	local hw, hh, gap = slotMetrics()
	local total = 0
	for i = 1, #slots do
		total += hw
		if i < #slots then
			total += gap
		end
	end
	local barY = if TOUCH then -10 else -108
	local bar = make("Frame", {
		Name = "CombatHotbar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, barY),
		Size = UDim2.fromOffset(math.max(total, 280), hh + 28),
		BackgroundColor3 = Theme.Fundo,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 9,
	}, stage)
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, bar)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.25 }, bar)
	local energyTrack = make("Frame", {
		Name = "EnergyTrack",
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.new(1, -20, 0, 8),
		BackgroundColor3 = Theme.Painel,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 10,
	}, bar)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, energyTrack)
	energyFill = make("Frame", {
		Name = "EnergyFill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Destaque,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 11,
	}, energyTrack)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, energyFill)
	energyText = label(bar, "100", if TOUCH then 15 else 16, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 2),
		Size = UDim2.fromOffset(56, 20),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 12,
	})
	energyTrack.Size = UDim2.new(1, -76, 0, 8)
	local slotsRow = make("Frame", {
		Name = "Slots",
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, hh),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 10,
	}, bar)
	local x = math.floor((math.max(total, 280) - total) / 2)
	for i, slotData in slots do
		createSkillSlot(slotsRow, slotData.ability, slotData.keyName, x, hw, hh)
		x += hw
		if i < #slots then
			x += gap
		end
	end
end

local function createCombatRow(title: string, keyName: string, ability: string, yOffset: number)
	local rowW = if TOUCH then 168 else 196
	local rowH = if TOUCH then 56 else 50
	local row = make("TextButton", {
		Name = "CombatHint_" .. ability,
		AnchorPoint = if TOUCH then Vector2.new(1, 1) else Vector2.new(1, 0.5),
		Position = if TOUCH then UDim2.new(1, -16, 1, yOffset) else UDim2.new(1, -22, 0.5, yOffset),
		Size = UDim2.fromOffset(rowW, rowH),
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Selectable = false,
		ZIndex = 10,
	}, stage)
	plate(row, Theme.Placa, 0.08)
	local keySize = if TOUCH then 46 else 38
	local nameLabel = label(row, title, if TOUCH then 20 else 20, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(keySize + 16), 0.5, 0),
		Size = UDim2.new(1, -(keySize + 26), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
	})
	local badge, keyLabel = keyBadge(row, keyName, keySize)
	badge.AnchorPoint = Vector2.new(1, 0.5)
	badge.Position = UDim2.new(1, -8, 0.5, 0)
	combatRows[ability] = { button = row, nameLabel = nameLabel, keyLabel = keyLabel, flashUntil = 0 }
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
	local untilTime = os.clock() + 0.18
	local slot = skillSlots[ability]
	if slot then
		slot.flashUntil = untilTime
		slot.nameLabel.TextColor3 = Theme.Destaque
	end
	local row = combatRows[ability]
	if row then
		row.flashUntil = untilTime
		row.nameLabel.TextColor3 = Theme.Destaque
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
		if keyHintLabel then
			keyHintLabel.Visible = false
		end
	else
		comboCount.Visible = false
		comboLabel.Visible = false
		if keyHintLabel then
			keyHintLabel.Visible = true
		end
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
		row.nameLabel.TextColor3 = if value then Theme.Destaque else Theme.Texto
		row.button.BackgroundColor3 = if value then Theme.Acao else Theme.Placa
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
	local box = make("Frame", {
		Name = "Menu",
		Size = UDim2.fromOffset(if TOUCH then 340 else 380, if TOUCH then 318 else 330),
		Position = UDim2.fromOffset(24, 96),
		BackgroundColor3 = Theme.Fundo,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 30,
	}, parent)
	menu = box
	make("UICorner", { CornerRadius = UDim.new(0, 16) }, box)
	make("UIStroke", { Color = Theme.Borda, Thickness = 3, Transparency = 0.1 }, box)
	label(box, "MENU", 20, Theme.Texto, Theme.Titulo, {
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.fromOffset(200, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 31,
	})
	local close = make("TextButton", {
		Name = "Fechar",
		Position = UDim2.new(1, -54, 0, 12),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Theme.Painel,
		Text = "X",
		TextColor3 = Theme.Texto,
		TextSize = 24,
		Font = Theme.Titulo,
		TextStrokeColor3 = Theme.Contorno,
		TextStrokeTransparency = 0.2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		ZIndex = 31,
	}, box)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, close)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2 }, close)
	close.Activated:Connect(function()
		setMenu(false)
	end)
	local itemW = if TOUCH then 300 else 340
	local function item(text: string, y: number, cb: () -> ()): TextButton
		local b = make("TextButton", {
			Position = UDim2.fromOffset(20, y),
			Size = UDim2.fromOffset(itemW, 44),
			BackgroundColor3 = Theme.Placa,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			Text = text,
			TextColor3 = Theme.Texto,
			TextSize = 18,
			Font = Theme.Forte,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeColor3 = Theme.Contorno,
			TextStrokeTransparency = 0.25,
			AutoButtonColor = true,
			ZIndex = 31,
		}, box)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
		make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.2 }, b)
		make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, b)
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
	panelInfo = label(box, "", 13, Theme.Suave, Theme.Corpo, {
		Position = UDim2.fromOffset(20, 270),
		Size = UDim2.fromOffset(itemW, 46),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		ZIndex = 31,
	})
	refreshStyleText()
end

local function buildJoystick(parent: Frame)
	local size = 150
	local joy = make("Frame", {
		Name = "Joystick",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -16),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 8,
	}, parent)
	joystick = joy
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, joy)
	local ring = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	make("UIStroke", { Color = Theme.Borda, Thickness = 3, Transparency = 0.1 }, ring)
	local inner = make("Frame", {
		Size = UDim2.fromScale(0.84, 0.84),
		Position = UDim2.fromScale(0.08, 0.08),
		BackgroundColor3 = Theme.Painel,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, inner)
	local knob = make("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.36, 0.36),
		BackgroundColor3 = Theme.Areia,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, joy)
	joyKnob = knob
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.15 }, knob)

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

	local function releaseJoy(input: InputObject)
		if joyTouchId ~= input then
			return
		end
		joyTouchId = nil
		knob.Position = UDim2.fromScale(0.5, 0.5)
		setJoy(0, 0)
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
	joy.InputEnded:Connect(releaseJoy)
	UserInputService.InputEnded:Connect(releaseJoy)
end

local function buildJump(parent: Frame)
	local jump = make("TextButton", {
		Name = "Jump",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(108, 108),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
	}, parent)
	jumpBtn = jump
	jump.BackgroundColor3 = Theme.Placa
	jump.BackgroundTransparency = 0.08
	jump.BorderSizePixel = 0
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, jump)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, jump)
	label(jump, "PULO", 22, Theme.Texto, Theme.Titulo, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 9,
	})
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

	local styleChip = make("Frame", {
		Name = "StyleChip",
		Position = UDim2.fromOffset(22, 86),
		Size = UDim2.fromOffset(if TOUCH then 260 else 300, 32),
		BackgroundColor3 = Theme.Fundo,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	}, stage)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, styleChip)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.3 }, styleChip)
	styleLabel = label(styleChip, "Estilo: " .. tostring(activeStyle.Name or "Padrão"), 16, Theme.Texto, Theme.Forte, {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -16, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 3,
	})
	menuBtn = make("TextButton", {
		Name = "MenuBtn",
		Position = UDim2.fromOffset(22, 22),
		Size = UDim2.fromOffset(if TOUCH then 72 else 64, if TOUCH then 52 else 48),
		Text = "MENU",
		TextColor3 = Theme.Texto,
		TextSize = 16,
		Font = Theme.Titulo,
		TextStrokeColor3 = Theme.Contorno,
		TextStrokeTransparency = 0.2,
		AutoButtonColor = false,
		ZIndex = 20,
	}, stage)
	plate(menuBtn, Theme.Placa, 0.04)
	menuBtn.Activated:Connect(function()
		setMenu(not (menu and (menu :: Frame).Visible))
	end)
	buildMenu(stage)

	if TOUCH then
		createCombatRow("Soco", HudConfig.Combat.Soco.keyName, HudConfig.Combat.Soco.ability, -268)
		createCombatRow("Defesa", HudConfig.Combat.Defesa.keyName, HudConfig.Combat.Defesa.ability, -204)
		createCombatRow("Esquiva", HudConfig.Combat.Esquiva.keyName, HudConfig.Combat.Esquiva.ability, -140)
	else
		createCombatRow("Soco", HudConfig.Combat.Soco.keyName, HudConfig.Combat.Soco.ability, -62)
		createCombatRow("Defesa", HudConfig.Combat.Defesa.keyName, HudConfig.Combat.Defesa.ability, 0)
		createCombatRow("Esquiva", HudConfig.Combat.Esquiva.keyName, HudConfig.Combat.Esquiva.ability, 62)
	end

	rebuildHotbar()

	comboCount = label(stage, "", 26, Theme.Destaque, Theme.Titulo, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, 28, 1, if TOUCH then -108 else -206),
		Size = UDim2.fromOffset(90, 34),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Visible = false,
		ZIndex = 4,
	})
	comboLabel = label(stage, "COMBO", 16, Theme.Texto, Theme.Titulo, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, 34, 1, if TOUCH then -108 else -206),
		Size = UDim2.fromOffset(110, 34),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Visible = false,
		ZIndex = 4,
	})

	keyHintLabel = label(stage, if TOUCH then "Toque: Soco, Esquiva, Defesa" else "Combo: clique      Esquiva: Q      Defesa: F", if TOUCH then 14 else 16, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -108 else -206),
		Size = UDim2.fromOffset(if TOUCH then 420 else 620, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 3,
	})

	chargeBar = make("Frame", {
		Name = "ChargeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -140 else -238),
		Size = UDim2.fromOffset(200, 8),
		BackgroundColor3 = Theme.Painel,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 3,
	}, stage)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, chargeBar)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2 }, chargeBar)
	chargeFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Destaque, BorderSizePixel = 0, Active = false }, chargeBar)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, chargeFill)

	toast = make("Frame", {
		Name = "CombatToast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(if TOUCH then 320 else 360, 42),
		BackgroundColor3 = Theme.Painel,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 25,
	}, stage)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, toast)
	make("UIStroke", { Color = Theme.Contorno, Thickness = 2, Transparency = 0.15 }, toast)
	local infoIcon = make("TextLabel", {
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.Areia,
		Text = "i",
		TextColor3 = Theme.Fundo,
		TextSize = 18,
		Font = Theme.Titulo,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 26,
	}, toast)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, infoIcon)
	toastText = label(toast, "", 14, Theme.Texto, Theme.Corpo, {
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, -56, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 26,
	})

	if TOUCH then
		buildJoystick(stage)
		buildJump(stage)
	else
		hintLabel = label(stage, "F: Defesa   Q: Esquiva   E: Extender   Espaço: Pulo", 14, Theme.Texto, Theme.Forte, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -22),
			Size = UDim2.fromOffset(560, 22),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
		})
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
	energyFill = nil
	energyText = nil
	keyHintLabel = nil
	joyTouchId = nil

	gui = make("ScreenGui", {
		Name = "PulsoHUD",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 8,
		Enabled = true,
	}, playerGui)
	build(gui)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	RunService.RenderStepped:Connect(function()
		local ok, err = pcall(function()
			if not gui.Parent then
				return
			end
			local now = workspace:GetServerTimeNow()
			local clock = os.clock()
			local maxEnergy = activeStyle.EnergyMax or StyleConfig.EnergyMax
			local currentEnergy = math.min(maxEnergy, energy + (now - energyStamp) * (activeStyle.EnergyRegen or StyleConfig.EnergyRegen))
			if energyFill then
				energyFill.Size = UDim2.fromScale(math.clamp(currentEnergy / math.max(maxEnergy, 1), 0, 1), 1)
			end
			if energyText then
				energyText.Text = tostring(math.floor(currentEnergy + 0.5))
			end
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
				local flashing = (slot.flashUntil or 0) > clock
				slot.keyLabel.TextColor3 = Theme.Fundo
				if flashing then
					slot.nameLabel.TextColor3 = Theme.Destaque
				elseif cooling or not hasEnergy then
					slot.nameLabel.TextColor3 = Theme.Suave
				else
					slot.nameLabel.TextColor3 = slot.accent
				end
			end
			for ability, row in combatRows do
				local flashing = (row.flashUntil or 0) > clock
				if flashing then
					row.nameLabel.TextColor3 = Theme.Destaque
				elseif ability == "Block" and blocking then
					row.nameLabel.TextColor3 = Theme.Destaque
				else
					row.nameLabel.TextColor3 = Theme.Texto
				end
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
	rebuildHotbar()
end

return HUD
