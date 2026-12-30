--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local Theme = require(script.Parent.Theme)
local HudConfig = require(Shared.Config.HudConfig)

export type Callbacks = {
	press: (string) -> (),
	release: (string) -> (),
	action: (string) -> (),
}

local HUD = {}

local gui: ScreenGui
local fill: Frame
local energyText: TextLabel
local toast: TextLabel
local panel: Frame
local qualityButton: TextButton
local slots: { [string]: { cover: Frame, timer: TextLabel, stroke: UIStroke } } = {}
local hints: { [string]: TextLabel } = {} -- ações que aparecem só como tecla (fora da barra)
local cooldowns: { [string]: number } = {}
local energy, energyStamp = StyleConfig.EnergyMax, 0
local toastStamp = 0
local chargeBar: Frame
local chargeFill: Frame
local chargeStart: number? = nil

function HUD.message(text: string)
	toastStamp += 1
	local stamp = toastStamp
	toast.Text = text
	task.delay(1.6, function()
		if stamp == toastStamp then
			toast.Text = ""
		end
	end)
end

function HUD.flash(ability: string)
	local hint = hints[ability]
	if hint then
		hint.TextColor3 = Theme.Destaque
		task.delay(0.2, function()
			hint.TextColor3 = Theme.Texto
		end)
	end
	local s = slots[ability]
	if s then
		s.stroke.Thickness = 5
		task.delay(0.2, function()
			s.stroke.Thickness = 3
		end)
	end
end

function HUD.update(state: { equipped: boolean, energy: number, cooldowns: { [string]: number }, reason: string? })
	gui.Enabled = state.equipped
	energy, energyStamp = state.energy, workspace:GetServerTimeNow()
	cooldowns = state.cooldowns
	if state.reason then
		HUD.message(state.reason)
	end
end

-- medidor da carga; a faixa dourada é a janela da Fenda Negra
function HUD.charge(active: boolean)
	chargeStart = if active then os.clock() else nil
	chargeBar.Visible = active
end

function HUD.togglePanel()
	panel.Visible = not panel.Visible
end

function HUD.setQualityText(name: string)
	qualityButton.Text = "Qualidade: " .. name
end

-- liga um botão (toque/mouse) a press/release, mesmo se o dedo sair dele
local function bindHold(button: GuiButton, ability: string, callbacks: Callbacks)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			callbacks.press(ability)
			local conn: RBXScriptConnection
			conn = UserInputService.InputEnded:Connect(function(ended)
				local sameMouse = input.UserInputType == Enum.UserInputType.MouseButton1
					and ended.UserInputType == Enum.UserInputType.MouseButton1
				if ended == input or sameMouse then
					conn:Disconnect()
					callbacks.release(ability)
				end
			end)
		end
	end)
end

function HUD.init(callbacks: Callbacks)
	gui = Theme.screen("PulsoHUD", Players.LocalPlayer:WaitForChild("PlayerGui"), 2)
	gui.Enabled = false
	local root = gui:FindFirstChild("Root") :: Frame

	-- BARRA: 4 vagas definidas em HudConfig.Slots (2 usadas + 2 livres)
	local count = #HudConfig.Slots
	local width = 24 + count * 86 - 6
	local bottom = Theme.panel({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40),
		Size = UDim2.fromOffset(width, 126) }, root)
	Theme.label(string.upper(StyleConfig.Name), 14, Theme.Destaque, Theme.Titulo, { Position = UDim2.fromOffset(12, 6),
		Size = UDim2.fromOffset(200, 18), TextXAlignment = Enum.TextXAlignment.Left }, bottom)
	energyText = Theme.label("100", 12, Theme.Suave, Theme.Forte, { Position = UDim2.fromOffset(width - 112, 6),
		Size = UDim2.fromOffset(100, 18), TextXAlignment = Enum.TextXAlignment.Right }, bottom)
	local bar = Theme.make("Frame", { Position = UDim2.fromOffset(12, 28), Size = UDim2.fromOffset(width - 24, 5),
		BackgroundColor3 = Theme.Painel, BorderSizePixel = 0 }, bottom)
	fill = Theme.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Destaque, BorderSizePixel = 0 }, bar)

	for i, slot in HudConfig.Slots do
		local position = UDim2.fromOffset(12 + (i - 1) * 86, 40)
		local size = UDim2.fromOffset(80, 76)
		local ability = slot.ability
		if not ability then
			-- vaga livre: ver CLAUDE.md, "Como adicionar uma habilidade"
			local empty = Theme.make("Frame", { Position = position, Size = size, BackgroundColor3 = Theme.Painel,
				BackgroundTransparency = 0.6, BorderSizePixel = 0 }, bottom)
			Theme.make("UIStroke", { Color = Theme.Borda, Thickness = 1, Transparency = 0.4 }, empty)
			Theme.label(slot.keyName, 12, Theme.Suave, Theme.Titulo, { Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(16, 14) }, empty)
			Theme.label("em breve", 11, Theme.Suave, Theme.Corpo, { Size = UDim2.fromScale(1, 1) }, empty)
			continue
		end
		local info = (StyleConfig.Abilities :: any)[ability]
		local button = Theme.button("", { Position = position, Size = size }, bottom)
		local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
		-- o centro fica livre para o ícone quando o grupo tiver um pacote
		Theme.label(info.name, 12, Theme.Texto, Theme.Forte, { Position = UDim2.fromOffset(4, 22), Size = UDim2.new(1, -8, 1, -30), TextWrapped = true }, button)
		Theme.label(info.keyName, 12, Theme.Destaque, Theme.Titulo, { Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(16, 14) }, button)
		local cover = Theme.make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, button)
		local timer = Theme.label("", 20, Theme.Texto, Theme.Titulo, { Size = UDim2.fromScale(1, 0.85), ZIndex = 3 }, button)
		slots[ability] = { cover = cover, timer = timer, stroke = stroke }
		bindHold(button, ability, callbacks)
	end

	-- AÇÕES BÁSICAS: só a dica da tecla, fora da barra
	for i, hint in HudConfig.KeyHints do
		local offset = (i - (#HudConfig.KeyHints + 1) / 2) * 140
		local key = Theme.make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(0.5, offset - 10, 1, -10),
			Size = UDim2.fromOffset(if #hint.keyName > 2 then 56 else 28, 24), BackgroundColor3 = Theme.Areia, BorderSizePixel = 0 }, root)
		Theme.plate(key)
		Theme.label(hint.keyName, 11, Theme.Texto, Theme.Titulo, { Size = UDim2.new(1, 0, 1, -3) }, key)
		hints[hint.ability] = Theme.label(hint.text, 13, Theme.Texto, Theme.Forte, { AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0.5, offset - 2, 1, -10), Size = UDim2.fromOffset(70, 24), TextXAlignment = Enum.TextXAlignment.Left }, root)
	end

	-- no celular não há teclado: botões de toque separados da barra
	if UserInputService.TouchEnabled then
		for i, hint in HudConfig.KeyHints do
			local button = Theme.button(hint.text, { AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -150, 1, -16 - (i - 1) * 58), Size = UDim2.fromOffset(78, 50) }, root)
			bindHold(button, hint.ability, callbacks)
		end
	end

	toast = Theme.label("", 16, Theme.Texto, Theme.Forte, { AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -176), Size = UDim2.fromOffset(420, 26), TextStrokeTransparency = 0.4 }, root)

	local menu = { { "Habilidades [H]", "Panel" }, { "Demonstração [C]", "Demo" }, { "Rever despertar", "Awaken" },
		{ "Qualidade", "Quality" }, { "Guardar luva [G]", "Unequip" } }
	for i, item in menu do
		local b = Theme.button(item[1], { BackgroundColor3 = if item[2] == "Unequip" then Theme.Acao else Theme.Placa, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.42, (i - 3) * 42),
			Size = UDim2.fromOffset(160, 34) }, root)
		if item[2] == "Quality" then
			qualityButton = b
		end
		b.Activated:Connect(function()
			callbacks.action(item[2])
		end)
	end

	panel = Theme.panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(460, 420), Visible = false }, root)
	local header = Theme.make("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Theme.Areia, BorderSizePixel = 0 }, panel)
	Theme.plate(header)
	Theme.label("CONTROLES", 19, Theme.Texto, Theme.Titulo, { Size = UDim2.new(1, 0, 1, -4) }, header)
	local y = 48
	local function row(title: string, text: string)
		local frame = Theme.make("Frame", { Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(428, 56),
			BackgroundColor3 = Theme.Painel, BorderSizePixel = 0 }, panel)
		Theme.label(title, 14, Theme.Texto, Theme.Forte, { Position = UDim2.fromOffset(10, 4),
			Size = UDim2.fromOffset(408, 18), TextXAlignment = Enum.TextXAlignment.Left }, frame)
		Theme.label(text, 11, Theme.Suave, Theme.Corpo, { Position = UDim2.fromOffset(10, 23), Size = UDim2.fromOffset(408, 30),
			TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, frame)
		y += 62
	end
	for _, ability in StyleConfig.Order do
		local info = (StyleConfig.Abilities :: any)[ability]
		row(`[{info.keyName}]  {info.name}`, info.text)
	end
	panel.Size = UDim2.fromOffset(460, y + 8)

	chargeBar = Theme.make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -208),
		Size = UDim2.fromOffset(260, 14), BackgroundColor3 = Theme.Painel, BorderSizePixel = 0, Visible = false }, root)
	local window = StyleConfig.FlashWindow
	Theme.make("Frame", { Position = UDim2.fromScale(window[1] / StyleConfig.ChargeMax, 0), BorderSizePixel = 0,
		Size = UDim2.fromScale((window[2] - window[1]) / StyleConfig.ChargeMax, 1), BackgroundColor3 = Theme.Destaque }, chargeBar)
	chargeFill = Theme.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Texto,
		BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2 }, chargeBar)

	RunService.RenderStepped:Connect(function()
		if chargeStart then
			chargeFill.Size = UDim2.fromScale(math.min(1, (os.clock() - chargeStart) / StyleConfig.ChargeMax), 1)
		end
		local now = workspace:GetServerTimeNow()
		local current = math.min(StyleConfig.EnergyMax, energy + (now - energyStamp) * StyleConfig.EnergyRegen)
		fill.Size = UDim2.fromScale(current / StyleConfig.EnergyMax, 1)
		energyText.Text = `{math.floor(current)} / {StyleConfig.EnergyMax}`
		for ability, s in slots do
			local info = (StyleConfig.Abilities :: any)[ability]
			local left = (cooldowns[ability] or 0) - now
			s.cover.Size = UDim2.fromScale(1, math.clamp(left / info.cooldown, 0, 1))
			s.timer.Text = if left > 0.6 then tostring(math.ceil(left)) else ""
			s.stroke.Color = if current >= info.cost and left <= 0 then Theme.Destaque else Theme.Contorno
		end
	end)
end

return HUD
