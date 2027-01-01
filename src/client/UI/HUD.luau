--!strict
-- HUD de combate alinhado à referência mobile.
-- Os controles são botões reais (Activated/InputBegan), não apenas elementos visuais.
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

type SlotView = {
	button: TextButton,
	nameLabel: TextLabel,
	keyLabel: TextLabel,
	cover: Frame,
	timer: TextLabel,
	stroke: UIStroke,
	accent: Color3,
}

type HintView = {
	button: TextButton,
	nameLabel: TextLabel,
	keyLabel: TextLabel,
}

local HUD = {}
local gui: ScreenGui
local root: Frame
local toast: Frame
local toastText: TextLabel
local chargeBar: Frame
local chargeFill: Frame
local slots: { [string]: SlotView } = {}
local hints: { [string]: HintView } = {}
local cooldowns: { [string]: number } = {}
local customCooldowns: { [string]: number } = {}
local energy = StyleConfig.EnergyMax
local energyStamp = 0
local chargeStart: number? = nil
local messageStamp = 0
local callbacks: Callbacks
local viewportConnection: RBXScriptConnection? = nil
local TOUCH = UserInputService.TouchEnabled

local function make(className: string, props: { [string]: any }, parent: Instance): any
	local object = Instance.new(className)
	for key, value in props do
		(object :: any)[key] = value
	end
	object.Parent = parent
	return object
end

local function makeLabel(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }): TextLabel
	props.Text = text
	props.TextSize = size
	props.TextColor3 = color
	props.Font = font
	props.BackgroundTransparency = 1
	props.Active = false
	return make("TextLabel", props, parent)
end

-- Para ações contínuas, pressionar inicia a ação e soltar encerra.
local function bindHold(button: GuiButton, ability: string)
	local held = false
	local activeInputType: Enum.UserInputType? = nil

	local function begin(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if held then
			return
		end
		held = true
		activeInputType = input.UserInputType
		callbacks.press(ability)
	end

	local function finish(input: InputObject)
		if not held or not activeInputType then
			return
		end
		if input.UserInputType == activeInputType then
			held = false
			activeInputType = nil
			callbacks.release(ability)
		end
	end

	button.InputBegan:Connect(begin)
	button.InputEnded:Connect(finish)
	UserInputService.InputEnded:Connect(finish)
end

local function makeKeyBadge(parent: Instance, text: string, x: number, y: number, size: number): (Frame, TextLabel, UIStroke)
	local badge = make("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 11,
	}, parent) :: Frame

	local stroke = make("UIStroke", {
		Color = Theme.Texto,
		Thickness = 2,
		Transparency = 0.08,
	}, badge) :: UIStroke

	local keyLabel = makeLabel(badge, text, if text == "M1" then 15 else 18, Theme.Texto, Theme.Forte, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 12,
	}) :: TextLabel

	return badge, keyLabel, stroke
end

local function createSkillSlot(parent: Frame, slotData: { ability: string?, keyName: string }, x: number, width: number)
	local ability = slotData.ability
	local displayNames = {
		Starter = if TOUCH then "Starter" else "Combo Starter",
		Ender = if TOUCH then "Ender" else "Combo Ender",
		ComboExtender = if TOUCH then "Extender" else "Combo Extender",
		Counter = if TOUCH then "Counter" else "Combo Counter",
	}
	local displayName = if ability then (displayNames[ability] or ability) else "livre"

	local button = make("TextButton", {
		Name = if ability then "Skill_" .. ability else "EmptySlot_" .. slotData.keyName,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.fromOffset(width, 56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = ability ~= nil,
		Selectable = false,
		ZIndex = 10,
	}, parent) :: TextButton

	local nameLabel = makeLabel(button, displayName, if TOUCH then 17 else 21,
		if ability == "Starter" then Color3.fromRGB(255, 135, 30)
			elseif ability == "Ender" then Color3.fromRGB(135, 75, 255)
			elseif ability == "ComboExtender" then Color3.fromRGB(70, 150, 255)
			elseif ability == "Counter" then Color3.fromRGB(255, 45, 45)
			elseif ability then Theme.Texto else Theme.Suave, Theme.Forte, {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, -48, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 11,
		}) :: TextLabel

	local keyBadge, keyLabel, stroke = makeKeyBadge(button, slotData.keyName, width - 42, 8, 40)
	keyBadge.Name = "KeyBadge"

	-- Cores dos quatro ataques novos: Starter laranja, Ender roxo,
	-- Extender azul e Counter vermelho.
	local accent = if ability == "ComboExtender" then Color3.fromRGB(70, 150, 255)
		elseif ability == "Starter" then Color3.fromRGB(255, 135, 30)
		elseif ability == "Ender" then Color3.fromRGB(135, 75, 255)
		elseif ability == "Counter" then Color3.fromRGB(255, 45, 45)
		else Theme.Texto
	stroke.Color = accent

	if not ability then
		return
	end

	local cover = make("Frame", {
		Name = "CooldownCover",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Contorno,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 13,
	}, button) :: Frame

	local timer = makeLabel(cover, "", 16, Theme.Texto, Theme.Forte, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
	}) :: TextLabel

	slots[ability] = {
		button = button,
		nameLabel = nameLabel,
		keyLabel = keyLabel,
		cover = cover,
		timer = timer,
		stroke = stroke,
		accent = accent,
	}

	if ability == "ComboExtender" then
		bindHold(button, ability)
	else
		button.Activated:Connect(function()
			callbacks.press(ability :: string)
		end)
	end
end

local function createRightHint(parent: Frame, ability: string, title: string, keyName: string, yScale: number)
	local row = make("TextButton", {
		Name = "CombatHint_" .. ability,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, yScale, 0),
		Size = UDim2.fromOffset(if TOUCH then 208 else 184, if TOUCH then 62 else 46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		Selectable = false,
		ZIndex = 10,
	}, parent) :: TextButton

	local keySize = if TOUCH then 48 else 40
	local nameLabel = makeLabel(row, title, if TOUCH then 20 else 22, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(keySize + 12), 0.5, 0),
		Size = UDim2.new(1, -(keySize + 22), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 11,
	}) :: TextLabel

	local keyBadge, keyLabel = makeKeyBadge(row, keyName, 0, 0, keySize)
	keyBadge.AnchorPoint = Vector2.new(1, 0.5)
	keyBadge.Position = UDim2.new(1, 0, 0.5, 0)

	hints[ability] = {
		button = row,
		nameLabel = nameLabel,
		keyLabel = keyLabel,
	}

	if ability == "Pulse" or ability == "Block" then
		bindHold(row, ability)
	elseif ability == "Dash" then
		row.Activated:Connect(function()
			callbacks.press("Dash")
		end)
	end
end

function HUD.message(text: string)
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
	local slot = slots[ability]
	if slot then
		slot.stroke.Color = Theme.Destaque
		slot.stroke.Transparency = 0
		task.delay(0.18, function()
			if slot.stroke.Parent then
				slot.stroke.Color = slot.accent
				slot.stroke.Transparency = 0.08
			end
		end)
	end

	local hint = hints[ability]
	if hint then
		hint.nameLabel.TextColor3 = Theme.Destaque
		task.delay(0.18, function()
			if hint.nameLabel.Parent then
				hint.nameLabel.TextColor3 = Theme.Texto
			end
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
	if not active then
		chargeFill.Size = UDim2.fromScale(0, 1)
	end
end

function HUD.togglePanel()
	-- O menu personalizado foi removido; o menu padrão do Roblox permanece.
end

function HUD.setQualityText(_name: string)
	-- Sem texto de qualidade no HUD de combate.
end

-- Ajusta a escala da interface ao tamanho da tela.
-- A versão anterior tinha aqui um bloco antigo de criação de slots, com
-- variáveis que não existiam; isso interrompia HUD.init antes de criar as GUIs.
local function resize()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local scale = root:FindFirstChildOfClass("UIScale") :: UIScale?
	if not scale then
		return
	end

	local referenceWidth = if TOUCH then 844 else 1280
	scale.Scale = math.clamp(camera.ViewportSize.X / referenceWidth, 0.7, 1.12)
end

function HUD.init(handlers: Callbacks)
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
		DisplayOrder = 8,
		Enabled = false,
	}, playerGui) :: ScreenGui

	root = make("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Active = false,
	}, gui) :: Frame
	make("UIScale", { Scale = 1 }, root)

	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	resize()
	local camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end

	makeLabel(root, "◆  Estilo: Padrão", 17, Theme.Texto, Theme.Forte, {
		Position = UDim2.fromOffset(28, 88),
		Size = UDim2.fromOffset(260, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 2,
	})

	-- Hotbar horizontal com os quatro slots definidos em HudConfig.
	local widths = if TOUCH then { 130, 130, 130, 130 } else { 185, 185, 185, 185 }
	local dividerGap = if TOUCH then 10 else 23
	local totalWidth = 0
	for index, width in widths do
		totalWidth += width
		if index < #widths then
			totalWidth += dividerGap
		end
	end

	local bar = make("Frame", {
		Name = "CombatHotbar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -128 else -118),
		Size = UDim2.fromOffset(totalWidth, 56),
		BackgroundTransparency = 1,
		Active = false,
	}, root) :: Frame

	local x = 0
	for index, slotData in HudConfig.Slots do
		local width = widths[index] or 62
		createSkillSlot(bar, slotData, x, width)
		x += width

		if index < #HudConfig.Slots then
			local divider = make("Frame", {
				Name = "SlotDivider",
				Position = UDim2.fromOffset(x + math.floor(dividerGap / 2), 8),
				Size = UDim2.fromOffset(1, 40),
				BackgroundColor3 = Theme.Suave,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Active = false,
			}, bar)
			divider.ZIndex = 2
			x += dividerGap
		end
	end

	-- Ações básicas à direita. São TextButtons reais e funcionam por toque e mouse.
	createRightHint(root, "Pulse", "Soco", "M1", 0.57)
	createRightHint(root, "Block", "Defesa", "Shift", 0.655)
	createRightHint(root, "Dash", "Esquiva", "Q", 0.74)

	makeLabel(root, "Combo: clique      Esquiva: Q      Defesa: Shift", if TOUCH then 14 else 17,
		Theme.Texto, Theme.Forte, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, if TOUCH then -76 else -64),
			Size = UDim2.fromOffset(if TOUCH then 420 else 600, 28),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
		})

	chargeBar = make("Frame", {
		Name = "ChargeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if TOUCH then -190 else -174),
		Size = UDim2.fromOffset(190, 4),
		BackgroundColor3 = Theme.Borda,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
	}, root) :: Frame

	chargeFill = make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Destaque,
		BorderSizePixel = 0,
		Active = false,
	}, chargeBar) :: Frame

	toast = make("Frame", {
		Name = "CombatToast",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 28, 1, -38),
		Size = UDim2.fromOffset(300, 40),
		BackgroundColor3 = Theme.Fundo,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
	}, root) :: Frame
	make("UICorner", { CornerRadius = UDim.new(0, 18) }, toast)

	local infoIcon = make("TextLabel", {
		Position = UDim2.fromOffset(10, 7),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.Texto,
		Text = "i",
		TextColor3 = Theme.Fundo,
		TextSize = 18,
		Font = Theme.Titulo,
		BorderSizePixel = 0,
		Active = false,
	}, toast) :: TextLabel
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, infoIcon)

	toastText = makeLabel(toast, "", 13, Theme.Texto, Theme.Corpo, {
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, -54, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}) :: TextLabel

	RunService.RenderStepped:Connect(function()
		if not gui.Parent then
			return
		end

		local now = workspace:GetServerTimeNow()
		local currentEnergy = math.min(
			StyleConfig.EnergyMax,
			energy + (now - energyStamp) * StyleConfig.EnergyRegen
		)

		for ability, slot in slots do
			local info = (StyleConfig.Abilities :: any)[ability]
			local remaining = (cooldowns[ability] or 0) - now
			local cooling = remaining > 0.08
			local hasEnergy = currentEnergy >= info.cost

			slot.cover.Visible = cooling or not hasEnergy
			slot.timer.Text = if cooling then string.format("%.1f", remaining)
				elseif not hasEnergy then "SEM ENERGIA"
				else ""

			slot.nameLabel.TextColor3 = if cooling or not hasEnergy then Theme.Suave else slot.accent
			slot.keyLabel.TextColor3 = if cooling or not hasEnergy then Theme.Suave else slot.accent
			slot.stroke.Color = if cooling or not hasEnergy then Theme.Suave else slot.accent
			slot.stroke.Transparency = if cooling or not hasEnergy then 0.45 else 0.08
		end

		if chargeStart then
			chargeFill.Size = UDim2.fromScale(
				math.clamp((os.clock() - chargeStart) / StyleConfig.ChargeMax, 0, 1),
				1
			)
		end
	end)
end

return HUD
