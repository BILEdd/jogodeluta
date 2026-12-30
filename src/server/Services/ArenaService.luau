--!strict
-- Arena de treino arquitetônica para o estilo Pulso Astral.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local EffectsConfig = require(Shared.Config.EffectsConfig)

local ArenaService = {}
local C = EffectsConfig.Colors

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

local function detail(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = part(parent, name, size, cf, color, material)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

local function segmentedRing(parent: Instance, name: string, center: Vector3, radius: number, thickness: number, count: number, color: Color3, y: number, material: Enum.Material)
	local segmentLength = (2 * math.pi * radius / count) * 0.88
	for i = 1, count do
		local angle = i / count * math.pi * 2
		local position = center + Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
		local cf = CFrame.new(position) * CFrame.Angles(0, math.pi / 2 - angle, 0)
		detail(parent, name, Vector3.new(segmentLength, 0.1, thickness), cf, color, material)
	end
end

local function addSign(parent: Instance, center: Vector3)
	local board = detail(
		parent, "ArenaTitle",
		Vector3.new(25, 6, 0.7),
		CFrame.new(center + Vector3.new(0, 10, -41)) * CFrame.Angles(0, math.pi, 0),
		Color3.fromRGB(11, 17, 29), Enum.Material.Metal
	)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "TitleSurface"
	gui.Face = Enum.NormalId.Front
	gui.PixelsPerStud = 38
	gui.Parent = board

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 0.66)
	title.Position = UDim2.fromScale(0, 0.04)
	title.Text = "P U L S O   A S T R A L"
	title.TextColor3 = C.Ciano
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.Parent = gui

	local subtitle = Instance.new("TextLabel")
	subtitle.BackgroundTransparency = 1
	subtitle.Size = UDim2.fromScale(1, 0.24)
	subtitle.Position = UDim2.fromScale(0, 0.69)
	subtitle.Text = "COMBAT TRIAL  //  TRAINING FACILITY"
	subtitle.TextColor3 = C.Ouro
	subtitle.Font = Enum.Font.GothamBold
	subtitle.TextScaled = true
	subtitle.Parent = gui
end

local function buildPillar(parent: Instance, center: Vector3, color: Color3, index: number)
	local base = center + Vector3.new(0, 0, 0)
	part(parent, "PillarBase", Vector3.new(6, 1.2, 6), CFrame.new(base + Vector3.new(0, 0.6, 0)), Color3.fromRGB(23, 29, 43), Enum.Material.Metal)
	part(parent, "PillarBody", Vector3.new(2.8, 16, 2.8), CFrame.new(base + Vector3.new(0, 9, 0)), Color3.fromRGB(14, 20, 32), Enum.Material.Metal)
	part(parent, "PillarCrown", Vector3.new(4.2, 0.8, 4.2), CFrame.new(base + Vector3.new(0, 17.4, 0)), Color3.fromRGB(33, 42, 60), Enum.Material.Metal)
	detail(parent, "PillarLight", Vector3.new(0.24, 13.6, 0.24), CFrame.new(base + Vector3.new(1.48, 9, 0)), color, Enum.Material.Neon)
	detail(parent, "PillarFootLight", Vector3.new(4.4, 0.12, 4.4), CFrame.new(base + Vector3.new(0, 1.28, 0)), color, Enum.Material.Neon)

	local lamp = Instance.new("PointLight")
	lamp.Color = color
	lamp.Range = 27
	lamp.Brightness = 1.35
	lamp.Parent = detail(parent, "PillarLamp" .. index, Vector3.new(0.5, 0.5, 0.5), CFrame.new(base + Vector3.new(0, 17.9, 0)), color, Enum.Material.Neon)
end

local function applyLighting()
	Lighting.ClockTime = 18.2
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(63, 70, 93)
	Lighting.OutdoorAmbient = Color3.fromRGB(80, 92, 122)
	Lighting.EnvironmentDiffuseScale = 0.35
	Lighting.EnvironmentSpecularScale = 0.55

	local atmosphere = Lighting:FindFirstChild("PulsoAtmosphere") :: Atmosphere?
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "PulsoAtmosphere"
		atmosphere.Parent = Lighting
	end
	atmosphere.Color = Color3.fromRGB(154, 174, 214)
	atmosphere.Decay = Color3.fromRGB(48, 46, 92)
	atmosphere.Density = 0.22
	atmosphere.Haze = 1.15
	atmosphere.Glare = 0.12

	local bloom = Lighting:FindFirstChild("PulsoBloom") :: BloomEffect?
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "PulsoBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.38
	bloom.Size = 28
	bloom.Threshold = 1.25

	local grade = Lighting:FindFirstChild("PulsoColorGrade") :: ColorCorrectionEffect?
	if not grade then
		grade = Instance.new("ColorCorrectionEffect")
		grade.Name = "PulsoColorGrade"
		grade.Parent = Lighting
	end
	grade.Brightness = 0.015
	grade.Contrast = 0.1
	grade.Saturation = -0.08
	grade.TintColor = Color3.fromRGB(220, 232, 255)
end

function ArenaService.build()
	local cfg = StyleConfig.Arena
	if not cfg.Enabled then return end

	local old = workspace:FindFirstChild("PulsoAstralArena")
	if old then old:Destroy() end

	local origin, size = cfg.Origin, cfg.Size
	local half = size / 2
	local dark = Color3.fromRGB(13, 18, 29)
	local metal = Color3.fromRGB(25, 33, 48)
	local folder = Instance.new("Folder")
	folder.Name = "PulsoAstralArena"
	folder.Parent = workspace

	-- Piso largo, acabamento fosco e moldura perimetral.
	part(folder, "MainFloor", Vector3.new(size, 1.2, size), CFrame.new(origin - Vector3.new(0, 0.6, 0)), dark, Enum.Material.Slate)
	detail(folder, "FloorInset", Vector3.new(size - 8, 0.1, size - 8), CFrame.new(origin + Vector3.new(0, 0.04, 0)), Color3.fromRGB(22, 29, 43), Enum.Material.SmoothPlastic)
	for i = 0, 3 do
		local angle = i * math.pi / 2
		local side = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
		detail(folder, "OuterTrim", Vector3.new(size, 0.2, 0.65), side * CFrame.new(0, 0.16, half - 0.5), if i % 2 == 0 then C.Ciano else C.Violeta, Enum.Material.Neon)
		detail(folder, "InnerTrim", Vector3.new(size - 12, 0.12, 0.22), side * CFrame.new(0, 0.12, half - 3.8), Color3.fromRGB(67, 83, 111), Enum.Material.Metal)
	end

	-- Circuitos concêntricos na zona central.
	segmentedRing(folder, "CoreRingOuter", origin, 19, 0.34, 48, C.Violeta, 0.13, Enum.Material.Neon)
	segmentedRing(folder, "CoreRingMid", origin, 15.7, 0.22, 40, C.Ciano, 0.15, Enum.Material.Neon)
	segmentedRing(folder, "CoreRingInner", origin, 8.8, 0.18, 32, C.Ouro, 0.17, Enum.Material.Neon)
	for i = 0, 7 do
		local angle = i / 8 * math.pi * 2
		local position = origin + Vector3.new(math.cos(angle) * 12.1, 0.12, math.sin(angle) * 12.1)
		detail(folder, "RadialMark", Vector3.new(2.2, 0.09, 0.18), CFrame.new(position) * CFrame.Angles(0, math.pi / 2 - angle, 0), C.Ouro, Enum.Material.Neon)
	end
	detail(folder, "CenterPlate", Vector3.new(5.8, 0.16, 5.8), CFrame.new(origin + Vector3.new(0, 0.12, 0)), metal, Enum.Material.Metal)
	segmentedRing(folder, "CenterSeal", origin, 3.7, 0.14, 24, C.Ciano, 0.25, Enum.Material.Neon)

	-- Marca circular independente do dummy.
	local dummyCenter = origin + Vector3.new(0, 0, -12)
	segmentedRing(folder, "DummyRing", dummyCenter, 7.4, 0.28, 32, C.Ouro, 0.16, Enum.Material.Neon)
	segmentedRing(folder, "DummyRingInner", dummyCenter, 6.6, 0.12, 24, C.Ciano, 0.17, Enum.Material.Neon)

	-- Colunas com faixas emissivas e travessas superiores.
	local corners = {
		Vector3.new(-half + 4, 0, -half + 4),
		Vector3.new(half - 4, 0, -half + 4),
		Vector3.new(-half + 4, 0, half - 4),
		Vector3.new(half - 4, 0, half - 4),
	}
	for index, offset in corners do
		local color = if index % 2 == 0 then C.Violeta else C.Ciano
		buildPillar(folder, origin + offset, color, index)
	end
	for i = 0, 3 do
		local angle = i * math.pi / 2
		local span = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
		detail(folder, "UpperCrossBeam", Vector3.new(size - 9, 0.7, 0.8), span * CFrame.new(0, 17.3, half - 4), metal, Enum.Material.Metal)
		detail(folder, "BeamLight", Vector3.new(size - 12, 0.12, 0.16), span * CFrame.new(0, 17.72, half - 4), if i % 2 == 0 then C.Ciano else C.Violeta, Enum.Material.Neon)
	end
	segmentedRing(folder, "CeilingHalo", origin + Vector3.new(0, 18.5, 0), 12.5, 0.28, 40, C.Ciano, 0, Enum.Material.Neon)

	-- Plataformas de observação laterais e degraus.
	local deck = origin + Vector3.new(half - 13, 0, 7)
	part(folder, "ObservationDeck", Vector3.new(16, 2.4, 22), CFrame.new(deck + Vector3.new(0, 1.2, 0)), metal, Enum.Material.Metal)
	detail(folder, "ObservationTop", Vector3.new(15.2, 0.12, 21.2), CFrame.new(deck + Vector3.new(0, 2.46, 0)), C.Ciano, Enum.Material.Neon)
	for i = 1, 3 do
		part(folder, "DeckStep", Vector3.new(2, i * 0.65, 8), CFrame.new(deck + Vector3.new(-12 - i * 1.5, i * 0.325, 0)), dark, Enum.Material.Metal)
	end

	addSign(folder, origin)
	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "SpawnTreino"
	spawnPad.Size = Vector3.new(8, 0.45, 8)
	spawnPad.CFrame = CFrame.new(origin + Vector3.new(0, 0.25, 14))
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Color = C.Violeta
	spawnPad.Material = Enum.Material.ForceField
	spawnPad.Parent = folder

	if cfg.AdjustLighting then applyLighting() end

	if cfg.TeleportOnSpawn then
		local function watch(player: Player)
			local function place(character: Model)
				task.wait(0.2)
				if character.Parent then
					character:PivotTo(CFrame.new(origin + Vector3.new(0, 4, 14)))
				end
			end
			player.CharacterAdded:Connect(place)
			if player.Character then task.spawn(place, player.Character) end
		end
		Players.PlayerAdded:Connect(watch)
		for _, player in Players:GetPlayers() do watch(player) end
	end
end

return ArenaService
