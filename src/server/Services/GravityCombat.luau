--!strict
-- Habilidades do Manto Nulo. Dano e hitbox passam pelo CombatCore.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatCore = require(Shared.Combat.CombatCore)
local CombatDamage = require(Shared.Combat.CombatDamage)
local DestructionService = require(script.Parent.DestructionService)

local GravityCombat = {}

local function lookOf(root: BasePart): Vector3
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
end

local function pullModel(target: Model, goal: Vector3, duration: number)
	local root = CombatCore.rootOf(target)
	if not root then
		return
	end
	if CombatCore.isDummy(target) then
		root.Anchored = false
	end
	local started = os.clock()
	while os.clock() - started < duration and root.Parent do
		local delta = goal - root.Position
		if delta.Magnitude < 4 then
			break
		end
		root.AssemblyLinearVelocity = delta.Unit * 78
		RunService.Heartbeat:Wait()
	end
end

function GravityCombat.arrasto(player: Player, character: Model): boolean
	local root = CombatCore.rootOf(character)
	if not root then
		return false
	end
	local look = lookOf(root)
	CombatCore.beginAttack(character, "Arrasto")
	DestructionService.pull(root.Position + look * 10, 22, 55)

	local target = CombatCore.findBestTarget(character, root.Position, 28, look, 0.25, {
		lineOfSight = true,
		maxVertical = 8,
		allowPlayers = true,
	})
	if not target then
		return false
	end
	local targetRoot = CombatCore.rootOf(target)
	if not targetRoot then
		return false
	end
	pullModel(target, root.Position + look * 4, 0.38)
	CombatCore.applyHit(character, target, CombatDamage.attackSpec("Arrasto"))
	character:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())
	return true
end

function GravityCombat.cratera(player: Player, character: Model): boolean
	local root = CombatCore.rootOf(character)
	if not root then
		return false
	end
	local look = lookOf(root)
	local origin = root.Position + look * 8
	CombatCore.beginAttack(character, "Cratera")
	DestructionService.blast(origin, 14, 42)

	local spec = CombatDamage.attackSpec("Cratera")
	spec.radius = 14
	local hits = CombatCore.activate(character, spec, {
		lineOfSight = false,
		maxVertical = 10,
		allowPlayers = true,
	})
	for _, target in hits do
		local humanoid = CombatCore.humanoidOf(target)
		local targetRoot = CombatCore.rootOf(target)
		if humanoid and targetRoot then
			CombatCore.applyStun(target, humanoid, 0.85)
			if CombatCore.isDummy(target) then
				targetRoot.Anchored = false
			end
			targetRoot.AssemblyLinearVelocity = Vector3.new(0, -40, 0)
		end
	end
	return #hits > 0
end

function GravityCombat.orbe(player: Player, character: Model): boolean
	local root = CombatCore.rootOf(character)
	if not root then
		return false
	end
	local look = lookOf(root)
	CombatCore.beginAttack(character, "Orbe")

	local ball = Instance.new("Part")
	ball.Name = "OrbeNulo"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(1.6, 1.6, 1.6)
	ball.Color = Color3.fromRGB(28, 10, 40)
	ball.Material = Enum.Material.Neon
	ball.Anchored = true
	ball.CanCollide = false
	ball.CFrame = CFrame.new(root.Position + look * 3 + Vector3.new(0, 1.2, 0))
	ball.Parent = workspace
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(150, 70, 255)
	light.Range = 12
	light.Brightness = 2
	light.Parent = ball

	local travelled = 0
	local hit = false
	while ball.Parent and travelled < 42 and not hit do
		local step = 3.2
		local nextPos = ball.Position + look * step
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, ball }
		params.RespectCanCollide = true
		local ray = workspace:Raycast(ball.Position, look * step, params)
		if ray then
			nextPos = ray.Position
			hit = true
			if ray.Instance:IsA("BasePart") then
				DestructionService.fracture(ray.Instance, look * 36)
			end
		end
		ball.CFrame = CFrame.new(nextPos)
		travelled += step

		local spec = CombatDamage.attackSpec("Orbe")
		spec.radius = 4.2
		local targets = CombatCore.queryRadius(character, ball.Position, 4.2, {
			lineOfSight = true,
			maxTargets = 3,
			allowPlayers = true,
		})
		if #targets > 0 then
			hit = true
			for _, target in targets do
				CombatCore.applyHit(character, target, spec)
				local targetRoot = CombatCore.rootOf(target)
				if targetRoot then
					pullModel(target, ball.Position, 0.18)
				end
			end
		end
		RunService.Heartbeat:Wait()
	end

	DestructionService.blast(ball.Position, 8, 28)
	DestructionService.pull(ball.Position, 12, 40)
	ball:Destroy()
	return true
end

function GravityCombat.colapso(player: Player, character: Model): boolean
	local root = CombatCore.rootOf(character)
	if not root then
		return false
	end
	local look = lookOf(root)
	CombatCore.beginAttack(character, "Colapso")

	local core = Instance.new("Part")
	core.Name = "NucleoColapso"
	core.Shape = Enum.PartType.Ball
	core.Size = Vector3.new(3.2, 3.2, 3.2)
	core.Color = Color3.fromRGB(18, 6, 28)
	core.Material = Enum.Material.Neon
	core.Anchored = true
	core.CanCollide = false
	core.CFrame = CFrame.new(root.Position + look * 10 + Vector3.new(0, 14, 0))
	core.Parent = workspace
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(140, 60, 230)
	light.Range = 28
	light.Brightness = 3
	light.Parent = core

	local duration = 3.4
	local started = os.clock()
	while core.Parent and os.clock() - started < duration do
		DestructionService.pull(core.Position, 38, 52)
		DestructionService.orbit(core.Position, 30, 22)
		local spec = CombatDamage.attackSpec("ColapsoTick")
		spec.radius = 16
		spec.skipClaim = true
		for _, target in CombatCore.queryRadius(character, core.Position, 16, { allowPlayers = true, maxVertical = 18 }) do
			local targetRoot = CombatCore.rootOf(target)
			if targetRoot then
				if CombatCore.isDummy(target) then
					targetRoot.Anchored = false
				end
				local delta = core.Position - targetRoot.Position
				if delta.Magnitude > 1 then
					targetRoot.AssemblyLinearVelocity = delta.Unit * 32
				end
			end
			if math.floor((os.clock() - started) * 2) ~= math.floor((os.clock() - started - 0.05) * 2) then
				CombatCore.applyHit(character, target, spec)
			end
		end
		RunService.Heartbeat:Wait()
	end

	local ground = core.Position - Vector3.new(0, 12, 0)
	DestructionService.blast(ground, 16, 50)
	DestructionService.fling(core.Position, 24, Vector3.new(0, -1, 0), 40)
	local spec = CombatDamage.attackSpec("Colapso")
	spec.radius = 16
	CombatCore.activate(character, spec, { allowPlayers = true, maxVertical = 20, lineOfSight = false })
	core:Destroy()
	return true
end

return GravityCombat
