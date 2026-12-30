--!strict
-- VFX de combate urbano: poeira, rastros de movimento, impactos em tinta e faíscas discretas.
-- Sem aura neon ou aparência de energia tecnológica.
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

local function quality()
	return (EffectsConfig.Quality :: any)[VFX.quality]
end

local function folder(): Folder
	local found = workspace:FindFirstChild("PulsoAstralFX")
	if found and found:IsA("Folder") then return found end
	local result = Instance.new("Folder")
	result.Name = "PulsoAstralFX"
	result.Parent = workspace
	return result
end

local function part(size: Vector3, cf: CFrame, color: Color3, transparency: number?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Transparency = transparency or 0
	p.Parent = folder()
	return p
end

local function importedMesh(name: string, cf: CFrame, scale: number, lifetime: number): boolean
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	local sourceFolder = assets and assets:FindFirstChild("VFX")
	local source = sourceFolder and sourceFolder:FindFirstChild(name, true)
	if not source or not (source:IsA("BasePart") or source:IsA("Model")) then return false end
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
			item.Material = Enum.Material.SmoothPlastic
		end
	end
	if clone:IsA("BasePart") then
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
		clone.Material = Enum.Material.SmoothPlastic
	end
	clone.Parent = folder()
	Debris:AddItem(clone, lifetime)
	return true
end

local function emit(parent: Instance, texture: string, color: Color3, count: number, size: number, life: NumberRange, speed: NumberRange, emission: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = texture
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(0.65, size * 0.72),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(0.7, 0.38),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = life
	emitter.Speed = speed
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rotation = NumberRange.new(-180, 180)
	emitter.RotSpeed = NumberRange.new(-90, 90)
	emitter.Drag = 4
	emitter.LightEmission = emission
	emitter.Rate = 0
	emitter.Parent = parent
	emitter:Emit(math.max(1, math.ceil(count * quality().particles)))
	Debris:AddItem(emitter, life.Max + 0.2)
end

function VFX.burst(position: Vector3, color: Color3, count: number, size: number, speed: number)
	local holder = part(Vector3.one * 0.12, CFrame.new(position), color, 1)
	emit(holder, EffectsConfig.Textures.Spark, color, count, size,
		NumberRange.new(0.18, 0.42), NumberRange.new(speed * 0.45, speed), 0.12)
	Debris:AddItem(holder, 0.9)
end

local function dust(position: Vector3, count: number, size: number, speed: number)
	local holder = part(Vector3.one * 0.1, CFrame.new(position), C.Poeira, 1)
	emit(holder, EffectsConfig.Textures.Smoke, C.Poeira, count, size,
		NumberRange.new(0.45, 1.05), NumberRange.new(speed * 0.35, speed), 0)
	Debris:AddItem(holder, 1.35)
end

-- Anel fosco de poeira/impacto, sem brilho emissivo.
function VFX.ring(cf: CFrame, from: number, to: number, duration: number, color: Color3, thickness: number)
	local count = quality().segments
	local pieces = {}
	for i = 1, count do
		pieces[i] = part(Vector3.one, cf, color, 0.08)
	end
	local started = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local alpha = math.min(1, (os.clock() - started) / duration)
		local eased = 1 - (1 - alpha) ^ 3
		local radius = from + (to - from) * eased
		local width = thickness * (1 - alpha * 0.75)
		for i, item in pieces do
			local angle = i / count * math.pi * 2
			item.Size = Vector3.new(2 * math.pi * radius / count * 0.78, width, width)
			item.CFrame = cf * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, radius)
			item.Transparency = 0.08 + alpha * 0.92
		end
		if alpha >= 1 then
			connection:Disconnect()
			for _, item in pieces do item:Destroy() end
		end
	end)
end

function VFX.shockwave(position: Vector3, radius: number, duration: number, color: Color3)
	local disc = part(Vector3.new(0.25, 0.05, 0.25), CFrame.new(position), color, 0.3)
	disc.Shape = Enum.PartType.Cylinder
	disc.Orientation = Vector3.new(0, 0, 90)
	TweenService:Create(disc, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, radius * 2, radius * 2),
		Transparency = 1,
	}):Play()
	Debris:AddItem(disc, duration + 0.12)
end

function VFX.scribbles(position: Vector3, color: Color3, count: number, length: number)
	for i = 1, math.ceil(count * quality().particles) do
		local angle = math.random() * math.pi * 2
		local direction = Vector3.new(math.cos(angle), math.random(-25, 25) / 100, math.sin(angle))
		local start = position + direction * 0.25
		local stroke = part(Vector3.new(0.055, 0.055, length * 0.16),
			CFrame.lookAt(start, start + direction), if i % 4 == 0 then C.Vermelho else color, 0.05)
		TweenService:Create(stroke, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = stroke.CFrame * CFrame.new(0, 0, -length),
			Size = Vector3.new(0.018, 0.018, length),
			Transparency = 1,
		}):Play()
		Debris:AddItem(stroke, 0.28)
	end
end

local function speedLines(duration: number)
	local gui = Instance.new("ScreenGui")
	gui.Name = "StreetImpactFrame"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	local count = quality().lines
	for i = 1, count do
		local angle = i / count * math.pi * 2 + (math.random() - 0.5) * 0.12
		local radius = 0.43 + math.random() * 0.08
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5 + math.cos(angle) * radius, 0.5 + math.sin(angle) * radius)
		line.Size = UDim2.new(0.11 + math.random() * 0.18, 0, 0, math.random(2, 5))
		line.Rotation = math.deg(angle)
		line.BorderSizePixel = 0
		line.BackgroundColor3 = if i % 5 == 0 then C.Vermelho else C.Papel
		line.BackgroundTransparency = 0.12
		line.Parent = gui
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	Debris:AddItem(gui, duration)
end

function VFX.impactFrame(position: Vector3)
	local camera = workspace.CurrentCamera
	if not quality().flashes or not camera or (camera.CFrame.Position - position).Magnitude > 60 then return end
	speedLines(0.16)
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "StreetImpactGrade"
	grade.Contrast = 0.48
	grade.Saturation = -0.58
	grade.Brightness = 0.07
	grade.TintColor = Color3.fromRGB(255, 245, 229)
	grade.Parent = Lighting
	TweenService:Create(grade, TweenInfo.new(0.24), {
		Contrast = 0,
		Saturation = 0,
		Brightness = 0,
		TintColor = Color3.new(1, 1, 1),
	}):Play()
	Debris:AddItem(grade, 0.28)
end

function VFX.trail(character: Model, duration: number)
	local hand = character:FindFirstChild("RightHand")
	if not (hand and hand:IsA("BasePart")) then return end
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position = Vector3.new(0.42, 0.20, -0.34)
	a1.Position = Vector3.new(0.42, -0.16, 0.34)
	a0.Parent, a1.Parent = hand, hand
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(C.Papel, C.Vermelho)
	trail.Transparency = NumberSequence.new(0.16, 1)
	trail.Lifetime = 0.13
	trail.LightEmission = 0
	trail.MinLength = 0.04
	trail.Parent = hand
	task.delay(duration, function()
		if trail.Parent then trail.Enabled = false end
	end)
	Debris:AddItem(a0, duration + 0.2)
	Debris:AddItem(a1, duration + 0.2)
	Debris:AddItem(trail, duration + 0.2)
end

function VFX.pulse(character: Model, combo: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	local direction = root.CFrame.LookVector
	local point = hand.Position + direction * 0.65
	importedMesh("FX_Skill1", CFrame.lookAt(point, point + direction), 1 + combo * 0.08, 0.34)
	VFX.scribbles(point, C.Papel, 8 + combo, 2.4 + combo * 0.3)
	dust(point - Vector3.new(0, 0.6, 0), 12 + combo * 4, 1.1, 8 + combo * 2)
	if combo >= 3 then VFX.impactFrame(point) end
end

function VFX.release(character: Model, power: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	local point = hand.Position + root.CFrame.LookVector * (1.2 + power)
	VFX.scribbles(point, C.Papel, 18, 3 + power * 2)
	dust(point, 22, 1.5, 12)
	VFX.impactFrame(point)
end

function VFX.specialRise(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local floor = root.Position - Vector3.new(0, 2.6, 0)
	dust(floor, 26, 2.8, 5)
	dust(floor + root.CFrame.LookVector * 2, 18, 1.8, 4)
	VFX.scribbles(root.Position, C.Papel, 12, 4.5)
end

function VFX.specialImpact(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local center = root.Position
	VFX.impactFrame(center)
	dust(center - Vector3.new(0, 2.6, 0), 58, 3.8, 16)
	dust(center + root.CFrame.LookVector * 3, 32, 2.2, 12)
	VFX.shockwave(center - Vector3.new(0, 2.4, 0), 13, 0.48, C.Papel)
	VFX.scribbles(center, C.Papel, 28, 10)
	VFX.burst(center, C.Bronze, 18, 0.34, 18)
end

function VFX.ignite(character: Model)
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not hand then return end
	dust(hand.Position, 10, 0.8, 3)
	VFX.burst(hand.Position, C.Bronze, 8, 0.22, 5)
end

function VFX.aura(_character: Model): (() -> ())?
	-- O estilo não tem aura permanente: a luva deve parecer equipamento físico usado.
	return nil
end

function VFX.combatImpact(character: Model, combo: number, variant: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	local direction = root.CFrame.LookVector
	local point = hand.Position + direction * 0.8
	importedMesh("FX_HitArc", CFrame.lookAt(point, point + direction), 1 + combo * 0.08, 0.34)
	if variant == "Uppercut" then
		VFX.scribbles(point, C.Papel, 14, 4.2)
		dust(point, 18, 1.3, 9)
	elseif variant == "Downslam" then
		local floor = root.Position - Vector3.new(0, 2.6, 0)
		dust(floor, 36, 2.4, 12)
		VFX.shockwave(floor, 5.2, 0.36, C.Papel)
		VFX.scribbles(floor, C.Vermelho, 12, 3.8)
	else
		VFX.scribbles(point, if combo % 2 == 0 then C.Vermelho else C.Papel, 7 + combo, 2.8 + combo * 0.25)
		dust(point - Vector3.new(0, 0.5, 0), 10 + combo * 3, 0.9, 8 + combo)
	end
	if combo == 4 then VFX.impactFrame(point) end
end

function VFX.block(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local point = root.Position + root.CFrame.LookVector * 1.25 + Vector3.new(0, 1.1, 0)
	importedMesh("FX_BlockGuard", CFrame.lookAt(point, point + root.CFrame.LookVector), 1, 0.25)
	VFX.burst(point, C.Bronze, 12, 0.24, 7)
	VFX.scribbles(point, C.Papel, 4, 1.4)
end

function VFX.dash(character: Model, direction: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	local dir = if direction == "Back" then -root.CFrame.LookVector
		elseif direction == "Left" then -root.CFrame.RightVector
		elseif direction == "Right" then root.CFrame.RightVector
		else root.CFrame.LookVector
	local origin = root.Position - dir * 1.2 + Vector3.new(0, 0.55, 0)
	importedMesh("FX_DashRibbon", CFrame.lookAt(origin, origin + dir), 1, 0.30)
	dust(origin - Vector3.new(0, 0.4, 0), 16, 1.1, 7)
	VFX.scribbles(origin, C.Papel, 7, 2.4)
end

function VFX.skillStart(character: Model, skillId: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end
	if skillId == "Skill4" then
		VFX.specialRise(character)
	elseif skillId == "Skill2" then
		VFX.scribbles(root.Position, C.Papel, 8, 2.2)
		dust(root.Position - Vector3.new(0, 2, 0), 12, 1.2, 4)
	end
end

function VFX.skill(character: Model, skillId: string)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hand = character:FindFirstChild("RightHand") :: BasePart?
	if not (root and hand) then return end
	if skillId == "Skill1" then
		VFX.pulse(character, 1)
	elseif skillId == "Skill2" then
		local point = root.Position + root.CFrame.LookVector * 1.2
		importedMesh("FX_Skill2_A", CFrame.lookAt(point, point + root.CFrame.LookVector), 1.3, 0.42)
		importedMesh("FX_Skill2_B", CFrame.lookAt(point, point - root.CFrame.LookVector), 1.15, 0.42)
		VFX.scribbles(point, C.Papel, 18, 4.4)
		dust(point - Vector3.new(0, 1.2, 0), 25, 1.8, 10)
	elseif skillId == "Skill3" then
		importedMesh("FX_Skill3", CFrame.lookAt(hand.Position, hand.Position + root.CFrame.LookVector), 1.1, 0.4)
		VFX.dash(character, "Forward")
		VFX.scribbles(hand.Position, C.Papel, 12, 3.6)
	elseif skillId == "Skill4" then
		local floor = root.Position - Vector3.new(0, 2.4, 0)
		importedMesh("FX_Skill4_Outer", CFrame.new(floor), 2.2, 0.8)
		importedMesh("FX_Skill4_Inner", CFrame.lookAt(root.Position, root.Position + root.CFrame.LookVector), 1.8, 0.75)
		importedMesh("FX_Skill4_Sigil", CFrame.new(root.Position), 1.5, 0.75)
		VFX.specialImpact(character)
	end
end

return VFX
