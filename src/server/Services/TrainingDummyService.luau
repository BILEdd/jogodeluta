--!strict
-- NPC de treino: mesmo padrao de Dummy/Player, ataca pelo CombatCore.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)
local CombatCore = require(Shared.Combat.CombatCore)
local CombatDamage = require(Shared.Combat.CombatDamage)
local CombatFighter = require(Shared.Combat.CombatFighter)

local TrainingDummyService = {}
local started = false

local function createModel(): Model
	local description = Instance.new("HumanoidDescription")
	local skin = Color3.fromRGB(132, 96, 84)
	description.HeadColor = skin
	description.LeftArmColor = skin
	description.RightArmColor = skin
	description.TorsoColor = Color3.fromRGB(78, 52, 46)
	description.LeftLegColor = Color3.fromRGB(52, 40, 38)
	description.RightLegColor = Color3.fromRGB(52, 40, 38)
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = "PulsoAstralAtacante"
	model:SetAttribute("TrainingAttacker", true)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	CombatFighter.applyDummy(model)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	model:PivotTo(CFrame.lookAt(
		StyleConfig.Arena.Origin + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 3),
		StyleConfig.Arena.Origin + Vector3.new(0, 3, 14)
	))
	model.Parent = workspace
	CombatFighter.rememberHome(model)
	humanoid.HealthChanged:Connect(function(health)
		if health < humanoid.MaxHealth then
			task.delay(3, function()
				if model.Parent and humanoid.Health < humanoid.MaxHealth then
					CombatFighter.restoreDummy(model)
				end
			end)
		end
	end)
	return model
end

local function nearestPlayer(position: Vector3): (Player?, Model?, BasePart?)
	local bestPlayer, bestCharacter, bestRoot = nil, nil, nil
	local bestDistance = 16
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
			local distance = (root.Position - position).Magnitude
			if distance < bestDistance then
				bestPlayer, bestCharacter, bestRoot = player, character, root
				bestDistance = distance
			end
		end
	end
	return bestPlayer, bestCharacter, bestRoot
end

local function strike(model: Model, target: Model, targetRoot: BasePart)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local facing = (targetRoot.Position - root.Position) * Vector3.new(1, 0, 1)
	if facing.Magnitude > 0.01 then root.CFrame = CFrame.lookAt(root.Position, root.Position + facing.Unit) end
	Remotes.get("Event"):FireAllClients("DummyAttack", model, { animation = "Pulse1" })

	task.delay(0.22, function()
		if not model.Parent or not root.Parent then return end
		CombatCore.beginAttack(model, "NPC")
		CombatCore.activate(model, CombatDamage.attackSpec("NPC"), {
			playersOnly = true,
			maxTargets = 1,
			lineOfSight = true,
		})
	end)
end

function TrainingDummyService.start()
	if started then return end
	started = true
	local model = createModel()
	task.spawn(function()
		while model.Parent do
			local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				local _, target, targetRoot = nearestPlayer(root.Position)
				if target and targetRoot then
					strike(model, target, targetRoot)
					task.wait(1.65)
				else
					Remotes.get("Event"):FireAllClients("DummyAttack", model, { animation = "Pulse1" })
					task.wait(1.1)
				end
			else
				break
			end
		end
	end)
end

return TrainingDummyService
