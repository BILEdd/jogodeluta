--!strict
-- Dummy R15 de treino: recebe os golpes pelo mesmo CombatCore do Player.
-- A vida e a reacao vem do Humanoid; este servico so mostra o placar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CombatFighter = require(Shared.Combat.CombatFighter)

local DummyService = {}

local dummy: Model? = nil
local hits = 0
local statusLabel: TextLabel? = nil
local countLabel: TextLabel? = nil
local fill: Frame? = nil
local highlight: Highlight? = nil
local hitStamp = 0
local total = 0

local function label(parent: Instance, y: number, h: number, size: number, color: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0, y)
	t.Size = UDim2.fromScale(1, h)
	t.Font = Enum.Font.GothamBold
	t.TextSize = size
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.5
	t.Parent = parent
	return t
end

local function buildBillboard(head: BasePart)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Status"
	gui.Size = UDim2.fromOffset(220, 74)
	gui.StudsOffset = Vector3.new(0, 2.6, 0)
	gui.MaxDistance = 120
	gui.Adornee = head

	local name = label(gui, 0, 0.3, 16, Color3.fromRGB(214, 196, 154))
	name.Text = "Dummy de treino"
	statusLabel = label(gui, 0.3, 0.3, 14, Color3.fromRGB(236, 232, 224))
	countLabel = label(gui, 0.76, 0.24, 12, Color3.fromRGB(196, 168, 112))

	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromScale(0.1, 0.64)
	bar.Size = UDim2.fromScale(0.8, 0.09)
	bar.BackgroundColor3 = Color3.fromRGB(28, 26, 24)
	bar.BorderSizePixel = 0
	bar.Parent = gui
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = Color3.fromRGB(168, 92, 72)
	f.BorderSizePixel = 0
	f.Parent = bar
	fill = f
	gui.Parent = head
end

local function refreshBar(humanoid: Humanoid)
	if fill then
		fill.Size = UDim2.fromScale(math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1), 1)
	end
end

function DummyService.reset()
	hits = 0
	hitStamp += 1
	total = 0
	if dummy then
		CombatFighter.restoreDummy(dummy)
	end
	if statusLabel then
		statusLabel.Text = "Pronto para treino"
	end
	if countLabel then
		countLabel.Text = ""
	end
	if fill then
		fill.Size = UDim2.fromScale(1, 1)
	end
	if highlight then
		highlight.Enabled = false
	end
end

local function buildModel(): Model
	local ok, result = pcall(function()
		local desc = Instance.new("HumanoidDescription")
		local skin = Color3.fromRGB(150, 142, 132)
		desc.HeadColor = skin
		desc.LeftArmColor = skin
		desc.RightArmColor = skin
		desc.TorsoColor = Color3.fromRGB(72, 68, 64)
		desc.LeftLegColor = Color3.fromRGB(48, 46, 44)
		desc.RightLegColor = Color3.fromRGB(48, 46, 44)
		return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok then
		error("[PulsoAstral] não foi possível criar o dummy R15: " .. tostring(result))
	end
	return result
end

function DummyService.spawn(at: CFrame)
	local model = buildModel()
	model.Name = "PulsoAstralDummy"
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	CombatFighter.applyDummy(model)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	model:PivotTo(at + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0))
	model.Parent = workspace
	CombatFighter.rememberHome(model)

	buildBillboard(model:FindFirstChild("Head") :: BasePart)
	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(168, 92, 72)
	h.OutlineColor = Color3.fromRGB(214, 196, 154)
	h.FillTransparency = 0.55
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Enabled = false
	h.Parent = model
	highlight = h

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Reiniciar treino"
	prompt.ObjectText = "Dummy de treino"
	prompt.KeyboardKeyCode = Enum.KeyCode.T
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	prompt.Triggered:Connect(DummyService.reset)

	dummy = model
	local lastHealth = humanoid.Health
	humanoid.HealthChanged:Connect(function(health)
		if health < lastHealth then
			local damage = lastHealth - health
			hits += 1
			hitStamp += 1
			total += damage
			local stamp = hitStamp
			if statusLabel then
				statusLabel.Text = `{hits} acertos  •  {math.floor(total)} de dano`
			end
			if highlight then
				highlight.Enabled = true
			end
			task.delay(0.45, function()
				if hitStamp == stamp and highlight then
					highlight.Enabled = false
				end
			end)
			task.delay(3, function()
				if hitStamp == stamp then
					DummyService.reset()
				end
			end)
		end
		lastHealth = humanoid.Health
		refreshBar(humanoid)
	end)
	DummyService.reset()
end

function DummyService.defaultSpot(): CFrame
	local o = StyleConfig.Arena.Origin
	return CFrame.lookAt(o + Vector3.new(0, 0, -12), o + Vector3.new(0, 0, 0))
end

return DummyService
