--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleCatalog = require(Shared.Config.StyleCatalog)
local GloveBuilder = require(Shared.Modules.GloveBuilder)
local MantleBuilder = require(Shared.Modules.MantleBuilder)
local Theme = require(script.Parent.Theme)

local SelectionScreen = {}
local gui: ScreenGui
local opener: ScreenGui
local selectedId = StyleCatalog.Default
local titleLabel: TextLabel
local descLabel: TextLabel
local keysLabel: TextLabel
local indexLabel: TextLabel
local openButton: TextButton
local view: ViewportFrame
local preview: Model?

local function currentConfig(): any
	return StyleCatalog.get(selectedId)
end

local function keysText(config: any): string
	local parts = {}
	for _, key in config.Order do
		local info = config.Abilities[key]
		if info and info.slot then
			table.insert(parts, (info.keyName or "?") .. ": " .. info.name)
		end
	end
	return table.concat(parts, "  •  ")
end

local function refreshPreview()
	if preview then
		preview:Destroy()
		preview = nil
	end
	local model = if selectedId == "MantoNulo" then MantleBuilder.preview() else GloveBuilder.preview()
	model.Parent = view
	preview = model
	local config = currentConfig()
	titleLabel.Text = string.upper((config.Name or selectedId):gsub(" ", "\n"))
	descLabel.Text = config.Description or ""
	keysLabel.Text = keysText(config)
	indexLabel.Text = if selectedId == "MantoNulo" then "ESTILO 02" else "ESTILO 01"
	if openButton then
		openButton.Text = "◆  Estilo: " .. tostring(config.Name or selectedId)
	end
end

function SelectionScreen.selected(): string
	return selectedId
end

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

function SelectionScreen.init(onEquip: (string) -> ())
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = Theme.screen("PulsoSelecao", playerGui, 3)
	opener = Theme.screen("PulsoAbrir", playerGui, 3)
	opener.Enabled = false

	openButton = Theme.make("TextButton", {
		Name = "StyleOpener",
		Position = UDim2.fromOffset(28, 88),
		Size = UDim2.fromOffset(280, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "◆  Estilo: Pulso Astral",
		TextColor3 = Theme.Texto,
		TextSize = 17,
		Font = Theme.Forte,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, opener:FindFirstChild("Root") :: Frame) :: TextButton
	openButton.Activated:Connect(function()
		SelectionScreen.show(true)
	end)

	local card = Theme.panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromOffset(680, 420) }, gui:FindFirstChild("Root") :: Frame, Theme.Borda)

	view = Theme.make("ViewportFrame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(310, 388),
		BackgroundColor3 = Theme.Painel, BorderSizePixel = 0, Ambient = Color3.fromRGB(150, 145, 138),
		LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -0.5) }, card)
	Theme.make("UICorner", {}, view)
	local camera = Theme.make("Camera", { FieldOfView = 30 }, view)
	view.CurrentCamera = camera

	local left = Enum.TextXAlignment.Left
	indexLabel = Theme.label("ESTILO 01", 13, Theme.Suave, Theme.Forte, { Position = UDim2.fromOffset(348, 24),
		Size = UDim2.fromOffset(300, 16), TextXAlignment = left }, card)
	titleLabel = Theme.label("PULSO\nASTRAL", 40, Theme.Texto, Theme.Titulo, { Position = UDim2.fromOffset(348, 44),
		Size = UDim2.fromOffset(310, 92), TextXAlignment = left }, card)
	descLabel = Theme.label("", 15, Theme.Suave, Theme.Corpo, { Position = UDim2.fromOffset(348, 142),
		Size = UDim2.fromOffset(300, 70), TextWrapped = true, TextXAlignment = left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	keysLabel = Theme.label("", 12, Theme.Destaque, Theme.Forte, {
		Position = UDim2.fromOffset(348, 216), Size = UDim2.fromOffset(310, 36), TextWrapped = true, TextXAlignment = left }, card)

	local prev = Theme.button("Anterior", { Position = UDim2.fromOffset(348, 258), Size = UDim2.fromOffset(146, 32) }, card)
	local nextBtn = Theme.button("Próximo", { Position = UDim2.fromOffset(502, 258), Size = UDim2.fromOffset(146, 32) }, card)
	local function cycle(step: number)
		local ids = {}
		for _, entry in StyleCatalog.List do
			table.insert(ids, entry.id)
		end
		local index = 1
		for i, id in ids do
			if id == selectedId then
				index = i
				break
			end
		end
		selectedId = ids[((index - 1 + step) % #ids) + 1]
		refreshPreview()
	end
	prev.Activated:Connect(function()
		cycle(-1)
	end)
	nextBtn.Activated:Connect(function()
		cycle(1)
	end)

	local equip = Theme.button("EQUIPAR", { Position = UDim2.fromOffset(348, 304), Size = UDim2.fromOffset(300, 52),
		BackgroundColor3 = Theme.Acao, TextSize = 24 }, card)
	equip.Activated:Connect(function()
		onEquip(selectedId)
	end)
	local close = Theme.button("Fechar", { Position = UDim2.fromOffset(348, 368), Size = UDim2.fromOffset(300, 28) }, card)
	close.Activated:Connect(function()
		SelectionScreen.show(false)
	end)

	refreshPreview()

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
