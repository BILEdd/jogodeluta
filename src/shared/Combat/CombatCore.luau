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
local CombatDamage = require(Shared.Combat.CombatDamage)
local CombatFighter = require(Shared.Combat.CombatFighter)
local DestructionConfig = require(Shared.Config.DestructionConfig)

local CombatCore = {}
CombatCore._seq = 0
CombatCore._stunSerial = {}
CombatCore._claims = {} :: { [Model]: { id: number, hits: { [string]: boolean } } }
CombatCore._dummyReturn = {} :: { [Model]: number }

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
	return CombatFighter.isDummy(model) or CollectionService:HasTag(model, "PulsoDummy")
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

local function combatants(): { Instance }
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	for _, dummy in CollectionService:GetTagged("PulsoDummy") do
		table.insert(list, dummy)
	end
	return list
end

local function lookFlat(root: BasePart): Vector3
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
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
	if opts.rejectAnchored and targetRoot.Anchored and not CombatCore.isDummy(target) then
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
		local exclude: { Instance } = combatants()
		table.insert(exclude, attacker)
		table.insert(exclude, target)
		for _, item in opts.excludeInstances or {} do
			table.insert(exclude, item)
		end
		params.FilterDescendantsInstances = exclude
		params.RespectCanCollide = true
		local origin = opts.losOrigin or attackerRoot.Position
		local goal = targetRoot.Position
		local hit = workspace:Raycast(origin, goal - origin, params)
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
local function overlapParams(attacker: Model, opts: { [string]: any }): OverlapParams
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { attacker }
	for _, item in opts.excludeInstances or {} do
		table.insert(exclude, item)
	end
	params.FilterDescendantsInstances = exclude
	return params
end

local function collectTargets(attacker: Model, parts: { BasePart }, origin: Vector3, opts: { [string]: any }): { Model }
	local seen: { [Model]: boolean } = {}
	local found: { Model } = {}
	for _, part in parts do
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

function CombatCore.queryBox(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local parts = workspace:GetPartBoundsInBox(boxCFrame, boxSize, overlapParams(attacker, opts))
	return collectTargets(attacker, parts, boxCFrame.Position, opts)
end

function CombatCore.queryRadius(attacker: Model, origin: Vector3, radius: number, opts: { [string]: any }?): { Model }
	opts = opts or {}
	local parts = workspace:GetPartBoundsInRadius(origin, radius, overlapParams(attacker, opts))
	return collectTargets(attacker, parts, origin, opts)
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
	local look = lookFlat(root)
	local center = root.Position + look * (range * 0.5) + Vector3.new(0, yOffset or 0, 0)
	return CFrame.lookAt(center, center + look), Vector3.new(width, height, range)
end

-- Hitbox no membro que anima o golpe, ainda limitada pelo alcance do root.
function CombatCore.limbBox(attacker: Model, limbName: string?, range: number, width: number, height: number, yOffset: number?): (CFrame, Vector3)
	local root = CombatCore.rootOf(attacker)
	if not root then
		return CFrame.new(), Vector3.new(width, height, range)
	end
	local look = lookFlat(root)
	local limb = if limbName then attacker:FindFirstChild(limbName) else nil
	local origin = if limb and limb:IsA("BasePart") then limb.Position else root.Position
	local depth = math.max(3.2, range * 0.72)
	local center = origin + look * (depth * 0.45) + Vector3.new(0, yOffset or 0, 0)
	return CFrame.lookAt(center, center + look), Vector3.new(width, height, depth)
end

function CombatCore.fillSpec(spec: { [string]: any }): { [string]: any }
	local kind = spec.kind or spec.action
	if type(kind) ~= "string" then
		return spec
	end
	local info = CombatDamage.get(kind)
	if spec.damage == nil and info.damage then spec.damage = info.damage end
	if spec.stun == nil and info.stun then spec.stun = info.stun end
	if spec.knockback == nil and info.knockback then spec.knockback = info.knockback end
	if spec.lift == nil and info.lift then spec.lift = info.lift end
	if spec.range == nil and info.range then spec.range = info.range end
	if spec.width == nil and info.width then spec.width = info.width end
	if spec.height == nil and info.height then spec.height = info.height end
	if spec.cone == nil and info.cone then spec.cone = info.cone end
	if spec.limb == nil and info.limb then spec.limb = info.limb end
	if spec.y == nil and info.y then spec.y = info.y end
	if spec.breakBlock == nil then spec.breakBlock = info.breaksBlock == true end
	if spec.blockFactor == nil then spec.blockFactor = CombatDamage.BlockFactor end
	return spec
end

local destructionModule: any = nil

local function destructionService(): any
	if destructionModule then
		return destructionModule
	end
	if not RunService:IsServer() then
		return nil
	end
	local server = game:GetService("ServerScriptService"):FindFirstChild("Server")
	local services = server and server:FindFirstChild("Services")
	local module = services and services:FindFirstChild("DestructionService")
	if module and module:IsA("ModuleScript") then
		destructionModule = require(module)
	end
	return destructionModule
end

-- Qualquer golpe com dano fere pecas Destructible perto do impacto.
function CombatCore.strikeWorld(attacker: any, spec: { [string]: any }, origin: Vector3, radius: number?)
	if not RunService:IsServer() then
		return
	end
	if spec.skipWorld == true or spec.kind == "Destroco" then
		return
	end
	local damage = math.max(0, tonumber(spec.damage) or 0)
	if damage <= 0 then
		return
	end
	local attackerModel: Model? = if typeof(attacker) == "Instance" and attacker:IsA("Model") then attacker else nil
	if attackerModel then
		local stamp = now()
		local last = attackerModel:GetAttribute("CombatWorldAt")
		local lastKind = attackerModel:GetAttribute("CombatWorldKind")
		if typeof(last) == "number" and lastKind == (spec.kind or spec.action) and stamp - last < 0.08 then
			return
		end
		attackerModel:SetAttribute("CombatWorldAt", stamp)
		attackerModel:SetAttribute("CombatWorldKind", spec.kind or spec.action or "Attack")
	end
	local service = destructionService()
	if not service then
		return
	end
	local reach = DestructionConfig.HitRadius
	if typeof(spec.radius) == "number" then
		reach = spec.radius
	elseif typeof(radius) == "number" then
		reach = radius
	end
	local direction = Vector3.new(0, 0, -1)
	if attackerModel then
		local root = CombatCore.rootOf(attackerModel)
		if root then
			local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
			if look.Magnitude > 0.05 then
				direction = look.Unit
			end
		end
	end
	service.hurtRadius(origin, reach, damage, direction * math.max(18, tonumber(spec.knockback) or 18) + Vector3.yAxis * 8)
end

-- Ativa uma hitbox e aplica os acertos de um golpe. Retorna os alvos acertados.
function CombatCore.activate(attacker: Model, spec: { [string]: any }, opts: { [string]: any }?): { Model }
	local root = CombatCore.rootOf(attacker)
	if not root then
		return {}
	end
	opts = opts or {}
	spec = CombatCore.fillSpec(table.clone(spec))
	local targets: { Model } = {}
	local box: CFrame
	if spec.radius then
		targets = CombatCore.queryRadius(attacker, root.Position, spec.radius, opts)
	else
		local range = spec.range or 5
		local size: Vector3
		if spec.limb then
			box, size = CombatCore.limbBox(attacker, spec.limb, range, spec.width or 4.5, spec.height or 5.4, spec.y or 0)
		else
			box, size = CombatCore.frontBox(attacker, range, spec.width or 4.5, spec.height or 5.4, spec.y or 0)
		end
		opts.losOrigin = box.Position
		opts.maxDistance = opts.maxDistance or (range + 2.5)
		opts.maxVertical = opts.maxVertical or 6
		opts.direction = opts.direction or lookFlat(root)
		opts.minDot = opts.minDot or spec.cone or 0
		opts.lineOfSight = if opts.lineOfSight == nil then true else opts.lineOfSight
		targets = CombatCore.queryBox(attacker, box, size, opts)
	end
	local hits: { Model } = {}
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			table.insert(hits, target)
		end
	end
	local impact = if spec.radius then root.Position else box.Position
	CombatCore.strikeWorld(attacker, spec, impact, spec.radius or DestructionConfig.HitRadius)
	return hits
end

-- ============ Acerto unico por golpe ============
function CombatCore.beginAttack(attacker: Model, kind: string)
	CombatCore._seq += 1
	attacker:SetAttribute("CombatHitId", CombatCore._seq)
	attacker:SetAttribute("CombatHitKind", kind)
	CombatCore._claims[attacker] = { id = CombatCore._seq, hits = {} }
end

local function claimBag(attacker: Model): { id: number, hits: { [string]: boolean } }
	local id = attacker:GetAttribute("CombatHitId")
	if type(id) ~= "number" then
		CombatCore.beginAttack(attacker, tostring(attacker:GetAttribute("CombatHitKind") or "Attack"))
		id = attacker:GetAttribute("CombatHitId")
	end
	local bag = CombatCore._claims[attacker]
	if not bag or bag.id ~= id then
		bag = { id = id :: number, hits = {} }
		CombatCore._claims[attacker] = bag
	end
	return bag
end

function CombatCore.claimStep(attacker: Model, target: Model, kind: string, step: number?): boolean
	local bag = claimBag(attacker)
	local key = kind .. ":" .. target:GetFullName() .. (if step then ":" .. tostring(step) else "")
	if bag.hits[key] then
		return false
	end
	bag.hits[key] = true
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
	end
	if target:GetAttribute("CombatSavedJumpPower") == nil then
		target:SetAttribute("CombatSavedJumpPower", humanoid.JumpPower)
	end
	if target:GetAttribute("CombatSavedJumpHeight") == nil then
		target:SetAttribute("CombatSavedJumpHeight", humanoid.JumpHeight)
	end
	humanoid.WalkSpeed = 0
	-- Humanoids podem usar JumpPower ou JumpHeight. Zerar ambos impede
	-- que um modo de salto alternativo ignore o stun.
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0

	local serial = (CombatCore._stunSerial[target] or 0) + 1
	CombatCore._stunSerial[target] = serial
	local function restore()
		if CombatCore._stunSerial[target] ~= serial or not target.Parent or not humanoid.Parent then
			return
		end
		-- o timer pode disparar um pouco antes do relógio do servidor: espera o resto em vez de desistir
		local stunUntil = target:GetAttribute("StunUntil")
		local remaining = (if type(stunUntil) == "number" then stunUntil else 0) - now()
		if remaining > 0 then
			task.delay(remaining + 0.03, restore)
			return
		end
		local speed = target:GetAttribute("CombatSavedWalkSpeed")
		local jumpPower = target:GetAttribute("CombatSavedJumpPower")
		local jumpHeight = target:GetAttribute("CombatSavedJumpHeight")
		if type(speed) == "number" then
			humanoid.WalkSpeed = speed
		end
		if type(jumpPower) == "number" then
			humanoid.JumpPower = jumpPower
		end
		if type(jumpHeight) == "number" then
			humanoid.JumpHeight = jumpHeight
		end
		target:SetAttribute("CombatSavedWalkSpeed", nil)
		target:SetAttribute("CombatSavedJumpPower", nil)
		target:SetAttribute("CombatSavedJumpHeight", nil)
	end
	task.delay(math.max(untilTime - now(), 0), restore)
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

local function returnDummyHome(target: Model)
	if not CombatCore.isDummy(target) or not target.Parent then
		return
	end
	if target:GetAttribute("AgarraoAtivo") or target:GetAttribute("EnderAtivo") or target:GetAttribute("ExtensorAtivo") then
		return
	end
	if target:FindFirstChild("AgarraoProtecao") or target:FindFirstChild("EnderProtecao") or target:FindFirstChild("ContraProtecao") then
		return
	end
	CombatFighter.restoreDummy(target)
end

function CombatCore.reactDummy(target: Model, knock: Vector3, stun: number?)
	if not CombatCore.isDummy(target) then
		return
	end
	local root = CombatCore.rootOf(target)
	if not root then
		return
	end
	if not CombatFighter.homeOf(target) then
		CombatFighter.rememberHome(target)
	end
	root.Anchored = false
	if knock.Magnitude > 0 then
		root.AssemblyLinearVelocity = knock
	end
	local serial = (CombatCore._dummyReturn[target] or 0) + 1
	CombatCore._dummyReturn[target] = serial
	local waitTime = math.max(stun or 0.35, 0.45) + 0.35
	task.delay(waitTime, function()
		if CombatCore._dummyReturn[target] ~= serial then
			return
		end
		returnDummyHome(target)
	end)
end

-- ============ Aplicar dano ============
function CombatCore.applyHit(attacker: any, target: Model, spec: { [string]: any }): (boolean, boolean, boolean)
	spec = CombatCore.fillSpec(spec)
	local debrisAttack = typeof(attacker) == "Instance" and attacker:IsA("BasePart")
	local attackerModel: Model? = if typeof(attacker) == "Instance" and attacker:IsA("Model") then attacker else nil
	local attackerRoot = if attackerModel then CombatCore.rootOf(attackerModel) elseif debrisAttack then attacker else nil
	local targetRoot = CombatCore.rootOf(target)
	local humanoid = CombatCore.humanoidOf(target)
	local attackingHumanoid = if attackerModel then CombatCore.humanoidOf(attackerModel) else nil
	if not attackerRoot or not targetRoot or not humanoid or humanoid.Health <= 0
		or (attackingHumanoid and attackingHumanoid.Health <= 0) then
		return false, false, false
	end
	if not spec.ignoreForceField and target:FindFirstChildOfClass("ForceField") then
		return false, false, false
	end
	-- controle de acerto unico por golpe/alvo
	if attackerModel and spec.kind and not spec.skipClaim then
		if spec.step and not CombatCore.claimStep(attackerModel, target, spec.kind, spec.step) then
			return false, false, false
		elseif not spec.step and not CombatCore.claimHit(attackerModel, target, spec.kind) then
			return false, false, false
		end
	end

	local direction = spec.direction or attackerRoot.CFrame.LookVector
	direction = direction * Vector3.new(1, 0, 1)
	direction = if direction.Magnitude > 0.01 then direction.Unit else Vector3.new(0, 0, -1)

	local blocked = attackerModel ~= nil and CombatCore.isBlockedByGuard(attackerModel, target, spec.blockDot)
		and spec.breakBlock ~= true and spec.ignoreBlock ~= true
	local baseDamage = math.max(0, tonumber(spec.damage) or 0)
	local damage = baseDamage * (if blocked then (spec.blockFactor or CombatDamage.BlockFactor) else 1)

	-- O Counter só responde a um acerto que realmente causaria dano.
	-- A validação acontece antes de alterar a vida, então o golpe original é anulado.
	if damage > 0 and attackerModel and spec.checkCounter ~= false
		and CombatCore.tryCounter(attackerModel, target) then
		return false, false, false
	end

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
		if CombatCore.isDummy(target) then
			humanoid.Health = math.max(1, humanoid.Health - damage)
		elseif spec.nonlethal then
			humanoid.Health = math.max(1, humanoid.Health - damage)
		else
			humanoid:TakeDamage(damage)
		end
		target:SetAttribute("CombatLastHitAt", now())
		target:SetAttribute("CombatLastDamage", damage)
		if not blocked then
			target:SetAttribute("Blocking", false)
			target:SetAttribute("CombatBlocking", false)
			if spec.stun and spec.stun > 0 then
				CombatCore.applyStun(target, humanoid, spec.stun)
			end
			if spec.applyKnockback ~= false and knock.Magnitude > 0 then
				if CombatCore.isDummy(target) then
					CombatCore.reactDummy(target, knock, spec.stun)
				elseif not targetRoot.Anchored then
					targetRoot.AssemblyLinearVelocity += knock
				end
			elseif CombatCore.isDummy(target) then
				CombatCore.reactDummy(target, Vector3.zero, spec.stun)
			end
			if attackerModel then
				attackerModel:SetAttribute("UltimoAcertoEm", now())
			end
		end
	end

	if spec.broadcast ~= false then
		Remotes.get("Event"):FireAllClients("Hit", target, {
			attacker = attackerModel,
			kind = spec.kind or spec.action or "Attack",
			damage = math.floor(damage + 0.5),
			blocked = blocked,
			knock = knock,
		})
	end

	if attackerModel and damage > 0 then
		CombatCore.strikeWorld(attackerModel, spec, targetRoot.Position, DestructionConfig.HitRadius)
	end

	return true, knockout, blocked
end

function CombatCore.resolveArea(attacker: Model, boxCFrame: CFrame, boxSize: Vector3, spec: { [string]: any }, opts: { [string]: any }?): number
	spec = CombatCore.fillSpec(spec)
	opts = opts or {}
	if opts.lineOfSight == nil then
		opts.lineOfSight = true
	end
	opts.losOrigin = opts.losOrigin or boxCFrame.Position
	local targets = CombatCore.queryBox(attacker, boxCFrame, boxSize, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			hits += 1
		end
	end
	CombatCore.strikeWorld(attacker, spec, boxCFrame.Position, DestructionConfig.HitRadius)
	return hits
end

function CombatCore.resolveRadius(attacker: Model, origin: Vector3, radius: number, spec: { [string]: any }, opts: { [string]: any }?): number
	spec = CombatCore.fillSpec(spec)
	local targets = CombatCore.queryRadius(attacker, origin, radius, opts)
	local hits = 0
	for _, target in targets do
		local applied = CombatCore.applyHit(attacker, target, spec)
		if applied then
			hits += 1
		end
	end
	CombatCore.strikeWorld(attacker, spec, origin, radius)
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
	local dummy = CombatCore.isDummy(target)
	if dummy and not CombatFighter.homeOf(target) then
		CombatFighter.rememberHome(target)
	end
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
	CombatCore.applyStun(target, humanoid, total)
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
		if dummy then
			CombatFighter.restoreDummy(target)
		elseif trainingAttacker then
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
		elseif opts.knockout then
			humanoid.Health = 0
		end
	end)
	return total
end

return CombatCore
