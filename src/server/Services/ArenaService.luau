--!strict
-- Patio urbano de treino: asfalto, calcada, fachadas, postes e obstaculos com colisao.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)

local ArenaService = {}

local ASFALTO = Color3.fromRGB(42, 42, 44)
local CALCADA = Color3.fromRGB(118, 114, 108)
local CONCRETO = Color3.fromRGB(92, 88, 82)
local TIJOLO = Color3.fromRGB(98, 62, 52)
local METAL = Color3.fromRGB(58, 58, 60)
local FAIXA = Color3.fromRGB(196, 184, 92)
local AMBAR = Color3.fromRGB(232, 176, 92)
local VIDRO = Color3.fromRGB(48, 56, 62)

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function lamp(parent: Instance, cf: CFrame)
	local poste = part(parent, "Poste", Vector3.new(0.35, 12, 0.35), cf * CFrame.new(0, 6, 0), METAL, Enum.Material.Metal)
	local braco = part(parent, "Braco", Vector3.new(2.4, 0.22, 0.22), cf * CFrame.new(1.1, 11.6, 0), METAL, Enum.Material.Metal)
	braco.CanCollide = false
	local cabeca = part(parent, "Luminaria", Vector3.new(1.1, 0.35, 0.7), cf * CFrame.new(2.1, 11.4, 0), Color3.fromRGB(36, 34, 32), Enum.Material.Metal)
	cabeca.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = AMBAR
	light.Range = 28
	light.Brightness = 1.4
	light.Parent = cabeca
	poste.CanCollide = true
end

function ArenaService.build()
	local cfg = StyleConfig.Arena
	if not cfg.Enabled then
		return
	end
	local o, s = cfg.Origin, cfg.Size
	local half = s / 2
	local folder = Instance.new("Folder")
	folder.Name = "PulsoAstralArena"
	folder.Parent = workspace

	part(folder, "Asfalto", Vector3.new(s, 1, s), CFrame.new(o - Vector3.new(0, 0.5, 0)), ASFALTO, Enum.Material.Asphalt)

	-- calcadas nas bordas
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		part(folder, "Calcada", Vector3.new(s, 0.35, 7), turn * CFrame.new(0, 0.18, half - 3.5), CALCADA, Enum.Material.Concrete)
	end

	-- faixa central gasta
	for z = -half + 10, half - 10, 8 do
		local faixa = part(folder, "Faixa", Vector3.new(0.35, 0.06, 3.2), CFrame.new(o + Vector3.new(0, 0.04, z)), FAIXA, Enum.Material.SmoothPlastic)
		faixa.CanCollide = false
	end

	-- fachadas de predio, com colisao para testar obstaculo
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		local parede = part(folder, "Fachada", Vector3.new(s - 2, 18, 2.2), turn * CFrame.new(0, 9, half - 1.1), if i % 2 == 0 then TIJOLO else CONCRETO, Enum.Material.Brick)
		for w = -2, 2 do
			local janela = part(folder, "Janela", Vector3.new(3.2, 3.6, 0.2), parede.CFrame * CFrame.new(w * 8, 1.4, -1.15), VIDRO, Enum.Material.Glass)
			janela.CanCollide = false
			janela.Transparency = 0.35
		end
		lamp(folder, turn * CFrame.new(half - 8, 0, half - 8))
	end

	-- obstaculos urbanos no patio, fora do eixo spawn-dummy
	part(folder, "Cacamba", Vector3.new(6.5, 3.2, 3.2), CFrame.new(o + Vector3.new(-18, 1.6, -4)), Color3.fromRGB(62, 78, 58), Enum.Material.Metal)
	part(folder, "Caixote", Vector3.new(2.4, 2.4, 2.4), CFrame.new(o + Vector3.new(-16, 1.2, 2)), Color3.fromRGB(112, 84, 52), Enum.Material.Wood)
	part(folder, "Caixote", Vector3.new(2.2, 2.2, 2.2), CFrame.new(o + Vector3.new(17, 1.1, -2)), Color3.fromRGB(104, 78, 50), Enum.Material.Wood)
	part(folder, "Banco", Vector3.new(6, 0.4, 1.6), CFrame.new(o + Vector3.new(18, 1.3, 8)), Color3.fromRGB(86, 64, 46), Enum.Material.Wood)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(15.4, 0.55, 8)), METAL, Enum.Material.Metal)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(20.6, 0.55, 8)), METAL, Enum.Material.Metal)
	part(folder, "Grade", Vector3.new(10, 2.4, 0.25), CFrame.new(o + Vector3.new(-22, 1.2, 12)), METAL, Enum.Material.DiamondPlate)

	-- circulo de treino pintado no asfalto
	local center = o + Vector3.new(0, 0.05, -12)
	for i = 1, 24 do
		local a = i / 24 * math.pi * 2
		local seg = part(folder, "MarcaDummy", Vector3.new(1.6, 0.06, 0.22),
			CFrame.new(center) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 7), FAIXA, Enum.Material.SmoothPlastic)
		seg.CanCollide = false
	end

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "SpawnTreino"
	spawnPad.Size = Vector3.new(8, 0.3, 8)
	spawnPad.CFrame = CFrame.new(o + Vector3.new(0, 0.16, 14))
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Color = CALCADA
	spawnPad.Material = Enum.Material.Concrete
	spawnPad.Transparency = 0.15
	spawnPad.Parent = folder

	if cfg.AdjustLighting then
		Lighting.ClockTime = 18.6
		Lighting.Ambient = Color3.fromRGB(78, 74, 70)
		Lighting.OutdoorAmbient = Color3.fromRGB(92, 86, 78)
		Lighting.Brightness = 1.6
		Lighting.ColorShift_Top = Color3.fromRGB(255, 214, 170)
		local bloom = Lighting:FindFirstChild("PulsoBloom")
		if bloom and bloom:IsA("BloomEffect") then
			bloom.Intensity = 0.25
			bloom.Size = 18
			bloom.Threshold = 1.4
		elseif not bloom then
			local created = Instance.new("BloomEffect")
			created.Name = "PulsoBloom"
			created.Intensity = 0.25
			created.Size = 18
			created.Threshold = 1.4
			created.Parent = Lighting
		end
		if not Lighting:FindFirstChild("PulsoAtmosphere") then
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Name = "PulsoAtmosphere"
			atmosphere.Density = 0.32
			atmosphere.Offset = 0.1
			atmosphere.Color = Color3.fromRGB(186, 168, 148)
			atmosphere.Decay = Color3.fromRGB(92, 84, 76)
			atmosphere.Glare = 0.1
			atmosphere.Haze = 1.4
			atmosphere.Parent = Lighting
		end
	end

	if cfg.TeleportOnSpawn then
		local function watch(player: Player)
			local function place(character: Model)
				task.wait(0.2)
				if character.Parent then
					character:PivotTo(CFrame.new(o + Vector3.new(0, 4, 14)))
				end
			end
			player.CharacterAdded:Connect(place)
			if player.Character then
				task.spawn(place, player.Character)
			end
		end
		Players.PlayerAdded:Connect(watch)
		for _, player in Players:GetPlayers() do
			watch(player)
		end
	end
end

return ArenaService
