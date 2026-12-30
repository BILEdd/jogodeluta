--!strict
-- Efeitos visuais decorativos. Tudo temporário é destruído; nada tem colisão ou efeito físico.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EffectsConfig = require(Shared.Config.EffectsConfig)
local C = EffectsConfig.Colors

local VFX = {}
VFX.quality = "Alta"

local function q()
	return (EffectsConfig.Quality :: any)[VFX.quality]
end

local function folder(): Instance
	local f = workspace:FindFirstChild("PulsoAstralFX")
	if not f then
		f = Instance.new("Folder")
		f.Name = "PulsoAstralFX"
		f.Parent = workspace
	end
	return f :: Instance
end


-- Quando os modelos FBX do Blender forem importados, eles substituem os traços geométricos de fallback.
local function importedMesh(name: string, cf: CFrame, scale: number, lifetime: number): boolean
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	local sourceFolder = assets and assets:FindFirstChild("VFX")
	local source = sourceFolder and sourceFolder:FindFirstChild(name, true)
	if not source or not (source:IsA("BasePart") or source:IsA("Model")) then
		return false
	end

	local clone = source:Clone()
	if clone:IsA("Model") then
		clone:ScaleTo(scale)
		clone:PivotTo(cf)
	else
		clone.Size *= scale
		clone.CFrame = cf
	end
	for _, item in clone:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			item.CastShadow = false
		end
	end
	if clone:IsA("BasePart") then
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
	end
	clone.Parent = folder()
	Debris:AddItem(clone, lifetime)
	return true
end

local function neon(size: Vector3, cf: CFrame, color: Color3, transparency: number?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Transparency = transparency or 0
	p.Parent = folder()
	return p
end

-- chama fn(alpha 0..1) por "duration" segundos e depois done()
local function animate(duration: number, fn: (number) -> (), done: (() -> ())?)
	local start = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		local a = math.min(1, (os.clock() - start) / duration)
		fn(a)
		if a >= 1 then
			conn:Disconnect()
			if done then
				done()
			end
		end
	end)
end

local function sequence(color: Color3): ColorSequence
	return ColorSequence.new(C.Branco, color)
end

local function emitter(parent: Instance, color: Color3, size: number, life: number, speed: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = EffectsConfig.Textures.Spark
	e.Color = sequence(color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.1, 1)
	e.Lifetime = NumberRange.new(life * 0.6, life)
	e.Speed = NumberRange.new(speed * 0.4, speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 1
	e.Drag = 3
	e.Rate = 0
	e.Parent = parent
	return e
end

function VFX.burst(position: Vector3, color: Color3, count: number, size: number, speed: number)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), color, 1)
	emitter(holder, color, size, 0.8, speed):Emit(math.ceil(count * q().particles))
	Debris:AddItem(holder, 1.2)
end

-- anel de segmentos; cf.UpVector é o eixo do anel
function VFX.ring(cf: CFrame, from: number, to: number, duration: number, color: Color3, thickness: number)
	local n = q().segments
	local parts = {}
	for i = 1, n do
		parts[i] = neon(Vector3.one, cf, color)
	end
	animate(duration, function(a)
		local e = 1 - (1 - a) ^ 3
		local r = from + (to - from) * e
		local th = thickness * (1 - a * 0.85)
		for i, p in parts do
			local angle = i / n * math.pi * 2 + a * 1.2
			p.Size = Vector3.new(2 * math.pi * r / n * 0.82, th, th)
			p.CFrame = cf * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, r)
			p.Transparency = a * a
		end
	end, function()
		for _, p in parts do
			p:Destroy()
		end
	end)
end

-- bolha com material ForceField: distorção estilizada
function VFX.shockwave(position: Vector3, radius: number, duration: number, color: Color3)
	local p = neon(Vector3.one, CFrame.new(position), color, 0.2)
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.ForceField
	TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = Vector3.one * radius * 2, Transparency = 1 }):Play()
	Debris:AddItem(p, duration + 0.1)
end

-- traços "desenhados" que saltam do ponto
function VFX.scribbles(position: Vector3, color: Color3, count: number, length: number)
	local n = math.ceil(count * q().particles)
	for i = 1, n do
		local dir = Random.new():NextUnitVector()
		local p = neon(Vector3.new(0.12, 0.12, length * 0.2), CFrame.lookAt(position, position + dir), if i % 2 == 0 then color else C.Branco)
		TweenService:Create(p, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {
			CFrame = p.CFrame * CFrame.new(0, 0, -length),
			Size = Vector3.new(0.02, 0.02, length),
			Transparency = 1,
		}):Play()
		Debris:AddItem(p, 0.35)
	end
end

-- fragmentos convergindo para a mão enquanto alive() for verdadeiro
function VFX.gather(getPosition: () -> Vector3, duration: number, alive: () -> boolean)
	local start = os.clock()
	local rng = Random.new()
	task.spawn(function()
		while os.clock() - start < duration and alive() do
			for _ = 1, math.max(1, math.floor(4 * q().particles)) do
				local from = rng:NextUnitVector() * rng:NextNumber(3, 6)
				local color = if rng:NextNumber() > 0.5 then C.Ciano else C.Violeta
				local p = neon(Vector3.new(0.09, 0.09, 0.8), CFrame.identity, color)
				animate(0.35, function(a)
					local target = getPosition()
					local pos = target + from * (1 - a * a)
					p.CFrame = CFrame.lookAt(pos, target + Vector3.new(0, 0.001, 0))
					p.Transparency = 1 - a
				end, function()
					p:Destroy()
				end)
			end
			task.wait(0.06)
		end
	end)
end

local function speedLines(duration: number)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PulsoImpacto"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	local rng = Random.new()
	local n = q().lines
	for i = 1, n do
		local angle = i / n * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		local r = rng:NextNumber(0.42, 0.52)
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5 + math.cos(angle) * r, 0.5 + math.sin(angle) * r)
		line.Size = UDim2.new(rng:NextNumber(0.12, 0.28), 0, 0, rng:NextInteger(2, 7))
		line.Rotation = math.deg(angle)
		line.BorderSizePixel = 0
		line.BackgroundColor3 = if i % 3 == 0 then C.Violeta else C.Branco
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new(1, 0)
		g.Parent = line
		line.Parent = gui
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	Debris:AddItem(gui, duration)
end

-- "quadro de impacto"; desligado na qualidade baixa (menos flashes)
function VFX.impactFrame(position: Vector3)
	local camera = workspace.CurrentCamera
	if not q().flashes or not camera or (camera.CFrame.Position - position).Magnitude > 60 then
		return
	end
	speedLines(0.22)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "PulsoImpactCC"
	cc.Contrast = 0.7
	cc.Saturation = -0.8
	cc.Brightness = 0.12
	cc.TintColor = Color3.fromRGB(215, 205, 255)
	cc.Parent = Lighting
	TweenService:Create(cc, TweenInfo.new(0.28), { Contrast = 0, Saturation = 0, Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 0.3)
end

function VFX.trail(character: Model, duration: number)
	local hand = character:FindFirstChild("RightHand")
	if not hand then
		return
	end
	for i, color in { C.Ciano, C.Violeta } do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position = Vector3.new(0.5, 0.3 - i * 0.3, -0.4)
		a1.Position = Vector3.new(0.5, -0.1 - i * 0.3, 0.4)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Color = sequence(color)
		t.Transparency = NumberSequence.new(0.2, 1)
		t.Lifetime = 0.25
		t.LightEmission = 1
		a0.Parent, a1.Parent, t.Parent = hand, hand, hand
		task.delay(duration, function()
			t.Enabled = false
		end)
		for _, inst in { a0, a1, t } :: { Instance } do
			Debris:AddItem(inst, duration + 0.4)
		end
	end
end

function VFX.pulse(character: Model, combo: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then
		return
	end
	local dir = root.CFrame.LookVector
	local color = if combo == 2 then C.Violeta else C.Ciano
	local at = hand.Position + dir * 0.6
	local cf = CFrame.lookAt(at, at + dir) * CFrame.Angles(math.rad(90), 0, 0)
	if combo == 2 then
		cf *= CFrame.Angles(0, 0, math.rad(55))
	end
	VFX.ring(cf, 0.3, 2.6 + combo * 0.5, 0.35, color, 0.22)
	VFX.scribbles(at, color, 8, 3)
	VFX.burst(at, color, 18, 0.5, 14)
	for i = 1, 3 do
		task.delay(i * 0.05, function()
			VFX.ring(cf + dir * i * 2.2, 0.2, 1.4 + i * 0.3, 0.3, if i % 2 == 0 then C.Violeta else color, 0.14)
		end)
	end
	if combo == 3 then
		VFX.shockwave(at, 5, 0.4, C.Violeta)
		VFX.impactFrame(at)
	end
end

function VFX.release(character: Model, power: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then
		return
	end
	local dir = root.CFrame.LookVector
	local from = hand.Position + dir
	local size = 1.4 + power * 2
	local orb = neon(Vector3.one * size, CFrame.new(from), C.Ciano, 0.1)
	orb.Shape = Enum.PartType.Ball
	emitter(orb, C.Violeta, 0.8, 0.5, 4).Rate = 50 * q().particles
	VFX.impactFrame(from)
	VFX.shockwave(from, size * 3, 0.45, C.Ciano)
	local last = 0
	animate(0.55, function(a)
		local pos = from + dir * (26 * a)
		orb.CFrame = CFrame.new(pos)
		orb.Size = Vector3.one * size * (1 + a * 0.5)
		if a - last > 0.16 then
			last = a
			VFX.ring(CFrame.lookAt(pos, pos + dir) * CFrame.Angles(math.rad(90), 0, 0), size * 0.5, size * 1.8, 0.4, C.Violeta, 0.2)
		end
	end, function()
		-- encerramento
		VFX.burst(orb.Position, C.Ciano, 45, 1, 22)
		VFX.scribbles(orb.Position, C.Violeta, 14, 5)
		VFX.shockwave(orb.Position, size * 3, 0.5, C.Violeta)
		orb:Destroy()
	end)
end

function VFX.specialRise(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local floor = CFrame.new(root.Position - Vector3.new(0, 2.8, 0))
	for i = 0, 5 do
		task.delay(i * 0.2, function()
			VFX.ring(floor + Vector3.new(0, i * 0.6, 0), 7 - i * 0.6, 2, 0.6, if i % 2 == 0 then C.Ciano else C.Violeta, 0.25)
		end)
	end
	-- pedrinhas de luz subindo
	local rng = Random.new()
	for _ = 1, math.ceil(40 * q().particles) do
		local offset = Vector3.new(rng:NextNumber(-8, 8), 0, rng:NextNumber(-8, 8))
		local p = neon(Vector3.one * rng:NextNumber(0.12, 0.4), floor + offset, if rng:NextNumber() > 0.3 then C.Violeta else C.Ouro, 0.1)
		TweenService:Create(p, TweenInfo.new(1.3, Enum.EasingStyle.Sine), {
			CFrame = floor * CFrame.new(offset + Vector3.new(0, rng:NextNumber(3, 9), 0)) * CFrame.Angles(2, 3, 1),
			Transparency = 1,
		}):Play()
		Debris:AddItem(p, 1.4)
	end
end

function VFX.specialImpact(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local center = root.Position
	local floor = CFrame.new(center - Vector3.new(0, 2.7, 0))
	VFX.impactFrame(center)
	VFX.shockwave(center, 30, 0.9, C.Violeta)
	VFX.shockwave(center, 18, 0.65, C.Ciano)
	for i = 0, 3 do
		task.delay(i * 0.12, function()
			VFX.ring(floor, 2, 34 - i * 5, 0.9, if i % 2 == 0 then C.Ciano else C.Violeta, 0.7 - i * 0.1)
		end)
	end
	VFX.ring(CFrame.new(center) * CFrame.Angles(math.rad(65), 0, 0.3), 3, 16, 0.8, C.Ouro, 0.25)
	VFX.ring(CFrame.new(center) * CFrame.Angles(math.rad(-60), 1, -0.3), 3, 14, 0.9, C.Ciano, 0.25)
	for i = 1, math.ceil(14 * q().particles) do
		local a = i * 2.4
		local r = 3 + i % 5 * 2.2
		local height = 8 + i % 4 * 5
		local base = floor.Position + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local beam = neon(Vector3.new(0.6, 0.2, 0.6), CFrame.new(base), if i % 2 == 0 then C.Violeta else C.Ciano, 0.15)
		animate(0.8, function(x)
			local h = height * (1 - (1 - x) ^ 4)
			beam.Size = Vector3.new(0.6 * (1 - x), h, 0.6 * (1 - x))
			beam.CFrame = CFrame.new(base + Vector3.new(0, h / 2, 0))
			beam.Transparency = x
		end, function()
			beam:Destroy()
		end)
	end
	VFX.burst(center, C.Ciano, 80, 1.3, 45)
	VFX.scribbles(center, C.Violeta, 30, 12)
end

function VFX.ignite(character: Model)
	local glove = character:FindFirstChild("PulsoAstralGlove")
	local core = glove and glove:FindFirstChild("Nucleo") :: BasePart?
	if not core then
		return
	end
	VFX.burst(core.Position, C.Ciano, 30, 0.6, 9)
	VFX.ring(core.CFrame * CFrame.Angles(0, 0, math.rad(90)), 0.2, 2.2, 0.5, C.Ciano, 0.12)
	local light = core:FindFirstChild("CoreLight") :: PointLight?
	if light then
		light.Brightness = 6
		TweenService:Create(light, TweenInfo.new(1), { Brightness = 1.6 }):Play()
	end
end

-- aura persistente: partículas, filamentos decorativos, módulos flutuantes
function VFX.aura(character: Model): (() -> ())?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	local forearm = character:FindFirstChild("RightLowerArm") :: BasePart?
	local glove = character:FindFirstChild("PulsoAstralGlove")
	local core = glove and glove:FindFirstChild("Nucleo") :: BasePart?
	if not (hand and forearm and core) then
		return nil
	end
	local quality = q()
	local made: { Instance } = {}
	local function keep<T>(x: T): T
		table.insert(made, x :: any)
		return x
	end

	local motes = keep(emitter(core, C.Ciano, 0.16, 0.9, 1.6))
	motes.Rate = 14 * quality.particles
	local ambient = keep(emitter(forearm, C.Violeta, 0.12, 1.6, 2.5))
	ambient.Rate = quality.ambient

	local beams: { Beam } = {}
	for i = 1, quality.filaments do
		local a0, a1 = keep(Instance.new("Attachment")), keep(Instance.new("Attachment"))
		local angle = i / quality.filaments * math.pi * 2
		a0.Position = Vector3.new(math.cos(angle) * 0.62, 0.35, math.sin(angle) * 0.62)
		a1.Position = Vector3.new(0.75, 0, math.sin(angle) * 0.2)
		a0.Parent, a1.Parent = forearm, hand
		local b = keep(Instance.new("Beam"))
		b.Attachment0, b.Attachment1 = a0, a1
		b.Color = sequence(if i % 2 == 0 then C.Violeta else C.Ciano)
		b.Width0, b.Width1 = 0.07, 0.03
		b.LightEmission = 1
		b.Segments = 14
		b.FaceCamera = true
		b.Parent = hand
		table.insert(beams, b)
	end

	local modules = {}
	for i = 1, 3 do
		modules[i] = keep(neon(Vector3.new(0.12, 0.26, 0.07), core.CFrame, if i == 2 then C.Violeta else C.Ouro))
	end

	if quality.highlight and glove then
		local h = keep(Instance.new("Highlight"))
		h.FillTransparency = 1
		h.OutlineColor = C.Ciano
		h.OutlineTransparency = 0.55
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = glove
	end

	local conn = RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for i, b in beams do
			b.CurveSize0 = math.sin(t * 3 + i * 1.7) * 0.8
			b.CurveSize1 = math.cos(t * 2.3 + i) * 0.8
		end
		for i, m in modules do
			local a = t * 1.8 + i * math.pi * 2 / 3
			local offset = Vector3.new(math.cos(a) * 1.05, 0.25 + math.sin(t * 2 + i) * 0.15, math.sin(a) * 1.05)
			m.CFrame = forearm.CFrame * CFrame.new(offset) * CFrame.Angles(0, -a, 0.3)
		end
	end)

	return function()
		conn:Disconnect()
		for _, x in made do
			x:Destroy()
		end
	end
end


-- Impactos de combate: linguagem visual de traços, anéis e pulsos, sem partes físicas.
function VFX.combatImpact(character: Model, combo: number, variant: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	local direction = root.CFrame.LookVector
	local point = hand.Position + direction * 0.8
	local color = if combo % 2 == 0 then C.Violeta else C.Ciano
	importedMesh("FX_HitArc", CFrame.lookAt(point, point + direction), 1 + combo * 0.08, 0.38)
	if variant == "Uppercut" then
		VFX.ring(CFrame.new(point) * CFrame.Angles(0, 0, math.rad(90)), 0.25, 2.8, 0.3, C.Ciano, 0.16)
		VFX.scribbles(point, C.Ciano, 12, 3.4)
		VFX.shockwave(point, 3.2, 0.28, C.Violeta)
	elseif variant == "Downslam" then
		local floor = CFrame.new(root.Position - Vector3.new(0, 2.6, 0))
		VFX.ring(floor, 0.7, 4.8, 0.34, C.Violeta, 0.24)
		VFX.scribbles(point, C.Ciano, 15, 4)
	else
		local cf = CFrame.lookAt(point, point + direction) * CFrame.Angles(math.rad(90), 0, 0)
		VFX.ring(cf, 0.25, 2.0 + combo * 0.45, 0.24, color, 0.14)
		VFX.scribbles(point, color, 7 + combo, 2.5 + combo * 0.25)
		VFX.burst(point, color, 10 + combo * 3, 0.35, 10 + combo * 2)
	end
	if combo == 4 then VFX.impactFrame(point) end
end

function VFX.block(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local point = root.Position + root.CFrame.LookVector * 1.4 + Vector3.new(0, 1.2, 0)
	importedMesh("FX_BlockGuard", CFrame.lookAt(point, point + root.CFrame.LookVector), 1, 0.28)
	VFX.ring(CFrame.lookAt(point, point + root.CFrame.LookVector) * CFrame.Angles(math.rad(90), 0, 0), 0.55, 1.8, 0.22, C.Ciano, 0.12)
	VFX.burst(point, C.Ciano, 10, 0.28, 7)
end

function VFX.dash(character: Model, direction: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local dir = if direction == "Back" then -root.CFrame.LookVector
		elseif direction == "Left" then -root.CFrame.RightVector
		elseif direction == "Right" then root.CFrame.RightVector
		else root.CFrame.LookVector
	local origin = root.Position - dir * 1.3 + Vector3.new(0, 0.7, 0)
	importedMesh("FX_DashRibbon", CFrame.lookAt(origin, origin + dir), 1, 0.34)
	VFX.scribbles(origin, C.Ciano, 9, 3.2)
	VFX.ring(CFrame.new(origin), 0.35, 1.5, 0.2, C.Violeta, 0.12)
end

function VFX.skillStart(character: Model, skillId: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	if skillId == "Skill4" then
		VFX.specialRise(character)
	elseif skillId == "Skill2" then
		local center = root.Position + Vector3.new(0, 1.1, 0)
		VFX.ring(CFrame.new(center), 0.4, 2.8, 0.35, C.Ciano, 0.13)
		VFX.burst(center, C.Violeta, 18, 0.3, 8)
	end
end

function VFX.skill(character: Model, skillId: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	if skillId == "Skill1" then
		importedMesh("FX_Skill1", CFrame.new(hand.Position), 1.2, 0.55)
		VFX.pulse(character, 1)
	elseif skillId == "Skill2" then
		local center = root.Position + Vector3.new(0, 1.1, 0)
		importedMesh("FX_Skill2_A", CFrame.new(center) * CFrame.Angles(math.rad(32), 0, math.rad(18)), 1.5, 0.7)
		importedMesh("FX_Skill2_B", CFrame.new(center) * CFrame.Angles(math.rad(-34), 0, math.rad(-18)), 1.8, 0.7)
		VFX.ring(CFrame.new(center), 1.2, 8, 0.48, C.Ciano, 0.2)
		VFX.ring(CFrame.new(center) * CFrame.Angles(math.rad(90), 0, math.rad(25)), 1, 6.6, 0.56, C.Violeta, 0.16)
		VFX.burst(center, C.Ciano, 35, 0.55, 15)
	elseif skillId == "Skill3" then
		importedMesh("FX_Skill3", CFrame.lookAt(hand.Position, hand.Position + root.CFrame.LookVector), 1.1, 0.45)
		VFX.dash(character, "Forward")
		VFX.shockwave(root.Position, 4.5, 0.3, C.Ciano)
		VFX.scribbles(hand.Position, C.Violeta, 18, 4)
	elseif skillId == "Skill4" then
		local center = root.Position - Vector3.new(0, 2.4, 0)
		importedMesh("FX_Skill4_Outer", CFrame.new(center), 3.0, 1.2)
		importedMesh("FX_Skill4_Inner", CFrame.new(center) * CFrame.Angles(math.rad(90), 0, 0), 2.3, 1.1)
		importedMesh("FX_Skill4_Sigil", CFrame.new(center), 2.7, 1.0)
		VFX.specialImpact(character)
	end
end

return VFX
