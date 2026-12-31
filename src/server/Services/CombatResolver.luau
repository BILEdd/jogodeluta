--!strict
-- Núcleo único do combate. Todo ataque consulta alvos, valida impacto, aplica dano,
-- Counter, bloqueio, stun, reação e lançamento por este módulo.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes.PulsoRemotes)
local DummyService = require(script.Parent.DummyService)

local CombatResolver = {}
local stunSerial: { [Model]: number } = {}

local function rootOf(model: Model): BasePart?
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function humanoidOf(model: Model): Humanoid?
	return model:FindFirstChildOfClass("Humanoid")
end

local function modelFromPart(part: BasePart): Model?
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") and rootOf(model) then
			return model
		end
		local parent = model.Parent
		model = if parent then parent:FindFirstAncestorOfClass("Model") else nil
	end
	return nil
end

local function applyStun(target: Model, humanoid: Humanoid, duration: number)
	if duration <= 0 then return end
	local untilTime = workspace:GetServerTimeNow() + duration
	local previous = target:GetAttribute("StunUntil")
	untilTime = math.max(if type(previous) == "number" then previous else 0, untilTime)
	target:SetAttribute("StunUntil", untilTime)

	if target:GetAttribute("CombatSavedWalkSpeed") == nil then
		target:SetAttribute("CombatSavedWalkSpeed", humanoid.WalkSpeed)
		target:SetAttribute("CombatSavedJumpPower", humanoid.JumpPower)
	end
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	local serial = (stunSerial[target] or 0) + 1
	stunSerial[target] = serial
	task.delay(math.max(untilTime - workspace:GetServerTimeNow(), 0), function()
		if stunSerial[target] ~= serial or not target.Parent or not humanoid.Parent then return end
		if (target:GetAttribute("StunUntil") or 0) > workspace:GetServerTimeNow() then return end
		local speed = target:GetAttribute("CombatSavedWalkSpeed")
		local jump = target:GetAttribute("CombatSavedJumpPower")
		if type(speed) == "number" then humanoid.WalkSpeed = speed end
		if type(jump) == "number" then humanoid.JumpPower = jump end
		target:SetAttribute("CombatSavedWalkSpeed", nil)
		target:SetAttribute("CombatSavedJumpPower", nil)
	end)
end

local function actorPlayer(actor: Model): Player?
	return Players:GetPlayerFromCharacter(actor)
end

local function validTarget(attacker: Model, target: Model, opts: { [string]: any }): boolean
	if target == attacker or not target.Parent then return false end
	local humanoid = humanoidOf(target)
	local targetRoot = rootOf(target)
	local attackerRoot = rootOf(attacker)
	if not humanoid or humanoid.Health <= 0 or not targetRoot or not attackerRoot then return false end
	if not opts.ignoreForceField and target:FindFirstChildOfClass("ForceField") then return false end
	if opts.rejectAnchored and targetRoot.Anchored then return false end

	local attackingPlayer = actorPlayer(attacker)
	local targetPlayer = actorPlayer(target)
	if opts.respectTeams ~= false and attackingPlayer and targetPlayer
		and attackingPlayer.Team ~= nil and attackingPlayer.Team == targetPlayer.Team then
		return false
	end
	if opts.playersOnly and not targetPlayer then return false end
	if targetPlayer and opts.allowPlayers == false then return false end
	if opts.excludeDummies and CollectionService:HasTag(target, "PulsoDummy") then return false end

	local delta = targetRoot.Position - attackerRoot.Position
	if opts.maxVertical and math.abs(delta.Y) > opts.maxVertical then return false end
	if opts.maxDistance and delta.Magnitude > opts.maxDistance then return false end
	if opts.direction and opts.minDot then
		local flat = delta * Vector3.new(1, 0, 1)
		local dir = (opts.direction * Vector3.new(1, 0, 1))
		if flat.Magnitude > 0.05 and dir.Magnitude > 0.05 and dir.Unit:Dot(flat.Unit) < opts.minDot then
			return false
		end
	end

	if opts.lineOfSight then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local exclude: { Instance } = { attacker, target }
		for _, item in opts.excludeInstances or {} do table.insert(exclude, item) end
		params.FilterDescendantsInstances = exclude
		params.RespectCanCollide = true
		local hit = workspace:Raycast(attackerRoot.Position, targetRoot.Position - attackerRoot.Position, params)
		if hit then return false end
	end

	if opts.predicate and not opts.predicate(target, humanoid, targetRoot) then return false end
	return true
end

function CombatResolver.queryBox(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { attacker }
	for _, item in opts.excludeInstances or {} do table.insert(exclude, item) end
	params.FilterDescendantsInstances = exclude

	local seen: { [Model]: boolean } = {}
	local found: { Model } = {}
	for _, part in workspace:GetPartBoundsInBox(boxCFrame, boxSize, params) do
		local target = modelFromPart(part)
		if target and not seen[target] then
			seen[target] = true
			if validTarget(attacker, target, opts) then table.insert(found, target) end
		end
	end
	local origin = boxCFrame.Position
	table.sort(found, function(a, b)
		local ar, br = rootOf(a), rootOf(b)
		return ar ~= nil and br ~= nil and (ar.Position - origin).Magnitude < (br.Position - origin).Magnitude
	end)
	local maxTargets = opts.maxTargets
	if type(maxTargets) == "number" and #found > maxTargets then
		for i = #found, maxTargets + 1, -1 do table.remove(found, i) end
	end
	return found
end

function CombatResolver.queryRadius(attacker: Model, origin: Vector3, radius: number, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { attacker }
	for _, item in opts.excludeInstances or {} do table.insert(exclude, item) end
	params.FilterDescendantsInstances = exclude

	local seen: { [Model]: boolean } = {}
	local found: { Model } = {}
	for _, part in workspace:GetPartBoundsInRadius(origin, radius, params) do
		local target = modelFromPart(part)
		if target and not seen[target] then
			seen[target] = true
			if validTarget(attacker, target, opts) then table.insert(found, target) end
		end
	end
	table.sort(found, function(a, b)
		local ar, br = rootOf(a), rootOf(b)
		return ar ~= nil and br ~= nil and (ar.Position - origin).Magnitude < (br.Position - origin).Magnitude
	end)
	local maxTargets = opts.maxTargets
	if type(maxTargets) == "number" and #found > maxTargets then
		for i = #found, maxTargets + 1, -1 do table.remove(found, i) end
	end
	return found
end

function CombatResolver.findBestTarget(attacker: Model, origin: Vector3, radius: number, direction: Vector3, minDot: number, opts: { [string]: any }?): Model?
	opts = table.clone(opts or {})
	opts.direction = direction
	opts.minDot = minDot
	opts.maxDistance = radius
	local candidates = CombatResolver.queryRadius(attacker, origin, radius, opts)
	return candidates[1]
end

function CombatResolver.tryCounter(attacker: Model, target: Model): boolean
	if not actorPlayer(target) then return false end
	local counter = ServerStorage:FindFirstChild("TentarContraAtaque")
	if not (counter and counter:IsA("BindableFunction")) then return false end
	local ok, intercepted = pcall(function()
		return counter:Invoke(attacker, target)
	end)
	if not ok then
		warn("[CombatResolver] Counter falhou: " .. tostring(intercepted))
		return false
	end
	return intercepted == true
end

function CombatResolver.isBlockedByGuard(attacker: Model, target: Model, blockDot: number?): boolean
	local attackerRoot = rootOf(attacker)
	local targetRoot = rootOf(target)
	if not attackerRoot or not targetRoot then return false end
	local blocking = target:GetAttribute("CombatBlocking") == true or target:GetAttribute("Blocking") == true
	if not blocking then return false end
	local towardAttacker = attackerRoot.Position - targetRoot.Position
	return towardAttacker.Magnitude < 0.01
		or targetRoot.CFrame.LookVector:Dot(towardAttacker.Unit) >= (blockDot or 0.2)
end

function CombatResolver.reportBlocked(attacker: Model, target: Model, kind: string)
	Remotes.get("Event"):FireAllClients("Hit", target, {
		attacker = attacker,
		kind = kind,
		damage = 0,
		blocked = true,
		knock = Vector3.zero,
	})
end

function CombatResolver.applyHit(attacker: Model, target: Model, spec: { [string]: any }): (boolean, boolean, boolean)
	local attackerRoot = rootOf(attacker)
	local targetRoot = rootOf(target)
	local humanoid = humanoidOf(target)
	local attackingHumanoid = humanoidOf(attacker)
	if not attackerRoot or not targetRoot or not humanoid or humanoid.Health <= 0
		or (attackingHumanoid and attackingHumanoid.Health <= 0) then
		return false, false, false
	end
	if not spec.ignoreForceField and target:FindFirstChildOfClass("ForceField") then return false, false, false end
	if spec.checkCounter ~= false and CombatResolver.tryCounter(attacker, target) then return false, false, false end

	local direction = spec.direction or attackerRoot.CFrame.LookVector
	direction = (direction * Vector3.new(1, 0, 1))
	direction = if direction.Magnitude > 0.01 then direction.Unit else Vector3.new(0, 0, -1)

	local isTrainingDummy = CollectionService:HasTag(target, "PulsoDummy")
	local blocked = CombatResolver.isBlockedByGuard(attacker, target, spec.blockDot)
		and spec.breakBlock ~= true and spec.ignoreBlock ~= true
	local baseDamage = math.max(0, tonumber(spec.damage) or 0)
	local damage = baseDamage * (if blocked then (spec.blockFactor or 0.2) else 1)
	local knockout = humanoid.Health - damage <= 0

	local knock = Vector3.zero
	if not blocked and spec.applyKnockback ~= false then
		if typeof(spec.knockVector) == "Vector3" then
			knock = spec.knockVector
		else
			knock = direction * (tonumber(spec.knockback) or 0) + Vector3.new(0, tonumber(spec.lift) or 0, 0)
		end
	end

	if damage > 0 then
		if isTrainingDummy then
			local actor: any = actorPlayer(attacker) or attacker
			DummyService.hit(actor, damage, knock)
		elseif spec.nonlethal then
			humanoid.Health = math.max(1, humanoid.Health - damage)
		else
			humanoid:TakeDamage(damage)
		end
		target:SetAttribute("CombatLastHitAt", workspace:GetServerTimeNow())
		if not blocked then
			target:SetAttribute("Blocking", false)
			target:SetAttribute("CombatBlocking", false)
			if spec.stun and spec.stun > 0 then applyStun(target, humanoid, spec.stun) end
			if spec.applyKnockback ~= false and not targetRoot.Anchored and knock.Magnitude > 0 then
				targetRoot.AssemblyLinearVelocity += knock
			end
			attacker:SetAttribute("UltimoAcertoEm", workspace:GetServerTimeNow())
		end
	end

	if spec.broadcast ~= false or isTrainingDummy then
		Remotes.get("Event"):FireAllClients("Hit", target, {
			attacker = attacker,
			kind = spec.kind or spec.action or "Attack",
			damage = math.floor(damage + 0.5),
			blocked = blocked,
			knock = knock,
		})
	end

	return true, knockout, blocked
end

function CombatResolver.resolveArea(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, spec: { [string]: any }, opts: { [string]: any }?): number
	local targets = CombatResolver.queryBox(attacker, boxCFrame, boxSize, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatResolver.applyHit(attacker, target, spec)
		if applied then hits += 1 end
	end
	return hits
end

function CombatResolver.resolveRadius(attacker: Model, origin: Vector3, radius: number, spec: { [string]: any }, opts: { [string]: any }?): number
	local targets = CombatResolver.queryRadius(attacker, origin, radius, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatResolver.applyHit(attacker, target, spec)
		if applied then hits += 1 end
	end
	return hits
end

-- Lançador compartilhado: arco, gravidade, colisão com parede, suspensão e limpeza
-- são parâmetros, não cópias de física espalhadas pelos scripts de cada técnica.
local function fireLaunchEvent(opts: { [string]: any }, eventName: string, ...)
	local eventRemote = opts.remote
	if not (eventRemote and eventRemote:IsA("RemoteEvent")) then
		eventRemote = Remotes.get("Event")
	end
	eventRemote:FireAllClients(eventName, ...)
end

function CombatResolver.launch(target: Model, attacker: Model, direction: Vector3, opts: { [string]: any }): number
	local humanoid = humanoidOf(target)
	local root = rootOf(target)
	if not humanoid or not root or humanoid.Health <= 0 then return 0 end
	if CollectionService:HasTag(target, "PulsoDummy") then return 0 end
	local trainingAttacker = target:GetAttribute("TrainingAttacker") == true
	local trainingHome = if trainingAttacker then target:GetPivot() else nil
	root.Anchored = false

	direction = direction * Vector3.new(1, 0, 1)
	direction = if direction.Magnitude > 0.01 then direction.Unit else root.CFrame.LookVector
	local seq = (target:GetAttribute("ExtensorSeq") or 0) + 1
	target:SetAttribute("ExtensorSeq", seq)
	target:SetAttribute("Atordoado", true)
	target:SetAttribute("AtordoadoAte", workspace:GetServerTimeNow() + (opts.duration or 0.8) + (opts.hoverDuration or 0))
	if opts.suspended ~= nil then target:SetAttribute("ExtSuspenso", opts.suspended) end

	for _, name in { "ExtVel", "ExtAtt" } do
		local old = root:FindFirstChild(name)
		if old then old:Destroy() end
	end
	local isNpc = actorPlayer(target) == nil
	local savedSpeed = humanoid.WalkSpeed
	if isNpc then
		target:SetAttribute("VelOriginal", target:GetAttribute("VelOriginal") or savedSpeed)
		humanoid.WalkSpeed = 0
		if root:CanSetNetworkOwnership() then root:SetNetworkOwner(nil) end
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "ExtAtt"
	attachment.Parent = root
	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "ExtVel"
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.MaxForce = root.AssemblyMass * (opts.maxForce or 3000)
	velocity.Parent = root

	local total = (opts.delay or 0) + (opts.duration or 0.7) + (opts.hoverDuration or 0)
	if actorPlayer(target) then applyStun(target, humanoid, total) end
	velocity.VectorVelocity = Vector3.zero
	task.spawn(function()
		if opts.delay and opts.delay > 0 then task.wait(opts.delay) end
		if target:GetAttribute("ExtensorSeq") ~= seq or not velocity.Parent then return end
		local currentVelocity = direction * (opts.forwardSpeed or 0) + Vector3.yAxis * (opts.upSpeed or 0)
		velocity.VectorVelocity = currentVelocity
		local started = os.clock()
		local bounced = false
		while target:GetAttribute("ExtensorSeq") == seq and velocity.Parent and os.clock() - started < (opts.duration or 0.7) do
			local dt = RunService.Heartbeat:Wait()
			currentVelocity -= Vector3.yAxis * (opts.gravity or 80) * dt
			if opts.horizontalDrag then
				local drag = math.exp(-opts.horizontalDrag * dt)
				currentVelocity = Vector3.new(currentVelocity.X * drag, currentVelocity.Y, currentVelocity.Z * drag)
			end
			local flat = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
			if not bounced and opts.wallBounce and flat.Magnitude > 2 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { target, attacker }
				local wall = workspace:Raycast(root.Position, flat.Unit * 3.5, params)
				if wall and wall.Instance.CanCollide and math.abs(wall.Normal.Y) < 0.5 then
					bounced = true
					currentVelocity = wall.Normal * opts.wallBounce + Vector3.yAxis * (opts.wallUp or 14)
					if opts.wallEvent then fireLaunchEvent(opts, opts.wallEvent, wall.Position, wall.Normal) end
				end
			end
			velocity.VectorVelocity = currentVelocity
		end
		if target:GetAttribute("ExtensorSeq") ~= seq or not velocity.Parent then return end

		if opts.landEvent then fireLaunchEvent(opts, opts.landEvent, target) end
		local hoverStart = os.clock()
		while target:GetAttribute("ExtensorSeq") == seq and velocity.Parent and os.clock() - hoverStart < (opts.hoverDuration or 0) do
			local elapsed = os.clock() - hoverStart
			local fade = math.max(1 - elapsed / math.max(opts.hoverDuration or 0.01, 0.01), 0)
			velocity.VectorVelocity = direction * (opts.hoverForward or 0) * fade
				+ Vector3.new(0, opts.hoverY or 0, 0)
			RunService.Heartbeat:Wait()
		end
		if target:GetAttribute("ExtensorSeq") ~= seq then return end
		velocity:Destroy()
		attachment:Destroy()
		target:SetAttribute("Atordoado", nil)
		target:SetAttribute("AtordoadoAte", nil)
		if opts.suspended ~= nil then target:SetAttribute("ExtSuspenso", nil) end
		if isNpc then
			humanoid.WalkSpeed = target:GetAttribute("VelOriginal") or savedSpeed
			target:SetAttribute("VelOriginal", nil)
		end
		if trainingAttacker and trainingHome then
			target:PivotTo(trainingHome)
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
		elseif opts.knockout then
			humanoid.Health = 0
		end
	end)
	return total
end

return CombatResolver
