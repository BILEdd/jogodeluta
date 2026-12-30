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
		t.Lifetime = 0.18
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

-- deslocamento de ar do golpe (sai na frente do personagem)
function VFX.swing(character: Model, combo: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local dir = root.CFrame.LookVector
	local side = if combo == 2 then 0.7 elseif combo == 4 then 0 else -0.7
	local at = root.Position + dir * 3 + root.CFrame.RightVector * side + Vector3.new(0, 0.8, 0)
	local cf = CFrame.lookAt(at, at + dir) * CFrame.Angles(math.rad(90), 0, 0)
	if combo == 4 then
		VFX.ring(CFrame.new(root.Position), 2, 8, 0.3, C.Violeta, 0.35)
		return
	end
	VFX.ring(cf, 0.2, 1.3 + combo * 0.2, 0.18, if combo == 2 then C.Violeta else C.Ciano, 0.14)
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

-- faíscas, número de dano e, nos golpes fortes, onda de choque
function VFX.hit(position: Vector3, kind: string, damage: number, blocked: boolean)
	if blocked then
		VFX.burst(position, C.Branco, 14, 0.35, 16)
		dmgNumber(position, `DEFENDIDO {damage}`, C.Branco, 16)
		return
	end
	if kind == "Flash" then
		-- clarão negro: estilhaços escuros com contorno vermelho
		VFX.impactFrame(position)
		for i = 1, math.ceil(22 * q().particles) do
			local dir = Random.new():NextUnitVector()
			local from = position
			for step = 1, 3 do
				local to = from + (dir + Random.new():NextUnitVector() * 0.8) * (1.4 + step * 0.5)
				local mid, length = (from + to) / 2, (to - from).Magnitude
				local width = 0.34 / step
				local bolt = neon(Vector3.new(width, width, length), CFrame.lookAt(mid, to),
					if i % 3 == 0 then C.Vermelho else C.Preto)
				if i % 3 ~= 0 then
					bolt.Material = Enum.Material.SmoothPlastic
				end
				TweenService:Create(bolt, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Transparency = 1 }):Play()
				Debris:AddItem(bolt, 0.5)
				from = to
			end
		end
		VFX.shockwave(position, 16, 0.5, C.Vermelho)
		dmgNumber(position, `FENDA NEGRA! {damage}`, C.Vermelho, 30)
		return
	end
	local heavy = kind == "Pulse4" or kind == "Echo" or kind == "Upper"
	VFX.burst(position, C.Ciano, if heavy then 30 else 14, if heavy then 0.8 else 0.45, if heavy then 24 else 14)
	VFX.scribbles(position, C.Violeta, if heavy then 12 else 5, if heavy then 4 else 2.2)
	VFX.ring(CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0), 0.3, if heavy then 6 else 2.6, 0.25, C.Branco, 0.2)
	if heavy then
		VFX.shockwave(position, 7, 0.35, C.Violeta)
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
	local glove = character:FindFirstChild("PulsoAstralGlove")
	for _, name in CORES do
		local core = glove and glove:FindFirstChild(name)
		if core and core:IsA("BasePart") then
			table.insert(list, core)
		end
	end
	return list
end

function VFX.ignite(character: Model)
	for _, core in cores(character) do
		VFX.burst(core.Position, C.Ciano, 24, 0.5, 9)
		VFX.ring(core.CFrame * CFrame.Angles(0, 0, math.rad(90)), 0.2, 1.8, 0.45, C.Ciano, 0.1)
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
		local motes = emitter(core, C.Ciano, 0.22, 0.6, 1.2)
		motes.Rate = 10 * q().particles
		motes.Acceleration = Vector3.new(0, 4, 0)
		table.insert(made, motes)
		local dark = emitter(core, C.Violeta, 0.35, 0.45, 0.8)
		dark.Rate = q().ambient
		dark.Acceleration = Vector3.new(0, 3, 0)
		table.insert(made, dark)
	end
	return function()
		for _, x in made do
			x:Destroy()
		end
	end
end

return VFX
