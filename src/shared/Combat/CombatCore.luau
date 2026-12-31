--!strict
-- NUCLEO UNICO DE COMBATE. Todo ataque, Player e Dummy passam por aqui:
-- hitbox, validacao de alvo, controle de acerto, dano, stun, knockback e lancamento.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes.PulsoRemotes)

local CombatCore = {}
CombatCore._seq = 0
CombatCore._stunSerial = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

function CombatCore.rootOf(model: Model): BasePart?
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function CombatCore.humanoidOf(model: Model): Humanoid?
	return model:FindFirstChildOfClass("Humanoid")
end

function CombatCore.isDummy(model: Model): boolean
	return CollectionService:HasTag(model, "PulsoDummy")
end

function CombatCore.modelFromPart(part: BasePart): Model?
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") and CombatCore.rootOf(model) then
			return model
		end
		local parent = model.Parent
		model = if parent then parent:FindFirstAncestorOfClass("Model") else nil
	end
	return nil
end

-- ============ Alvo ============
function CombatCore.validTarget(attacker: Model, target: Model, opts: { [string]: any }): boolean
	if target == attacker or not target.Parent then
		return false
	end
	local humanoid = CombatCore.humanoidOf(target)
	local targetRoot = CombatCore.rootOf(target)
	local attackerRoot = CombatCore.rootOf(attacker)
	if not humanoid or humanoid.Health <= 0 or not targetRoot or not attackerRoot then
		return false
	end
	if not opts.ignoreForceField and target:FindFirstChildOfClass("ForceField") then
		return false
	end
	if opts.rejectAnchored and targetRoot.Anchored then
		return false
	end

	local attackingPlayer = Players:GetPlayerFromCharacter(attacker)
	local targetPlayer = Players:GetPlayerFromCharacter(target)
	if opts.respectTeams ~= false and attackingPlayer and targetPlayer
		and attackingPlayer.Team ~= nil and attackingPlayer.Team == targetPlayer.Team then
		return false
	end
	if opts.playersOnly and not targetPlayer then
		return false
	end
	if targetPlayer and opts.allowPlayers == false then
		return false
	end
	if opts.excludeDummies and CombatCore.isDummy(target) then
		return false
	end

	local delta = targetRoot.Position - attackerRoot.Position
	if opts.maxVertical and math.abs(delta.Y) > opts.maxVertical then
		return false
	end
	if opts.maxDistance and delta.Magnitude > opts.maxDistance then
		return false
	end
	if opts.direction and opts.minDot then
		local flat = delta * Vector3.new(1, 0, 1)
		local dir = opts.direction * Vector3.new(1, 0, 1)
		if flat.Magnitude > 0.05 and dir.Magnitude > 0.05 and dir.Unit:Dot(flat.Unit) < opts.minDot then
			return false
		end
	end

	if opts.lineOfSight then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local exclude: { Instance } = { attacker, target }
		for _, item in opts.excludeInstances or {} do
			table.insert(exclude, item)
		end
		params.FilterDescendantsInstances = exclude
		params.RespectCanCollide = true
		local hit = workspace:Raycast(attackerRoot.Position, targetRoot.Position - attackerRoot.Position, params)
		if hit then
			return false
		end
	end

	if opts.predicate and not opts.predicate(target, humanoid, targetRoot) then
		return false
	end
	return true
end

-- ============ Hitboxes centralizadas ============
function CombatCore.queryBox(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { attacker }
	for _, item in opts.excludeInstances or {} do
		table.insert(exclude, item)
	end
	params.FilterDescendantsInstances = exclude

	local seen: { [Model]: boolean } = {}
	local found: { Model } = {}
	for _, part in workspace:GetPartBoundsInBox(boxCFrame, boxSize, params) do
		local target = CombatCore.modelFromPart(part)
		if target and not seen[target] then
			seen[target] = true
			if CombatCore.validTarget(attacker, target, opts) then
				table.insert(found, target)
			end
		end
	end
	local origin = boxCFrame.Position
	table.sort(found, function(a, b)
		local ar, br = CombatCore.rootOf(a), CombatCore.rootOf(b)
		return ar ~= nil and br ~= nil and (ar.Position - origin).Magnitude < (br.Position - origin).Magnitude
	end)
	local maxTargets = opts.maxTargets
	if type(maxTargets) == "number" and #found > maxTargets then
		for i = #found, maxTargets + 1, -1 do
			table.remove(found, i)
		end
	end
	return found
end

function CombatCore.queryRadius(attacker: Model, origin: Vector3, radius: number, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { attacker }
	for _, item in opts.excludeInstances or {} do
		table.insert(exclude, item)
	end
	params.FilterDescendantsInstances = exclude

	local seen: { [Model]: boolean } = {}
	local found: { Model } = {}
	for _, part in workspace:GetPartBoundsInRadius(origin, radius, params) do
		local target = CombatCore.modelFromPart(part)
		if target and not seen[target] then
			seen[target] = true
			if CombatCore.validTarget(attacker, target, opts) then
				table.insert(found, target)
			end
		end
	end
	table.sort(found, function(a, b)
		local ar, br = CombatCore.rootOf(a), CombatCore.rootOf(b)
		return ar ~= nil and br ~= nil and (ar.Position - origin).Magnitude < (br.Position - origin).Magnitude
	end)
	local maxTargets = opts.maxTargets
	if type(maxTargets) == "number" and #found > maxTargets then
		for i = #found, maxTargets + 1, -1 do
			table.remove(found, i)
		end
	end
	return found
end

function CombatCore.findBestTarget(attacker: Model, origin: Vector3, radius: number, direction: Vector3, minDot: number, opts: { [string]: any }?): Model?
	opts = opts or {}
	opts.direction = direction
	opts.minDot = minDot
	opts.maxDistance = radius
	local candidates = CombatCore.queryRadius(attacker, origin, radius, opts)
	return candidates[1]
end

-- Hitbox frontal: caixa na frente do atacante, acompanha o root
function CombatCore.frontBox(attacker: Model, range: number, width: number, height: number, yOffset: number?): (CFrame, Vector3)
	local root = CombatCore.rootOf(attacker)
	if not root then
		return CFrame.new(), Vector3.new(width, height, range)
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local center = root.Position + look * (range * 0.5 + 0.6) + Vector3.new(0, yOffset or 0, 0)
	return CFrame.lookAt(center, center + look), Vector3.new(width, height, range)
end

-- Ativa uma hitbox e aplica os acertos de um golpe. Retorna os alvos acertados.
function CombatCore.activate(attacker: Model, spec: { [string]: any }, opts: { [string]: any }?): { Model }
	local root = CombatCore.rootOf(attacker)
	if not root then
		return {}
	end
	opts = opts or {}
	local targets: { Model } = {}
	if spec.radius then
		targets = CombatCore.queryRadius(attacker, root.Position, spec.radius, opts)
	else
		local range = spec.range or 5
		local box, size = CombatCore.frontBox(attacker, range, spec.width or 4.5, spec.height or 4.5, spec.y or 0)
		targets = CombatCore.queryBox(attacker, box, size, opts)
	end
	local hits: { Model } = {}
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			table.insert(hits, target)
		end
	end
	return hits
end

-- ============ Acerto unico por golpe ============
local function claimKey(attacker: Model, kind: string): string
	local id = attacker:GetAttribute("CombatHitId")
	if type(id) ~= "number" then
		CombatCore._seq += 1
		id = CombatCore._seq
		attacker:SetAttribute("CombatHitId", id)
	end
	return tostring(id) .. ":" .. kind
end

function CombatCore.claimStep(attacker: Model, target: Model, kind: string, step: number?): boolean
	local key = claimKey(attacker, kind) .. (if step then ":" .. tostring(step) else "")
	local claimed = target:GetAttribute("CombatClaimed_" .. key)
	if claimed == true then
		return false
	end
	target:SetAttribute("CombatClaimed_" .. key, true)
	return true
end

function CombatCore.claimHit(attacker: Model, target: Model, kind: string): boolean
	return CombatCore.claimStep(attacker, target, kind, nil)
end

-- ============ Stun ============
function CombatCore.applyStun(target: Model, humanoid: Humanoid, duration: number)
	if duration <= 0 then
		return
	end
	local untilTime = now() + duration
	local previous = target:GetAttribute("StunUntil")
	untilTime = math.max(if type(previous) == "number" then previous else 0, untilTime)
	target:SetAttribute("StunUntil", untilTime)

	if target:GetAttribute("CombatSavedWalkSpeed") == nil then
		target:SetAttribute("CombatSavedWalkSpeed", humanoid.WalkSpeed)
		target:SetAttribute("CombatSavedJumpPower", humanoid.JumpPower)
	end
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	local serial = (CombatCore._stunSerial[target] or 0) + 1
	CombatCore._stunSerial[target] = serial
	task.delay(math.max(untilTime - now(), 0), function()
		if CombatCore._stunSerial[target] ~= serial or not target.Parent or not humanoid.Parent then
			return
		end
		if (target:GetAttribute("StunUntil") or 0) > now() then
			return
		end
		local speed = target:GetAttribute("CombatSavedWalkSpeed")
		local jump = target:GetAttribute("CombatSavedJumpPower")
		if type(speed) == "number" then
			humanoid.WalkSpeed = speed
		end
		if type(jump) == "number" then
			humanoid.JumpPower = jump
		end
		target:SetAttribute("CombatSavedWalkSpeed", nil)
		target:SetAttribute("CombatSavedJumpPower", nil)
	end)
end

-- ============ Bloqueio / Counter ============
function CombatCore.tryCounter(attacker: Model, target: Model): boolean
	if not Players:GetPlayerFromCharacter(target) then
		return false
	end
	local counter = ServerStorage:FindFirstChild("TentarContraAtaque")
	if not (counter and counter:IsA("BindableFunction")) then
		return false
	end
	local ok, intercepted = pcall(function()
		return counter:Invoke(attacker, target)
	end)
	if not ok then
		warn("[CombatCore] Counter falhou: " .. tostring(intercepted))
		return false
	end
	return intercepted == true
end

function CombatCore.isBlockedByGuard(attacker: Model, target: Model, blockDot: number?): boolean
	local attackerRoot = CombatCore.rootOf(attacker)
	local targetRoot = CombatCore.rootOf(target)
	if not attackerRoot or not targetRoot then
		return false
	end
	local blocking = target:GetAttribute("CombatBlocking") == true or target:GetAttribute("Blocking") == true
	if not blocking then
		return false
	end
	local towardAttacker = attackerRoot.Position - targetRoot.Position
	return towardAttacker.Magnitude < 0.01
		or targetRoot.CFrame.LookVector:Dot(towardAttacker.Unit) >= (blockDot or 0.2)
end

function CombatCore.reportBlocked(attacker: Model, target: Model, kind: string)
	Remotes.get("Event"):FireAllClients("Hit", target, {
		attacker = attacker,
		kind = kind,
		damage = 0,
		blocked = true,
		knock = Vector3.zero,
	})
end

-- ============ Aplicar dano ============
function CombatCore.applyHit(attacker: Model, target: Model, spec: { [string]: any }): (boolean, boolean, boolean)
	local attackerRoot = CombatCore.rootOf(attacker)
	local targetRoot = CombatCore.rootOf(target)
	local humanoid = CombatCore.humanoidOf(target)
	local attackingHumanoid = CombatCore.humanoidOf(attacker)
	if not attackerRoot or not targetRoot or not humanoid or humanoid.Health <= 0
		or (attackingHumanoid and attackingHumanoid.Health <= 0) then
		return false, false, false
	end
	if not spec.ignoreForceField and target:FindFirstChildOfClass("ForceField") then
		return false, false, false
	end
	if spec.checkCounter ~= false and CombatCore.tryCounter(attacker, target) then
		return false, false, false
	end

	-- controle de acerto unico por golpe/alvo
	if spec.kind and not spec.skipClaim then
		if spec.step and not CombatCore.claimStep(attacker, target, spec.kind, spec.step) then
			return false, false, false
		elseif not spec.step and not CombatCore.claimHit(attacker, target, spec.kind) then
			return false, false, false
		end
	end

	local direction = spec.direction or attackerRoot.CFrame.LookVector
	direction = direction * Vector3.new(1, 0, 1)
	direction = if direction.Magnitude > 0.01 then direction.Unit else Vector3.new(0, 0, -1)

	local blocked = CombatCore.isBlockedByGuard(attacker, target, spec.blockDot)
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
		if spec.nonlethal then
			humanoid.Health = math.max(1, humanoid.Health - damage)
		else
			humanoid:TakeDamage(damage)
		end
		target:SetAttribute("CombatLastHitAt", now())
		if not blocked then
			target:SetAttribute("Blocking", false)
			target:SetAttribute("CombatBlocking", false)
			if spec.stun and spec.stun > 0 then
				CombatCore.applyStun(target, humanoid, spec.stun)
			end
			if spec.applyKnockback ~= false and not targetRoot.Anchored and knock.Magnitude > 0 then
				targetRoot.AssemblyLinearVelocity += knock
			end
			attacker:SetAttribute("UltimoAcertoEm", now())
		end
	end

	if spec.broadcast ~= false then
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

function CombatCore.resolveArea(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, spec: { [string]: any }, opts: { [string]: any }?): number
	local targets = CombatCore.queryBox(attacker, boxCFrame, boxSize, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			hits += 1
		end
	end
	return hits
end

function CombatCore.resolveRadius(attacker: Model, origin: Vector3, radius: number, spec: { [string]: any }, opts: { [string]: any }?): number
	local targets = CombatCore.queryRadius(attacker, origin, radius, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			hits += 1
		end
	end
	return hits
end

-- ============ Lancamento ============
local function fireLaunchEvent(opts: { [string]: any }, eventName: string, ...)
	local eventRemote = opts.remote
	if not (eventRemote and eventRemote:IsA("RemoteEvent")) then
		eventRemote = Remotes.get("Event")
	end
	eventRemote:FireAllClients(eventName, ...)
end

function CombatCore.launch(target: Model, attacker: Model, direction: Vector3, opts: { [string]: any }): number
	local humanoid = CombatCore.humanoidOf(target)
	local root = CombatCore.rootOf(target)
	if not humanoid or not root or humanoid.Health <= 0 then
		return 0
	end
	local trainingAttacker = target:GetAttribute("TrainingAttacker") == true
	local trainingHome = if trainingAttacker then target:GetPivot() else nil
	local dummyHome = if CombatCore.isDummy(target) and not trainingAttacker then root.CFrame else nil
	root.Anchored = false

	direction = direction * Vector3.new(1, 0, 1)
	direction = if direction.Magnitude > 0.01 then direction.Unit else root.CFrame.LookVector
	local seq = (target:GetAttribute("ExtensorSeq") or 0) + 1
	target:SetAttribute("ExtensorSeq", seq)
	target:SetAttribute("Atordoado", true)
	target:SetAttribute("AtordoadoAte", now() + (opts.duration or 0.8) + (opts.hoverDuration or 0))
	if opts.suspended ~= nil then
		target:SetAttribute("ExtSuspenso", opts.suspended)
	end

	for _, name in { "ExtVel", "ExtAtt" } do
		local old = root:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local isNpc = Players:GetPlayerFromCharacter(target) == nil
	local savedSpeed = humanoid.WalkSpeed
	if isNpc then
		target:SetAttribute("VelOriginal", target:GetAttribute("VelOriginal") or savedSpeed)
		humanoid.WalkSpeed = 0
		if root:CanSetNetworkOwnership() then
			root:SetNetworkOwner(nil)
		end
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
	if Players:GetPlayerFromCharacter(target) then
		CombatCore.applyStun(target, humanoid, total)
	end
	velocity.VectorVelocity = Vector3.zero

	task.spawn(function()
		if opts.delay and opts.delay > 0 then
			task.wait(opts.delay)
		end
		if target:GetAttribute("ExtensorSeq") ~= seq or not velocity.Parent then
			return
		end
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
					if opts.wallEvent then
						fireLaunchEvent(opts, opts.wallEvent, wall.Position, wall.Normal)
					end
				end
			end
			velocity.VectorVelocity = currentVelocity
		end
		if target:GetAttribute("ExtensorSeq") ~= seq or not velocity.Parent then
			return
		end

		if opts.landEvent then
			fireLaunchEvent(opts, opts.landEvent, target)
		end
		local hoverStart = os.clock()
		while target:GetAttribute("ExtensorSeq") == seq and velocity.Parent and os.clock() - hoverStart < (opts.hoverDuration or 0) do
			local elapsed = os.clock() - hoverStart
			local fade = math.max(1 - elapsed / math.max(opts.hoverDuration or 0.01, 0.01), 0)
			velocity.VectorVelocity = direction * (opts.hoverForward or 0) * fade + Vector3.new(0, opts.hoverY or 0, 0)
			RunService.Heartbeat:Wait()
		end
		if target:GetAttribute("ExtensorSeq") ~= seq then
			return
		end
		velocity:Destroy()
		attachment:Destroy()
		target:SetAttribute("Atordoado", nil)
		target:SetAttribute("AtordoadoAte", nil)
		if opts.suspended ~= nil then
			target:SetAttribute("ExtSuspenso", nil)
		end
		if isNpc then
			humanoid.WalkSpeed = target:GetAttribute("VelOriginal") or savedSpeed
			target:SetAttribute("VelOriginal", nil)
		end
		if trainingAttacker and trainingHome then
			target:PivotTo(trainingHome)
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
		elseif dummyHome then
			root.Anchored = true
			root.CFrame = dummyHome
		elseif opts.knockout then
			humanoid.Health = 0
		end
	end)
	return total
end

function CombatCore.beginAttack(attacker: Model, kind: string)
	CombatCore._seq += 1
	attacker:SetAttribute("CombatHitId", CombatCore._seq)
	attacker:SetAttribute("CombatHitKind", kind)
end

return CombatCore
