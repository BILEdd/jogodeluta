--!strict
-- Destruicao por blocos: pecas se soltam, ganham fisica e viram destrocos manipulaveis.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatCore = require(Shared.Combat.CombatCore)
local CombatDamage = require(Shared.Combat.CombatDamage)
local EffectsConfig = require(Shared.Config.EffectsConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local DestructionService = {}

DestructionService.MaxDebris = 96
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

function DestructionService.mark(part: BasePart)
	part:SetAttribute("Destructible", true)
	CollectionService:AddTag(part, DestructionService.Tag)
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
	chunk.AssemblyLinearVelocity = impulse
	chunk.AssemblyAngularVelocity = Vector3.new(math.random() * 8 - 4, math.random() * 8 - 4, math.random() * 8 - 4)
	CollectionService:AddTag(chunk, DestructionService.DebrisTag)
	chunk:SetAttribute("GravityDebris", true)
	table.insert(live, chunk)
	Debris:AddItem(chunk, 18)
	prune()

	chunk.Touched:Connect(function(hit)
		local model = CombatCore.modelFromPart(hit)
		if not model or chunk:GetAttribute("DebrisHit") then
			return
		end
		if chunk.AssemblyLinearVelocity.Magnitude < 28 then
			return
		end
		chunk:SetAttribute("DebrisHit", true)
		CombatCore.applyHit(chunk, model, {
			damage = CombatDamage.get("Destroco").damage or 6,
			stun = 0.25,
			knockback = 10,
			kind = "Destroco",
			skipClaim = true,
		})
		task.delay(0.4, function()
			if chunk.Parent then
				chunk:SetAttribute("DebrisHit", nil)
			end
		end)
	end)
	return chunk
end

function DestructionService.fracture(part: BasePart, impulse: Vector3?)
	if not part.Parent or part:GetAttribute("Broken") then
		return
	end
	if not (part:GetAttribute("Destructible") or CollectionService:HasTag(part, DestructionService.Tag)) then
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

	local splits = if size.Magnitude > 8 then 4 else 3
	for i = 1, splits do
		local pieceSize = Vector3.new(
			math.max(0.7, size.X / splits + math.random() * 0.5),
			math.max(0.5, size.Y / (1.6 + math.random())),
			math.max(0.6, size.Z / splits + math.random() * 0.45)
		)
		local offset = Vector3.new((i - 2) * 0.7, 0.3 + math.random() * 0.4, (i % 2) * 0.6)
		makeDebris(colorPart, pieceSize, cf * CFrame.new(offset) * CFrame.Angles(math.random() * 0.4, math.random() * 0.5, math.random() * 0.3), force + Vector3.new(math.random() * 10 - 5, 12, math.random() * 10 - 5))
	end
	for _ = 1, 3 do
		makeDebris(colorPart, Vector3.new(0.5 + math.random() * 0.4, 0.35, 0.45 + math.random() * 0.4), cf * CFrame.new(math.random() - 0.5, 0.2, math.random() - 0.5), force * 0.6 + Vector3.new(math.random() * 8 - 4, 8, math.random() * 8 - 4))
	end
end

function DestructionService.blast(origin: Vector3, radius: number, force: number)
	for _, inst in CollectionService:GetTagged(DestructionService.Tag) do
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") then
			local delta = inst.Position - origin
			if delta.Magnitude <= radius then
				local dir = if delta.Magnitude > 0.1 then delta.Unit else Vector3.yAxis
				DestructionService.fracture(inst, dir * force + Vector3.yAxis * (force * 0.35))
			end
		end
	end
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

	for _ = 1, 10 do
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
		if inst:IsA("BasePart") and inst.Parent and not inst:GetAttribute("Broken") then
			if (inst.Position - origin).Magnitude <= radius * 0.85 then
				local delta = origin - inst.Position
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
