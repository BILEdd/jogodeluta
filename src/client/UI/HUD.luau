--!strict
-- HUD minimalista: habilidades centralizadas, cooldowns reais e área livre
-- para os controles de toque padrão do Roblox (joystick e pulo).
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
local root: Frame
local fill: Frame
local energyText: TextLabel
local toast: TextLabel
local panel: Frame
local qualityButton: TextButton
local slots: { [string]: { cover: Frame, timer: TextLabel, stroke: UIStroke } } = {}
local cooldowns: { [string]: number } = {}
local energy, energyStamp = StyleConfig.EnergyMax, 0
local toastStamp = 0
local menuOpen = false

local function makeLabel(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font, props: { [string]: any }): TextLabel
	return Theme.label(text, size, color, font, props, parent)
end

local function icon(kind: string, parent: Instance)
	local color = if kind == "Pulse" then Theme.Ciano elseif kind == "Charge" then Theme.Ouro else Theme.Violeta
	local outer = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1,
	}, parent)
	Theme.make("UIStroke", { Color = color, Thickness = 2 }, outer)
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0) }, outer)
	local core = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(11, 11), BackgroundColor3 = color, BorderSizePixel = 0,
	}, outer)
	Theme.make("UICorner", { CornerRadius = UDim.new(1, 0) }, core)
	if kind == "Charge" then
		outer.Rotation = 45
	elseif kind == "Special" then
		outer.Size = UDim2.fromOffset(28, 28)
		Theme.make("UIStroke", { Color = Theme.Ciano, Thickness = 1.5 }, outer)
	end
end

function HUD.message(message: string)
	toastStamp += 1
	local stamp = toastStamp
	toast.Text = message
	task.delay(1.8, function()
		if stamp == toastStamp then
			toast.Text = ""
		end
	end)
end

function HUD.flash(ability: string)
	local slot = slots[ability]
	if slot then
		slot.stroke.Thickness = 4
		task.delay(0.2, function()
			if slot.stroke.Parent then slot.stroke.Thickness = 1.5 end
		end)
	end
end

function HUD.update(state: { equipped: boolean, energy: number, cooldowns: { [string]: number }, reason: string? })
	gui.Enabled = state.equipped
	energy, energyStamp = state.energy, workspace:GetServerTimeNow()
	cooldowns = state.cooldowns
	if state.reason then HUD.message(state.reason) end
end

function HUD.togglePanel()
	menuOpen = not menuOpen
	panel.Visible = menuOpen
end

function HUD.setQualityText(name: string)
	qualityButton.Text = "Qualidade: " .. name
end

function HUD.init(callbacks: Callbacks)
	gui = Theme.screen("PulsoHUD", Players.LocalPlayer:WaitForChild("PlayerGui"), 2)
	gui.Enabled = false
	root = gui:FindFirstChild("Root") :: Frame

	-- No toque, neutraliza a escala global antiga para manter alvos confortáveis.
	-- O layout usa âncoras e dimensões compactas; os controles nativos ficam intactos.
	local scale = root:FindFirstChildOfClass("UIScale")
	local function fitTouch()
		if UserInputService.TouchEnabled and scale then
			scale.Scale = 1
			root.Size = UDim2.fromScale(1, 1)
		end
	end
	fitTouch()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitTouch)
	end

	-- Identificação discreta no topo esquerdo. A barra superior do Roblox é nativa.
	local style = makeLabel(root, "◆  Estilo: Pulso Astral", 14, Theme.Texto, Theme.Forte, {
		Position = UDim2.fromOffset(18, 12), Size = UDim2.fromOffset(220, 24),
		TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.75,
	})
	style.Name = "StyleName"

	-- Um único botão abre as opções; evita a coluna de botões permanente.
	local menuButton = Theme.button("⋯", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 12),
		Size = UDim2.fromOffset(42, 36), TextSize = 24, BackgroundTransparency = 0.35,
		BackgroundColor3 = Theme.Grafite, AutoButtonColor = true,
	}, root)
	menuButton.Activated:Connect(function() HUD.togglePanel() end)

	-- Hotbar: centralizada na base, longe do joystick (esquerda) e do pulo (direita).
	local touch = UserInputService.TouchEnabled
	local slotWidth = if touch then 88 else 100
	local slotHeight = if touch then 72 else 82
	local gap = if touch then 7 else 12
	local totalWidth = #StyleConfig.Order * slotWidth + (#StyleConfig.Order - 1) * gap
	local hotbar = Theme.make("Frame", {
		Name = "CombatHotbar", AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if touch then -22 else -18),
		Size = UDim2.fromOffset(totalWidth, slotHeight + 42),
		BackgroundTransparency = 1,
	}, root)

	for i, ability in StyleConfig.Order do
		local info = (StyleConfig.Abilities :: any)[ability]
		local button = Theme.button("", {
			Position = UDim2.fromOffset((i - 1) * (slotWidth + gap), 0),
			Size = UDim2.fromOffset(slotWidth, slotHeight),
			BackgroundColor3 = Color3.fromRGB(25, 28, 36),
			BackgroundTransparency = 0.18, Text = "", AutoButtonColor = false,
		}, hotbar)
		button.Name = ability
		button.Active = true
		button.Selectable = true
		local stroke = Theme.make("UIStroke", {
			Color = Theme.Ciano, Thickness = 1.5, Transparency = 0.18,
		}, button)
		icon(ability, button)
		if not touch then
			makeLabel(button, info.key.Name, 13, Theme.Texto, Theme.Titulo, {
				Position = UDim2.fromOffset(7, 5), Size = UDim2.fromOffset(22, 18),
				TextXAlignment = Enum.TextXAlignment.Left,
			})
		end
		makeLabel(button, info.name, if touch then 10 else 11, Theme.Texto, Theme.Forte, {
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5),
			Size = UDim2.new(1, -8, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local cover = Theme.make("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.32, BorderSizePixel = 0, ZIndex = button.ZIndex + 1,
		}, button)
		Theme.make("UICorner", { CornerRadius = UDim.new(0, 8) }, cover)
		local timer = makeLabel(button, "", 20, Theme.Texto, Theme.Titulo, {
			Size = UDim2.fromScale(1, 0.72), ZIndex = button.ZIndex + 2,
		})
		slots[ability] = { cover = cover, timer = timer, stroke = stroke }

		button.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				callbacks.press(ability)
				local connection: RBXScriptConnection
				connection = UserInputService.InputEnded:Connect(function(ended)
					if ended == input then
						connection:Disconnect()
						callbacks.release(ability)
					end
				end)
			end
		end)
	end

	-- Energia real do servidor em uma linha fina, sem painel grande.
	local energyRow = Theme.make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if touch then -5 else -2),
		Size = UDim2.fromOffset(totalWidth, 4), BackgroundColor3 = Theme.Painel, BorderSizePixel = 0,
	}, root)
	fill = Theme.make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Texto, BorderSizePixel = 0,
	}, energyRow)
	Theme.make("UIGradient", { Color = ColorSequence.new(Theme.Violeta, Theme.Ciano) }, fill)
	energyText = makeLabel(root, "100", 11, Theme.Suave, Theme.Forte, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if touch then -10 else -7),
		Size = UDim2.fromOffset(totalWidth, 16), TextXAlignment = Enum.TextXAlignment.Center,
	})

	toast = makeLabel(root, "", 14, Theme.Texto, Theme.Forte, {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, if touch then -150 else -110),
		Size = UDim2.fromOffset(250, 24), TextXAlignment = Enum.TextXAlignment.Left,
		TextStrokeTransparency = 0.45,
	})

	-- Painel secundário simples, aberto apenas pelo menu.
	panel = Theme.panel({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 56),
		Size = UDim2.fromOffset(if touch then 230 else 260, 250),
		Visible = false, BackgroundTransparency = 0.08,
	}, root, Theme.Suave)
	panel.Name = "QuickMenu"
	makeLabel(panel, "MENU", 16, Theme.Texto, Theme.Titulo, {
		Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local menu = {
		{ "Habilidades  [H]", "Panel" },
		{ "Demonstração  [C]", "Demo" },
		{ "Rever despertar", "Awaken" },
		{ "Qualidade: Alta", "Quality" },
		{ "Guardar luva  [G]", "Unequip" },
	}
	for i, item in menu do
		local button = Theme.button(item[1], {
			Position = UDim2.fromOffset(10, 42 + (i - 1) * 39),
			Size = UDim2.new(1, -20, 0, 32), TextSize = 12,
			BackgroundColor3 = Theme.Painel, TextXAlignment = Enum.TextXAlignment.Left,
		}, panel)
		if item[2] == "Quality" then qualityButton = button end
		button.Activated:Connect(function()
			callbacks.action(item[2])
			if item[2] ~= "Quality" then
				menuOpen = false
				panel.Visible = false
			end
		end)
	end

	-- Cartela de habilidades: mantém nomes, custos e cooldowns da configuração real.
	local infoPanel = Theme.panel({
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromOffset(if touch then 330 else 420, if touch then 270 else 285),
		Visible = false, BackgroundTransparency = 0.04,
	}, root, Theme.Suave)
	infoPanel.Name = "AbilitiesPanel"
	panel:SetAttribute("InfoPanel", infoPanel.Name)
	local openInfo = panel:FindFirstChild("OpenInfo")
	if openInfo then openInfo:Destroy() end
	local infoButton = Theme.button("Ver detalhes das habilidades", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -20, 0, 28), TextSize = 11,
	}, panel)
	infoButton.Activated:Connect(function()
		infoPanel.Visible = not infoPanel.Visible
	end)
	makeLabel(infoPanel, "HABILIDADES", 18, Theme.Texto, Theme.Titulo, {
		Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	for i, ability in StyleConfig.Order do
		local info = (StyleConfig.Abilities :: any)[ability]
		local row = Theme.make("Frame", {
			Position = UDim2.fromOffset(12, 42 + (i - 1) * 70),
			Size = UDim2.new(1, -24, 0, 62), BackgroundColor3 = Theme.Painel,
			BackgroundTransparency = 0.12, BorderSizePixel = 0,
		}, infoPanel)
		Theme.make("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
		makeLabel(row, info.name .. "  [" .. info.key.Name .. "]", 13, Theme.Texto, Theme.Forte, {
			Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		makeLabel(row, info.text .. "  •  Custo " .. tostring(info.cost) .. "  •  Recarga " .. tostring(info.cooldown) .. "s", 10,
			Theme.Suave, Theme.Corpo, {
				Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -20, 0, 30),
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
			})
	end

	RunService.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local current = math.min(StyleConfig.EnergyMax, energy + (now - energyStamp) * StyleConfig.EnergyRegen)
		fill.Size = UDim2.fromScale(current / StyleConfig.EnergyMax, 1)
		energyText.Text = "ENERGIA  " .. tostring(math.floor(current)) .. " / " .. tostring(StyleConfig.EnergyMax)
		for ability, slot in slots do
			local info = (StyleConfig.Abilities :: any)[ability]
			local left = (cooldowns[ability] or 0) - now
			local fraction = math.clamp(left / info.cooldown, 0, 1)
			slot.cover.Size = UDim2.fromScale(1, fraction)
			slot.timer.Text = if left > 0.15 then string.format("%.1f", left) else ""
			slot.stroke.Color = if current >= info.cost and left <= 0 then Theme.Texto else Theme.Suave
			slot.stroke.Transparency = if current >= info.cost and left <= 0 then 0.08 else 0.55
		end
	end)
end

return HUD
