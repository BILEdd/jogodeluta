--!strict
-- Monta a luva no personagem. Usa os meshes do Blender se existirem em
-- ReplicatedStorage.PulsoAstralAssets.LuvaAstral; senão monta com Parts (mesmas medidas).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = script.Parent.Parent.Config
local GloveData = require(Config.GloveData)
local EffectsConfig = require(Config.EffectsConfig)

local GloveBuilder = {}
GloveBuilder.ModelName = "PulsoAstralGlove"

-- medidas de referência usadas na modelagem
local REF_HAND = Vector3.new(1, 0.35, 1)
local REF_FOREARM = Vector3.new(1, 1.05, 1)

local function assetFolder(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	return assets and assets:FindFirstChild("LuvaAstral")
end

local function imported(name: string): BasePart?
	local model = assetFolder()
	local found = model and model:FindFirstChild(name, true)
	return if found and found:IsA("BasePart") then found else nil
end

-- O FBX só pode ser usado com todos os meshes importados e nomeados corretamente.
-- Aguarda a árvore do Rojo por alguns segundos antes de decidir usar o fallback.
local warnedMissingMeshes = false
local reportedImportedMeshes = false

local function waitForAssetModel(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("PulsoAstralAssets")
	if not assets then
		assets = ReplicatedStorage:WaitForChild("PulsoAstralAssets", 5)
	end
	if not assets then
		return nil
	end

	local model = assets:FindFirstChild("LuvaAstral")
	if not model then
		model = assets:WaitForChild("LuvaAstral", 5)
	end
	return model
end

local function useMeshes(): boolean
	local source = if RunService:IsServer() then "servidor" else "cliente"
	local root = waitForAssetModel()
	local missing = {}
	for _, d in GloveData.Meshes do
		if not imported(d.name) then
			table.insert(missing, d.name)
		end
	end

	if #missing == 0 then
		if not reportedImportedMeshes then
			reportedImportedMeshes = true
			print(("[GloveBuilder] %s encontrou o modelo importado: %d/%d MeshParts em ReplicatedStorage.PulsoAstralAssets.LuvaAstral.")
				:format(source, #GloveData.Meshes, #GloveData.Meshes))
		end
		return true
	end

	if not warnedMissingMeshes then
		warnedMissingMeshes = true
		local rootInfo = if root then root.ClassName .. " '" .. root.Name .. "'" else "não encontrado"
		warn(("[GloveBuilder] %s usando fallback procedural: asset %s; %d/%d MeshParts ausentes. Faltando: %s")
			:format(source, rootInfo, #missing, #GloveData.Meshes, table.concat(missing, ", ")))
	end
	return false
end

local function style(part: BasePart, name: string, mat: string)
	part.Name = name
	-- O FBX salvo pelo Studio está com Color3 cinza. Reaplica a paleta do jogo
	-- também nas MeshParts importadas para manter ouro, grafite e núcleos luminosos.
	local glow = mat == "Ciano" or mat == "Violeta"
	local color = (EffectsConfig.Colors :: any)[mat]
	if color then
		part.Color = color
	end
	part.Material = if glow then Enum.Material.Neon
		elseif mat == "Couro" or mat == "Faixa" then Enum.Material.Fabric
		else Enum.Material.Metal
	part.Reflectance = if mat == "Ouro" then 0.18 else 0
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = not glow
end
-- devolve a peça e o deslocamento (já em escala) em relação à mão/antebraço
local function makePart(d: any, scale: number, mesh: boolean): (BasePart, CFrame)
	local part: BasePart
	local offset = CFrame.new(d.pos * scale)
	if mesh then
		part = (imported(d.name) :: BasePart):Clone()
		part.Size = d.size * scale
	else
		local p = Instance.new("Part")
		p.Shape = if d.shape == "sphere" then Enum.PartType.Ball
			elseif d.shape == "cyl" then Enum.PartType.Cylinder
			else Enum.PartType.Block
		p.Size = d.size * scale
		part = p
		offset *= CFrame.Angles(math.rad(d.rot.X), math.rad(d.rot.Y), math.rad(d.rot.Z))
	end
	style(part, d.name, d.mat)
	return part, offset
end

local function weld(part: BasePart, to: BasePart, offset: CFrame)
	part.CFrame = to.CFrame * offset
	local w = Instance.new("Weld")
	w.Part0 = to
	w.Part1 = part
	w.C0 = offset
	w.Parent = part
end

local function limb(character: Model, side: string, on: string): BasePart?
	local prefix = if side == "D" then "Right" else "Left"
	local found = character:FindFirstChild(prefix .. (if on == "H" then "Hand" else "LowerArm"))
	return if found and found:IsA("BasePart") then found else nil
end

-- Cria o PAR de luvas no personagem (precisa ser R15).
function GloveBuilder.attach(character: Model): Model?
	for _, side in { "D", "E" } do
		if not (limb(character, side, "H") and limb(character, side, "F")) then
			return nil
		end
	end
	GloveBuilder.detach(character)

	local model = Instance.new("Model")
	model.Name = GloveBuilder.ModelName
	local mesh = useMeshes()
	for _, d in if mesh then GloveData.Meshes else GloveData.Parts :: any do
		local base = limb(character, d.side, d.on) :: BasePart
		local ref = if d.on == "H" then REF_HAND else REF_FOREARM
		local part, offset = makePart(d, base.Size.X / ref.X, mesh)
		weld(part, base, offset)
		part.Parent = model
	end

	for _, name in { "Nucleo", "Nucleo_E" } do
		local core = model:FindFirstChild(name)
		if core then
			local light = Instance.new("PointLight")
			light.Name = "CoreLight"
			light.Color = EffectsConfig.Colors.Ciano
			light.Range = 7
			light.Brightness = 1.2
			light.Parent = core
		end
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

-- cópia ancorada do par para ViewportFrame (interface)
function GloveBuilder.preview(): Model
	local model = Instance.new("Model")
	local mesh = useMeshes()
	for _, d in if mesh then GloveData.Meshes else GloveData.Parts :: any do
		local part, offset = makePart(d, 1, mesh)
		local x = if d.side == "D" then 0.95 else -0.95
		local y = if d.on == "F" then 0.6 else 0
		part.Anchored = true
		part.CFrame = CFrame.new(x, y, 0) * offset
		part.Parent = model
	end
	return model
end

return GloveBuilder
