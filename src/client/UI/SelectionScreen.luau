--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local GloveBuilder = require(Shared.Modules.GloveBuilder)
local Theme = require(script.Parent.Theme)

local SelectionScreen = {}
local gui: ScreenGui
local opener: ScreenGui

function SelectionScreen.show(visible: boolean)
	gui.Enabled = visible
	opener.Enabled = not visible
end

function SelectionScreen.isOpen(): boolean
	return gui.Enabled
end

function SelectionScreen.equipped(isEquipped: boolean)
	if isEquipped then
		gui.Enabled = false
		opener.Enabled = false
	elseif not gui.Enabled then
		opener.Enabled = true
	end
end

function SelectionScreen.init(onEquip: () -> ())
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = Theme.screen("PulsoSelecao", playerGui, 3)
	opener = Theme.screen("PulsoAbrir", playerGui, 3)
	opener.Enabled = false

	-- Indicador clicável no canto superior esquerdo, inspirado na referência.
	local open = Theme.make("TextButton", {
		Name = "StyleOpener",
		Position = UDim2.fromOffset(28, 88),
		Size = UDim2.fromOffset(260, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "◆  Estilo: Padrão",
		TextColor3 = Theme.Texto,
		TextSize = 17,
		Font = Theme.Forte,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, opener:FindFirstChild("Root") :: Frame) :: TextButton
	open.Activated:Connect(function()
		SelectionScreen.show(true)
	end)

	local card = Theme.panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromOffset(680, 380) }, gui:FindFirstChild("Root") :: Frame, Theme.Borda)

	local view = Theme.make("ViewportFrame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(310, 348),
		BackgroundColor3 = Theme.Painel, BorderSizePixel = 0, Ambient = Color3.fromRGB(150, 145, 138),
		LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -0.5) }, card)
	Theme.make("UICorner", {}, view)
	local model = GloveBuilder.preview()
	model.Parent = view
	local camera = Theme.make("Camera", { FieldOfView = 30 }, view)
	view.CurrentCamera = camera

	local left = Enum.TextXAlignment.Left
	Theme.label("ESTILO 01", 13, Theme.Suave, Theme.Forte, { Position = UDim2.fromOffset(348, 30),
		Size = UDim2.fromOffset(300, 16), TextXAlignment = left }, card)
	Theme.label("PULSO\nASTRAL", 44, Theme.Texto, Theme.Titulo, { Position = UDim2.fromOffset(348, 52),
		Size = UDim2.fromOffset(310, 100), TextXAlignment = left }, card)
	Theme.label(StyleConfig.Description, 15, Theme.Suave, Theme.Corpo, { Position = UDim2.fromOffset(348, 168),
		Size = UDim2.fromOffset(300, 60), TextWrapped = true, TextXAlignment = left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	Theme.label("Clique: combo  •  Q: investida  •  F: defesa", 12, Theme.Destaque, Theme.Forte, {
		Position = UDim2.fromOffset(348, 240), Size = UDim2.fromOffset(310, 18), TextXAlignment = left }, card)

	local equip = Theme.button("EQUIPAR", { Position = UDim2.fromOffset(348, 276), Size = UDim2.fromOffset(300, 52),
		BackgroundColor3 = Theme.Acao, TextSize = 24 }, card)
	equip.Activated:Connect(function()
		onEquip()
	end)
	local close = Theme.button("Fechar", { Position = UDim2.fromOffset(348, 336), Size = UDim2.fromOffset(300, 28) }, card)
	close.Activated:Connect(function()
		SelectionScreen.show(false)
	end)

	RunService.RenderStepped:Connect(function()
		if gui.Enabled then
			local a = os.clock() * 0.6
			local focus = Vector3.new(0, 0.25, 0)
			local position = focus + Vector3.new(math.cos(a) * 7.4, 1.8, math.sin(a) * 7.4)
			camera.CFrame = CFrame.lookAt(position, focus)
		end
	end)
end

return SelectionScreen
