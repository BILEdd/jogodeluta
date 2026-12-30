--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local EffectsConfig = require(Shared.Config.EffectsConfig)

local ArenaService = {}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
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

	local dark = Color3.fromRGB(30, 32, 44)
	part(folder, "Piso", Vector3.new(s, 1, s), CFrame.new(o - Vector3.new(0, 0.5, 0)), dark, Enum.Material.Slate)

	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		local color = if i % 2 == 0 then EffectsConfig.Colors.Ciano else EffectsConfig.Colors.Violeta
		part(folder, "Borda", Vector3.new(s, 0.2, 0.6), turn * CFrame.new(0, 0.1, half - 0.3), color, Enum.Material.Neon).CanCollide = false
		local pillar = part(folder, "Pilar", Vector3.new(2, 14, 2), turn * CFrame.new(half - 1, 7, half - 1), dark, Enum.Material.Metal)
		local lamp = part(folder, "Lanterna", Vector3.new(2.2, 0.6, 2.2), pillar.CFrame * CFrame.new(0, 7.3, 0), color, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = 40
		light.Brightness = 1.2
		light.Parent = lamp
	end

	-- anel de treino em volta do dummy
	local center = o + Vector3.new(0, 0.05, -12)
	for i = 1, 24 do
		local a = i / 24 * math.pi * 2
		local seg = part(folder, "MarcaDummy", Vector3.new(1.6, 0.1, 0.25),
			CFrame.new(center) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 7), EffectsConfig.Colors.Ouro, Enum.Material.Neon)
		seg.CanCollide = false
	end

	-- plataforma de observação
	local deck = o + Vector3.new(half - 12, 0, 8)
	part(folder, "Observacao", Vector3.new(14, 3, 20), CFrame.new(deck + Vector3.new(0, 1.5, 0)), dark, Enum.Material.Metal)
	for i = 1, 3 do
		part(folder, "Degrau", Vector3.new(2, i, 8), CFrame.new(deck + Vector3.new(-13 + i * 2 + 1, i / 2, 0)), dark, Enum.Material.Metal)
	end

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "SpawnTreino"
	spawnPad.Size = Vector3.new(8, 0.4, 8)
	spawnPad.CFrame = CFrame.new(o + Vector3.new(0, 0.2, 14))
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Color = EffectsConfig.Colors.Violeta
	spawnPad.Material = Enum.Material.ForceField
	spawnPad.Parent = folder

	if cfg.AdjustLighting then
		Lighting.ClockTime = 19.4
		Lighting.Ambient = Color3.fromRGB(80, 82, 105)
		Lighting.OutdoorAmbient = Color3.fromRGB(95, 95, 125)
		Lighting.Brightness = 2
		if not Lighting:FindFirstChild("PulsoBloom") then
			local bloom = Instance.new("BloomEffect")
			bloom.Name = "PulsoBloom"
			bloom.Intensity = 0.6
			bloom.Size = 24
			bloom.Threshold = 1.1
			bloom.Parent = Lighting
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
