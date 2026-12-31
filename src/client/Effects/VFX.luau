--!strict
-- Par com StyleController: VFX.pair deve ser "pulso-clash-5".
-- Gravado junto com StyleController.luau no par pulso-clash-5.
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
VFX.pair = "pulso-clash-5"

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

local function emitter(parent: Instance, color: Color3, size: number, life: number, speed: number, texture: string?): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = texture or EffectsConfig.texture("Spark")
	e.Color = sequence(color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.1, 1)
	e.Lifetime = NumberRange.new(life * 0.6, life)
	e.Speed = NumberRange.new(speed * 0.4, speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 0.35
	e.LightInfluence = 0.25
	e.ZOffset = 1.4
	e.Drag = 3
	e.Rate = 0
	e.Rotation = NumberRange.new(0, 359)
	e.Parent = parent
	return e
end

local function dustEmitter(parent: Instance, color: Color3, size: number): ParticleEmitter
	local e = emitter(parent, color, size, 0.55, 10, EffectsConfig.texture("Dirt"))
	e.LightEmission = 0
	e.LightInfluence = 0.6
	e.Drag = 6
	e.Acceleration = Vector3.new(0, 4, 0)
	e.SpreadAngle = Vector2.new(50, 50)
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	return e
end

function VFX.burst(position: Vector3, color: Color3, count: number, size: number, speed: number)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), color, 1)
	emitter(holder, color, size, 0.8, speed, EffectsConfig.texture("Sparks")):Emit(math.ceil(count * q().particles))
	emitter(holder, color, size * 0.7, 0.35, speed * 0.4, EffectsConfig.texture("Glow")):Emit(math.ceil(count * 0.25 * q().particles))
	Debris:AddItem(holder, 1.2)
end

function VFX.fracture(position: Vector3, color: Color3?)
	local tint = color or C.Concreto
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), tint, 1)
	dustEmitter(holder, C.Poeira, 1.1):Emit(math.ceil(10 * q().particles))
	emitter(holder, tint, 0.35, 0.45, 16, EffectsConfig.texture("Dirt")):Emit(math.ceil(8 * q().particles))
	emitter(holder, C.Concreto, 1.3, 0.5, 5, EffectsConfig.texture("Smoke")):Emit(math.ceil(5 * q().particles))
	local rng = Random.new()
	for _ = 1, math.ceil(5 * q().particles) do
		local chip = neon(Vector3.new(rng:NextNumber(0.12, 0.28), rng:NextNumber(0.08, 0.18), rng:NextNumber(0.14, 0.32)), CFrame.new(position), tint, 0.05)
		chip.Material = Enum.Material.Concrete
		local dest = position + rng:NextUnitVector() * rng:NextNumber(1.4, 3.6) + Vector3.new(0, rng:NextNumber(0.4, 1.6), 0)
		TweenService:Create(chip, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(dest) * CFrame.Angles(rng:NextNumber(), rng:NextNumber(), rng:NextNumber()),
			Transparency = 1,
		}):Play()
		Debris:AddItem(chip, 0.45)
	end
	Debris:AddItem(holder, 1.1)
end

function VFX.dashDust(position: Vector3, direction: Vector3)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), C.Poeira, 1)
	local dust = dustEmitter(holder, C.Poeira, 0.9)
	dust.EmissionDirection = Enum.NormalId.Front
	dust.SpreadAngle = Vector2.new(28, 18)
	holder.CFrame = CFrame.lookAt(position, position + direction)
	dust:Emit(math.ceil(8 * q().particles))
	emitter(holder, C.Concreto, 0.22, 0.28, 10, EffectsConfig.texture("Dirt")):Emit(math.ceil(5 * q().particles))
	emitter(holder, C.Poeira, 0.7, 0.4, 4, EffectsConfig.texture("Smoke")):Emit(math.ceil(3 * q().particles))
	Debris:AddItem(holder, 0.8)
end

function VFX.craterDust(position: Vector3)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), C.Poeira, 1)
	dustEmitter(holder, C.Poeira, 1.6):Emit(math.ceil(16 * q().particles))
	emitter(holder, C.Concreto, 0.4, 0.4, 18, EffectsConfig.texture("Dirt")):Emit(math.ceil(12 * q().particles))
	emitter(holder, C.Preto, 1.4, 0.35, 3, EffectsConfig.texture("Scorch")):Emit(math.ceil(4 * q().particles))
	emitter(holder, C.Concreto, 1.8, 0.7, 4, EffectsConfig.texture("Smoke")):Emit(math.ceil(6 * q().particles))
	Debris:AddItem(holder, 1.4)
end

function VFX.scratch(position: Vector3, direction: Vector3?)
	local look = if direction and direction.Magnitude > 0.05 then direction.Unit else Vector3.new(0, 0, -1)
	local floor = Vector3.new(position.X, position.Y - 2.4, position.Z)
	for i = 1, 3 do
		local mark = neon(Vector3.new(0.08, 0.04, 1.6 + i * 0.35), CFrame.lookAt(floor, floor + look) * CFrame.new((i - 2) * 0.22, 0, 0), C.Concreto, 0.15)
		mark.Material = Enum.Material.Slate
		TweenService:Create(mark, TweenInfo.new(1.4), { Transparency = 1 }):Play()
		Debris:AddItem(mark, 1.5)
	end
end

function VFX.blockGuard(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local origin = root.Position + root.CFrame.LookVector * 1.6 + Vector3.new(0, 0.4, 0)
	local holder = neon(Vector3.one * 0.1, CFrame.new(origin), C.Poeira, 1)
	emitter(holder, C.Faisca, 0.16, 0.14, 8, EffectsConfig.texture("Spark")):Emit(math.ceil(4 * q().particles))
	dustEmitter(holder, C.Poeira, 0.55):Emit(math.ceil(4 * q().particles))
	Debris:AddItem(holder, 0.45)
end

function VFX.landDust(position: Vector3)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position), C.Poeira, 1)
	dustEmitter(holder, C.Poeira, 0.85):Emit(math.ceil(7 * q().particles))
	emitter(holder, C.Concreto, 0.2, 0.28, 9, EffectsConfig.texture("Dirt")):Emit(math.ceil(5 * q().particles))
	Debris:AddItem(holder, 0.7)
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

-- disco baixo de impacto, sem bolha holografica
function VFX.shockwave(position: Vector3, radius: number, duration: number, color: Color3)
	local p = neon(Vector3.new(0.2, radius * 0.15, radius * 0.15), CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)), color, 0.35)
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.SmoothPlastic
	TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.08, radius * 2, radius * 2), Transparency = 1 }):Play()
	Debris:AddItem(p, duration + 0.1)
end

-- traços "desenhados" que saltam do ponto
function VFX.scribbles(position: Vector3, color: Color3, count: number, length: number)
	local n = math.ceil(count * q().particles)
	for i = 1, n do
		local dir = Random.new():NextUnitVector()
		local p = neon(Vector3.new(0.12, 0.12, length * 0.2), CFrame.lookAt(position, position + dir), if i % 2 == 0 then color else C.Branco)
		TweenService:Create(p, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
			CFrame = p.CFrame * CFrame.new(0, 0, -length * 0.7),
			Size = Vector3.new(0.02, 0.02, length * 0.7),
			Transparency = 1,
		}):Play()
		Debris:AddItem(p, 0.28)
	end
end

local function solid(size: Vector3, cf: CFrame, color: Color3, transparency: number?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Transparency = transparency or 0.15
	p.Parent = folder()
	return p
end

local function lookOf(direction: Vector3?): Vector3
	if direction and direction.Magnitude > 0.05 then
		return direction.Unit
	end
	return Vector3.new(0, 0, -1)
end

local function slashEmitter(parent: Instance, color: Color3, size: number, life: number, speed: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = EffectsConfig.texture("Slash")
	e.Color = ColorSequence.new(C.Branco, color)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, size * 0.15),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.55, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(life * 0.55, life)
	e.Speed = NumberRange.new(speed * 0.45, speed)
	e.SpreadAngle = Vector2.new(16, 22)
	e.EmissionDirection = Enum.NormalId.Front
	e.LightEmission = 0.7
	e.LightInfluence = 0
	e.ZOffset = 1.2
	e.Drag = 4
	e.Rate = 0
	e.Rotation = NumberRange.new(-18, 18)
	e.Parent = parent
	return e
end

local function moteEmitter(parent: Instance, color: Color3, size: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = EffectsConfig.texture("Flare")
	e.Color = ColorSequence.new(color, C.Branco)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0.2, 1)
	e.Lifetime = NumberRange.new(0.18, 0.32)
	e.Speed = NumberRange.new(0.2, 0.8)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 0.85
	e.LightInfluence = 0
	e.Rate = 0
	e.Parent = parent
	return e
end

local function followEmitter(parent: Instance, texture: string, color: Color3, size: number, life: number, speed: number, spread: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = texture
	e.Color = ColorSequence.new(color, C.Branco)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0.15, 1)
	e.Lifetime = NumberRange.new(life * 0.7, life)
	e.Speed = NumberRange.new(speed * 0.4, speed)
	e.SpreadAngle = Vector2.new(spread, spread)
	e.LightEmission = 0.8
	e.LightInfluence = 0
	e.Rate = 0
	e.Parent = parent
	return e
end

-- energia entra na luva; degraus visiveis enquanto a carga sobe
function VFX.gather(getPosition: () -> Vector3, duration: number, alive: () -> boolean)
	local start = os.clock()
	local rng = Random.new()
	task.spawn(function()
		local core = solid(Vector3.one * 0.22, CFrame.new(getPosition()), C.Grafite, 0.35, Enum.PartType.Ball)
		local light = Instance.new("PointLight")
		light.Color = C.Violeta
		light.Brightness = 0.4
		light.Range = 4.5
		light.Parent = core
		local glow = followEmitter(core, EffectsConfig.texture("Flare"), C.Violeta, 0.22, 0.2, 0.3, 180)
		glow.Rate = 10
		local swirl = followEmitter(core, EffectsConfig.texture("Twirl"), C.Ciano, 0.34, 0.28, 0.15, 40)
		swirl.Rate = 4
		swirl.RotSpeed = NumberRange.new(-80, 80)
		local lastStep = -1
		while os.clock() - start < duration and alive() and core.Parent do
			local alpha = math.clamp((os.clock() - start) / math.max(duration, 0.01), 0, 1)
			local step = if alpha >= 0.82 then 3 elseif alpha >= 0.52 then 2 elseif alpha >= 0.24 then 1 else 0
			local pos = getPosition()
			core.Size = Vector3.one * (0.2 + step * 0.08)
			core.CFrame = CFrame.new(pos)
			core.Color = if step >= 3 then C.Branco elseif step >= 2 then C.Ciano elseif step >= 1 then C.Violeta else C.Grafite
			core.Transparency = 0.28 - step * 0.05
			light.Color = if step >= 2 then C.Ciano else C.Violeta
			light.Brightness = 0.55 + step * 0.4
			light.Range = 4 + step
			glow.Rate = 8 + step * 5
			glow.Color = ColorSequence.new(if step >= 2 then C.Ciano else C.Violeta, C.Branco)
			swirl.Rate = 3 + step
			if step > lastStep then
				lastStep = step
				glow:Emit(4 + step)
				swirl:Emit(2)
			end
			local pulls = math.max(1, math.floor((2 + step) * q().particles))
			for _ = 1, pulls do
				local from = rng:NextUnitVector() * rng:NextNumber(1.3, 2.4)
				local mote = solid(Vector3.one * 0.06, CFrame.new(pos + from), C.Branco, 1)
				local spark = followEmitter(mote, EffectsConfig.texture("Flare"), if rng:NextNumber() > 0.45 then C.Ciano else C.Violeta, 0.12, 0.2, 0.1, 20)
				spark:Emit(1)
				animate(0.2, function(a)
					if not mote.Parent then
						return
					end
					local target = getPosition()
					mote.CFrame = CFrame.new(target + from * (1 - a * a))
				end, function()
					mote:Destroy()
				end)
			end
			task.wait(0.08)
		end
		glow.Enabled = false
		swirl.Enabled = false
		if core.Parent then
			core:Destroy()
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

function VFX.trail(character: Model, duration: number, limbName: string?)
	local hand = character:FindFirstChild(limbName or "RightHand")
	if not hand then
		return
	end
	for i, color in { C.Ciano, C.Violeta } do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.2 - i * 0.2, -0.55)
		a1.Position = Vector3.new(0, 0.1 - i * 0.2, 0.55)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Color = sequence(color)
		t.Transparency = NumberSequence.new(0.15, 1)
		t.Lifetime = 0.12
		t.LightEmission = 0.4
		a0.Parent, a1.Parent, t.Parent = hand, hand, hand
		task.delay(duration, function()
			t.Enabled = false
		end)
		for _, inst in { a0, a1, t } :: { Instance } do
			Debris:AddItem(inst, duration + 0.4)
		end
	end
end

-- deslocamento de ar do golpe (sai na frente do personagem)
function VFX.swing(character: Model, combo: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local dir = root.CFrame.LookVector
	local side = if combo == 2 then 0.7 elseif combo == 4 then 0 else -0.7
	local limbName = if combo == 4 then "RightFoot" elseif combo == 2 then "RightHand" else "LeftHand"
	local limb = character:FindFirstChild(limbName)
	local origin = if limb and limb:IsA("BasePart") then limb.Position else root.Position + dir * 2
	local at = origin + dir * 1.4 + root.CFrame.RightVector * side * 0.2
	local holder = neon(Vector3.one * 0.1, CFrame.new(at), C.Poeira, 1)
	dustEmitter(holder, C.Poeira, 0.7):Emit(math.ceil(6 * q().particles))
	emitter(holder, C.Concreto, 0.22, 0.28, 10, EffectsConfig.texture("Dirt")):Emit(math.ceil(4 * q().particles))
	emitter(holder, C.Faisca, 0.18, 0.18, 12, EffectsConfig.texture("Slash")):Emit(math.ceil(5 * q().particles))
	Debris:AddItem(holder, 0.7)
	VFX.scratch(root.Position, dir)
	if combo == 4 then
		VFX.ring(CFrame.new(root.Position - Vector3.new(0, 2.5, 0)), 1.4, 5.5, 0.22, C.Poeira, 0.18)
		VFX.scratch(root.Position, dir)
		VFX.landDust(root.Position - Vector3.new(0, 2.6, 0))
	end
end

local function dmgNumber(position: Vector3, text: string, color: Color3, size: number)
	local holder = neon(Vector3.one * 0.1, CFrame.new(position + Vector3.new(math.random() * 2 - 1, 2, 0)), color, 1)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 40)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = size
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.2
	label.Text = text
	label.Parent = gui
	gui.Parent = holder
	TweenService:Create(holder, TweenInfo.new(0.7), { Position = holder.Position + Vector3.new(0, 1.6, 0) }):Play()
	Debris:AddItem(holder, 0.7)
end

-- impacto em camadas: flash curto, faisca, poeira e numero de dano
local function pulseKind(kind: string): boolean
	return kind == "Pulse1" or kind == "Pulse2" or kind == "Pulse3" or kind == "Pulse4" or kind == "Punch" or kind == "Echo" or kind == "Flash" or kind == "Extender" or kind == "ExtenderRepeat" or kind == "Counter"
end

local function pulseWeight(kind: string): number
	if kind == "Flash" or kind == "Extender" or kind == "Counter" then
		return 1.4
	elseif kind == "Echo" or kind == "Pulse4" or kind == "ExtenderRepeat" then
		return 1.2
	elseif kind == "Punch" or kind == "Pulse3" then
		return 1.05
	elseif kind == "Pulse2" then
		return 0.95
	end
	return 0.88
end

local function contactFlash(holder: BasePart, tint: Color3, weight: number)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PulsoContato"
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Size = UDim2.fromScale(1.05 * weight, 1.05 * weight)
	gui.Parent = holder
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = EffectsConfig.texture("Flare")
	img.ImageColor3 = C.Branco
	img.ImageTransparency = 0.02
	img.Parent = gui
	local rim = Instance.new("ImageLabel")
	rim.BackgroundTransparency = 1
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.fromScale(0.5, 0.5)
	rim.Size = UDim2.fromScale(0.55, 0.55)
	rim.Image = EffectsConfig.texture("Twirl")
	rim.ImageColor3 = tint
	rim.ImageTransparency = 0.2
	rim.Parent = gui
	task.delay(0.045, function()
		if img.Parent then
			TweenService:Create(img, TweenInfo.new(0.07), { ImageTransparency = 1 }):Play()
		end
		if rim.Parent then
			TweenService:Create(rim, TweenInfo.new(0.08), { ImageTransparency = 1 }):Play()
		end
	end)
	Debris:AddItem(gui, 0.15)
end

local function fadeBeam(beam: Beam, duration: number)
	local start = os.clock()
	task.spawn(function()
		while beam.Parent and os.clock() - start < duration do
			local a = (os.clock() - start) / duration
			beam.Transparency = NumberSequence.new(0.08 + a * 0.92)
			task.wait()
		end
		if beam.Parent then
			beam:Destroy()
		end
	end)
end

local function directionalBeam(at: CFrame, tint: Color3, length: number, width: number, life: number)
	local from = solid(Vector3.one * 0.06, at, tint, 1)
	local to = solid(Vector3.one * 0.06, at * CFrame.new(0, 0, -length), tint, 1)
	local a0 = Instance.new("Attachment")
	local a1 = Instance.new("Attachment")
	a0.Parent = from
	a1.Parent = to
	local beam = Instance.new("Beam")
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Texture = EffectsConfig.texture("Flare")
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureSpeed = 0
	beam.Color = ColorSequence.new(C.Branco, tint)
	beam.Transparency = NumberSequence.new(0.05)
	beam.Width0 = width
	beam.Width1 = width * 0.18
	beam.FaceCamera = true
	beam.LightEmission = 0.85
	beam.LightInfluence = 0
	beam.Parent = from
	fadeBeam(beam, life)
	Debris:AddItem(from, life + 0.04)
	Debris:AddItem(to, life + 0.04)
end

local function slashMark(at: CFrame, tint: Color3, size: number, life: number)
	local holder = solid(Vector3.one * 0.06, at, tint, 1)
	local mark = Instance.new("ParticleEmitter")
	mark.Texture = EffectsConfig.texture("Slash")
	mark.Color = ColorSequence.new(C.Branco, tint)
	mark.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, size * 0.55),
	})
	mark.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(0.55, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	mark.Lifetime = NumberRange.new(life * 0.85, life)
	mark.Speed = NumberRange.new(0.4, 0.8)
	mark.SpreadAngle = Vector2.new(4, 6)
	mark.EmissionDirection = Enum.NormalId.Front
	mark.Orientation = Enum.ParticleOrientation.VelocityParallel
	mark.Rotation = NumberRange.new(80, 100)
	mark.LightEmission = 0.75
	mark.LightInfluence = 0
	mark.Rate = 0
	mark.Parent = holder
	mark:Emit(2)
	Debris:AddItem(holder, life + 0.08)
end

local function sparkBurst(at: CFrame, tint: Color3, weight: number, count: number)
	local holder = solid(Vector3.one * 0.08, at, tint, 1)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = EffectsConfig.texture("Spark")
	sparks.Color = ColorSequence.new(C.Branco, tint)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22 * weight),
		NumberSequenceKeypoint.new(1, 0.03),
	})
	sparks.Transparency = NumberSequence.new(0.04, 1)
	sparks.Lifetime = NumberRange.new(0.08, 0.16)
	sparks.Speed = NumberRange.new(11 * weight, 18 * weight)
	sparks.SpreadAngle = Vector2.new(12, 16)
	sparks.EmissionDirection = Enum.NormalId.Front
	sparks.Orientation = Enum.ParticleOrientation.VelocityParallel
	sparks.LightEmission = 0.85
	sparks.LightInfluence = 0
	sparks.Drag = 5
	sparks.Rate = 0
	sparks.Parent = holder
	sparks:Emit(count)
	local slash = slashEmitter(holder, tint, 0.32 * weight, 0.12, 12 * weight)
	slash.Orientation = Enum.ParticleOrientation.VelocityParallel
	slash:Emit(math.max(1, math.floor(count * 0.4)))
	Debris:AddItem(holder, 0.28)
end

local function lowDust(position: Vector3)
	local dustHolder = solid(Vector3.one * 0.08, CFrame.new(position.X, position.Y - 2.15, position.Z), C.Poeira, 1)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = EffectsConfig.texture("Dirt")
	dust.Color = ColorSequence.new(C.Poeira, C.Concreto)
	dust.Size = NumberSequence.new(0.28, 0.55)
	dust.Transparency = NumberSequence.new(0.38, 1)
	dust.Lifetime = NumberRange.new(0.18, 0.28)
	dust.Speed = NumberRange.new(1.6, 3.6)
	dust.SpreadAngle = Vector2.new(55, 10)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.LightEmission = 0
	dust.Rate = 0
	dust.Parent = dustHolder
	dust:Emit(math.ceil(5 * q().particles))
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = EffectsConfig.texture("Smoke")
	smoke.Color = ColorSequence.new(C.Concreto, C.Poeira)
	smoke.Size = NumberSequence.new(0.35, 0.7)
	smoke.Transparency = NumberSequence.new(0.55, 1)
	smoke.Lifetime = NumberRange.new(0.2, 0.3)
	smoke.Speed = NumberRange.new(0.6, 1.4)
	smoke.SpreadAngle = Vector2.new(40, 8)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.LightEmission = 0
	smoke.Rate = 0
	smoke.Parent = dustHolder
	smoke:Emit(2)
	Debris:AddItem(dustHolder, 0.4)
end

function VFX.pulseMark(position: Vector3, direction: Vector3?, kind: string, blocked: boolean)
	local look = lookOf(direction)
	local weight = pulseWeight(kind)
	local heavy = kind == "Pulse4" or kind == "Echo" or kind == "Flash" or kind == "Extender" or kind == "Counter"
	local tint = if kind == "Pulse2" or kind == "Echo" or kind == "Counter" then C.Violeta else C.Ciano
	local at = CFrame.lookAt(position, position + look)
	local flash = solid(Vector3.one * 0.16, at, C.Branco, 1)
	contactFlash(flash, tint, if blocked then weight * 0.8 else math.min(weight, 1.15))
	local light = Instance.new("PointLight")
	light.Color = C.Branco
	light.Brightness = 1.8 * weight
	light.Range = 6
	light.Parent = flash
	TweenService:Create(light, TweenInfo.new(0.08), { Brightness = 0 }):Play()
	Debris:AddItem(flash, 0.15)
	if blocked then
		slashMark(at * CFrame.Angles(0, math.rad(90), 0), C.Branco, 1.15 * weight, 0.12)
		sparkBurst(at, C.Branco, weight * 0.75, math.ceil(4 * q().particles))
		return
	end
	local reach = (if heavy then 2.15 else 1.55) * math.min(weight, 1.2)
	slashMark(at, tint, (if heavy then 1.7 else 1.35) * math.min(weight, 1.15), 0.13)
	directionalBeam(at, tint, reach, 0.42 * math.min(weight, 1.15), 0.11)
	sparkBurst(at, tint, math.min(weight, 1.15), math.ceil((if heavy then 7 else 5) * q().particles))
	if heavy then
		lowDust(position)
	end
end

function VFX.hit(position: Vector3, kind: string, damage: number, blocked: boolean, direction: Vector3?, astral: boolean?)
	if astral and pulseKind(kind) then
		VFX.pulseMark(position, direction, kind, blocked)
		if blocked then
			dmgNumber(position, `DEFENDIDO {damage}`, C.Branco, 16)
		elseif kind == "Flash" then
			dmgNumber(position, `FENDA NEGRA! {damage}`, C.Ouro, 30)
		else
			dmgNumber(position, tostring(damage), if kind == "Pulse4" or kind == "Echo" or kind == "Extender" or kind == "Counter" then C.Ouro else C.Branco, if kind == "Pulse4" or kind == "Extender" or kind == "Counter" then 24 else 18)
		end
		return
	end
	if blocked then
		VFX.burst(position, C.Branco, 10, 0.28, 12)
		local holder = neon(Vector3.one * 0.1, CFrame.new(position), C.Branco, 1)
		emitter(holder, C.Branco, 0.22, 0.16, 10, EffectsConfig.texture("Spark")):Emit(math.ceil(6 * q().particles))
		dustEmitter(holder, C.Poeira, 0.6):Emit(math.ceil(4 * q().particles))
		VFX.scratch(position)
		Debris:AddItem(holder, 0.5)
		dmgNumber(position, `DEFENDIDO {damage}`, C.Branco, 16)
		return
	end
	if kind == "Flash" then
		VFX.impactFrame(position)
		VFX.burst(position, C.Vermelho, 18, 0.55, 20)
		VFX.shockwave(position, 12, 0.35, C.Vermelho)
		VFX.fracture(position, C.Concreto)
		VFX.scratch(position)
		VFX.landDust(position - Vector3.new(0, 2.2, 0))
		dmgNumber(position, `FENDA NEGRA! {damage}`, C.Vermelho, 30)
		return
	end
	local gravity = kind == "Arrasto" or kind == "Cratera" or kind == "Orbe" or kind == "Colapso" or kind == "ColapsoTick" or kind == "Destroco"
	if gravity then
		local holder = neon(Vector3.one * 0.1, CFrame.new(position), C.Violeta, 1)
		emitter(holder, C.Violeta, 0.55, 0.4, 10, EffectsConfig.texture("Twirl")):Emit(math.ceil(10 * q().particles))
		emitter(holder, C.Preto, 1.2, 0.28, 2, EffectsConfig.texture("Magic")):Emit(2)
		emitter(holder, C.Violeta, 0.28, 0.22, 14, EffectsConfig.texture("Spark")):Emit(math.ceil(12 * q().particles))
		dustEmitter(holder, C.Poeira, 0.9):Emit(math.ceil(6 * q().particles))
		emitter(holder, C.Concreto, 0.24, 0.3, 12, EffectsConfig.texture("Dirt")):Emit(math.ceil(5 * q().particles))
		Debris:AddItem(holder, 0.9)
		VFX.ring(CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0), 0.3, 3.4, 0.22, C.Preto, 0.14)
		if kind == "Destroco" or kind == "Cratera" or kind == "Colapso" then
			VFX.fracture(position, C.Concreto)
			VFX.scratch(position)
		end
		dmgNumber(position, tostring(damage), C.Violeta, 20)
		return
	end
	local heavy = kind == "Pulse4" or kind == "Echo" or kind == "Upper" or kind == "Ender" or kind == "Extender" or kind == "Counter" or kind == "Starter"
	local holder = neon(Vector3.one * 0.12, CFrame.new(position), C.Faisca, 1)
	local flash = emitter(holder, C.Branco, if heavy then 1.6 else 0.9, 0.08, 2)
	flash.LightEmission = 1
	flash:Emit(1)
	emitter(holder, C.Faisca, if heavy then 0.32 else 0.2, 0.22, if heavy then 22 else 14, EffectsConfig.texture("Spark")):Emit(math.ceil((if heavy then 16 else 8) * q().particles))
	emitter(holder, C.Branco, if heavy then 1.8 else 1.1, 0.16, 1, EffectsConfig.texture("Slash")):Emit(1)
	dustEmitter(holder, C.Poeira, if heavy then 1.1 else 0.7):Emit(math.ceil((if heavy then 8 else 4) * q().particles))
	emitter(holder, C.Concreto, 0.2, 0.3, 12, EffectsConfig.texture("Dirt")):Emit(math.ceil((if heavy then 7 else 3) * q().particles))
	if not heavy then
		VFX.scratch(position)
	end
	if heavy then
		emitter(holder, C.Ambar, 1.1, 0.28, 4, EffectsConfig.texture("Scorch")):Emit(math.ceil(3 * q().particles))
		VFX.scribbles(position, C.Poeira, 8, 4)
		VFX.scratch(position)
		local scorch = neon(Vector3.new(2.4, 0.05, 2.4), CFrame.new(position.X, position.Y - 2.35, position.Z), C.Preto, 0.25)
		scorch.Material = Enum.Material.Slate
		TweenService:Create(scorch, TweenInfo.new(2.2), { Transparency = 1 }):Play()
		Debris:AddItem(scorch, 2.3)
	end
	task.delay(0.04, function()
		if holder.Parent then
			dustEmitter(holder, C.Poeira, if heavy then 1.3 else 0.8):Emit(math.ceil((if heavy then 10 else 5) * q().particles))
			emitter(holder, C.Concreto, if heavy then 1.6 else 1.0, 0.45, 6, EffectsConfig.texture("ExplosionSmoke")):Emit(math.ceil((if heavy then 8 else 4) * q().particles))
		end
	end)
	local light = Instance.new("PointLight")
	light.Color = if heavy then C.Ambar else C.Faisca
	light.Brightness = if heavy then 6 else 3
	light.Range = if heavy then 12 else 8
	light.Parent = holder
	TweenService:Create(light, TweenInfo.new(0.28), { Brightness = 0 }):Play()
	Debris:AddItem(holder, 0.9)
	VFX.ring(CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0), 0.25, if heavy then 4.2 else 2.1, 0.18, C.Poeira, 0.12)
	if heavy then
		VFX.impactFrame(position)
	end
	dmgNumber(position, tostring(damage), if heavy then C.Ouro else C.Branco, if heavy then 24 else 18)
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

local CORES = { "Nucleo", "Nucleo_E" }

local function cores(character: Model): { BasePart }
	local list: { BasePart } = {}
	local glove = character:FindFirstChild("PulsoAstralGlove") or character:FindFirstChild("MantoNuloSkin")
	for _, name in CORES do
		local core = glove and glove:FindFirstChild(name)
		if core and core:IsA("BasePart") then
			table.insert(list, core)
		end
	end
	return list
end

function VFX.ignite(character: Model)
	local mantle = character:FindFirstChild("MantoNuloSkin") ~= nil
	local tint = if mantle then C.Violeta else C.Ciano
	for _, core in cores(character) do
		VFX.burst(core.Position, tint, 24, 0.5, 9)
		VFX.ring(core.CFrame * CFrame.Angles(0, 0, math.rad(90)), 0.2, 1.8, 0.45, tint, 0.1)
		local light = core:FindFirstChild("CoreLight") :: PointLight?
		if light then
			light.Brightness = 6
			TweenService:Create(light, TweenInfo.new(1), { Brightness = 1.2 }):Play()
		end
	end
end

-- aura persistente: brasas de energia nos dois núcleos
function VFX.aura(character: Model): (() -> ())?
	local list = cores(character)
	if #list < 2 then
		return nil
	end
	local made: { Instance } = {}
	for _, core in list do
		local mantle = character:FindFirstChild("MantoNuloSkin") ~= nil
		local motes = emitter(core, if mantle then C.Violeta else C.Ciano, 0.22, 0.6, 1.2, EffectsConfig.texture(if mantle then "Twirl" else "Flare"))
		motes.Rate = 10 * q().particles
		motes.Acceleration = Vector3.new(0, if mantle then -2 else 4, 0)
		table.insert(made, motes)
		local dark = emitter(core, if mantle then C.Preto else C.Violeta, 0.35, 0.45, 0.8, EffectsConfig.texture(if mantle then "Magic" else "Spark"))
		dark.Rate = q().ambient
		dark.Acceleration = Vector3.new(0, if mantle then -1 else 3, 0)
		table.insert(made, dark)
	end
	return function()
		for _, x in made do
			x:Destroy()
		end
	end
end

function VFX.gravityPull(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local origin = root.Position + look * 8 + Vector3.new(0, 1, 0)
	VFX.burst(origin, C.Violeta, 22, 0.45, 10)
	VFX.ring(CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90)), 4, 1.2, 0.35, C.Preto, 0.18)
	VFX.fracture(origin, C.Concreto)
	VFX.landDust(root.Position - Vector3.new(0, 2.6, 0) + look * 4)
	for i = 1, math.ceil(10 * q().particles) do
		local start = origin + Vector3.new(math.cos(i) * 6, (i % 3) - 1, math.sin(i) * 6)
		local p = neon(Vector3.one * 0.28, CFrame.new(start), if i % 2 == 0 then C.Violeta else C.Preto, 0.1)
		TweenService:Create(p, TweenInfo.new(0.32), { CFrame = CFrame.new(root.Position + look * 3), Transparency = 1 }):Play()
		Debris:AddItem(p, 0.35)
	end
end

function VFX.gravityCrater(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local origin = root.Position + look * 8
	VFX.shockwave(origin, 14, 0.45, C.Violeta)
	VFX.ring(CFrame.new(origin - Vector3.new(0, 2.6, 0)), 1, 14, 0.5, C.Preto, 0.28)
	VFX.burst(origin, C.Poeira, 28, 0.9, 18)
	VFX.craterDust(origin)
	VFX.scratch(origin, look)
end

function VFX.gravityOrb(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local origin = root.Position + look * 3 + Vector3.new(0, 1.1, 0)
	VFX.burst(origin, C.Violeta, 18, 0.4, 12)
	VFX.ring(CFrame.new(origin) * CFrame.Angles(0, math.rad(90), 0), 0.4, 2.4, 0.28, C.Preto, 0.12)
	VFX.landDust(root.Position - Vector3.new(0, 2.6, 0))
	local holder = neon(Vector3.one * 0.1, CFrame.new(origin), C.Violeta, 1)
	emitter(holder, C.Violeta, 0.7, 0.45, 2, EffectsConfig.texture("Twirl")):Emit(math.ceil(6 * q().particles))
	emitter(holder, C.Preto, 0.9, 0.35, 1, EffectsConfig.texture("Magic")):Emit(2)
	Debris:AddItem(holder, 0.8)
end

local function limbOf(character: Model, combo: number): BasePart?
	local name = if combo == 4 then "RightFoot" elseif combo == 2 then "RightHand" else "LeftHand"
	local limb = character:FindFirstChild(name)
	return if limb and limb:IsA("BasePart") then limb else nil
end

local function pulsePath(character: Model, combo: number): (Vector3, Vector3)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local look = if root then root.CFrame.LookVector else Vector3.new(0, 0, -1)
	local right = if root then root.CFrame.RightVector else Vector3.new(1, 0, 0)
	local up = Vector3.yAxis
	if combo == 1 then
		return look, look
	elseif combo == 2 then
		return (look + right * 0.28).Unit, look
	elseif combo == 3 then
		return (look - right * 0.55 + up * 0.12).Unit, (look - right * 0.2).Unit
	end
	return (look + right * 0.85).Unit, look
end

function VFX.pulseTrail(character: Model, combo: number, duration: number)
	local limb = limbOf(character, combo)
	if not limb then
		return
	end
	local tint = if combo == 2 or combo == 4 then C.Violeta else C.Ciano
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	local span = if combo == 3 or combo == 4 then 0.72 else 0.48
	a0.Position = Vector3.new(0, 0.12, -span)
	a1.Position = Vector3.new(0, -0.08, span * 0.35)
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a0, a1
	trail.Texture = EffectsConfig.texture("Slash")
	trail.TextureMode = Enum.TextureMode.Stretch
	trail.Color = ColorSequence.new(C.Branco, tint)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(1, 0.08),
	})
	trail.Lifetime = if combo >= 3 then 0.16 else 0.11
	trail.LightEmission = 0.7
	trail.FaceCamera = true
	a0.Parent, a1.Parent, trail.Parent = limb, limb, limb
	task.delay(duration, function()
		trail.Enabled = false
	end)
	for _, inst in { a0, a1, trail } :: { Instance } do
		Debris:AddItem(inst, duration + 0.28)
	end
end

function VFX.pulseSwing(character: Model, combo: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local path, hitDir = pulsePath(character, combo)
	local limb = limbOf(character, combo)
	local origin = if limb then limb.Position else root.Position + hitDir * 2
	local at = CFrame.lookAt(origin + path * 1.05, origin + path * 2.2)
	local tint = if combo == 2 or combo == 4 then C.Violeta else C.Ciano
	local length = if combo == 1 then 1.45 elseif combo == 2 then 1.7 else 2.05
	slashMark(at, tint, if combo >= 3 then 1.45 else 1.2, 0.12)
	directionalBeam(at, tint, length, 0.28, 0.1)
	local holder = solid(Vector3.one * 0.08, at, tint, 1)
	slashEmitter(holder, tint, 0.26, 0.11, 11):Emit(math.ceil(3 * q().particles))
	Debris:AddItem(holder, 0.28)
end

function VFX.releaseShot(character: Model, power: number, flight: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local look = lookOf(root.CFrame.LookVector * Vector3.new(1, 0, 1))
	local hand = character:FindFirstChild("RightHand")
	local origin = if hand and hand:IsA("BasePart") then hand.Position else root.Position + look * 2 + Vector3.new(0, 1, 0)
	local scale = 0.7 + math.clamp(power, 0, 1) * 0.55
	local launch = CFrame.lookAt(origin, origin + look)
	local burst = solid(Vector3.one * 0.16, launch, C.Branco, 1)
	contactFlash(burst, C.Ciano, math.min(1.05 * scale, 1.2))
	slashMark(launch, C.Ciano, 1.25 * scale, 0.12)
	directionalBeam(launch, C.Ciano, 1.7 * scale, 0.38, 0.1)
	sparkBurst(launch, C.Ciano, math.min(scale, 1.1), math.ceil(6 * q().particles))
	Debris:AddItem(burst, 0.16)

	local shell = solid(Vector3.one * (0.82 * scale), CFrame.new(origin), C.Violeta, 0.48, Enum.PartType.Ball)
	local core = solid(Vector3.one * (0.38 * scale), CFrame.new(origin), C.Branco, 0.08, Enum.PartType.Ball)
	local light = Instance.new("PointLight")
	light.Color = C.Ciano
	light.Brightness = 1.3 + power
	light.Range = 6.5
	light.Parent = core
	local glow = followEmitter(core, EffectsConfig.texture("Flare"), C.Ciano, 0.28 * scale, 0.16, 0.4, 180)
	glow.Rate = 18
	local skin = followEmitter(shell, EffectsConfig.texture("Twirl"), C.Violeta, 0.42 * scale, 0.2, 0.2, 30)
	skin.Rate = 8
	skin.RotSpeed = NumberRange.new(-120, 120)
	local back0, back1 = Instance.new("Attachment"), Instance.new("Attachment")
	back0.Position = Vector3.new(0, 0.1, 0.16)
	back1.Position = Vector3.new(0, -0.1, 0.16)
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = back0, back1
	trail.Texture = EffectsConfig.texture("Flare")
	trail.TextureMode = Enum.TextureMode.Stretch
	trail.Color = ColorSequence.new(C.Ciano, C.Violeta)
	trail.Transparency = NumberSequence.new(0.18, 1)
	trail.Lifetime = 0.12
	trail.WidthScale = NumberSequence.new(0.55, 0.04)
	trail.LightEmission = 0.65
	back0.Parent, back1.Parent, trail.Parent = core, core, core

	local anchor = solid(Vector3.one * 0.06, CFrame.new(origin), C.Ciano, 1)
	local beam0 = Instance.new("Attachment")
	local beam1 = Instance.new("Attachment")
	beam0.Parent = anchor
	beam1.Parent = core
	local beam = Instance.new("Beam")
	beam.Attachment0 = beam0
	beam.Attachment1 = beam1
	beam.Texture = EffectsConfig.texture("Flare")
	beam.TextureMode = Enum.TextureMode.Wrap
	beam.TextureLength = 1.2
	beam.TextureSpeed = 2.4
	beam.Color = ColorSequence.new(C.Branco, C.Ciano)
	beam.Transparency = NumberSequence.new(0.25, 0.7)
	beam.Width0 = 0.12
	beam.Width1 = 0.28 * scale
	beam.FaceCamera = true
	beam.LightEmission = 0.7
	beam.Parent = anchor

	local distance = 8 + power * 3
	animate(math.max(flight, 0.12), function(a)
		if not shell.Parent then
			return
		end
		local pos = origin + look * (distance * a)
		shell.CFrame = CFrame.new(pos)
		core.CFrame = CFrame.new(pos)
		shell.Transparency = 0.5 + a * 0.4
		core.Transparency = 0.1 + a * 0.7
	end, function()
		glow.Enabled = false
		skin.Enabled = false
		shell:Destroy()
		core:Destroy()
		anchor:Destroy()
	end)
end

function VFX.gravityCollapse(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local origin = root.Position + look * 10 + Vector3.new(0, 12, 0)
	VFX.burst(origin, C.Violeta, 28, 0.7, 14)
	VFX.ring(CFrame.new(origin), 1, 8, 0.6, C.Preto, 0.22)
	task.delay(3.2, function()
		local ground = origin - Vector3.new(0, 12, 0)
		VFX.shockwave(ground, 18, 0.55, C.Violeta)
		VFX.ring(CFrame.new(ground - Vector3.new(0, 2.4, 0)), 2, 18, 0.55, C.Preto, 0.3)
		VFX.burst(ground, C.Poeira, 36, 1.1, 22)
		VFX.craterDust(ground)
		VFX.scratch(ground, look)
	end)
end

return VFX
