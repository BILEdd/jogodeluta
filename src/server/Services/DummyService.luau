--!strict
-- Dummy R15 de treino: recebe os golpes. Leva dano e empurrão, nunca morre.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CombatCore = require(Shared.Combat.CombatCore)

local DummyService = {}

local dummy: Model? = nil
local hits = 0
local statusLabel: TextLabel? = nil
local countLabel: TextLabel? = nil
local fill: Frame? = nil
local highlight: Highlight? = nil
local hitStamp = 0
local total = 0
local MAX_HEALTH = 200
local health = MAX_HEALTH
local home: CFrame? = nil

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

	local name = label(gui, 0, 0.3, 16, Color3.fromRGB(222, 184, 105))
	name.Text = "PulsoAstralDummy"
	statusLabel = label(gui, 0.3, 0.3, 14, Color3.fromRGB(245, 250, 255))
	countLabel = label(gui, 0.76, 0.24, 12, Color3.fromRGB(60, 230, 255))

	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromScale(0.1, 0.64)
	bar.Size = UDim2.fromScale(0.8, 0.09)
	bar.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	bar.BorderSizePixel = 0
	bar.Parent = gui
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(0, 1)
	f.BackgroundColor3 = Color3.fromRGB(150, 90, 255)
	f.BorderSizePixel = 0
	f.Parent = bar
	fill = f
	gui.Parent = head
end

function DummyService.reset()
	hits = 0
	hitStamp += 1
	total = 0
	health = MAX_HEALTH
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
		local skin = Color3.fromRGB(150, 156, 172)
		desc.HeadColor = skin
		desc.LeftArmColor = skin
		desc.RightArmColor = skin
		desc.TorsoColor = Color3.fromRGB(70, 74, 92)
		desc.LeftLegColor = Color3.fromRGB(45, 48, 62)
		desc.RightLegColor = Color3.fromRGB(45, 48, 62)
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
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.RequiresNeck = true
	humanoid.MaxHealth = 200
	humanoid.Health = 200
	model:SetAttribute("DummyMaxHealth", 200)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	model:PivotTo(at + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0))
	model.Parent = workspace

	buildBillboard(model:FindFirstChild("Head") :: BasePart)
	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(60, 230, 255)
	h.OutlineColor = Color3.fromRGB(150, 90, 255)
	h.FillTransparency = 0.45
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Enabled = false
	h.Parent = model
	highlight = h

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Reiniciar treino"
	prompt.ObjectText = "PulsoAstralDummy"
	prompt.KeyboardKeyCode = Enum.KeyCode.T
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	prompt.Triggered:Connect(DummyService.reset)

	CollectionService:AddTag(model, "PulsoDummy")
	model:SetAttribute("Dummy", true)
	dummy = model
	home = root.CFrame
	DummyService.reset()
end

function DummyService.hit(actor: Player | Model, damage: number, knock: Vector3)
	local model = dummy
	local root = model and model:FindFirstChild("HumanoidRootPart")
	local start = home
	if not (model and root and root:IsA("BasePart") and start) then
		return
	end
	hits += 1
	hitStamp += 1
	total += damage
	health = math.max(0, health - damage)
	local stamp = hitStamp
	if statusLabel then
		statusLabel.Text = `{hits} acertos  •  {math.floor(total)} de dano`
	end
	if countLabel then
		local actorName = if actor:IsA("Player") then actor.DisplayName else actor.Name
		countLabel.Text = `último: {actorName}`
	end
	if fill then
		fill.Size = UDim2.fromScale(health / MAX_HEALTH, 1)
	end
	if highlight then
		highlight.Enabled = true
	end

	-- empurrão limitado; o dummy volta ao lugar depois
	local push = knock * Vector3.new(1, 0, 1) * 0.08
	local lift = math.min(knock.Y * 0.06, 3)
	TweenService:Create(root, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { CFrame = start + push + Vector3.new(0, lift, 0) }):Play()
	task.delay(0.45, function()
		if hitStamp == stamp and highlight then
			highlight.Enabled = false
		end
	end)
	task.delay(0.9, function()
		if hitStamp == stamp then
			TweenService:Create(root, TweenInfo.new(0.35), { CFrame = start }):Play()
		end
	end)
	task.delay(3, function()
		if hitStamp == stamp then
			DummyService.reset()
		end
	end)
end

function DummyService.defaultSpot(): CFrame
	local o = StyleConfig.Arena.Origin
	return CFrame.lookAt(o + Vector3.new(0, 0, -12), o + Vector3.new(0, 0, 0))
end

return DummyService
