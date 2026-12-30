--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local Theme = require(script.Parent.Theme)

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
local cooldowns: { [string]: number } = {}
local energy, energyStamp = StyleConfig.EnergyMax, 0
local toastStamp = 0
local chargeBar: Frame
local chargeFill: Frame
local chargeStart: number? = nil

-- ícones próprios desenhados com frames
local function icon(kind: string, parent: Instance)
	local function shape(size: number, rot: number, color: Color3, round: boolean, filled: boolean, height: number?)
		local f = Theme.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42),
			Size = UDim2.fromOffset(size, height or size), Rotation = rot, BorderSizePixel = 0,
			BackgroundColor3 = color, BackgroundTransparency = if filled then 0 else 1,
		}, parent)
		if round then
			Theme.make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		end
		if not filled then
			Theme.make("UIStroke", { Color = color, Thickness = 2.5 }, f)
		end
	end
	if kind == "Pulse" then
		shape(12, 0, Theme.Texto, true, true)
		shape(26, 0, Theme.Ciano, true, false)
		shape(40, 0, Theme.Violeta, true, false)
	elseif kind == "Charge" then
		shape(30, 45, Theme.Ciano, false, false)
		shape(14, 45, Theme.Ouro, false, true)
	elseif kind == "Dash" then
		for i = -1, 1 do
			shape(5, 30, if i == 1 then Theme.Texto else Theme.Ciano, true, true, 34)
		end
	elseif kind == "Block" then
		shape(34, 0, Theme.Ouro, false, false)
		shape(14, 0, Theme.Ciano, true, true)
	else
		for i = 0, 3 do
			shape(46, i * 45, if i % 2 == 0 then Theme.Violeta else Theme.Ciano, true, true, 5)
		end
		shape(16, 0, Theme.Texto, true, true)
	end
end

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
	local s = slots[ability]
	if s then
		s.stroke.Thickness = 6
		task.delay(0.2, function()
			s.stroke.Thickness = 2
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

function HUD.init(callbacks: Callbacks)
	gui = Theme.screen("PulsoHUD", Players.LocalPlayer:WaitForChild("PlayerGui"), 2)
	gui.Enabled = false
	local root = gui:FindFirstChild("Root") :: Frame

	local bottom = Theme.panel({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(440, 150), BackgroundTransparency = 0.15 }, root)
	Theme.label("PULSO ASTRAL", 18, Theme.Ouro, Theme.Titulo, { Position = UDim2.fromOffset(16, 8),
		Size = UDim2.fromOffset(200, 22), TextXAlignment = Enum.TextXAlignment.Left }, bottom)
	energyText = Theme.label("100", 14, Theme.Ciano, Theme.Forte, { Position = UDim2.fromOffset(324, 8),
		Size = UDim2.fromOffset(100, 22), TextXAlignment = Enum.TextXAlignment.Right }, bottom)
	local bar = Theme.make("Frame", { Position = UDim2.fromOffset(16, 34), Size = UDim2.fromOffset(408, 8),
		BackgroundColor3 = Theme.Painel, BorderSizePixel = 0 }, bottom)
	fill = Theme.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
	Theme.make("UIGradient", { Color = ColorSequence.new(Theme.Violeta, Theme.Ciano) }, fill)

	for i, ability in StyleConfig.Order do
		local info = (StyleConfig.Abilities :: any)[ability]
		local button = Theme.button("", { Position = UDim2.fromOffset(16 + (i - 1) * 82, 52), Size = UDim2.fromOffset(80, 88) }, bottom)
		local stroke = Theme.make("UIStroke", { Color = Theme.Violeta, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
		icon(ability, button)
		Theme.label(info.name, 11, Theme.Texto, Theme.Forte, { Position = UDim2.new(0, 0, 1, -20), Size = UDim2.new(1, 0, 0, 16) }, button)
		Theme.label(info.keyName, 13, Theme.Ouro, Theme.Titulo, { Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(22, 16) }, button)
		local cover = Theme.make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, button)
		local timer = Theme.label("", 22, Theme.Texto, Theme.Titulo, { Size = UDim2.fromScale(1, 0.85), ZIndex = 3 }, button)
		slots[ability] = { cover = cover, timer = timer, stroke = stroke }
		button.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				callbacks.press(ability)
				-- solta mesmo que o dedo/mouse saia do botão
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

	toast = Theme.label("", 17, Theme.Ouro, Theme.Forte, { AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -170), Size = UDim2.fromOffset(420, 26), TextStrokeTransparency = 0.4 }, root)

	local menu = { { "Habilidades [H]", "Panel" }, { "Demonstração [C]", "Demo" }, { "Rever despertar", "Awaken" },
		{ "Qualidade", "Quality" }, { "Guardar luva [G]", "Unequip" } }
	for i, item in menu do
		local b = Theme.button(item[1], { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.42, (i - 3) * 42),
			Size = UDim2.fromOffset(160, 34) }, root)
		if item[2] == "Quality" then
			qualityButton = b
		end
		b.Activated:Connect(function()
			callbacks.action(item[2])
		end)
	end

	panel = Theme.panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(460, 440), Visible = false }, root, Theme.Ciano)
	Theme.label("HABILIDADES", 20, Theme.Ouro, Theme.Titulo, { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 26) }, panel)
	for i, ability in StyleConfig.Order do
		local info = (StyleConfig.Abilities :: any)[ability]
		local row = Theme.make("Frame", { Position = UDim2.fromOffset(16, 46 + (i - 1) * 77), Size = UDim2.fromOffset(428, 70),
			BackgroundColor3 = Theme.Painel, BorderSizePixel = 0 }, panel)
		Theme.make("UICorner", {}, row)
		local holder = Theme.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(70, 82) }, row)
		icon(ability, holder)
		Theme.label(`{info.name}  [{info.keyName}]`, 15, Theme.Ciano, Theme.Forte, { Position = UDim2.fromOffset(76, 6),
			Size = UDim2.fromOffset(340, 18), TextXAlignment = Enum.TextXAlignment.Left }, row)
		Theme.label(`{info.text} Custo {info.cost} • recarga {info.cooldown}s`, 12, Theme.Suave, Theme.Corpo, {
			Position = UDim2.fromOffset(76, 26), Size = UDim2.fromOffset(340, 38), TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, row)
	end

	chargeBar = Theme.make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -204),
		Size = UDim2.fromOffset(260, 14), BackgroundColor3 = Theme.Painel, BorderSizePixel = 0, Visible = false }, root)
	local window = StyleConfig.FlashWindow
	Theme.make("Frame", { Position = UDim2.fromScale(window[1] / StyleConfig.ChargeMax, 0), BorderSizePixel = 0,
		Size = UDim2.fromScale((window[2] - window[1]) / StyleConfig.ChargeMax, 1), BackgroundColor3 = Theme.Ouro }, chargeBar)
	chargeFill = Theme.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Ciano,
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
			s.stroke.Color = if current >= info.cost and left <= 0 then Theme.Ciano else Theme.Painel
		end
	end)
end

return HUD
