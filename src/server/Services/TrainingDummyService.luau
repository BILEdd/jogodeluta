--!strict
-- NPC de treino: fica no ponto, executa golpes no ar e ataca jogadores próximos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local TrainingDummyService = {}
local started = false

local function createModel(): Model
	local description = Instance.new("HumanoidDescription")
	local skin = Color3.fromRGB(120, 72, 72)
	description.HeadColor = skin
	description.LeftArmColor = skin
	description.RightArmColor = skin
	description.TorsoColor = Color3.fromRGB(65, 35, 42)
	description.LeftLegColor = Color3.fromRGB(42, 30, 38)
	description.RightLegColor = Color3.fromRGB(42, 30, 38)
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = "PulsoAstralAtacante"
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.AutoRotate = false
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = false
	root.CanCollide = false
	model:PivotTo(CFrame.lookAt(
		StyleConfig.Arena.Origin + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 3),
		StyleConfig.Arena.Origin + Vector3.new(0, 3, 14)
	))
	model.Parent = workspace
	if root:CanSetNetworkOwnership() then root:SetNetworkOwner(nil) end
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
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	local direction = (targetRoot.Position - root.Position) * Vector3.new(1, 0, 1)
	if direction.Magnitude < 0.01 then return end
	direction = direction.Unit
	root.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
	Remotes.get("Event"):FireAllClients("DummyAttack", model, { animation = "Pulse1" })

	task.delay(0.22, function()
		if not model.Parent or not target.Parent or humanoid.Health <= 0 then return end
		local currentRoot = target:FindFirstChild("HumanoidRootPart")
		if not (currentRoot and currentRoot:IsA("BasePart")) then return end
		if (currentRoot.Position - root.Position).Magnitude > 9 then return end
		local facing = root.CFrame.LookVector:Dot((currentRoot.Position - root.Position).Unit)
		if facing < 0.45 then return end

		local counter = ServerStorage:FindFirstChild("TentarContraAtaque")
		if counter and counter:IsA("BindableFunction") then
			local ok, intercepted = pcall(function()
				return counter:Invoke(model, target)
			end)
			if ok and intercepted == true then return end
			if not ok then warn("[TrainingDummy] Counter: " .. tostring(intercepted)) end
		end

		humanoid:TakeDamage(8)
		target:SetAttribute("StunUntil", workspace:GetServerTimeNow() + 0.35)
		local knock = direction * 12 + Vector3.new(0, 3, 0)
		currentRoot.AssemblyLinearVelocity += knock
		Remotes.get("Event"):FireAllClients("Hit", target, {
			attacker = model, kind = "NPC", damage = 8, blocked = false, knock = knock,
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
					-- socos no ar enquanto aguarda alguém chegar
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
