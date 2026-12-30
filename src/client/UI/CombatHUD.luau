--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.CombatConfig)

type Callbacks = { press: (string) -> (), release: (string) -> (), action: (string) -> () }
local HUD = {}
local gui: ScreenGui
local energyFill: Frame
local energyText: TextLabel
local messageLabel: TextLabel
local skillsPanel: Frame
local cooldowns: { [string]: number } = {}
local energy = CombatConfig.Energy.Max
local energyStamp = 0
local slots: { [string]: { cover: Frame, timer: TextLabel, stroke: UIStroke } } = {}
local callbacks: Callbacks

local C = {
	Back = Color3.fromRGB(18, 17, 16), Panel = Color3.fromRGB(39, 36, 32),
	PanelHi = Color3.fromRGB(57, 51, 44), Line = Color3.fromRGB(104, 83, 65),
	Cyan = Color3.fromRGB(148, 45, 39), Purple = Color3.fromRGB(115, 55, 43),
	White = Color3.fromRGB(239, 229, 207), Muted = Color3.fromRGB(168, 158, 141),
	Gold = Color3.fromRGB(165, 125, 78),
}
local function make(className: string, props: { [string]: any }, parent: Instance): any
	local item = Instance.new(className)
	for key, value in props do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local function corner(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end
local function label(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font?): TextLabel
	return make("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color,
		Font = font or Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end
local function button(parent: Instance, text: string, size: UDim2, position: UDim2): TextButton
	local b = make("TextButton", {
		Size = size, Position = position, BackgroundColor3 = C.PanelHi,
		BorderSizePixel = 0, Text = text, TextColor3 = C.White,
		Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = true,
	}, parent)
	corner(b, 10)
	make("UIStroke", { Color = C.Line, Transparency = 0.25, Thickness = 1 }, b)
	return b
end
local function bindHold(b: GuiButton, name: string)
	b.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			callbacks.press(name)
			local connection: RBXScriptConnection
			connection = UserInputService.InputEnded:Connect(function(ended)
				if ended.UserInputType == input.UserInputType then
					connection:Disconnect()
					callbacks.release(name)
				end
			end)
		end
	end)
end

function HUD.message(message: string)
	messageLabel.Text = message
	local stamp = os.clock()
	task.delay(1.8, function()
		if messageLabel and messageLabel.Parent and os.clock() - stamp >= 1.75 then messageLabel.Text = "" end
	end)
end

function HUD.flash(skillId: string)
	local slot = slots[skillId]
	if slot then
		slot.stroke.Color = C.White
		slot.stroke.Thickness = 2.5
		task.delay(0.18, function()
			if slot.stroke.Parent then slot.stroke.Color = C.Line; slot.stroke.Thickness = 1 end
		end)
	end
end

function HUD.update(state: { equipped: boolean, energy: number, cooldowns: { [string]: number }, reason: string? })
	gui.Enabled = state.equipped
	energy = state.energy
	energyStamp = workspace:GetServerTimeNow()
	cooldowns = state.cooldowns
	if state.reason then HUD.message(state.reason) end
end

function HUD.togglePanel()
	skillsPanel.Visible = not skillsPanel.Visible
end
function HUD.setQualityText(_value: string) end

function HUD.init(handlers: Callbacks)
	callbacks = handlers
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("PulsoCombatHUD")
	if old then old:Destroy() end
	gui = make("ScreenGui", {
		Name = "PulsoCombatHUD", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 8, Enabled = false,
	}, playerGui)
	local root = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local scale = make("UIScale", { Scale = 1 }, root)
	local function resize()
		local camera = workspace.CurrentCamera
		if camera then
			scale.Scale = math.clamp(math.min(camera.ViewportSize.X / 1150, camera.ViewportSize.Y / 700), 0.58, 1)
		end
	end
	resize()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end

	-- Identificação e energia em cartão compacto.
	local status = make("Frame", {
		Position = UDim2.new(0, 24, 1, -122), Size = UDim2.fromOffset(250, 82),
		BackgroundColor3 = C.Back, BackgroundTransparency = 0.12, BorderSizePixel = 0,
	}, root)
	corner(status, 12)
	make("UIStroke", { Color = C.Line, Transparency = 0.18, Thickness = 1 }, status)
	local title = label(status, "M A N O P L A   D E   R U A", 12, C.Cyan, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(14, 9); title.Size = UDim2.new(1, -28, 0, 18)
	local hint = label(status, "STREET COMBAT  /  R15", 9, C.Muted)
	hint.Position = UDim2.fromOffset(14, 28); hint.Size = UDim2.new(1, -28, 0, 13)
	local energyBack = make("Frame", {
		Position = UDim2.fromOffset(14, 53), Size = UDim2.new(1, -28, 0, 9),
		BackgroundColor3 = C.PanelHi, BorderSizePixel = 0,
	}, status)
	corner(energyBack, 5)
	energyFill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Cyan, BorderSizePixel = 0 }, energyBack)
	corner(energyFill, 5)
	energyText = label(status, "100 / 100", 10, C.White, Enum.Font.GothamBold)
	energyText.Position = UDim2.new(1, -90, 0, 34)
	energyText.Size = UDim2.fromOffset(76, 15)
	energyText.TextXAlignment = Enum.TextXAlignment.Right

	-- Quatro espaços iguais para habilidades.
	local bar = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(520, 94), BackgroundColor3 = C.Back,
		BackgroundTransparency = 0.08, BorderSizePixel = 0,
	}, root)
	corner(bar, 14)
	make("UIStroke", { Color = C.Line, Transparency = 0.12, Thickness = 1 }, bar)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9) }, bar)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8) }, bar)

	local icons = { Skill1 = "✦", Skill2 = "◎", Skill3 = "➤", Skill4 = "✧" }
	for _, skillId in { "Skill1", "Skill2", "Skill3", "Skill4" } do
		local info = (CombatConfig.Skills :: any)[skillId]
		local card = make("Frame", { Size = UDim2.fromOffset(118, 74), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true }, bar)
		corner(card, 10)
		local stroke = make("UIStroke", { Color = C.Line, Transparency = 0.2, Thickness = 1 }, card)
		local key = label(card, info.key.Name, 10, C.Gold, Enum.Font.GothamBold)
		key.Position = UDim2.fromOffset(9, 6); key.Size = UDim2.fromOffset(18, 14)
		local icon = label(card, icons[skillId], 22, if skillId == "Skill4" then C.Purple else C.Cyan, Enum.Font.GothamBlack)
		icon.Position = UDim2.fromOffset(31, 1); icon.Size = UDim2.fromOffset(30, 29)
		local name = label(card, info.name, 10, C.White, Enum.Font.GothamBold)
		name.Position = UDim2.fromOffset(8, 35); name.Size = UDim2.new(1, -16, 0, 26); name.TextWrapped = true
		local cover = make("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.Back,
			BackgroundTransparency = 0.18, BorderSizePixel = 0, ZIndex = 4,
		}, card)
		corner(cover, 10)
		local timer = label(card, "", 18, C.White, Enum.Font.GothamBlack)
		timer.Position = UDim2.fromScale(0, 0.25); timer.Size = UDim2.fromScale(1, 0.5)
		timer.TextXAlignment = Enum.TextXAlignment.Center; timer.ZIndex = 5
		slots[skillId] = { cover = cover, timer = timer, stroke = stroke }
		card.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then callbacks.press(skillId) end
		end)
	end

	messageLabel = label(root, "", 14, C.Gold, Enum.Font.GothamBold)
	messageLabel.AnchorPoint = Vector2.new(0.5, 1)
	messageLabel.Position = UDim2.new(0.5, 0, 1, -120)
	messageLabel.Size = UDim2.fromOffset(480, 24)
	messageLabel.TextXAlignment = Enum.TextXAlignment.Center

	skillsPanel = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(420, 260), BackgroundColor3 = C.Back,
		Visible = false, BorderSizePixel = 0,
	}, root)
	corner(skillsPanel, 14)
	make("UIStroke", { Color = C.Cyan, Transparency = 0.18, Thickness = 1.2 }, skillsPanel)
	local heading = label(skillsPanel, "RUA / MOVIMENTOS", 18, C.White, Enum.Font.GothamBlack)
	heading.Position = UDim2.fromOffset(20, 16); heading.Size = UDim2.new(1, -40, 0, 28)
	local help = label(skillsPanel, "M1  Ataque   •   F  Bloquear   •   Q  Dash", 11, C.Muted)
	help.Position = UDim2.fromOffset(20, 48); help.Size = UDim2.new(1, -40, 0, 18)
	for index, skillId in { "Skill1", "Skill2", "Skill3", "Skill4" } do
		local info = (CombatConfig.Skills :: any)[skillId]
		local row = make("Frame", {
			Position = UDim2.fromOffset(20, 76 + (index - 1) * 42),
			Size = UDim2.new(1, -40, 0, 34), BackgroundColor3 = C.Panel, BorderSizePixel = 0,
		}, skillsPanel)
		corner(row, 7)
		local text = label(row, tostring(index) .. "   " .. info.name .. "   /   " .. tostring(info.cooldown) .. "s", 11, C.White, Enum.Font.GothamBold)
		text.Position = UDim2.fromOffset(10, 0); text.Size = UDim2.new(1, -20, 1, 0)
	end

	if UserInputService.TouchEnabled then
		local touch = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
		local attack = button(touch, "M1", UDim2.fromOffset(78, 78), UDim2.new(1, -104, 1, -190))
		attack.TextSize = 20
		attack.Activated:Connect(function() callbacks.press("M1") end)
		local block = button(touch, "BLOCK", UDim2.fromOffset(66, 54), UDim2.new(1, -184, 1, -124))
		bindHold(block, "Block")
		local dash = button(touch, "DASH", UDim2.fromOffset(66, 54), UDim2.new(1, -104, 1, -100))
		dash.Activated:Connect(function() callbacks.action("Dash") end)
	end

	RunService.RenderStepped:Connect(function()
		if not gui.Parent then return end
		local current = math.min(CombatConfig.Energy.Max, energy + (workspace:GetServerTimeNow() - energyStamp) * CombatConfig.Energy.RegenPerSecond)
		energyFill.Size = UDim2.fromScale(current / CombatConfig.Energy.Max, 1)
		energyText.Text = tostring(math.floor(current)) .. " / " .. tostring(CombatConfig.Energy.Max)
		for skillId, slot in slots do
			local info = (CombatConfig.Skills :: any)[skillId]
			local remaining = (cooldowns[skillId] or 0) - workspace:GetServerTimeNow()
			slot.cover.Size = UDim2.fromScale(1, math.clamp(remaining / info.cooldown, 0, 1))
			slot.timer.Text = if remaining > 0.55 then tostring(math.ceil(remaining)) else ""
			slot.stroke.Color = if current >= info.cost and remaining <= 0 then C.Cyan else C.Line
		end
	end)
end

return HUD
