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

function Kit.trail(limb: Instance?, duration: number, color: Color3, span: number)
	if not (limb and limb:IsA("BasePart")) then
		return
	end
	for i, layer in { { Kit.Branco, span * 0.32, 0.11 }, { color, span, 0.2 } } do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, 0, -(layer[2] :: number)), Vector3.new(0, 0, layer[2] :: number)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Texture = EffectsConfig.texture(if i == 1 then "Trail" else "Slash")
		t.TextureMode = Enum.TextureMode.Stretch
		t.Color = ColorSequence.new(layer[1] :: Color3, color)
		t.Transparency = NumberSequence.new(if i == 1 then 0.02 else 0.22, 1)
		t.WidthScale = NumberSequence.new(1, 0)
		t.Lifetime = layer[3] :: number
		t.LightEmission, t.LightInfluence = 1, 0
		t.FaceCamera = true
		a0.Parent, a1.Parent, t.Parent = limb, limb, limb
		task.delay(duration, function()
			if t.Parent then
				t.Enabled = false
			end
		end)
		for _, x in { a0, a1, t } :: { Instance } do
			Debris:AddItem(x, duration + 0.35)
		end
	end
	local aura = emitter(limb, "Flare", color, span * 0.55, 0.16, 0.4, 40)
	aura.Rate = 28
	aura.LockedToPart = true
	task.delay(duration, function()
		if aura.Parent then
			aura.Enabled = false
		end
	end)
	Debris:AddItem(aura, duration + 0.2)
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
	if combo == 1 then
		local prep = weldPrep(member, Kit.Ciano)
		if not prep then
			return
		end
		local gather = emitter(prep, "Flare", Kit.Ciano, 0.28, 0.12, 0.12, 18)
		gather.LockedToPart = true
		gather.Shape = Enum.ParticleEmitterShape.Sphere
		gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		gather:Emit(4)
		local glow = emitter(prep, "Glow", Kit.Ciano, 0.32, 0.1, 0.08, 180)
		glow.LockedToPart = true
		glow:Emit(1)
		give(prep, 0.16)
	elseif combo == 2 then
		local prep = weldPrep(member, Kit.Violeta)
		if not prep then
			return
		end
		local gather = emitter(prep, "Twirl", Kit.Violeta, 0.46, 0.14, 0.1, 28)
		gather.LockedToPart = true
		gather.RotSpeed = NumberRange.new(-90, 90)
		gather.Shape = Enum.ParticleEmitterShape.Sphere
		gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		gather:Emit(5)
		local glow = emitter(prep, "Glow", Kit.Violeta, 0.4, 0.12, 0.08, 180)
		glow.LockedToPart = true
		glow:Emit(1)
		give(prep, 0.18)
	elseif combo == 3 then
		local prep = weldPrep(member, Kit.Ciano)
		if not prep then
			return
		end
		local gather = emitter(prep, "Claw", Kit.Ciano, 0.62, 0.16, 0.12, 22)
		gather.LockedToPart = true
		gather.Shape = Enum.ParticleEmitterShape.Sphere
		gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		gather:Emit(4)
		local swirl = emitter(prep, "Twirl", Kit.Ciano, 0.5, 0.14, 0.1, 40)
		swirl.LockedToPart = true
		swirl.RotSpeed = NumberRange.new(70, 120)
		swirl:Emit(2)
		give(prep, 0.2)
	else
		local prep = weldPrep(member, Kit.Violeta)
		if not prep then
			return
		end
		local gather = emitter(prep, "Twirl", Kit.Violeta, 0.7, 0.18, 0.12, 30)
		gather.LockedToPart = true
		gather.RotSpeed = NumberRange.new(-140, 140)
		gather.Shape = Enum.ParticleEmitterShape.Sphere
		gather.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		gather:Emit(6)
		local gold = emitter(prep, "Star", Kit.Ouro, 0.28, 0.12, 0.2, 40)
		gold.LockedToPart = true
		gold:Emit(2)
		give(prep, 0.22)
	end
end

function Kit.comboTrail(character: Model, combo: number, duration: number)
	local member = limb(character, ARMS[combo] or "RightHand")
	if combo == 1 then
		Kit.trail(member, duration, Kit.Ciano, 0.42)
	elseif combo == 2 then
		Kit.trail(member, duration, Kit.Violeta, 0.68)
		Kit.trail(member, duration * 0.85, Kit.Branco, 0.28)
	elseif combo == 3 then
		Kit.trail(member, duration, Kit.Ciano, 0.92)
		if member then
			local claw = emitter(member, "Claw", Kit.Ciano, 0.55, 0.14, 0.3, 24)
			claw.Rate = 18
			claw.LockedToPart = true
			task.delay(duration, function()
				claw.Enabled = false
			end)
			Debris:AddItem(claw, duration + 0.2)
		end
	else
		Kit.trail(member, duration, Kit.Violeta, 1.12)
		Kit.trail(member, duration, Kit.Ciano, 0.48)
	end
end

-- golpe no ar no markers.impact; não é marca de acerto
function Kit.comboSwing(character: Model, combo: number)
	local root = limb(character, "HumanoidRootPart")
	local member = limb(character, ARMS[combo] or "RightHand")
	if not (root and member) then
		return
	end
	local look, up, right = root.CFrame.LookVector, Vector3.yAxis, root.CFrame.RightVector
	local at = member.Position + look * 0.7
	if combo == 1 then
		Kit.shards(at, look, 0.08, 3, 1.15, Kit.Ciano, 0.09)
		Kit.sparks(at, "Muzzle", Kit.Ciano, 1, 0.42, 2, 0.08)
	elseif combo == 2 then
		Kit.shards(at, look, 0.04, 4, 1.8, Kit.Violeta, 0.1)
		Kit.sparks(at, "Trace", Kit.Branco, 2, 0.28, 8, 0.08)
	elseif combo == 3 then
		Kit.shards(at, look + right * 0.4, 0.18, 3, 1.15, Kit.Ciano, 0.1)
		Kit.sparks(at, "Claw", Kit.Ciano, 1, 0.55, 2, 0.09)
	else
		Kit.shards(member.Position, look + up * 0.25, 0.2, 3, 1.2, Kit.Violeta, 0.1)
		Kit.sparks(member.Position, "Twirl", Kit.Violeta, 1, 0.45, 1.5, 0.09)
	end
end

function Kit.comboHit(position: Vector3, direction: Vector3?, kind: string, blocked: boolean)
	local look = unit(direction)
	local forward = CFrame.lookAt(position, position + look)
	if blocked then
		Kit.hexagon(CFrame.lookAt(position - look * 0.8, position - look * 3), 1.8, Kit.Branco, 0.22, 0.5)
		Kit.sparks(position, "Spark", Kit.Branco, 10, 0.28, 16, 0.16)
		Kit.flash(position, 1.2, Kit.Branco, 0.07)
		return
	end
	if kind == "Starter" or kind == "Ender" or kind == "Extender" or kind == "ExtenderRepeat" or kind == "Counter" then
		return
	end
	if kind == "Pulse1" or kind == "Punch" then
		Kit.flash(position, 1.7, Kit.Ciano, 0.08)
		Kit.sparks(position, "Spark", Kit.Ciano, 6, 0.32, 18, 0.16, -12)
		sheet(position, Kit.Ciano, 1.2, 0.1)
		Kit.ring(forward, 0.18, 1.35, 0.12, Kit.Ciano, 0.16)
		Kit.smoke(position, 0.95, 3, 0.34, Kit.Ciano)
	elseif kind == "Pulse2" then
		Kit.flash(position, 2.0, Kit.Violeta, 0.09)
		Kit.sparks(position, "Trace", Kit.Violeta, 3, 0.55, 12, 0.12)
		sheet(position, Kit.Violeta, 1.45, 0.12)
		Kit.crescent(forward, 1.7, 0.34, 0.14, Kit.Violeta, 0)
		Kit.smoke(position, 1.1, 3, 0.36, Kit.Violeta)
	elseif kind == "Pulse3" then
		Kit.flash(position, 2.2, Kit.Ciano, 0.1)
		Kit.sparks(position, "Claw", Kit.Ciano, 2, 1.35, 3, 0.13)
		sheet(position, Kit.Ciano, 1.6, 0.13)
		Kit.crescent(forward * CFrame.Angles(0, 0, 0.45), 2.15, 0.55, 0.16, Kit.Ciano, 0.45)
		Kit.smoke(position, 1.2, 4, 0.38, Kit.Ciano)
	elseif kind == "Pulse4" or kind == "Echo" or kind == "Flash" then
		Kit.flash(position, 3.1, Kit.Violeta, 0.13)
		Kit.sparks(position, "Spark", Kit.Ouro, 12, 0.4, 24, 0.2, -16)
		sheet(position, Kit.Violeta, 2.3, 0.16)
		Kit.warp(position, 5.6, 0.18)
		Kit.crescent(forward * CFrame.Angles(0, 0, rng:NextNumber(-0.5, 0.5)), 2.4, 0.7, 0.18, Kit.Branco, 0.4)
		Kit.ring(forward, 0.35, 3.4, 0.22, Kit.Violeta, 0.32)
		Kit.sparks(position, "KenneyStar", Kit.Ouro, 2, 0.9, 5, 0.14)
		Kit.ground(position, 4.4, Kit.Violeta)
	else
		Kit.flash(position, 2.0, Kit.Ciano, 0.09)
		Kit.shards(position, look, 0.4, 6, 1.3, Kit.Ciano, 0.16)
		Kit.sparks(position, "Spark", Kit.Ciano, 8, 0.36, 20, 0.18, -14)
		sheet(position, Kit.Ciano, 1.4, 0.12)
		Kit.smoke(position, 1.05, 3, 0.34, Kit.Ciano)
	end
end

function Kit.dash(character: Model)
	local root = limb(character, "HumanoidRootPart")
	if not root then
		return
	end
	local back = -root.CFrame.LookVector
	Kit.trail(limb(character, "LeftHand"), 0.28, Kit.Ciano, 0.5)
	Kit.trail(limb(character, "RightHand"), 0.28, Kit.Violeta, 0.5)
	Kit.ring(CFrame.lookAt(root.Position, root.Position + back), 0.5, 3.2, 0.22, Kit.Ciano, 0.28)
	Kit.ground(root.Position, 3.6, Kit.Ciano)
	for i = 0, 3 do
		task.delay(i * 0.05, function()
			if root.Parent then
				Kit.afterimage(character, if i % 2 == 0 then Kit.Ciano else Kit.Violeta, 0.18)
				Kit.shards(root.Position, back, 0.22, 3, 2.2, Kit.Ciano, 0.14)
			end
		end)
	end
end

function Kit.guard(character: Model)
	local root = limb(character, "HumanoidRootPart")
	if not root then
		return
	end
	local cf = root.CFrame * CFrame.new(0, 0.4, -2)
	Kit.hexagon(cf, 2.3, Kit.Ciano, 0.4, 0.35)
	Kit.hexagon(cf * CFrame.new(0, 0, 0.15), 1.45, Kit.Violeta, 0.32, -0.5)
	Kit.sparks(cf.Position, "Flare", Kit.Ciano, 6, 0.5, 6, 0.2)
end

return Kit
