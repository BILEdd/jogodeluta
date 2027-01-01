--!strict
--[[ Kit de efeitos do Pulso Astral (somente cliente, só visual).
     Identidade: núcleo branco, ciano astral, violeta profundo e um toque dourado nos finalizadores.
     Camadas: ParticleEmitter, Beam, Trail e Attachment. Peças invisíveis só ancoram o efeito. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EffectsConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EffectsConfig"))

local Kit = {}

Kit.Branco = Color3.fromRGB(236, 248, 255)
Kit.Ciano = Color3.fromRGB(70, 215, 255)
Kit.Azul = Color3.fromRGB(60, 120, 255)
Kit.Violeta = Color3.fromRGB(150, 90, 255)
Kit.Profundo = Color3.fromRGB(58, 30, 120)
Kit.Ouro = Color3.fromRGB(255, 205, 110)

local rng = Random.new()
local MAX_DISTANCE = 180
local MAX_ACTIVE = 280
local POOL_LIMIT = 90

local folder: Folder? = nil
local pool: { Part } = {}
local active = 0

Kit.particles = 1
Kit.allowHighlight = true

local function qty(n: number): number
	return math.max(1, math.floor(n * (Kit.particles or 1) + 0.5))
end

local function home(): Folder
	if folder and folder.Parent then
		return folder
	end
	local existing = workspace:FindFirstChild("VFX_Astral")
	if existing and existing:IsA("Folder") then
		folder = existing
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "VFX_Astral"
	f.Parent = workspace
	folder = f
	return f
end

function Kit.folder(): Folder
	return home()
end

function Kit.near(position: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude <= MAX_DISTANCE
end

local function resetPart(part: Part)
	part.Anchored = true
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.AssemblyLinearVelocity = Vector3.zero
	part.AssemblyAngularVelocity = Vector3.zero
	for _, child in part:GetChildren() do
		if child:IsA("WeldConstraint") or child:IsA("Weld") or child:IsA("Motor6D") then
			child:Destroy()
		end
	end
end

local function take(cf: CFrame, size: Vector3, color: Color3, transparency: number): Part?
	if active >= MAX_ACTIVE then
		return nil
	end
	local p = table.remove(pool)
	if not p then
		p = Instance.new("Part")
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
	end
	local part = p :: Part
	resetPart(part)
	part.Shape = Enum.PartType.Block
	part.CFrame, part.Size, part.Color, part.Transparency = cf, size, color, transparency
	part.Parent = home()
	active += 1
	return part
end

local function give(p: Part, after: number)
	task.delay(after, function()
		active -= 1
		if p.Parent then
			p:ClearAllChildren()
		end
		resetPart(p)
		if #pool < POOL_LIMIT then
			p.Parent = nil
			table.insert(pool, p)
		else
			p:Destroy()
		end
	end)
end

local function tween(object: Instance, duration: number, goal: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?)
	TweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), goal):Play()
end

local function animate(duration: number, step: (number) -> ())
	local start = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		local a = math.min((os.clock() - start) / duration, 1)
		step(a)
		if a >= 1 then
			conn:Disconnect()
		end
	end)
end

local function unit(direction: Vector3?): Vector3
	return if direction and direction.Magnitude > 0.05 then direction.Unit else Vector3.new(0, 0, -1)
end

local function fade(a: number, width: number): NumberSequence
	local t = math.clamp(a, 0, 1)
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, math.min(1, t + width)),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function beam(parent: BasePart, p0: CFrame, p1: CFrame, curve0: number, curve1: number, width: number, color: Color3, texture: string?): Beam
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = parent, parent
	a0.WorldCFrame, a1.WorldCFrame = p0, p1
	local b = Instance.new("Beam")
	b.Attachment0, b.Attachment1 = a0, a1
	b.CurveSize0, b.CurveSize1 = curve0, curve1
	b.Width0, b.Width1 = width, width
	b.Color = ColorSequence.new(Kit.Branco, color)
	b.LightEmission, b.LightInfluence = 1, 0
	b.Segments = 18
	b.FaceCamera = true
	if texture then
		b.Texture = EffectsConfig.texture(texture)
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureSpeed = 0
	end
	b.Parent = parent
	return b
end

local function axis(right: Vector3, up: Vector3): CFrame
	return CFrame.fromMatrix(Vector3.zero, right.Unit, up.Unit)
end

local function emitter(parent: Instance, texture: string, color: Color3, size: number, life: number, speed: number, spread: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = EffectsConfig.texture(texture)
	e.Color = ColorSequence.new(Kit.Branco, color)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.55, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(life * 0.55, life)
	e.Speed = NumberRange.new(speed * 0.45, speed)
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Rotation = NumberRange.new(0, 360)
	e.LightEmission, e.LightInfluence = 1, 0
	e.Drag = 5
	e.Rate = 0
	e.ZOffset = 1.2
	e.Parent = parent
	return e
end

function Kit.ring(cf: CFrame, from: number, to: number, duration: number, color: Color3, width: number)
	if not Kit.near(cf.Position) then
		return
	end
	local holder = take(cf, Vector3.one * 0.1, color, 1)
	if not holder then
		return
	end
	local points: { Attachment } = {}
	local beams: { Beam } = {}
	for i = 1, 4 do
		local a = Instance.new("Attachment")
		a.Parent = holder
		points[i] = a
	end
	for i = 1, 4 do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = points[i], points[i % 4 + 1]
		b.Color = ColorSequence.new(Kit.Branco, color)
		b.Texture = EffectsConfig.texture("Flare")
		b.TextureMode = Enum.TextureMode.Stretch
		b.LightEmission, b.LightInfluence, b.Segments = 1, 0, 14
		b.FaceCamera = true
		b.Parent = holder
		beams[i] = b
	end
	animate(duration, function(a)
		local ease = 1 - (1 - a) ^ 4
		local radius = from + (to - from) * ease
		for i, point in points do
			local angle = (i - 1) * math.pi / 2
			local radial = Vector3.new(math.cos(angle), math.sin(angle), 0)
			local tangent = Vector3.new(-radial.Y, radial.X, 0)
			point.CFrame = CFrame.new(radial * radius) * axis(tangent, Vector3.zAxis)
		end
		for _, b in beams do
			b.CurveSize0, b.CurveSize1 = radius * 0.552, radius * 0.552
			b.Width0, b.Width1 = width * (1 - a * 0.8), width * (1 - a * 0.8)
			b.Transparency = NumberSequence.new(a ^ 2)
		end
	end)
	give(holder, duration + 0.03)
end

function Kit.crescent(cf: CFrame, radius: number, width: number, duration: number, color: Color3, sweep: number?)
	if not Kit.near(cf.Position) then
		return
	end
	local holder = take(cf, Vector3.one * 0.1, color, 1)
	if not holder then
		return
	end
	local up = Vector3.zAxis
	local function end_(angle: number): (CFrame, Vector3)
		local radial = Vector3.new(math.cos(angle), math.sin(angle), 0)
		return cf * CFrame.new(radial * radius) * axis(Vector3.new(-radial.Y, radial.X, 0), up), radial
	end
	local span = math.rad(150)
	local p0 = end_(math.pi / 2 - span / 2)
	local p1 = end_(math.pi / 2 + span / 2)
	local k = radius * 4 / 3 * math.tan(span / 4)
	local arcs = {
		beam(holder, p0, p1, k, k, width, color, "Slash"),
		beam(holder, p0, p1, k * 1.08, k * 1.08, width * 0.28, Kit.Branco, "Flare"),
	}
	animate(duration, function(a)
		holder.CFrame = cf * CFrame.Angles(0, 0, (sweep or 0) * (1 - (1 - a) ^ 3))
		for i, b in arcs do
			local w = (if i == 1 then width else width * 0.28) * (1 - a)
			b.CurveSize0 = k * (1 + a * 0.25)
			b.CurveSize1 = b.CurveSize0
			b.Transparency = fade(a * a, 0)
			b.Width0 = w * 0.7
			b.Width1 = w * 0.08
		end
	end)
	give(holder, duration + 0.03)
end

function Kit.flash(position: Vector3, size: number, color: Color3, duration: number)
	if not Kit.near(position) then
		return
	end
	local p = take(CFrame.new(position), Vector3.one * 0.08, color, 1)
	if not p then
		return
	end
	local flare = emitter(p, "Flare", color, size * 0.95, duration, 0.4, 180)
	flare.LightEmission = 1
	flare.Brightness = 8
	flare:Emit(2)
	local star = emitter(p, "Star", Kit.Branco, size * 0.7, duration * 0.85, 0.2, 180)
	star:Emit(1)
	local core = emitter(p, "Glow", Kit.Branco, size * 0.42, duration * 0.7, 0.2, 180)
	core:Emit(1)
	local dark = emitter(p, "Glow", Kit.Profundo, size * 1.15, duration * 1.1, 0.1, 180)
	dark.LightEmission = 0
	dark:Emit(1)
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range = color, 5.5, size * 3.2
	light.Parent = p
	tween(light, duration, { Brightness = 0 })
	give(p, duration + 0.08)
end

-- onda de ar: anel de partículas, sem esfera de vidro
function Kit.warp(position: Vector3, size: number, duration: number)
	if not Kit.near(position) then
		return
	end
	local p = take(CFrame.new(position), Vector3.one * 0.08, Kit.Branco, 1)
	if not p then
		return
	end
	local wave = emitter(p, "Slash", Kit.Ciano, size * 0.55, duration, 1.2, 8)
	wave.Orientation = Enum.ParticleOrientation.FacingCamera
	wave:Emit(1)
	local ring = emitter(p, "Twirl", Kit.Violeta, size * 0.42, duration * 0.85, 0.6, 20)
	ring.RotSpeed = NumberRange.new(-90, 90)
	ring:Emit(1)
	give(p, duration + 0.05)
end

function Kit.shards(position: Vector3, direction: Vector3?, spread: number, count: number, length: number, color: Color3, duration: number)
	if not Kit.near(position) then
		return
	end
	local look = unit(direction)
	local p = take(CFrame.lookAt(position, position + look), Vector3.one * 0.08, color, 1)
	if not p then
		return
	end
	local slash = emitter(p, "Streak", color, length * 0.55, duration, 16 + length * 5, math.clamp(spread * 40, 8, 50))
	slash.EmissionDirection = Enum.NormalId.Front
	slash.Orientation = Enum.ParticleOrientation.VelocityParallel
	slash.Rotation = NumberRange.new(-12, 12)
	slash.Squash = NumberSequence.new(1.4, 0.2)
	slash:Emit(qty(math.max(2, count)))
	local sparks = emitter(p, "Spark", Kit.Branco, length * 0.22, duration * 0.8, 20, math.clamp(spread * 50, 10, 60))
	sparks.EmissionDirection = Enum.NormalId.Front
	sparks.Orientation = Enum.ParticleOrientation.VelocityParallel
	sparks:Emit(qty(math.max(3, count + 2)))
	local dark = emitter(p, "Streak", Kit.Profundo, length * 0.7, duration * 1.05, 12, math.clamp(spread * 40, 8, 50))
	dark.LightEmission = 0
	dark.EmissionDirection = Enum.NormalId.Front
	dark.Orientation = Enum.ParticleOrientation.VelocityParallel
	dark.ZOffset = 0.4
	dark:Emit(qty(math.max(1, math.floor(count * 0.4))))
	give(p, duration + 0.08)
end

function Kit.sparks(position: Vector3, texture: string, color: Color3, count: number, size: number, speed: number, life: number, gravity: number?)
	if not Kit.near(position) then
		return
	end
	local p = take(CFrame.new(position), Vector3.one * 0.1, color, 1)
	if not p then
		return
	end
	local e = emitter(p, texture, color, size, life, speed, 180)
	e.Acceleration = Vector3.new(0, gravity or 0, 0)
	e:Emit(qty(count))
	give(p, life + 0.05)
end

local function floorUnder(position: Vector3): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { home() }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(position, Vector3.new(0, -12, 0), params)
	return hit and hit.Position
end

function Kit.ground(position: Vector3, radius: number, color: Color3)
	local floor = floorUnder(position)
	if not floor or not Kit.near(floor) then
		return
	end
	local flat = CFrame.new(floor + Vector3.new(0, 0.15, 0)) * CFrame.Angles(math.pi / 2, 0, 0)
	Kit.ring(flat, 1, radius, 0.38, color, 0.55)
	Kit.ring(flat, 0.5, radius * 0.62, 0.28, Kit.Branco, 0.2)
	local holder = take(CFrame.new(floor + Vector3.new(0, 0.2, 0)), Vector3.one * 0.1, color, 1)
	if holder then
		local dust = emitter(holder, "Dirt", Color3.fromRGB(150, 150, 170), 1.6, 0.5, radius * 1.8, 50)
		dust.LightEmission = 0.15
		dust.LightInfluence = 0.55
		dust.Acceleration = Vector3.new(0, 3, 0)
		dust:Emit(qty(8))
		local smoke = emitter(holder, "Smoke", Color3.fromRGB(120, 118, 140), 1.8, 0.55, radius * 1.1, 40)
		smoke.LightEmission = 0.05
		smoke.LightInfluence = 0.7
		smoke:Emit(qty(4))
		give(holder, 0.7)
	end
end

-- fumaça macia, iluminada pela cena; casca curta, nunca o corpo do golpe
function Kit.smoke(position: Vector3, size: number, count: number, life: number, tint: Color3?)
	if not Kit.near(position) then
		return
	end
	local holder = take(CFrame.new(position), Vector3.one * 0.1, tint or Color3.fromRGB(150, 148, 160), 1)
	if not holder then
		return
	end
	local grey = Color3.fromRGB(148, 146, 158)
	local warm = if tint then grey:Lerp(tint, 0.18) else grey
	local puff = emitter(holder, "Smoke", warm, size, life, size * 2.4, 42)
	puff.LightEmission = 0.06
	puff.LightInfluence = 0.75
	puff.Drag = 5
	puff.Acceleration = Vector3.new(0, 2.2, 0)
	puff.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28),
		NumberSequenceKeypoint.new(0.45, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	puff.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size * 0.55),
		NumberSequenceKeypoint.new(0.4, size),
		NumberSequenceKeypoint.new(1, size * 1.15),
	})
	puff:Emit(qty(math.max(2, count)))
	local dust = emitter(holder, "Dirt", Color3.fromRGB(150, 150, 170), size * 0.55, life * 0.75, size * 3.2, 36)
	dust.LightEmission = 0.12
	dust.LightInfluence = 0.6
	dust.Acceleration = Vector3.new(0, 3, 0)
	dust:Emit(qty(math.max(1, math.floor(count * 0.6))))
	give(holder, life + 0.08)
end

function Kit.pillar(position: Vector3, height: number, width: number, color: Color3, duration: number)
	if not Kit.near(position) then
		return
	end
	local holder = take(CFrame.new(position), Vector3.one * 0.1, color, 1)
	if not holder then
		return
	end
	local up = CFrame.Angles(0, 0, math.pi / 2)
	local base = CFrame.new(position - Vector3.new(0, 2.5, 0)) * up
	local b = beam(holder, base, base + Vector3.new(0, height, 0), 0, 0, width, color, "Flare")
	local sparks = emitter(holder, "Spark", color, 0.28, duration, 8, 18)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Rate = 40
	sparks.Enabled = true
	animate(duration, function(a)
		b.Width0 = width * (1 - a)
		b.Width1 = width * 0.3 * (1 - a)
		b.Transparency = NumberSequence.new(0.08 + a * 0.92, 1)
	end)
	task.delay(duration, function()
		if sparks.Parent then
			sparks.Enabled = false
		end
	end)
	give(holder, duration + 0.08)
end

function Kit.hexagon(cf: CFrame, radius: number, color: Color3, duration: number, spin: number?)
	if not Kit.near(cf.Position) then
		return
	end
	local holder = take(cf, Vector3.one * 0.1, color, 1)
	if not holder then
		return
	end
	local points: { Attachment } = {}
	local beams: { Beam } = {}
	for i = 1, 6 do
		local a = Instance.new("Attachment")
		a.Parent = holder
		points[i] = a
	end
	for i = 1, 6 do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = points[i], points[i % 6 + 1]
		b.Color = ColorSequence.new(Kit.Branco, color)
		b.Texture = EffectsConfig.texture("Hex")
		b.TextureMode = Enum.TextureMode.Stretch
		b.LightEmission, b.LightInfluence, b.Segments = 1, 0, 8
		b.FaceCamera = true
		b.Width0, b.Width1 = 0.18, 0.18
		b.Parent = holder
		beams[i] = b
	end
	local glow = emitter(holder, "Hex", color, radius * 0.7, duration, 0.2, 20)
	glow.RotSpeed = NumberRange.new(-70, 70)
	glow:Emit(1)
	animate(duration, function(a)
		local grow = 0.62 + 0.38 * (1 - (1 - a) ^ 5)
		for i, point in points do
			local angle = (i - 1) / 6 * math.pi * 2 + (spin or 0) * a
			point.CFrame = CFrame.new(math.cos(angle) * radius * grow, math.sin(angle) * radius * grow, 0)
		end
		for _, b in beams do
			b.Width0, b.Width1 = 0.2 * (1 - a), 0.2 * (1 - a)
			b.Transparency = NumberSequence.new(a ^ 2)
		end
	end)
	give(holder, duration + 0.04)
end

function Kit.highlight(model: Instance, color: Color3, duration: number)
	if Kit.allowHighlight == false then
		return
	end
	if not model:IsA("Model") or not Kit.near(model:GetPivot().Position) then
		return
	end
	local old = model:FindFirstChild("AstralHit")
	if old then
		old:Destroy()
	end
	local h = Instance.new("Highlight")
	h.Name = "AstralHit"
	h.FillColor, h.OutlineColor = color, Kit.Branco
	h.FillTransparency, h.OutlineTransparency = 0.42, 0.05
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = model
	tween(h, duration, { FillTransparency = 1, OutlineTransparency = 1 })
	Debris:AddItem(h, duration)
end

function Kit.trail(limbPart: Instance?, duration: number, color: Color3, span: number)
	if not (limbPart and limbPart:IsA("BasePart")) then
		return
	end
	local layers = {
		{ Kit.Profundo, span * 1.08, 0.22, "Trail", 0.58, 0.12 },
		{ color, span, 0.17, "Slash", 0.12, 1 },
		{ Kit.Branco, span * 0.24, 0.075, "Trail", 0.02, 1 },
	}
	for _, layer in layers do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0, -(layer[2] :: number))
		a1.Position = Vector3.new(0, 0, layer[2] :: number)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Texture = EffectsConfig.texture(layer[4] :: string)
		t.TextureMode = Enum.TextureMode.Stretch
		t.Color = ColorSequence.new(layer[1] :: Color3)
		t.Transparency = NumberSequence.new(layer[5] :: number, 1)
		t.WidthScale = NumberSequence.new(1, 0)
		t.Lifetime = layer[3] :: number
		t.LightEmission = layer[6] :: number
		t.LightInfluence = 0
		t.FaceCamera = true
		a0.Parent, a1.Parent, t.Parent = limbPart, limbPart, limbPart
		task.delay(duration, function()
			if t.Parent then
				t.Enabled = false
			end
		end)
		for _, x in { a0, a1, t } :: { Instance } do
			Debris:AddItem(x, duration + 0.35)
		end
	end
	local aura = emitter(limbPart, "Flare", color, span * 0.42, 0.14, 0.35, 36)
	aura.Rate = 18
	aura.LockedToPart = true
	task.delay(duration, function()
		if aura.Parent then
			aura.Enabled = false
		end
	end)
	Debris:AddItem(aura, duration + 0.18)
end

local function limb(character: Model, name: string): BasePart?
	local found = character:FindFirstChild(name)
	return if found and found:IsA("BasePart") then found else nil
end
Kit.limb = limb

function Kit.afterimage(character: Model, color: Color3, duration: number)
	local root = limb(character, "HumanoidRootPart")
	if not root or not Kit.near(root.Position) then
		return
	end
	local holder = take(root.CFrame, Vector3.one * 0.1, color, 1)
	if not holder then
		return
	end
	local ghost = emitter(holder, "Twirl", color, 2.4, duration, 0.3, 12)
	ghost.LockedToPart = false
	ghost:Emit(1)
	local sparks = emitter(holder, "Spark", Kit.Branco, 0.22, duration, 6, 40)
	sparks:Emit(4)
	give(holder, duration + 0.05)
end

----------------------------------------------------------------------------- M1, investida e defesa

local ARMS = { "LeftHand", "RightHand", "LeftHand", "RightFoot" }

local function sheet(position: Vector3, color: Color3, size: number, life: number)
	if not Kit.near(position) then
		return
	end
	local p = take(CFrame.new(position), Vector3.one * 0.08, color, 1)
	if not p then
		return
	end
	local e = emitter(p, "Impact", color, size, life, 0.3, 8)
	e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	e.Rotation = NumberRange.new(-18, 18)
	e:Emit(2)
	local twin = emitter(p, "Impact", Kit.Profundo, size * 1.08, life, 0.2, 8)
	twin.LightEmission = 0
	twin.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	twin.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	twin.ZOffset = 0.3
	twin:Emit(1)
	give(p, life + 0.06)
end

function Kit.impact(position: Vector3, color: Color3, size: number, life: number)
	sheet(position, color, size, life)
end

local function weldPrep(member: BasePart, color: Color3): Part?
	local prep = take(member.CFrame, Vector3.one * 0.08, color, 1)
	if not prep then
		return nil
	end
	prep.Massless = true
	prep.Anchored = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = prep, member
	weld.Parent = prep
	return prep
end

function Kit.comboPrep(character: Model, combo: number)
	local member = limb(character, ARMS[combo] or "RightHand")
	if not member then
		return
	end
	local tint = if combo == 2 or combo == 4 then Kit.Violeta else Kit.Ciano
	local texture = if combo == 3 then "Claw" elseif combo == 2 or combo == 4 then "Twirl" else "Flare"
	local prep = weldPrep(member, tint)
	if not prep then
		return
	end

	-- A energia fecha sobre o punho antes de abrir o golpe.
	local gather = emitter(prep, texture, tint, 0.34 + combo * 0.07, 0.14, 0.12, 24)
	gather.LockedToPart = true
	gather.Shape = Enum.ParticleEmitterShape.Sphere
	gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	gather.RotSpeed = NumberRange.new(-100 - combo * 12, 100 + combo * 12)
	gather:Emit(qty(3 + combo))

	local shadow = emitter(prep, "Twirl", Kit.Profundo, 0.36 + combo * 0.06, 0.16, 0.08, 32)
	shadow.LightEmission = 0
	shadow.LockedToPart = true
	shadow.RotSpeed = NumberRange.new(110, 170)
	shadow:Emit(qty(2 + math.floor(combo / 2)))

	local core = emitter(prep, "Star", Kit.Branco, 0.16 + combo * 0.025, 0.1, 0.05, 180)
	core.LockedToPart = true
	core:Emit(qty(if combo == 4 then 3 else 1))
	give(prep, 0.16 + combo * 0.015)
end

function Kit.comboTrail(character: Model, combo: number, duration: number)
	local member = limb(character, ARMS[combo] or "RightHand")
	if combo == 1 then
		Kit.trail(member, duration, Kit.Ciano, 0.44)
	elseif combo == 2 then
		Kit.trail(member, duration, Kit.Violeta, 0.58)
	elseif combo == 3 then
		Kit.trail(member, duration, Kit.Ciano, 0.78)
		Kit.trail(member, duration * 0.8, Kit.Violeta, 0.3)
	else
		Kit.trail(member, duration, Kit.Violeta, 0.96)
		Kit.trail(member, duration, Kit.Ciano, 0.48)
		if member then
			local embers = emitter(member, "Star", Kit.Ouro, 0.14, 0.16, 1.2, 30)
			embers.Rate = 8
			embers.LockedToPart = true
			task.delay(duration, function()
				embers.Enabled = false
			end)
			Debris:AddItem(embers, duration + 0.2)
		end
	end
end

-- golpe no ar no markers.impact; não é marca de acerto
function Kit.comboSwing(character: Model, combo: number)
	local root = limb(character, "HumanoidRootPart")
	local member = limb(character, ARMS[combo] or "RightHand")
	if not (root and member) then
		return
	end
	local look = unit(root.CFrame.LookVector)
	local right = root.CFrame.RightVector
	local at = member.Position + look * 0.65
	local slash = CFrame.lookAt(at, at + look)

	if combo == 1 then
		Kit.crescent(slash, 0.92, 0.2, 0.1, Kit.Ciano, 0.24)
		Kit.shards(at, look, 0.08, 3, 0.9, Kit.Ciano, 0.09)
		Kit.sparks(at, "Muzzle", Kit.Branco, 2, 0.2, 6, 0.08)
	elseif combo == 2 then
		Kit.crescent(slash * CFrame.Angles(0, 0, -0.22), 1.25, 0.25, 0.12, Kit.Violeta, -0.36)
		Kit.shards(at, look, 0.06, 4, 1.3, Kit.Violeta, 0.1)
		Kit.sparks(at, "Trace", Kit.Branco, 3, 0.22, 9, 0.08)
	elseif combo == 3 then
		Kit.crescent(slash * CFrame.Angles(0, 0, 0.38), 1.5, 0.34, 0.14, Kit.Ciano, 0.5)
		Kit.crescent(slash * CFrame.Angles(0, 0, -0.3), 1.05, 0.14, 0.1, Kit.Violeta, -0.34)
		Kit.shards(at, look + right * 0.28, 0.14, 5, 1.35, Kit.Ciano, 0.11)
		Kit.sparks(at, "Claw", Kit.Branco, 2, 0.3, 8, 0.09)
	else
		Kit.crescent(slash * CFrame.Angles(0, 0, 0.18), 2.0, 0.46, 0.16, Kit.Violeta, 0.55)
		Kit.crescent(slash * CFrame.Angles(0, 0, -0.26), 1.55, 0.2, 0.13, Kit.Ciano, -0.42)
		Kit.shards(member.Position, look + Vector3.yAxis * 0.22, 0.18, 7, 1.7, Kit.Violeta, 0.13)
		Kit.sparks(member.Position, "Star", Kit.Ouro, 3, 0.38, 10, 0.12)
	end
end

function Kit.comboHit(position: Vector3, direction: Vector3?, kind: string, blocked: boolean)
	local look = unit(direction)
	local forward = CFrame.lookAt(position, position + look)

	if blocked then
		Kit.hexagon(CFrame.lookAt(position - look * 0.8, position - look * 3), 1.85, Kit.Branco, 0.2, 0.65)
		Kit.ring(forward, 0.25, 1.9, 0.13, Kit.Ciano, 0.13)
		Kit.sparks(position, "Spark", Kit.Branco, 8, 0.24, 15, 0.13)
		Kit.flash(position, 1.15, Kit.Branco, 0.065)
		return
	end

	if kind == "Pulse1" or kind == "Punch" then
		-- Estalo curto: núcleo ciano, lascas direcionais e uma onda pequena.
		Kit.flash(position, 1.35, Kit.Ciano, 0.065)
		Kit.shards(position, look, 0.06, 4, 0.95, Kit.Ciano, 0.1)
		Kit.sparks(position, "Spark", Kit.Branco, 4, 0.2, 14, 0.1, -10)
		sheet(position, Kit.Ciano, 0.95, 0.1)
		Kit.ring(forward, 0.14, 1.05, 0.11, Kit.Ciano, 0.12)
		Kit.smoke(position, 0.7, 2, 0.25, Kit.Ciano)
	elseif kind == "Pulse2" then
		-- Cruzado: meia-lua violeta com fio branco no corte.
		Kit.flash(position, 1.6, Kit.Violeta, 0.075)
		Kit.crescent(forward * CFrame.Angles(0, 0, -0.2), 1.35, 0.25, 0.13, Kit.Violeta, -0.3)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.16), 0.95, 0.11, 0.11, Kit.Branco, 0.22)
		Kit.shards(position, look, 0.1, 4, 1.3, Kit.Violeta, 0.12)
		sheet(position, Kit.Violeta, 1.15, 0.12)
		Kit.ring(forward, 0.18, 1.55, 0.14, Kit.Violeta, 0.16)
		Kit.smoke(position, 0.82, 2, 0.28, Kit.Violeta)
	elseif kind == "Pulse3" then
		-- Gancho: duas garras cruzadas e estilhaços em leque.
		Kit.flash(position, 1.95, Kit.Ciano, 0.085)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.42), 1.8, 0.38, 0.15, Kit.Ciano, 0.48)
		Kit.crescent(forward * CFrame.Angles(0, 0, -0.32), 1.35, 0.18, 0.13, Kit.Violeta, -0.38)
		Kit.shards(position, look, 0.2, 6, 1.6, Kit.Ciano, 0.13)
		sheet(position, Kit.Ciano, 1.45, 0.13)
		Kit.warp(position, 2.6, 0.14)
		Kit.ring(forward, 0.22, 2.0, 0.16, Kit.Ciano, 0.19)
		Kit.smoke(position, 0.95, 3, 0.3, Kit.Ciano)
	elseif kind == "Pulse4" or kind == "Echo" or kind == "Flash" then
		-- Finalizador: núcleo escuro, borda ciano/violeta e fragmentos dourados.
		local tint = if kind == "Flash" then Kit.Ouro else Kit.Violeta
		Kit.flash(position, 3.0, Kit.Ciano, 0.12)
		Kit.warp(position, 4.6, 0.19)
		Kit.sparks(position, "Spark", Kit.Ouro, 10, 0.38, 23, 0.18, -14)
		Kit.shards(position, look, 0.22, 9, 2.2, tint, 0.17)
		sheet(position, tint, 2.0, 0.16)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.24), 2.35, 0.58, 0.18, Kit.Branco, 0.42)
		Kit.crescent(forward * CFrame.Angles(0, 0, -0.28), 2.75, 0.28, 0.2, Kit.Profundo, -0.36)
		Kit.ring(forward, 0.35, 3.25, 0.22, tint, 0.28)
		Kit.ground(position, 3.8, tint)
		Kit.smoke(position, 1.55, 4, 0.38, tint)
	elseif kind == "Starter" then
		Kit.flash(position, 1.8, Kit.Ciano, 0.08)
		Kit.crescent(forward, 1.55, 0.28, 0.14, Kit.Ciano, 0.3)
		Kit.shards(position, look, 0.12, 5, 1.25, Kit.Ciano, 0.12)
		sheet(position, Kit.Ciano, 1.25, 0.12)
		Kit.ring(forward, 0.2, 1.8, 0.15, Kit.Violeta, 0.16)
		Kit.smoke(position, 0.9, 2, 0.28, Kit.Ciano)
	elseif kind == "Ender" then
		Kit.flash(position, 2.8, Kit.Violeta, 0.12)
		Kit.warp(position, 3.8, 0.17)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.2), 2.25, 0.5, 0.17, Kit.Ouro, 0.38)
		Kit.shards(position, look, 0.2, 8, 1.9, Kit.Violeta, 0.16)
		Kit.sparks(position, "Star", Kit.Ouro, 6, 0.42, 15, 0.15)
		sheet(position, Kit.Violeta, 1.9, 0.15)
		Kit.ring(forward, 0.35, 3.0, 0.2, Kit.Violeta, 0.25)
		Kit.ground(position, 3.4, Kit.Violeta)
	elseif kind == "Extender" or kind == "ExtenderRepeat" then
		Kit.flash(position, 2.1, Kit.Ciano, 0.09)
		Kit.crescent(forward * CFrame.Angles(0, 0, -0.2), 1.9, 0.38, 0.16, Kit.Ciano, -0.45)
		Kit.shards(position, look, 0.18, 7, 1.65, Kit.Ciano, 0.14)
		Kit.sparks(position, "Trace", Kit.Branco, 5, 0.28, 16, 0.13)
		sheet(position, Kit.Ciano, 1.55, 0.13)
		Kit.ring(forward, 0.25, 2.3, 0.17, Kit.Ciano, 0.2)
	elseif kind == "Counter" then
		Kit.hexagon(forward * CFrame.new(0, 0, -0.25), 2.2, Kit.Branco, 0.24, -0.6)
		Kit.flash(position, 2.0, Kit.Branco, 0.08)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.3), 1.75, 0.35, 0.14, Kit.Violeta, 0.5)
		Kit.shards(position, look, 0.25, 8, 1.8, Kit.Ciano, 0.14)
		Kit.sparks(position, "Star", Kit.Ouro, 3, 0.3, 13, 0.13)
		Kit.ring(forward, 0.2, 2.4, 0.16, Kit.Ciano, 0.2)
	else
		Kit.flash(position, 1.7, Kit.Ciano, 0.08)
		Kit.shards(position, look, 0.3, 5, 1.35, Kit.Ciano, 0.13)
		Kit.sparks(position, "Spark", Kit.Branco, 5, 0.28, 17, 0.14)
		sheet(position, Kit.Ciano, 1.25, 0.12)
	end
end

function Kit.dash(character: Model)
	local root = limb(character, "HumanoidRootPart")
	if not root then
		return
	end
	local back = -root.CFrame.LookVector
	local launch = CFrame.lookAt(root.Position, root.Position + back)
	Kit.trail(limb(character, "LeftHand"), 0.28, Kit.Ciano, 0.58)
	Kit.trail(limb(character, "RightHand"), 0.28, Kit.Violeta, 0.58)
	Kit.ring(launch, 0.5, 3.0, 0.2, Kit.Ciano, 0.24)
	Kit.crescent(launch * CFrame.Angles(0, 0, 0.25), 2.0, 0.28, 0.16, Kit.Violeta, 0.42)
	Kit.ground(root.Position, 3.2, Kit.Ciano)
	Kit.smoke(root.Position - Vector3.new(0, 2.2, 0), 1.15, 4, 0.35, Kit.Ciano)
	for i = 0, 3 do
		task.delay(i * 0.045, function()
			if root.Parent then
				Kit.afterimage(character, if i % 2 == 0 then Kit.Ciano else Kit.Violeta, 0.16)
				Kit.shards(root.Position, back, 0.18, 3, 1.9, if i % 2 == 0 then Kit.Ciano else Kit.Violeta, 0.12)
			end
		end)
	end
end

function Kit.guard(character: Model)
	local root = limb(character, "HumanoidRootPart")
	if not root then
		return
	end
	local forward = CFrame.lookAt(root.Position + Vector3.new(0, 0.45, 0), root.Position + Vector3.new(0, 0.45, 0) + unit(root.CFrame.LookVector))
	local shield = forward * CFrame.new(0, 0, -2)
	Kit.hexagon(shield, 2.35, Kit.Ciano, 0.42, 0.42)
	Kit.hexagon(shield * CFrame.new(0, 0, 0.12), 1.5, Kit.Violeta, 0.34, -0.62)
	Kit.ring(shield, 1.15, 2.65, 0.28, Kit.Branco, 0.1)
	Kit.sparks(shield.Position, "Flare", Kit.Ciano, 7, 0.38, 7, 0.18)
	Kit.sparks(shield.Position, "Star", Kit.Branco, 3, 0.2, 4, 0.13)
end

return Kit
