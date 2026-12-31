--!strict
-- Destruicao por blocos: pecas se soltam, ganham fisica e viram destrocos manipulaveis.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EffectsConfig = require(Shared.Config.EffectsConfig)
local DestructionConfig = require(Shared.Config.DestructionConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local DestructionService = {}

DestructionService.MaxDebris = DestructionConfig.MaxDebris
DestructionService.Tag = "Destructible"
DestructionService.DebrisTag = "GravityDebris"

local live: { BasePart } = {}
local folder: Folder? = nil

local function debrisFolder(): Folder
	if folder and folder.Parent then
		return folder
	end
	local created = Instance.new("Folder")
	created.Name = "Destrocos"
	created.Parent = workspace
	folder = created
	return created
end

local function prune()
	for i = #live, 1, -1 do
		if not live[i].Parent then
			table.remove(live, i)
		end
	end
	while #live > DestructionService.MaxDebris do
		local oldest = table.remove(live, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end
end

function DestructionService.mark(part: BasePart, health: number?)
	part:SetAttribute("Destructible", true)
	if part:GetAttribute("BlockHealth") == nil then
		local fallback = if part:IsA("MeshPart") then DestructionConfig.MeshHealth else DestructionConfig.BlockHealth
		part:SetAttribute("BlockHealth", health or fallback)
	end
	CollectionService:AddTag(part, DestructionService.Tag)
end

local function skipMark(part: BasePart): boolean
	if part.Transparency >= 0.95 or part:GetAttribute("Broken") then
		return true
	end
	if part:GetAttribute("KitWall") then
		return false
	end
	return part.Size.Magnitude < DestructionConfig.MinMarkSize
end

function DestructionService.markModel(model: Instance, health: number?)
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") and not skipMark(inst) then
			DestructionService.mark(inst, health)
		end
	end
	if model:IsA("BasePart") and not skipMark(model) then
		DestructionService.mark(model, health)
	end
end

local function makeDebris(source: BasePart, size: Vector3, cf: CFrame, impulse: Vector3): BasePart
	local chunk = Instance.new("Part")
	chunk.Name = "Destroco"
	chunk.Size = size
	chunk.CFrame = cf
	chunk.Color = source.Color
	chunk.Material = source.Material
	chunk.Anchored = false
	chunk.CanCollide = true
	chunk.CanQuery = true
	chunk.CustomPhysicalProperties = PhysicalProperties.new(1.4, 0.4, 0.2, 1, 1)
	chunk.Parent = debrisFolder()
	local puff = Instance.new("ParticleEmitter")
	puff.Texture = EffectsConfig.texture("Smoke")
	puff.Color = ColorSequence.new(Color3.fromRGB(150, 138, 118))
	puff.Size = NumberSequence.new(0.5, 0.1)
	puff.Transparency = NumberSequence.new(0.4, 1)
	puff.Lifetime = NumberRange.new(0.3, 0.5)
	puff.Speed = NumberRange.new(2, 5)
	puff.Rate = 0
	puff.LightEmission = 0
	puff.Parent = chunk
	puff:Emit(6)
	chunk.CanTouch = false
	chunk.AssemblyLinearVelocity = impulse
	chunk.AssemblyAngularVelocity = Vector3.new(math.random() * 8 - 4, math.random() * 8 - 4, math.random() * 8 - 4)
	CollectionService:AddTag(chunk, DestructionService.DebrisTag)
	chunk:SetAttribute("GravityDebris", true)
	table.insert(live, chunk)
	Debris:AddItem(chunk, 18)
	prune()
	return chunk
end

local function debrisSize(size: Vector3, scale: number): Vector3
	return Vector3.new(
		math.clamp(size.X * scale, 0.22, 1.5),
		math.clamp(size.Y * scale, 0.18, 1.3),
		math.clamp(size.Z * scale, 0.22, 1.5)
	)
end

local function alreadyBlocked(parent: Instance, worldPos: Vector3, cell: number): boolean
	for _, child in parent:GetChildren() do
		if child:IsA("BasePart") and child.Name == "Bloco" and (child.Position - worldPos).Magnitude < cell * 0.45 then
			return true
		end
	end
	return false
end

local function chunkWall(part: BasePart, origin: Vector3, radius: number)
	if not part.Parent or part:GetAttribute("Broken") then
		return
	end
	local parent = part.Parent
	local cf = part.CFrame
	local size = part.Size
	local cell = DestructionConfig.WallCell
	local thick = DestructionConfig.WallThick
	local patch = math.max(radius, DestructionConfig.WallPatch)
	local localOrigin = cf:PointToObjectSpace(origin)
	local xFace = math.abs(math.abs(localOrigin.X) - size.X * 0.5) <= math.abs(math.abs(localOrigin.Z) - size.Z * 0.5)
	local axis = if xFace then "X" else "Z"
	local sign = if axis == "X" then (if localOrigin.X >= 0 then 1 else -1) else (if localOrigin.Z >= 0 then 1 else -1)
	local uSize = size.Y
	local vSize = if axis == "X" then size.Z else size.X
	local extent = if axis == "X" then size.X else size.Z
	local uCount = math.max(1, math.ceil(uSize / cell))
	local vCount = math.max(1, math.ceil(vSize / cell))
	local uStep = uSize / uCount
	local vStep = vSize / vCount
	local pending: { { cf: CFrame, size: Vector3, dist: number } } = {}
	for iu = 0, uCount - 1 do
		for iv = 0, vCount - 1 do
			local u = -uSize / 2 + (iu + 0.5) * uStep
			local v = -vSize / 2 + (iv + 0.5) * vStep
			local localPos = if axis == "X"
				then Vector3.new(sign * (extent / 2 + thick / 2), u, v)
				else Vector3.new(v, u, sign * (extent / 2 + thick / 2))
			local worldCf = cf * CFrame.new(localPos)
			local worldPos = worldCf.Position
			local flat = Vector3.new(worldPos.X - origin.X, 0, worldPos.Z - origin.Z)
			if flat.Magnitude <= patch and math.abs(worldPos.Y - origin.Y) <= DestructionConfig.HitHeight + cell then
				if not alreadyBlocked(parent, worldPos, cell) then
					table.insert(pending, {
						cf = worldCf,
						size = if axis == "X"
							then Vector3.new(thick, uStep * 0.92, vStep * 0.92)
							else Vector3.new(vStep * 0.92, uStep * 0.92, thick),
						dist = (worldPos - origin).Magnitude,
					})
				end
			end
		end
	end
	table.sort(pending, function(a, b)
		return a.dist < b.dist
	end)
	for index, item in pending do
		if index > DestructionConfig.WallBlocks then
			break
		end
		local block = Instance.new("Part")
		block.Name = "Bloco"
		block.Size = item.size
		block.CFrame = item.cf
		block.Color = part.Color
		block.Material = part.Material
		block.Anchored = true
		block.TopSurface = Enum.SurfaceType.Smooth
		block.BottomSurface = Enum.SurfaceType.Smooth
		block.Parent = parent
		DestructionService.mark(block)
	end
end

function DestructionService.hurt(part: BasePart, damage: number, impulse: Vector3?)
	if not part.Parent or part:GetAttribute("Broken") then
		return
	end
	if not (part:GetAttribute("Destructible") or CollectionService:HasTag(part, DestructionService.Tag)) then
		return
	end
	local dealt = math.max(0, damage)
	if dealt <= 0 then
		return
	end
	local health = tonumber(part:GetAttribute("BlockHealth"))
	if health == nil then
		health = if part:IsA("MeshPart") then DestructionConfig.MeshHealth else DestructionConfig.BlockHealth
	end
	health -= dealt
	part:SetAttribute("BlockHealth", health)
	if health > 0 then
		part.Color = part.Color:Lerp(Color3.fromRGB(42, 34, 30), DestructionConfig.CrackDarken)
		return
	end
	if part:GetAttribute("KitWall") then
		return
	end
	DestructionService.fracture(part, impulse)
end

local function closestOnPart(part: BasePart, origin: Vector3): Vector3
	local localPos = part.CFrame:PointToObjectSpace(origin)
	local half = part.Size * 0.5
	local closestLocal = Vector3.new(
		math.clamp(localPos.X, -half.X, half.X),
		math.clamp(localPos.Y, -half.Y, half.Y),
		math.clamp(localPos.Z, -half.Z, half.Z)
	)
	return part.CFrame:PointToWorldSpace(closestLocal)
end

local function inHitRange(part: BasePart, origin: Vector3, radius: number): (boolean, Vector3)
	local closest = closestOnPart(part, origin)
	local delta = closest - origin
	local flat = Vector3.new(delta.X, 0, delta.Z)
	local hit = flat.Magnitude <= radius and math.abs(delta.Y) <= DestructionConfig.HitHeight
	return hit, delta
end

function DestructionService.hurtRadius(origin: Vector3, radius: number, damage: number, impulse: Vector3?)
	for _, inst in CollectionService:GetTagged(DestructionService.Tag) do
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") and inst:GetAttribute("KitWall") then
			local hit = inHitRange(inst, origin, radius)
			if hit then
				chunkWall(inst, origin, radius)
				inst.Color = inst.Color:Lerp(Color3.fromRGB(42, 34, 30), DestructionConfig.CrackDarken)
			end
		end
	end
	local candidates: { { part: BasePart, delta: Vector3 } } = {}
	for _, inst in CollectionService:GetTagged(DestructionService.Tag) do
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") and not inst:GetAttribute("KitWall") then
			local hit, delta = inHitRange(inst, origin, radius)
			if hit then
				table.insert(candidates, { part = inst, delta = delta })
			end
		end
	end
	table.sort(candidates, function(a, b)
		return a.delta.Magnitude < b.delta.Magnitude
	end)
	local cap = if radius > DestructionConfig.HitRadius + 0.5 then DestructionConfig.AreaBreaks else DestructionConfig.MaxBreaksPerHit
	for index, item in candidates do
		local name = item.part.Name
		local fragile = item.part.Size.Magnitude < 3.4
			or string.find(name, "Glass", 1, true) ~= nil
			or string.find(name, "Window", 1, true) ~= nil
			or string.find(name, "Rat", 1, true) ~= nil
		if index > cap and not fragile then
			continue
		end
		local dir = if item.delta.Magnitude > 0.1 then item.delta.Unit else Vector3.yAxis
		local push = impulse or (dir * 28 + Vector3.yAxis * 10)
		DestructionService.hurt(item.part, damage, push)
	end
end

function DestructionService.fracture(part: BasePart, impulse: Vector3?)
	if not part.Parent or part:GetAttribute("Broken") then
		return
	end
	if not (part:GetAttribute("Destructible") or CollectionService:HasTag(part, DestructionService.Tag)) then
		return
	end
	if part:GetAttribute("KitWall") then
		chunkWall(part, part.Position, DestructionConfig.WallPatch)
		part.Color = part.Color:Lerp(Color3.fromRGB(42, 34, 30), DestructionConfig.CrackDarken)
		return
	end
	part:SetAttribute("Broken", true)
	local force = impulse or Vector3.new(0, 18, 0)
	local size = part.Size
	local cf = part.CFrame
	local colorPart = part
	part.CanCollide = false
	part.Transparency = 1
	part.Anchored = true
	for _, child in part:GetChildren() do
		if child:IsA("BasePart") then
			child:Destroy()
		end
	end

	Remotes.get("Event"):FireAllClients("Fracture", nil, {
		position = cf.Position,
		color = colorPart.Color,
	})

	local splits = if size.Magnitude < 2.4 then 1 else DestructionConfig.DebrisCount
	for i = 1, splits do
		local pieceSize = debrisSize(size, if splits == 1 then 0.7 else 0.45)
		local offset = Vector3.new((i - 1.5) * 0.35, 0.2, (i % 2) * 0.25)
		makeDebris(colorPart, pieceSize, cf * CFrame.new(offset) * CFrame.Angles(math.random() * 0.4, math.random() * 0.5, math.random() * 0.3), force + Vector3.new(math.random() * 6 - 3, 10, math.random() * 6 - 3))
	end
end

function DestructionService.blast(origin: Vector3, radius: number, force: number)
	for _, inst in CollectionService:GetTagged(DestructionService.Tag) do
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") then
			local closest = closestOnPart(inst, origin)
			local delta = closest - origin
			if delta.Magnitude <= radius then
				local dir = if delta.Magnitude > 0.1 then delta.Unit else Vector3.yAxis
				if inst:GetAttribute("KitWall") then
					chunkWall(inst, origin, math.min(radius, DestructionConfig.WallPatch + 2))
					inst.Color = inst.Color:Lerp(Color3.fromRGB(42, 34, 30), DestructionConfig.CrackDarken)
				else
					DestructionService.fracture(inst, dir * force + Vector3.yAxis * (force * 0.35))
				end
			end
		end
	end
	DestructionService.hurtRadius(origin, radius, 1, Vector3.yAxis * 12)
	DestructionService.crater(origin, math.max(4, radius * 0.45))
end

function DestructionService.crater(origin: Vector3, radius: number)
	local mark = Instance.new("Part")
	mark.Name = "Cratera"
	mark.Shape = Enum.PartType.Cylinder
	mark.Size = Vector3.new(0.28, radius * 2.2, radius * 2.2)
	mark.CFrame = CFrame.new(origin.X, origin.Y - 0.32, origin.Z) * CFrame.Angles(0, 0, math.rad(90))
	for i = 1, 8 do
		local crack = Instance.new("Part")
		crack.Name = "Rachadura"
		crack.Size = Vector3.new(0.16 + (i % 3) * 0.04, 0.08, radius * (0.55 + (i % 3) * 0.12))
		crack.CFrame = CFrame.new(origin.X, origin.Y - 0.28, origin.Z) * CFrame.Angles(0, i / 8 * math.pi * 2 + 0.2, 0) * CFrame.new(0, 0, radius * 0.38)
		crack.Anchored = true
		crack.CanCollide = false
		crack.CanQuery = false
		crack.Material = Enum.Material.Slate
		crack.Color = Color3.fromRGB(22, 20, 18)
		crack.Parent = debrisFolder()
		Debris:AddItem(crack, 22)
	end
	mark.Anchored = true
	mark.CanCollide = false
	mark.CanQuery = false
	mark.Material = Enum.Material.Slate
	mark.Color = Color3.fromRGB(28, 24, 22)
	mark.Parent = debrisFolder()
	Debris:AddItem(mark, 22)
	Remotes.get("Event"):FireAllClients("Crater", nil, { position = origin, radius = radius })

	for _ = 1, 4 do
		local rubble = Instance.new("Part")
		rubble.Size = Vector3.new(math.random() * 1.4 + 0.5, 0.35 + math.random() * 0.4, math.random() * 1.4 + 0.5)
		rubble.CFrame = CFrame.new(origin + Vector3.new(math.random() * radius - radius / 2, 0.4, math.random() * radius - radius / 2))
		rubble.Color = Color3.fromRGB(70, 66, 62)
		rubble.Material = Enum.Material.Concrete
		rubble.Anchored = false
		rubble.Parent = debrisFolder()
		local puff = Instance.new("ParticleEmitter")
		puff.Texture = EffectsConfig.texture("Dirt")
		puff.Color = ColorSequence.new(Color3.fromRGB(150, 138, 118))
		puff.Size = NumberSequence.new(0.4, 0.08)
		puff.Transparency = NumberSequence.new(0.45, 1)
		puff.Lifetime = NumberRange.new(0.25, 0.45)
		puff.Speed = NumberRange.new(1, 3)
		puff.Rate = 0
		puff.LightEmission = 0
		puff.Parent = rubble
		puff:Emit(4)
		CollectionService:AddTag(rubble, DestructionService.DebrisTag)
		table.insert(live, rubble)
		Debris:AddItem(rubble, 14)
	end
	prune()
end

function DestructionService.forEachDebris(radiusOrigin: Vector3, radius: number, fn: (BasePart) -> ())
	for _, inst in CollectionService:GetTagged(DestructionService.DebrisTag) do
		if inst:IsA("BasePart") and inst.Parent and (inst.Position - radiusOrigin).Magnitude <= radius then
			fn(inst)
		end
	end
end

function DestructionService.pull(origin: Vector3, radius: number, speed: number)
	DestructionService.forEachDebris(origin, radius, function(part)
		part.Anchored = false
		local delta = origin - part.Position
		if delta.Magnitude > 0.2 then
			part.AssemblyLinearVelocity = delta.Unit * speed
		end
	end)
	local ripped = 0
	for _, inst in CollectionService:GetTagged(DestructionService.Tag) do
		if ripped >= 12 then
			break
		end
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") and not inst:GetAttribute("KitWall") then
			local closest = closestOnPart(inst, origin)
			if (closest - origin).Magnitude <= radius * 0.85 then
				local delta = origin - closest
				local dir = if delta.Magnitude > 0.1 then delta.Unit else Vector3.yAxis
				DestructionService.fracture(inst, dir * speed * 0.45)
				ripped += 1
			end
		end
	end
end

function DestructionService.orbit(origin: Vector3, radius: number, spin: number)
	DestructionService.forEachDebris(origin, radius, function(part)
		part.Anchored = false
		local offset = part.Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local tangent = if flat.Magnitude > 0.2 then Vector3.new(-flat.Z, 0, flat.X).Unit else Vector3.xAxis
		local toward = if offset.Magnitude > 0.2 then -offset.Unit else Vector3.zero
		part.AssemblyLinearVelocity = tangent * spin + toward * 10 + Vector3.yAxis * 2
	end)
end

function DestructionService.fling(origin: Vector3, radius: number, direction: Vector3, speed: number)
	DestructionService.forEachDebris(origin, radius, function(part)
		part.Anchored = false
		part.AssemblyLinearVelocity = direction.Unit * speed + Vector3.yAxis * 12
	end)
end

return DestructionService
