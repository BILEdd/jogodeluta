--!strict
-- HUD de combate: visual limpo inspirado na referência enviada.
-- Desktop: hotbar inferior central e atalhos discretos à direita.
-- Mobile: botões de combate à direita, acima da zona do pulo nativo do Roblox.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local HudConfig = require(Shared.Config.HudConfig)
local Theme = require(script.Parent.Theme)

export type Callbacks = {
	press: (string) -> (),
	release: (string) -> (),
	action: (string) -> (),
}

type SlotView = { cover: Frame, timer: TextLabel, stroke: UIStroke }

local HUD = {}
local gui: ScreenGui
local root: Frame
local energyFill: Frame
local energyText: TextLabel
local messageLabel: TextLabel
local panel: Frame
local qualityButton: TextButton
local chargeBar: Frame
local chargeFill: Frame
local slots: { [string]: SlotView } = {}
local hints: { [string]: TextLabel } = {}
local cooldowns: { [string]: number } = {}
local customCooldowns: { [string]: number } = {}
local energy = StyleConfig.EnergyMax
local energyStamp = 0
local chargeStart: number? = nil
local messageStamp = 0
local callbacks: Callbacks

local TOUCH = UserInputService.TouchEnabled

local function make(className: string, props: { [string]: any }, parent: Instance): any
	local item = Instance.new(className)
	for key, value in props do
		(item :: any)[key] = value
	end
	item.Parent = parent
	return item
end

local function label(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }): TextLabel
	props.Text = text
	props.TextSize = size
	props.TextColor3 = color
	props.Font = font
	props.BackgroundTransparency = 1
	return make("TextLabel", props, parent)
end

local function button(parent: Instance, text: string, size: UDim2, position: UDim2): TextButton
	return Theme.button(text, {
		Size = size,
		Position = position,
		BackgroundColor3 = Theme.Placa,
		TextColor3 = Theme.Texto,
		TextSize = 12,
		AutoButtonColor = true,
	}, parent)
end

local function bindHold(target: GuiButton, ability: string)
	target.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		callbacks.press(ability)
		local connection: RBXScriptConnection
		connection = UserInputService.InputEnded:Connect(function(ended)
			local sameTouch = input.UserInputType == Enum.UserInputType.Touch and ended == input
			local sameMouse = input.UserInputType == Enum.UserInputType.MouseButton1
				and ended.UserInputType == Enum.UserInputType.MouseButton1
			if sameTouch or sameMouse then
				connection:Disconnect()
				callbacks.release(ability)
			end
		end)
	end)
end

local function setPanelVisible(visible: boolean)
	panel.Visible = visible
end

function HUD.message(text: string)
	messageStamp += 1
	local stamp = messageStamp
	messageLabel.Text = text
	task.delay(1.8, function()
		if stamp == messageStamp and messageLabel.Parent then
			messageLabel.Text = ""
		end
	end)
end

function HUD.flash(ability: string)
	local slot = slots[ability]
	if slot then
		slot.stroke.Color = Theme.Texto
		slot.stroke.Thickness = 3
		task.delay(0.2, function()
			if slot.stroke.Parent then
				slot.stroke.Color = Theme.Borda
				slot.stroke.Thickness = 1
			end
		end)
	end
	local hint = hints[ability]
	if hint then
		hint.TextColor3 = Theme.Destaque
		task.delay(0.2, function()
			if hint.Parent then hint.TextColor3 = Theme.Texto end
		end)
	end
end

function HUD.update(state: { equipped: boolean, energy: number, cooldowns: { [string]: number }, reason: string? })
	gui.Enabled = state.equipped
	energy = state.energy
	energyStamp = workspace:GetServerTimeNow()
	cooldowns = table.clone(state.cooldowns)
	local now = workspace:GetServerTimeNow()
	for ability, expiresAt in customCooldowns do
		if expiresAt > now then
			cooldowns[ability] = math.max(cooldowns[ability] or 0, expiresAt)
		else
			customCooldowns[ability] = nil
		end
	end
	if state.reason then HUD.message(state.reason) end
end

function HUD.cooldown(ability: string, duration: number)
	local expiresAt = workspace:GetServerTimeNow() + duration
	customCooldowns[ability] = expiresAt
	cooldowns[ability] = expiresAt
end

function HUD.charge(active: boolean)
	chargeStart = if active then os.clock() else nil
	chargeBar.Visible = active
	if not active then chargeFill.Size = UDim2.fromScale(0, 1) end
end

function HUD.togglePanel()
	setPanelVisible(not panel.Visible)
end

function HUD.setQualityText(name: string)
	qualityButton.Text = "Qualidade: " .. name
end

local function createSkillSlot(parent: Instance, slotData: { ability: string?, keyName: string }, index: number, width: number, height: number)
	local x = 8 + (index - 1) * (width + 7)
	local position = UDim2.fromOffset(x, 0)
	local size = UDim2.fromOffset(width, height)
	local ability = slotData.ability

	if not ability then
		local empty = make("Frame", {
			Position = position, Size = size,
			BackgroundColor3 = Theme.Painel, BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
		}, parent)
		Theme.plate(empty)
		label(empty, slotData.keyName, 11, Theme.Suave, Theme.Titulo, {
			Position = UDim2.fromOffset(7, 5), Size = UDim2.fromOffset(20, 15),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		label(empty, "livre", 11, Theme.Suave, Theme.Corpo, {
			Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
		})
		return
	end

	local info = (StyleConfig.Abilities :: any)[ability]
	local card = button(parent, "", size, position)
	card.Name = "Skill_" .. ability
	card.Text = ""
	card.BackgroundColor3 = Theme.Painel
	card.BackgroundTransparency = 0.08
	card.AutoButtonColor = false
	local stroke = make("UIStroke", {
		Color = Theme.Borda, Thickness = 1, Transparency = 0.12,
	}, card) :: UIStroke
	label(card, slotData.keyName, 11, Theme.Destaque, Theme.Titulo, {
		Position = UDim2.fromOffset(7, 5), Size = UDim2.fromOffset(22, 15),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local glyph = if ability == "Extensor" then "✊" elseif ability == "Charge" then "◇" else "✦"
	label(card, glyph, 25, Theme.Texto, Theme.Titulo, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.43, 0),
		Size = UDim2.fromOffset(34, 34), TextXAlignment = Enum.TextXAlignment.Center,
	})
	label(card, info.name, 10, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5),
		Size = UDim2.new(1, -8, 0, 17), TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local cover = make("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0), BackgroundColor3 = Theme.Contorno,
		BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 4,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, cover)
	local timer = label(card, "", 19, Theme.Texto, Theme.Titulo, {
		Size = UDim2.fromScale(1, 0.65), ZIndex = 5,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	slots[ability] = { cover = cover, timer = timer, stroke = stroke }
	bindHold(card, ability)
end

local function createRightHint(parent: Instance, hint: any, index: number)
	local row = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -22, 0.5, (index - 2) * 42),
		Size = UDim2.fromOffset(148, 32),
		BackgroundTransparency = 1,
	}, parent)
	local text = label(row, hint.text, 14, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -38, 0.5, 0),
		Size = UDim2.fromOffset(92, 26), TextXAlignment = Enum.TextXAlignment.Right,
	})
	hints[hint.ability] = text
	local key = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 28), BackgroundColor3 = Theme.Painel,
		BorderSizePixel = 0,
	}, row)
	Theme.plate(key)
	label(key, hint.keyName, 11, Theme.Texto, Theme.Titulo, {
		Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
	})
end

function HUD.init(handlers: Callbacks)
	callbacks = handlers
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("PulsoHUD")
	if old then old:Destroy() end
	gui = Theme.screen("PulsoHUD", playerGui, 8)
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	root = gui:FindFirstChild("Root") :: Frame

	-- Mantém os controles padrão do Roblox; só ajusta a escala dos elementos personalizados.
	local scale = root:FindFirstChildOfClass("UIScale") :: UIScale
	local function resize()
		local camera = workspace.CurrentCamera
		if not camera then return end
		local viewport = camera.ViewportSize
		if TOUCH then
			scale.Scale = math.clamp(viewport.X / 520, 0.72, 0.9)
		else
			scale.Scale = math.clamp(math.min(viewport.X / 1100, viewport.Y / 650), 0.72, 1)
		end
		root.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
	end
	resize()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end

	-- O topo fica limpo: apenas um botão pequeno para opções.
	local menuButton = button(root, "⋯", UDim2.fromOffset(38, 32), UDim2.new(1, -54, 0, 14))
	menuButton.AnchorPoint = Vector2.new(1, 0)
	menuButton.TextSize = 22
	menuButton.Activated:Connect(function() HUD.togglePanel() end)

	-- Habilidades no centro inferior, sem uma placa grande ao redor.
	local count = #HudConfig.Slots
	local slotWidth = if TOUCH then 66 else 76
	local slotHeight = if TOUCH then 62 else 68
	local barWidth = 16 + count * slotWidth + (count - 1) * 7
	local bar = make("Frame", {
		Name = "CombatHotbar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -20 else -18),
		Size = UDim2.fromOffset(barWidth, slotHeight),
		BackgroundTransparency = 1,
	}, root)
	for index, slotData in HudConfig.Slots do
		createSkillSlot(bar, slotData, index, slotWidth, slotHeight)
	end

	-- Energia é uma linha fina acima da hotbar, sem título/cartão extra.
	local energyBack = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -87 else -92),
		Size = UDim2.fromOffset(math.min(barWidth - 16, 250), 3),
		BackgroundColor3 = Theme.Borda, BorderSizePixel = 0,
	}, root)
	energyFill = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Destaque,
		BorderSizePixel = 0,
	}, energyBack)
	energyText = label(root, "", 9, Theme.Suave, Theme.Corpo, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -92 else -97),
		Size = UDim2.fromOffset(180, 13), TextXAlignment = Enum.TextXAlignment.Center,
	})

	-- Desktop: dicas no canto direito. Mobile: botões no mesmo eixo, acima do pulo nativo.
	if TOUCH then
		local touchControls = make("Frame", {
			Name = "TouchCombatControls", BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, root)
		local definitions = {
			{ ability = "Pulse", text = "SOCO", size = 62, y = 0.43 },
			{ ability = "Block", text = "DEFESA", size = 54, y = 0.56 },
			{ ability = "Dash", text = "ESQUIVA", size = 54, y = 0.68 },
		}
		for _, item in definitions do
			local control = button(touchControls, item.text,
				UDim2.fromOffset(item.size, item.size),
				UDim2.new(1, -18, item.y, 0))
			control.AnchorPoint = Vector2.new(1, 0.5)
			control.TextSize = if item.ability == "Pulse" then 12 else 10
			control.BackgroundColor3 = Theme.Painel
			if item.ability == "Dash" then
				control.Activated:Connect(function() callbacks.press("Dash") end)
			else
				bindHold(control, item.ability)
			end
		end
	else
		for index, hint in HudConfig.KeyHints do
			createRightHint(root, hint, index)
		end
	end

	messageLabel = label(root, "", 13, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -160 else -145),
		Size = UDim2.fromOffset(360, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.45,
	})

	-- Indicador de carga aparece somente enquanto o jogador segura a habilidade.
	chargeBar = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -112 else -118),
		Size = UDim2.fromOffset(190, 5),
		BackgroundColor3 = Theme.Borda, BorderSizePixel = 0, Visible = false,
	}, root)
	chargeFill = make("Frame", {
		Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Destaque,
		BorderSizePixel = 0,
	}, chargeBar)

	-- Painel secundário acessível pelo botão de reticências ou H.
	panel = Theme.panel({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 54),
		Size = UDim2.fromOffset(260, 300), Visible = false,
		BackgroundColor3 = Theme.Fundo, BackgroundTransparency = 0.06,
	}, root)
	label(panel, "COMBATE", 16, Theme.Texto, Theme.Titulo, {
		Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local rows = {
		{ "Demonstração", "Demo" },
		{ "Rever despertar", "Awaken" },
		{ "Qualidade: Alta", "Quality" },
		{ "Guardar luva  [G]", "Unequip" },
	}
	for index, item in rows do
		local option = button(panel, item[1], UDim2.new(1, -24, 0, 34),
			UDim2.fromOffset(12, 44 + (index - 1) * 40))
		option.TextXAlignment = Enum.TextXAlignment.Left
		option.Activated:Connect(function()
			callbacks.action(item[2])
			if item[2] ~= "Quality" then setPanelVisible(false) end
		end)
		if item[2] == "Quality" then qualityButton = option end
	end
	local controls = label(panel, "M1  Soco   •   F  Defesa   •   Q  Esquiva", 10, Theme.Suave, Theme.Corpo, {
		Position = UDim2.fromOffset(12, 212), Size = UDim2.new(1, -24, 0, 30),
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	})
	controls.TextYAlignment = Enum.TextYAlignment.Center

	RunService.RenderStepped:Connect(function()
		if not gui.Parent then return end
		local now = workspace:GetServerTimeNow()
		local current = math.min(StyleConfig.EnergyMax, energy + (now - energyStamp) * StyleConfig.EnergyRegen)
		energyFill.Size = UDim2.fromScale(current / StyleConfig.EnergyMax, 1)
		energyText.Text = "ENERGIA  " .. tostring(math.floor(current)) .. " / " .. tostring(StyleConfig.EnergyMax)
		for ability, slot in slots do
			local info = (StyleConfig.Abilities :: any)[ability]
			local remaining = (cooldowns[ability] or 0) - now
			local fraction = math.clamp(remaining / info.cooldown, 0, 1)
			slot.cover.Size = UDim2.fromScale(1, fraction)
			slot.timer.Text = if remaining > 0.1 then string.format("%.1f", remaining) else ""
			local ready = current >= info.cost and remaining <= 0
			slot.stroke.Color = if ready then Theme.Destaque else Theme.Borda
			slot.stroke.Transparency = if ready then 0.05 else 0.45
		end
		if chargeStart then
			chargeFill.Size = UDim2.fromScale(math.clamp((os.clock() - chargeStart) / StyleConfig.ChargeMax, 0, 1), 1)
		end
	end)
end

return HUD
