--!strict
-- Pátio urbano de treino: asfalto, fachadas de concreto, grafite e postes de rua.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)

local ArenaService = {}
local RED = Color3.fromRGB(130, 39, 34)
local PAPER = Color3.fromRGB(202, 190, 166)
local ASPHALT = Color3.fromRGB(35, 36, 37)
local CONCRETE = Color3.fromRGB(91, 89, 83)
local CONCRETE_DARK = Color3.fromRGB(55, 54, 51)
local METAL = Color3.fromRGB(53, 54, 54)
local WINDOW = Color3.fromRGB(25, 31, 35)
local WARM = Color3.fromRGB(255, 190, 120)

local function makePart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, collide: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = collide ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function detail(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	return makePart(parent, name, size, cf, color, material, false)
end

local function surfaceText(part: BasePart, face: Enum.NormalId, title: string, subtitle: string?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PaintedSign"
	gui.Face = face
	gui.PixelsPerStud = 30
	gui.LightInfluence = 1
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.7)
	label.Position = UDim2.fromScale(0, 0.06)
	label.Text = title
	label.TextColor3 = RED
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Rotation = -1
	label.Parent = gui

	if subtitle then
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.Size = UDim2.fromScale(1, 0.2)
		sub.Position = UDim2.fromScale(0, 0.76)
		sub.Text = subtitle
		sub.TextColor3 = PAPER
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.Parent = gui
	end
end

local function streetLamp(parent: Instance, base: Vector3, index: number)
	detail(parent, "LampBase", Vector3.new(1.8, 0.45, 1.8), CFrame.new(base + Vector3.new(0, 0.22, 0)), METAL, Enum.Material.Metal)
	makePart(parent, "LampPost", Vector3.new(0.35, 13, 0.35), CFrame.new(base + Vector3.new(0, 6.7, 0)), METAL, Enum.Material.Metal)
	detail(parent, "LampArm", Vector3.new(3.2, 0.28, 0.28), CFrame.new(base + Vector3.new(1.45, 12.9, 0)), METAL, Enum.Material.Metal)
	detail(parent, "LampShade", Vector3.new(1.1, 0.25, 0.8), CFrame.new(base + Vector3.new(2.75, 12.72, 0)), Color3.fromRGB(78, 72, 61), Enum.Material.Metal)
	local lightPart = detail(parent, "LampGlass", Vector3.new(0.7, 0.08, 0.52), CFrame.new(base + Vector3.new(2.75, 12.55, 0)), WARM, Enum.Material.SmoothPlastic)
	local light = Instance.new("PointLight")
	light.Color = WARM
	light.Range = 24
	light.Brightness = 1.5
	light.Shadows = true
	light.Parent = lightPart
end

local function fence(parent: Instance, center: Vector3, length: number, facing: string)
	local horizontal = facing == "X"
	local frame = if horizontal then CFrame.new(center) else CFrame.new(center) * CFrame.Angles(0, math.pi / 2, 0)
	local count = math.floor(length / 3)
	for i = 0, count do
		local x = -length / 2 + i * (length / count)
		detail(parent, "FencePost", Vector3.new(0.18, 5.2, 0.18), frame * CFrame.new(x, 2.6, 0), METAL, Enum.Material.Metal)
	end
	for y = 0, 2 do
		detail(parent, "FenceRail", Vector3.new(length, 0.16, 0.16), frame * CFrame.new(0, 0.35 + y * 2.15, 0), METAL, Enum.Material.Metal)
	end
	for i = 0, count do
		local x = -length / 2 + i * (length / count)
		detail(parent, "FenceBar", Vector3.new(0.055, 4.6, 0.055), frame * CFrame.new(x, 2.6, 0), Color3.fromRGB(79, 80, 79), Enum.Material.Metal)
	end
end

local function buildingFacade(parent: Instance, origin: Vector3, side: string, half: number)
	local center, size, rotation
	if side == "Back" then
		center, size, rotation = origin + Vector3.new(0, 9, -half + 1), Vector3.new(90, 18, 2), 0
	elseif side == "Front" then
		center, size, rotation = origin + Vector3.new(0, 9, half - 1), Vector3.new(90, 18, 2), math.pi
	elseif side == "Left" then
		center, size, rotation = origin + Vector3.new(-half + 1, 9, 0), Vector3.new(90, 18, 2), math.pi / 2
	else
		center, size, rotation = origin + Vector3.new(half - 1, 9, 0), Vector3.new(90, 18, 2), -math.pi / 2
	end
	local cf = CFrame.new(center) * CFrame.Angles(0, rotation, 0)
	makePart(parent, "BuildingFacade_" .. side, size, cf, CONCRETE, Enum.Material.Concrete)

	-- Janelas escuras e grades simples quebram a aparência de uma parede lisa.
	for i = -2, 2 do
		local windowCF = cf * CFrame.new(i * 14, 3.8, -1.08)
		detail(parent, "WindowRecess", Vector3.new(8.5, 4.2, 0.12), windowCF, CONCRETE_DARK, Enum.Material.Metal)
		detail(parent, "WindowGlass", Vector3.new(7.8, 3.4, 0.08), windowCF * CFrame.new(0, 0, -0.08), WINDOW, Enum.Material.Glass)
		detail(parent, "WindowSill", Vector3.new(9, 0.28, 0.32), windowCF * CFrame.new(0, -2.15, -0.15), METAL, Enum.Material.Metal)
	end

	-- Faixa comercial baixa: portas de aço e placas pintadas.
	local shutter = detail(parent, "StoreShutter", Vector3.new(13, 5.2, 0.18), cf * CFrame.new(0, -5.3, -1.12), Color3.fromRGB(69, 68, 64), Enum.Material.Metal)
	for i = 1, 8 do
		detail(parent, "ShutterGroove", Vector3.new(12.8, 0.045, 0.04), shutter.CFrame * CFrame.new(0, -2.3 + i * 0.55, -0.12), Color3.fromRGB(39, 40, 40), Enum.Material.Metal)
	end

	if side == "Back" then
		local sign = detail(parent, "GraffitiBoard", Vector3.new(20, 4.5, 0.15), cf * CFrame.new(-20, -4.0, -1.2), Color3.fromRGB(48, 45, 41), Enum.Material.WoodPlanks)
		surfaceText(sign, Enum.NormalId.Front, "MANOPLA DE RUA", "PÁTIO 09  /  TREINO")
	end
end

local function dumpster(parent: Instance, center: Vector3)
	makePart(parent, "Dumpster", Vector3.new(8, 3.2, 3.2), CFrame.new(center + Vector3.new(0, 1.6, 0)), Color3.fromRGB(55, 68, 60), Enum.Material.Metal)
	detail(parent, "DumpsterLid", Vector3.new(8.3, 0.25, 3.5), CFrame.new(center + Vector3.new(0, 3.3, 0)), Color3.fromRGB(37, 47, 42), Enum.Material.Metal)
	for i = -2, 2 do
		detail(parent, "DumpsterRib", Vector3.new(0.12, 2.7, 0.1), CFrame.new(center + Vector3.new(i * 1.35, 1.65, -1.65)), Color3.fromRGB(92, 101, 90), Enum.Material.Metal)
	end
end

local function bench(parent: Instance, center: Vector3)
	makePart(parent, "BenchSeat", Vector3.new(6, 0.28, 1.6), CFrame.new(center + Vector3.new(0, 1.3, 0)), Color3.fromRGB(93, 62, 41), Enum.Material.WoodPlanks)
	makePart(parent, "BenchBack", Vector3.new(6, 1.6, 0.22), CFrame.new(center + Vector3.new(0, 2.1, 0.68)), Color3.fromRGB(93, 62, 41), Enum.Material.WoodPlanks)
	for _, x in {-2.4, 2.4} do
		detail(parent, "BenchLeg", Vector3.new(0.25, 1.2, 1.25), CFrame.new(center + Vector3.new(x, 0.65, 0)), METAL, Enum.Material.Metal)
	end
end

local function lighting()
	Lighting.ClockTime = 19.1
	Lighting.Brightness = 1.65
	Lighting.Ambient = Color3.fromRGB(86, 78, 69)
	Lighting.OutdoorAmbient = Color3.fromRGB(104, 91, 76)
	Lighting.EnvironmentDiffuseScale = 0.45
	Lighting.EnvironmentSpecularScale = 0.25

	local atmosphere = Lighting:FindFirstChild("PulsoAtmosphere") :: Atmosphere?
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "PulsoAtmosphere"
		atmosphere.Parent = Lighting
	end
	atmosphere.Color = Color3.fromRGB(190, 166, 134)
	atmosphere.Decay = Color3.fromRGB(70, 65, 60)
	atmosphere.Density = 0.12
	atmosphere.Haze = 0.7
	atmosphere.Glare = 0.02

	local bloom = Lighting:FindFirstChild("PulsoBloom") :: BloomEffect?
	if bloom then bloom:Destroy() end
	local grade = Lighting:FindFirstChild("PulsoColorGrade") :: ColorCorrectionEffect?
	if not grade then
		grade = Instance.new("ColorCorrectionEffect")
		grade.Name = "PulsoColorGrade"
		grade.Parent = Lighting
	end
	grade.Brightness = -0.025
	grade.Contrast = 0.12
	grade.Saturation = -0.16
	grade.TintColor = Color3.fromRGB(255, 233, 205)
end

function ArenaService.build()
	local cfg = StyleConfig.Arena
	if not cfg.Enabled then return end
	local previous = workspace:FindFirstChild("PulsoAstralArena")
	if previous then previous:Destroy() end

	local origin, size = cfg.Origin, cfg.Size
	local half = size / 2
	local arena = Instance.new("Folder")
	arena.Name = "PulsoAstralArena"
	arena.Parent = workspace

	-- Asfalto escuro e calçadas de concreto.
	makePart(arena, "MainFloor", Vector3.new(size, 1.2, size), CFrame.new(origin - Vector3.new(0, 0.6, 0)), ASPHALT, Enum.Material.Asphalt)
	for _, x in {-half + 4, half - 4} do
		makePart(arena, "Sidewalk", Vector3.new(6, 0.35, size - 8), CFrame.new(origin + Vector3.new(x, -0.08, 0)), CONCRETE, Enum.Material.Concrete)
	end
	for _, z in {-half + 4, half - 4} do
		makePart(arena, "Curb", Vector3.new(size - 8, 0.35, 1), CFrame.new(origin + Vector3.new(0, -0.08, z)), CONCRETE_DARK, Enum.Material.Concrete)
	end

	-- Marcações gastas no piso: quadra improvisada de treino.
	local paint = Color3.fromRGB(166, 157, 140)
	detail(arena, "CourtLineTop", Vector3.new(42, 0.035, 0.16), CFrame.new(origin + Vector3.new(0, 0.03, -20)), paint, Enum.Material.SmoothPlastic)
	detail(arena, "CourtLineBottom", Vector3.new(42, 0.035, 0.16), CFrame.new(origin + Vector3.new(0, 0.03, 20)), paint, Enum.Material.SmoothPlastic)
	detail(arena, "CourtLineLeft", Vector3.new(0.16, 0.035, 40), CFrame.new(origin + Vector3.new(-21, 0.03, 0)), paint, Enum.Material.SmoothPlastic)
	detail(arena, "CourtLineRight", Vector3.new(0.16, 0.035, 40), CFrame.new(origin + Vector3.new(21, 0.03, 0)), paint, Enum.Material.SmoothPlastic)
	detail(arena, "CenterMark", Vector3.new(0.16, 0.035, 12), CFrame.new(origin + Vector3.new(0, 0.03, 0)), paint, Enum.Material.SmoothPlastic)
	detail(arena, "SpawnMark", Vector3.new(8, 0.025, 0.22), CFrame.new(origin + Vector3.new(0, 0.035, 14)), RED, Enum.Material.SmoothPlastic)

	-- Fachadas ao redor criam uma rua fechada, mas deixam o centro livre para a luta.
	for _, side in {"Back", "Front", "Left", "Right"} do
		buildingFacade(arena, origin, side, half)
	end

	-- Trechos de grade e postes, como pátio cercado.
	fence(arena, origin + Vector3.new(-half + 3.5, 0, -5), 22, "Z")
	fence(arena, origin + Vector3.new(half - 3.5, 0, 5), 22, "Z")

	streetLamp(arena, origin + Vector3.new(-half + 10, 0, -half + 9), 1)
	streetLamp(arena, origin + Vector3.new(half - 10, 0, -half + 9), 2)
	streetLamp(arena, origin + Vector3.new(-half + 10, 0, half - 9), 3)
	streetLamp(arena, origin + Vector3.new(half - 10, 0, half - 9), 4)

	dumpster(arena, origin + Vector3.new(-half + 10, 0, -half + 15))
	bench(arena, origin + Vector3.new(half - 12, 0, half - 17))

	-- Manhole cover e pequenas marcas na rua, todos sem emissão de luz.
	local cover = detail(arena, "ManholeCover", Vector3.new(0.18, 3.4, 3.4), CFrame.new(origin + Vector3.new(-28, 0.03, 22)) * CFrame.Angles(0, 0, math.rad(90)), METAL, Enum.Material.Metal)
	cover.Shape = Enum.PartType.Cylinder
	for i = 1, 6 do
		local x = -half + 16 + i * 9
		detail(arena, "RoadDash", Vector3.new(3.2, 0.03, 0.16), CFrame.new(origin + Vector3.new(x, 0.025, half - 13)), paint, Enum.Material.SmoothPlastic)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnTreino"
	spawn.Size = Vector3.new(7, 0.35, 7)
	spawn.CFrame = CFrame.new(origin + Vector3.new(0, 0.2, 14))
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = CONCRETE
	spawn.Material = Enum.Material.Concrete
	spawn.Parent = arena

	if cfg.AdjustLighting then lighting() end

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
