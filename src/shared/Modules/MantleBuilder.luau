--!strict
-- Visual do Manto Nulo: roupa escura, detalhes roxos e nucleos gravitacionais.
local MantleBuilder = {}
MantleBuilder.ModelName = "MantoNuloSkin"

local PRETO = Color3.fromRGB(18, 14, 24)
local ROXO = Color3.fromRGB(112, 52, 176)
local NUCLEO = Color3.fromRGB(168, 92, 255)

local function weld(part: BasePart, limb: BasePart, offset: CFrame)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = limb.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = limb
	w.Part1 = part
	w.Parent = part
end

local function piece(name: string, size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

function MantleBuilder.attach(character: Model): boolean
	MantleBuilder.detach(character)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local lower = character:FindFirstChild("LowerTorso")
	local right = character:FindFirstChild("RightHand")
	local left = character:FindFirstChild("LeftHand")
	if not (torso and torso:IsA("BasePart") and right and right:IsA("BasePart") and left and left:IsA("BasePart")) then
		return false
	end

	local model = Instance.new("Model")
	model.Name = MantleBuilder.ModelName

	local coat = piece("Casaco", Vector3.new(2.1, 1.7, 1.15), PRETO, Enum.Material.Fabric)
	weld(coat, torso, CFrame.new(0, -0.1, 0))
	coat.Parent = model

	local sash = piece("Faixa", Vector3.new(2.15, 0.22, 1.2), ROXO, Enum.Material.SmoothPlastic)
	weld(sash, if lower and lower:IsA("BasePart") then lower else torso, CFrame.new(0, 0.2, 0))
	sash.Parent = model

	for _, pair in { { right, "Nucleo" }, { left, "Nucleo_E" } } do
		local core = piece(pair[2], Vector3.new(0.42, 0.42, 0.42), NUCLEO, Enum.Material.Neon)
		core.Shape = Enum.PartType.Ball
		weld(core, pair[1], CFrame.new(0, 0, -0.15))
		local light = Instance.new("PointLight")
		light.Name = "CoreLight"
		light.Color = NUCLEO
		light.Range = 8
		light.Brightness = 1.4
		light.Parent = core
		core.Parent = model
	end

	local collar = piece("Gola", Vector3.new(1.4, 0.28, 1.2), ROXO, Enum.Material.SmoothPlastic)
	weld(collar, torso, CFrame.new(0, 0.85, 0))
	collar.Parent = model

	model.Parent = character
	return true
end

function MantleBuilder.detach(character: Model)
	local old = character:FindFirstChild(MantleBuilder.ModelName)
	if old then
		old:Destroy()
	end
end

function MantleBuilder.preview(): Model
	local model = Instance.new("Model")
	local core = piece("Nucleo", Vector3.new(1.4, 1.4, 1.4), NUCLEO, Enum.Material.Neon)
	core.Shape = Enum.PartType.Ball
	core.Anchored = true
	core.Parent = model
	local ring = piece("Anel", Vector3.new(2.4, 0.18, 2.4), ROXO, Enum.Material.SmoothPlastic)
	ring.Anchored = true
	ring.CFrame = CFrame.new(0, -0.2, 0)
	ring.Parent = model
	return model
end

return MantleBuilder
