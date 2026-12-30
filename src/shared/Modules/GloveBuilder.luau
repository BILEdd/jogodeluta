--!strict
-- Monta a manopla cosmética no rig R15. Malhas Blender têm prioridade; fallback mantém o preview.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = script.Parent.Parent.Config
local GloveData = require(Config.GloveData)
local EffectsConfig = require(Config.EffectsConfig)

local GloveBuilder = {}
GloveBuilder.ModelName = "PulsoAstralGlove"
local REF_HAND = Vector3.new(1, 0.35, 1)
local REF_FOREARM = Vector3.new(1, 1.05, 1)

local MATERIALS = {
	Couro = Enum.Material.SmoothPlastic,
	CouroEscuro = Enum.Material.SmoothPlastic,
	AcoGasto = Enum.Material.Metal,
	AcoClaro = Enum.Material.Metal,
	Linho = Enum.Material.Fabric,
	Vermelho = Enum.Material.Fabric,
	Bronze = Enum.Material.Metal,
}

local function imported(name: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	local model = assets and assets:FindFirstChild("LuvaAstral")
	local found = model and model:FindFirstChild(name, true)
	if found and found:IsA("BasePart") then return found end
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

	local color = (EffectsConfig.Colors :: any)[d.mat] or EffectsConfig.Colors.AcoGasto
	part.Name = d.name
	part.Color = color
	part.Material = (MATERIALS :: any)[d.mat] or Enum.Material.Metal
	part.Reflectance = if d.mat == "AcoClaro" or d.mat == "Bronze" then 0.08 else 0
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = true
	return part
end

local function weld(part: BasePart, target: BasePart, offset: CFrame)
	part.CFrame = target.CFrame * offset
	local joint = Instance.new("Weld")
	joint.Part0 = target
	joint.Part1 = part
	joint.C0 = offset
	joint.Parent = part
end

function GloveBuilder.attach(character: Model): Model?
	local hand = character:FindFirstChild("RightHand")
	local forearm = character:FindFirstChild("RightLowerArm")
	if not (hand and forearm and hand:IsA("BasePart") and forearm:IsA("BasePart")) then return nil end
	GloveBuilder.detach(character)

	local model = Instance.new("Model")
	model.Name = GloveBuilder.ModelName
	for _, definition in GloveData do
		local isHand = definition.on == "H"
		local base = if isHand then hand else forearm
		local reference = if isHand then REF_HAND else REF_FOREARM
		local scale = base.Size.X / reference.X
		local part = makePart(definition, scale)
		local offset = CFrame.new(definition.pos * scale)
		if not imported(definition.name) then
			local r = definition.rot
			offset *= CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		end
		weld(part, base, offset)
		part.Parent = model
	end
	model.Parent = character
	return model
end

function GloveBuilder.detach(character: Model)
	local old = character:FindFirstChild(GloveBuilder.ModelName)
	if old then old:Destroy() end
end

function GloveBuilder.preview(): Model
	local model = Instance.new("Model")
	for _, definition in GloveData do
		local part = makePart(definition, 1)
		local forearmOffset = if definition.on == "F" then Vector3.new(0, 0.6, 0) else Vector3.zero
		local r = definition.rot
		part.Anchored = true
		part.CFrame = CFrame.new(definition.pos + forearmOffset) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		part.Parent = model
	end
	return model
end

return GloveBuilder
