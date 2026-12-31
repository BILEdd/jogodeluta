--!strict
-- Destruição por blocos: recorta a peça numa grade, abre um buraco de verdade
-- e solta cubos da mesma cor. Peças que não são blocos (props) quebram inteiras.
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config.DestructionConfig)
local Remotes = require(Shared.Remotes.PulsoRemotes)

local DestructionService = {}
DestructionService.MaxDebris = Config.MaxDebris
DestructionService.Tag = "Destructible"
DestructionService.DebrisTag = "GravityDebris"

type Record = { original: BasePart, parent: Instance, pieces: { [BasePart]: boolean }, last: number }
type Box = { lo: Vector3, hi: Vector3 }

local records: { [BasePart]: Record } = {} -- por peça original ou pedaço
local live: { BasePart } = {}
local folder: Folder? = nil
local rng = Random.new()

-- cubos não empurram nem prendem os personagens
pcall(function()
	PhysicsService:RegisterCollisionGroup("Destrocos")
	PhysicsService:RegisterCollisionGroup("Personagens")
	PhysicsService:CollisionGroupSetCollidable("Destrocos", "Personagens", false)
end)

local function watchCharacter(character: Model)
	local function group(inst: Instance)
		if inst:IsA("BasePart") then
			inst.CollisionGroup = "Personagens"
		end
	end
	for _, inst in character:GetDescendants() do
		group(inst)
	end
	character.DescendantAdded:Connect(group)
end
local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end
end
Players.PlayerAdded:Connect(watchPlayer)
for _, player in Players:GetPlayers() do
	watchPlayer(player)
end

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

function DestructionService.mark(part: BasePart, _health: number?)
	part:SetAttribute("Destructible", true)
	CollectionService:AddTag(part, DestructionService.Tag)
end

function DestructionService.markModel(model: Instance, _health: number?)
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") and inst.Transparency < 0.95 then
			DestructionService.mark(inst)
		end
	end
	if model:IsA("BasePart") then
		DestructionService.mark(model)
	end
end

local function breakable(part: BasePart): boolean
	return part.Parent ~= nil and part:GetAttribute("Destructible") == true
end

local function sliceable(part: BasePart): boolean
	return part:IsA("Part") and part.Shape == Enum.PartType.Block
end

-- cubo solto
local function cube(color: Color3, material: Enum.Material, cf: CFrame, size: number, velocity: Vector3)
	local c = Instance.new("Part")
	c.Name = "Destroco"
	c.Size = Vector3.one * size
	c.CFrame = cf
	c.Color = color
	c.Material = material
	c.TopSurface, c.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	c.CollisionGroup = "Destrocos"
	c.CanQuery = false
	c.CanTouch = false
	c.CustomPhysicalProperties = PhysicalProperties.new(1.2, 0.6, 0.15, 1, 1)
	c.AssemblyLinearVelocity = velocity
	c.AssemblyAngularVelocity = rng:NextUnitVector() * rng:NextNumber(3, 9)
	c:SetAttribute("GravityDebris", true)
	CollectionService:AddTag(c, DestructionService.DebrisTag)
	c.Parent = debrisFolder()
	table.insert(live, c)

	task.delay(Config.DebrisLifetime + rng:NextNumber(0, 2), function()
		if c.Parent then
			TweenService:Create(c, TweenInfo.new(0.6), { Size = Vector3.one * 0.2, Transparency = 1 }):Play()
			task.wait(0.6)
			c:Destroy()
		end
	end)

	for i = #live, 1, -1 do
		if not live[i].Parent then
			table.remove(live, i)
		end
	end
	while #live > Config.MaxDebris do
		local oldest = table.remove(live, 1)
		if oldest then
			oldest:Destroy()
		end
	end
end

local function recordFor(part: BasePart): Record
	local record = records[part]
	if not record then
		record = { original = part, parent = part.Parent :: Instance, pieces = {}, last = 0 }
		records[part] = record
	end
	return record
end

-- tira a peça do mapa sem destruir a original (ela volta depois)
local function remove(part: BasePart, record: Record)
	if part == record.original then
		part.Parent = nil
	else
		record.pieces[part] = nil
		records[part] = nil
		part:Destroy()
	end
end

local function throw(at: Vector3, origin: Vector3, force: number): Vector3
	local out = at - origin
	out = if out.Magnitude > 0.1 then out.Unit else Vector3.yAxis
	return out * force * rng:NextNumber(0.4, 1) + Vector3.yAxis * rng:NextNumber(10, 26) + rng:NextUnitVector() * 6
end

local function breakWhole(part: BasePart, origin: Vector3, force: number)
	local record = recordFor(part)
	record.last = os.clock()
	local size, color, material, cf = part.Size, part.Color, part.Material, part.CFrame
	remove(part, record)
	local edge = math.clamp(math.min(size.X, size.Y, size.Z), 0.6, Config.Cell * 0.9)
	for _ = 1, math.clamp(math.floor(size.X * size.Y * size.Z / 8), 1, 6) do
		local offset = Vector3.new(rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.5, 0.5))
		local at = cf:PointToWorldSpace(offset * size)
		cube(color, material, CFrame.new(at), edge, throw(at, origin, force))
	end
end

--[[ Divide a caixa (coordenadas locais da peça) e devolve o que sobra.
     Retorna true quando a caixa ficou intacta, para não fragmentar à toa. ]]
local function split(box: Box, center: Vector3, radius: number, kept: { Box }, removed: { Box }): boolean
	local size = box.hi - box.lo
	if (center:Max(box.lo):Min(box.hi) - center).Magnitude > radius then
		return true
	end
	local cell = Config.Cell * 1.05
	if size.X <= cell and size.Y <= cell and size.Z <= cell then
		if ((box.lo + box.hi) / 2 - center).Magnitude <= radius then
			table.insert(removed, box)
			return false
		end
		return true
	end
	local axis = if size.X >= size.Y and size.X >= size.Z then Vector3.xAxis
		elseif size.Y >= size.Z then Vector3.yAxis else Vector3.zAxis
	local length = size:Dot(axis)
	local count = math.ceil(length / Config.Cell - 0.05)
	local step = length / count * math.floor(count / 2)
	local a: Box = { lo = box.lo, hi = box.hi - axis * (length - step) }
	local b: Box = { lo = box.lo + axis * step, hi = box.hi }
	local keptA: { Box }, keptB: { Box } = {}, {}
	local wholeA = split(a, center, radius, keptA, removed)
	local wholeB = split(b, center, radius, keptB, removed)
	if wholeA and wholeB then
		return true
	end
	for _, pair in { { a, wholeA, keptA }, { b, wholeB, keptB } } do
		if pair[2] then
			table.insert(kept, pair[1] :: Box)
		else
			for _, piece in pair[3] :: { Box } do
				table.insert(kept, piece)
			end
		end
	end
	return false
end

-- abre o buraco numa peça de bloco; devolve os volumes retirados
local function carve(part: BasePart, origin: Vector3, radius: number, removedOut: { any })
	local half = part.Size / 2
	local center = part.CFrame:PointToObjectSpace(origin)
	local kept: { Box }, removed: { Box } = {}, {}
	if split({ lo = -half, hi = half }, center, radius, kept, removed) or #removed == 0 then
		return
	end
	local record = recordFor(part)
	record.last = os.clock()
	local ground = part:GetAttribute("Ground") == true
	for _, box in kept do
		local size = box.hi - box.lo
		if math.min(size.X, size.Y, size.Z) < 0.04 then
			continue
		end
		local piece = (part :: Part):Clone()
		piece.Size = size
		piece.CFrame = part.CFrame * CFrame.new((box.lo + box.hi) / 2)
		-- borda da cratera levemente mais escura
		if ground and size.X <= Config.Cell * 1.1 and size.Z <= Config.Cell * 1.1
			and (piece.Position - origin).Magnitude < radius + Config.Cell then
			piece.Color = part.Color:Lerp(Color3.new(0, 0, 0), 0.1)
		end
		record.pieces[piece] = true
		records[piece] = record
		piece.Parent = record.parent
	end
	for _, box in removed do
		local size = box.hi - box.lo
		if math.min(size.X, size.Y, size.Z) >= 0.2 then
			table.insert(removedOut, {
				at = part.CFrame:PointToWorldSpace((box.lo + box.hi) / 2),
				rotation = part.CFrame.Rotation, color = part.Color, material = part.Material,
			})
		end
	end
	remove(part, record)
end

-- todo dano ao mapa passa por aqui
local function damage(origin: Vector3, radius: number, groundRadius: number, force: number)
	local arena = workspace:FindFirstChild("PulsoAstralArena")
	if not arena then
		return
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena }
	local removed: { any } = {}
	local broke = false
	for _, part in workspace:GetPartBoundsInRadius(origin, math.max(radius, groundRadius), params) do
		if not breakable(part) then
			continue
		end
		local reach = if part:GetAttribute("Ground") then groundRadius else radius
		if reach <= 0 then
			continue
		end
		if sliceable(part) then
			carve(part, origin, reach, removed)
		else
			local localPos = part.CFrame:PointToObjectSpace(origin)
			local closest = localPos:Max(-part.Size / 2):Min(part.Size / 2)
			if (closest - localPos).Magnitude <= reach * 0.7 then
				breakWhole(part, origin, force)
				broke = true
			end
		end
	end

	local amount = math.min(#removed, Config.DebrisPerBlast)
	for i = 1, amount do
		local item = removed[math.floor((i - 1) * #removed / amount) + 1]
		cube(item.color, item.material, item.rotation + item.at + Vector3.yAxis * 0.6,
			Config.Cell * rng:NextNumber(0.55, 0.9), throw(item.at, origin, force))
	end
	if amount > 0 or broke then
		local first = removed[1]
		Remotes.get("Event"):FireAllClients("Fracture", nil, { position = origin, color = first and first.color })
	end
end

-- golpes comuns: quebram paredes e objetos, nunca o chão
function DestructionService.hurtRadius(origin: Vector3, radius: number, amount: number, impulse: Vector3?)
	if amount > 0 then
		damage(origin, radius * 0.85, 0, if impulse then math.min(impulse.Magnitude, 45) else 24)
	end
end

function DestructionService.hurt(part: BasePart, amount: number, impulse: Vector3?)
	if amount > 0 and breakable(part) then
		DestructionService.hurtRadius(part.Position, Config.HitRadius, amount, impulse)
	end
end

function DestructionService.fracture(part: BasePart, impulse: Vector3?)
	if breakable(part) and not sliceable(part) then
		breakWhole(part, part.Position - (impulse or Vector3.yAxis).Unit, 30)
	end
end

-- golpes de área: abrem paredes e fazem cratera no chão
function DestructionService.blast(origin: Vector3, radius: number, force: number)
	local craterRadius = math.max(4, radius * 0.5)
	damage(origin, radius * 0.75, craterRadius, force)
	Remotes.get("Event"):FireAllClients("Crater", nil, { position = origin, radius = craterRadius })
end

function DestructionService.crater(origin: Vector3, radius: number)
	damage(origin, 0, radius, 28)
	Remotes.get("Event"):FireAllClients("Crater", nil, { position = origin, radius = radius })
end

function DestructionService.forEachDebris(origin: Vector3, radius: number, fn: (BasePart) -> ())
	for _, inst in CollectionService:GetTagged(DestructionService.DebrisTag) do
		if inst:IsA("BasePart") and inst.Parent and (inst.Position - origin).Magnitude <= radius then
			fn(inst)
		end
	end
end

function DestructionService.pull(origin: Vector3, radius: number, speed: number)
	damage(origin, math.min(radius * 0.3, 6), 0, 12)
	DestructionService.forEachDebris(origin, radius, function(part)
		local delta = origin - part.Position
		if delta.Magnitude > 0.2 then
			part.AssemblyLinearVelocity = delta.Unit * speed
		end
	end)
end

function DestructionService.orbit(origin: Vector3, radius: number, spin: number)
	DestructionService.forEachDebris(origin, radius, function(part)
		local offset = part.Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local tangent = if flat.Magnitude > 0.2 then Vector3.new(-flat.Z, 0, flat.X).Unit else Vector3.xAxis
		local toward = if offset.Magnitude > 0.2 then -offset.Unit else Vector3.zero
		part.AssemblyLinearVelocity = tangent * spin + toward * 10 + Vector3.yAxis * 2
	end)
end

function DestructionService.fling(origin: Vector3, radius: number, direction: Vector3, speed: number)
	DestructionService.forEachDebris(origin, radius, function(part)
		part.AssemblyLinearVelocity = direction.Unit * speed + Vector3.yAxis * 12
	end)
end

local function occupied(part: BasePart): boolean
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local p = part.CFrame:PointToObjectSpace(root.Position)
			if (p - p:Max(-part.Size / 2):Min(part.Size / 2)).Magnitude < 3 then
				return true
			end
		end
	end
	return false
end

-- reconstrói o que ficou um tempo sem apanhar (sem prender ninguém dentro)
local function restore()
	local done: { [Record]: boolean } = {}
	for _, record in records do
		if done[record] or os.clock() - record.last < Config.RestoreTime then
			continue
		end
		done[record] = true
		if record.original.Parent or not record.parent:IsDescendantOf(workspace) or occupied(record.original) then
			continue
		end
		for piece in record.pieces do
			records[piece] = nil
			piece:Destroy()
		end
		records[record.original] = nil
		record.original.Parent = record.parent
	end
end

if Config.RestoreTime > 0 then
	task.spawn(function()
		while true do
			task.wait(5)
			restore()
		end
	end)
end

return DestructionService
