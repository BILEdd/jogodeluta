--!strict
-- Monta a luva no personagem. Usa os meshes do Blender se existirem em
-- ReplicatedStorage.PulsoAstralAssets.LuvaAstral; senão monta com Parts (mesmas medidas).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = script.Parent.Parent.Config
local GloveData = require(Config.GloveData)
local EffectsConfig = require(Config.EffectsConfig)

local GloveBuilder = {}
GloveBuilder.ModelName = "PulsoAstralGlove"

-- medidas de referência usadas na modelagem
local REF_HAND = Vector3.new(1, 0.35, 1)
local REF_FOREARM = Vector3.new(1, 1.05, 1)

local function imported(name: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	local model = assets and assets:FindFirstChild("LuvaAstral")
	local found = model and model:FindFirstChild(name, true)
	if found and found:IsA("BasePart") then
		return found
	end
	return nil
end

local function makePart(d: any, scale: number): BasePart
	local source = imported(d.name)
	local part: BasePart
	if source then
		part = source:Clone()
		part.Size = d.bbox * scale
	else
		local p = Instance.new("Part")
		if d.shape == "sphere" or d.shape == "capsule" then
			p.Shape = Enum.PartType.Ball
		elseif d.shape == "cylinder" or d.shape == "torus" then
			p.Shape = Enum.PartType.Cylinder
		else
			p.Shape = Enum.PartType.Block
		end
		p.Size = d.size * scale
		part = p
	end
	local glow = d.mat == "Ciano" or d.mat == "Violeta"
	part.Name = d.name
	part.Color = (EffectsConfig.Colors :: any)[d.mat]
	part.Material = if glow then Enum.Material.Neon else Enum.Material.Metal
	part.Reflectance = if d.mat == "Ouro" then 0.18 else 0.04
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = not glow
	return part
end

local function weld(part: BasePart, to: BasePart, offset: CFrame)
	part.CFrame = to.CFrame * offset
	local w = Instance.new("Weld")
	w.Part0 = to
	w.Part1 = part
	w.C0 = offset
	w.Parent = part
end

-- Cria a luva. Se "parent" for uma ViewportFrame, use GloveBuilder.preview.
function GloveBuilder.attach(character: Model): Model?
	local hand = character:FindFirstChild("RightHand")
	local forearm = character:FindFirstChild("RightLowerArm")
	if not (hand and forearm and hand:IsA("BasePart") and forearm:IsA("BasePart")) then
		return nil
	end
	GloveBuilder.detach(character)

	local model = Instance.new("Model")
	model.Name = GloveBuilder.ModelName
	for _, d in GloveData do
		local isHand = d.on == "H"
		local base = if isHand then hand else forearm
		local ref = if isHand then REF_HAND else REF_FOREARM
		local scale = base.Size.X / ref.X
		local part = makePart(d, scale)
		local r = d.rot
		local offset = CFrame.new(d.pos * scale)
		-- o mesh importado já tem a rotação aplicada na geometria
		if not imported(d.name) then
			offset *= CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		end
		weld(part, base, offset)
		part.Parent = model
	end

	local core = model:FindFirstChild("Nucleo") :: BasePart?
	if core then
		local att = Instance.new("Attachment")
		att.Name = "Core"
		att.Parent = core
		local light = Instance.new("PointLight")
		light.Name = "CoreLight"
		light.Color = EffectsConfig.Colors.Ciano
		light.Range = 9
		light.Brightness = 1.6
		light.Parent = core
	end
	model.Parent = character
	return model
end

function GloveBuilder.detach(character: Model)
	local old = character:FindFirstChild(GloveBuilder.ModelName)
	if old then
		old:Destroy()
	end
end

-- cópia ancorada para ViewportFrame (interface)
function GloveBuilder.preview(): Model
	local model = Instance.new("Model")
	for _, d in GloveData do
		local part = makePart(d, 1)
		local offset = if d.on == "F" then Vector3.new(0, 0.6, 0) else Vector3.zero
		local r = d.rot
		part.Anchored = true
		part.CFrame = CFrame.new(d.pos + offset)
		if not imported(d.name) then
			part.CFrame *= CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		end
		part.Parent = model
	end
	return model
end

return GloveBuilder
