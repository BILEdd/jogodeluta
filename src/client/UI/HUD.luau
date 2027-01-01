--!strict
-- HUD de combate da referência mobile.
-- Joystick, pulo, Soco/Defesa/Esquiva, barra de habilidades e toast ficam aqui.
-- A barra é sempre as quatro vagas: Punho eco (E), Rajada (R), livre (V) e livre (B).
-- Os botões chamam os mesmos callbacks do StyleController (press/release/action).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)

local HUD = {}
local gui: ScreenGui
local root: Frame
local toast: Frame
local toastText: TextLabel
local chargeBar: Frame
local chargeFill: Frame
local bar: Frame
local slots: { [string]: any } = {}
local hints: { [string]: any } = {}
local joystick: Frame? = nil
local joyKnob: Frame? = nil
local joyTouchId: InputObject? = nil
local cooldowns: { [string]: number } = {}
local customCooldowns: { [string]: number } = {}
local energy = StyleConfig.EnergyMax
local energyStamp = 0
local chargeStart: number? = nil
local messageStamp = 0
local callbacks: any = nil
local viewportConnection: RBXScriptConnection? = nil
local TOUCH = UserInputService.TouchEnabled

local COL = {
	Fundo = Color3.fromRGB(24, 29, 38),
	Placa = Color3.fromRGB(16, 20, 27),
	Cartao = Color3.fromRGB(26, 31, 40),
	Anel = Color3.fromRGB(74, 80, 89),
	Contorno = Color3.fromRGB(220, 224, 228),
	Thumb = Color3.fromRGB(74, 80, 90),
	Texto = Color3.fromRGB(245, 247, 250),
	Suave = Color3.fromRGB(150, 156, 162),
	Escuro = Color3.fromRGB(18, 21, 27),
	Branco = Color3.fromRGB(255, 255, 255),
}
local FONT = Enum.Font.GothamBold
local FONT_BLACK = Enum.Font.GothamBlack

local BAR_SLOTS = {
	{ ability = "Charge", label = "Punho eco", key = "E", kind = "ativo" },
	{ ability = "Special", label = "Rajada", key = "R", kind = "ativo" },
	{ ability = "Extensor", label = "livre", key = "V", kind = "livre" },
	{ ability = "LivreB", label = "livre", key = "B", kind = "livre" },
}

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local o = Instance.new(class)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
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
	if not gui or not root then
		return
	end
	local s = 0.62
	if gui.AbsoluteSize.X > 0 then
		local designW = if TOUCH then 900 else 1600
		local designH = if TOUCH then 420 else 900
		s = math.clamp(math.min(gui.AbsoluteSize.X / designW, gui.AbsoluteSize.Y / designH), 0.35, 2.2)
	end
	local sc = root:FindFirstChildOfClass("UIScale") :: UIScale
	sc.Scale = s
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
		held, kind = true, input.UserInputType
		if callbacks and callbacks.press then
			callbacks.press(ability)
		end
	end
	local function finish(input: InputObject)
		if not held or not kind then
			return
		end
		if input.UserInputType == kind then
			held, kind = false, nil
			if callbacks and callbacks.release then
				callbacks.release(ability)
			end
		end
	end
	button.InputBegan:Connect(begin)
	button.InputEnded:Connect(finish)
	UserInputService.InputEnded:Connect(finish)
end

local function keyBox(parent: Instance, text: string, size: number, textSize: number, z: number): (Frame, TextLabel)
	local box = make("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = z,
	}, parent) :: Frame
	make("UIStroke", { Color = COL.Texto, Thickness = 2, Transparency = 0.12 }, box)
	local lbl = label(box, text, textSize, COL.Texto, FONT, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z + 1,
	})
	return box, lbl
end

local function buildBar(parent: Frame)
	bar = make("Frame", {
		Name = "CombatHotbar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -150),
		Size = UDim2.fromOffset(760, 56),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 10,
	}, parent) :: Frame

	local row = make("Frame", {
		Name = "Slots",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(760, 56),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 10,
	}, bar) :: Frame
	local rowLayout = make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
	}, row) :: UIListLayout
	rowLayout.Name = "SlotsLayout"

	for index, spec in BAR_SLOTS do
		local used = spec.kind == "ativo"
		local item = make("TextButton", {
			Name = "Slot_" .. spec.ability,
			LayoutOrder = index,
			Size = UDim2.fromOffset(if used then 168 else 120, 52),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = used,
			Selectable = false,
			ZIndex = 11,
		}, row) :: TextButton

		local nameLbl = label(item, spec.label, 26, if used then COL.Texto else COL.Suave, FONT, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(0, if used then 118 else 74, 0.5, 0),
			Size = UDim2.fromOffset(if used then 120 else 80, 40),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 12,
		}) :: TextLabel
		local box, keyLbl = keyBox(item, spec.key, 44, 22, 12)
		box.AnchorPoint = Vector2.new(0, 0.5)
		box.Position = UDim2.new(0, if used then 126 else 80, 0.5, 0)
		box.Size = UDim2.fromOffset(if used then 42 else 40, if used then 42 else 40)

		make("Frame", {
			Name = "Divider_" .. index,
			LayoutOrder = 100 + index,
			Size = UDim2.fromOffset(1, 34),
			BackgroundColor3 = COL.Anel,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 11,
		}, row)

		if used then
			local cover = make("Frame", {
				Name = "CooldownCover",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(0, 120, 0.5, 0),
				Size = UDim2.fromOffset(120, 40),
				BackgroundColor3 = COL.Escuro,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				Visible = false,
				Active = false,
				ZIndex = 13,
			}, item)
			make("UICorner", { CornerRadius = UDim.new(0, 8) }, cover)
			local timer = label(cover, "", 16, COL.Texto, FONT, {
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 14,
			})
			slots[spec.ability] = {
				button = item,
				nameLabel = nameLbl,
				keyLabel = keyLbl,
				cover = cover,
				timer = timer,
				active = true,
				kind = spec.kind,
			}
			local function onAct()
				if callbacks and callbacks.press then
					callbacks.press(spec.ability)
				end
			end
			if spec.ability == "Charge" then
				bindHold(item, spec.ability)
			else
				item.Activated:Connect(onAct)
			end
		else
			slots[spec.ability] = {
				button = item,
				nameLabel = nameLbl,
				keyLabel = keyLbl,
				cover = nil,
				timer = nil,
				active = false,
				kind = spec.kind,
			}
		end
	end
end

local function buildHint(parent: Frame, ability: string, title: string, keyName: string, yOffset: number, size: number, keySize: number)
	local row = make("TextButton", {
		Name = "CombatHint_" .. ability,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -26, 0.5, yOffset),
		Size = UDim2.fromOffset(if TOUCH then 200 else 180, if TOUCH then 56 else 52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Selectable = false,
		ZIndex = 10,
	}, parent) :: TextButton
	local nameLbl = label(row, title, size, COL.Texto, FONT, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(keySize + 12), 0.5, 0),
		Size = UDim2.new(1, -(keySize + 22), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
	})
	local box, keyLbl = keyBox(row, keyName, keySize, if keyName == "M1" then 17 else 22, 11)
	box.AnchorPoint = Vector2.new(1, 0.5)
	box.Position = UDim2.new(1, 0, 0.5, 0)
	box.Size = UDim2.fromOffset(keySize, keySize)
	hints[ability] = { button = row, nameLabel = nameLbl, keyLabel = keyLbl }
	if ability == "Pulse" or ability == "Block" then
		bindHold(row, ability)
	else
		row.Activated:Connect(function()
			if callbacks and callbacks.press then
				callbacks.press("Dash")
			end
		end)
	end
end

local function buildJoystick(parent: Frame)
	local size = 208
	local joy = make("Frame", {
		Name = "Joystick",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 28, 1, -44),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 8,
	}, parent) :: Frame
	joystick = joy
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, joy)
	local ring = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	make("UIStroke", { Color = COL.Anel, Thickness = 3, Transparency = 0.1 }, ring)
	local inner = make("Frame", {
		Size = UDim2.fromScale(0.86, 0.86),
		Position = UDim2.fromScale(0.07, 0.07),
		BackgroundColor3 = COL.Cartao,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, joy)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, inner)
	local knob = make("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.38, 0.38),
		BackgroundColor3 = COL.Thumb,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, joy) :: Frame
	joyKnob = knob
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	make("UIStroke", { Color = COL.Contorno, Thickness = 2, Transparency = 0.35 }, knob)

	local function setKnob(nx: number, ny: number)
		knob.Position = UDim2.fromScale(0.5 + nx * 0.32, 0.5 + ny * 0.32)
		if callbacks and callbacks.move then
			callbacks.move(nx, -ny)
		end
	end

	local function begin(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if joyTouchId then
			return
		end
		joyTouchId = input
		local center = joy.AbsolutePosition + joy.AbsoluteSize / 2
		local d = input.Position - center
		local max = joy.AbsoluteSize.X * 0.42
		if d.Magnitude > max then
			d = d.Unit * max
		end
		setKnob(d.X / max, d.Y / max)
	end
	local function move(input: InputObject)
		if joyTouchId ~= input then
			return
		end
		local center = joy.AbsolutePosition + joy.AbsoluteSize / 2
		local d = input.Position - center
		local max = joy.AbsoluteSize.X * 0.42
		if d.Magnitude > max then
			d = d.Unit * max
		end
		setKnob(d.X / max, d.Y / max)
	end
	local function finish(input: InputObject)
		if joyTouchId ~= input then
			return
		end
		joyTouchId = nil
		setKnob(0, 0)
	end
	joy.InputBegan:Connect(begin)
	joy.InputChanged:Connect(move)
	joy.InputEnded:Connect(finish)
	UserInputService.InputChanged:Connect(function(input)
		if input.InputType == Enum.UserInputType.Touch then
			move(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.InputType == Enum.UserInputType.Touch then
			finish(input)
		end
	end)
end

local function buildJump(parent: Frame)
	local size = 168
	local btn = make("TextButton", {
		Name = "Jump",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -28, 1, -30),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = COL.Escuro,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 8,
	}, parent) :: TextButton
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, btn)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, btn)
	make("UIStroke", { Color = COL.Anel, Thickness = 3, Transparency = 0.05 }, btn)
	label(btn, "▲", 58, COL.Texto, FONT_BLACK, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 9,
	})
	btn.Activated:Connect(function()
		if callbacks and callbacks.jump then
			callbacks.jump()
		end
	end)
end

local function buildStyleChip(parent: Frame)
	label(parent, "◆  Estilo: Padrão", 20, COL.Texto, FONT, {
		Position = UDim2.fromOffset(28, 96),
		Size = UDim2.fromOffset(340, 32),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 3,
	})
end

local function buildToast(parent: Frame)
	toast = make("Frame", {
		Name = "CombatToast",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 24, 1, -18),
		Size = UDim2.fromOffset(320, 44),
		BackgroundColor3 = COL.Fundo,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 25,
	}, parent) :: Frame
	make("UICorner", { CornerRadius = UDim.new(0, 22) }, toast)
	make("UIStroke", { Color = COL.Anel, Thickness = 1, Transparency = 0.5 }, toast)
	local icon = label(toast, "i", 18, COL.Fundo, FONT_BLACK, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 22),
		Size = UDim2.fromOffset(26, 26),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 26,
	})
	icon.BackgroundTransparency = 0
	icon.BackgroundColor3 = COL.Texto
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)
	toastText = label(toast, "", 17, COL.Texto, FONT, {
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.new(1, -58, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 26,
	})
end

local function build(parent: Frame)
	root = make("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Active = false,
	}, parent) :: Frame
	make("UIScale", { Scale = 1 }, root)

	buildStyleChip(root)
	buildBar(root)

	buildHint(root, "Pulse", "Soco", "M1", -56, 24, 44)
	buildHint(root, "Block", "Defesa", "F", 0, 24, 44)
	buildHint(root, "Dash", "Esquiva", "Q", 56, 24, 44)

	label(root, "Combo: clique     Investida: Q     Defesa: F", 20, COL.Texto, FONT, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -104),
		Size = UDim2.fromOffset(720, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 2,
	})

	chargeBar = make("Frame", {
		Name = "ChargeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -78),
		Size = UDim2.fromOffset(210, 5),
		BackgroundColor3 = COL.Anel,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 3,
	}, root) :: Frame
	chargeFill = make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = COL.Texto,
		BorderSizePixel = 0,
		Active = false,
	}, chargeBar) :: Frame

	buildToast(root)

	if TOUCH then
		buildJoystick(root)
		buildJump(root)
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
	task.delay(2.4, function()
		if stamp == messageStamp and toast.Parent then
			toast.Visible = false
			toastText.Text = ""
		end
	end)
end

function HUD.flash(ability: string)
	local slot = slots[ability]
	if slot and slot.nameLabel then
		slot.nameLabel.TextColor3 = COL.Branco
		task.delay(0.18, function()
			if slot.nameLabel.Parent and slot.active then
				slot.nameLabel.TextColor3 = COL.Texto
			end
		end)
	end
	local hint = hints[ability]
	if hint then
		hint.nameLabel.TextColor3 = COL.Branco
		task.delay(0.18, function()
			if hint.nameLabel.Parent then
				hint.nameLabel.TextColor3 = COL.Texto
			end
		end)
	end
end

function HUD.update(state: any)
	if state.equipped ~= nil and gui then
		gui.Enabled = state.equipped == true
	end
	if state.energy then
		energy = state.energy
		energyStamp = workspace:GetServerTimeNow()
	end
	if state.cooldowns then
		cooldowns = table.clone(state.cooldowns)
	end
	if state.combo and HUD.setCombo then
		HUD.setCombo(state.combo)
	end
	if state.reason then
		HUD.message(state.reason)
	end
end

function HUD.cooldown(ability: string, duration: number)
	local expiresAt = workspace:GetServerTimeNow() + duration
	customCooldowns[ability] = expiresAt
	cooldowns[ability] = expiresAt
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
	-- O menu padrão do Roblox permanece.
end

function HUD.setQualityText(_name: string)
end

function HUD.setEquipped(value: boolean)
	if gui then
		gui.Enabled = value
	end
end

function HUD.setBlocking(value: boolean)
	local hint = hints["Block"]
	if hint then
		hint.nameLabel.TextColor3 = if value then COL.Branco else COL.Texto
	end
end

function HUD.setCombo(_count: number)
end

function HUD.isMenuOpen(): boolean
	return false
end

function HUD.setStyle(_styleId: string?)
end

function HUD.init(handlers: any)
	callbacks = handlers
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("PulsoHUD")
	if old then
		old:Destroy()
	end

	slots = {}
	hints = {}
	cooldowns = {}
	customCooldowns = {}

	gui = make("ScreenGui", {
		Name = "PulsoHUD",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 8,
		Enabled = true,
	}, playerGui) :: ScreenGui

	build(gui)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	local camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

	RunService.RenderStepped:Connect(function()
		if not gui or not gui.Parent then
			return
		end
		local now = workspace:GetServerTimeNow()
		local maxEnergy = StyleConfig.EnergyMax or 100
		local regen = StyleConfig.EnergyRegen or 11
		local currentEnergy = math.min(maxEnergy, energy + (now - energyStamp) * regen)

		for ability, slot in slots do
			if slot.active and slot.cover then
				local expires = math.max(cooldowns[ability] or 0, customCooldowns[ability] or 0)
				local remaining = expires - now
				local info = (StyleConfig.Abilities :: any)[ability]
				local cost = if info and info.cost then info.cost else 0
				local cooling = remaining > 0.08
				local hasEnergy = currentEnergy >= cost
				slot.cover.Visible = cooling or not hasEnergy
				slot.timer.Text = if cooling then string.format("%.1f", remaining)
					elseif not hasEnergy then "SEM ENERGIA"
					else ""
				slot.nameLabel.TextColor3 = if cooling or not hasEnergy then COL.Suave else COL.Texto
				slot.keyLabel.TextColor3 = if cooling or not hasEnergy then COL.Suave else COL.Texto
			end
		end

		if chargeStart and chargeFill then
			chargeFill.Size = UDim2.fromScale(
				math.clamp((os.clock() - chargeStart) / (StyleConfig.ChargeMax or 2), 0, 1),
				1
			)
		end
	end)
end

return HUD
