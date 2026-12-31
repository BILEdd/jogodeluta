--!strict
-- Rua de treino montada com os modelos do kit City.
-- A rua reta, as calcadas e os carros estacionados seguem a referencia Fallstreet.
-- As paredes grandes do kit viram blocos quebráveis. Props de combate levam a tag Destructible.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local CityKitColors = require(Shared.Config.CityKitColors)
local DestructionService = require(script.Parent.DestructionService)

local ArenaService = {}

local ASFALTO = Color3.fromRGB(42, 42, 46)
local CALCADA = Color3.fromRGB(118, 112, 104)
local MEIOFIO = Color3.fromRGB(92, 86, 80)
local METAL = Color3.fromRGB(72, 74, 78)
local FAIXA = Color3.fromRGB(228, 206, 92)
local MADEIRA = Color3.fromRGB(122, 86, 54)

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

local function group(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function decor(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = part(parent, name, size, cf, color, material)
	p.CanCollide = false
	p.CanQuery = false
	return p
end

local function destructible(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = part(parent, name, size, cf, color, material)
	DestructionService.mark(p)
	return p
end

local function namedKit(name: string): Instance?
	local kit = ServerStorage:FindFirstChild(name)
	if kit and (kit:IsA("Folder") or kit:IsA("Model")) then
		return kit
	end
	return nil
end

local function liveKit(): Folder
	local existing = namedKit("CityKitLive")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local created = Instance.new("Folder")
	created.Name = "CityKitLive"
	created.Parent = ServerStorage
	return created
end

local function anchorModel(model: Model)
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = true
		end
	end
end

local function paintLookup(palette: { [string]: any }, name: string): any
	local paint = palette[name]
	if paint then
		return paint
	end
	for key, value in palette do
		if #key > #name and string.sub(key, -#name) == name and string.sub(key, -#name - 1, -#name - 1) == "_" then
			return value
		end
	end
	return nil
end

local function loudGreen(color: Color3): boolean
	return color.G > 0.38 and color.G > color.R + 0.12 and color.G > color.B + 0.08
end

local function paintModel(model: Model, kitName: string)
	local palette = CityKitColors[kitName]
	for _, inst in model:GetDescendants() do
		if inst:IsA("BasePart") then
			local paint = if palette then paintLookup(palette, inst.Name) else nil
			if not paint and palette and inst.Parent then
				paint = paintLookup(palette, inst.Parent.Name)
			end
			if paint then
				inst.Color = paint.color
				inst.Material = paint.material
				if paint.transparency then
					inst.Transparency = paint.transparency
				end
			end
			if loudGreen(inst.Color) or string.find(inst.Name, "Green", 1, true) then
				if string.find(inst.Name, "Foliage", 1, true) or string.find(inst.Name, "Hedge", 1, true) or string.find(inst.Name, "Leaf", 1, true) then
					inst.Color = Color3.fromRGB(92, 78, 58)
				else
					inst.Color = Color3.fromRGB(78, 80, 84)
					inst.Material = Enum.Material.Metal
				end
			end
		end
	end
end

local SIGNATURE: { [string]: { string } } = {
	["basketball-half-court"] = { "CourtSlab" },
	["brick-city-apartment"] = { "Apt_Brick" },
	["brick-fire-station"] = { "GarageDoor_1", "GarageDoor_2" },
	["city-bike-props"] = { "BikeRack_TwoBikes" },
	["city-dumpster"] = { "ForkPockets" },
	["construction-site-props"] = { "Pallet_Slat_0" },
	["green-newsstand-kiosk"] = { "Awning_Stripe_0" },
	["ladder-fire-truck"] = { "Door_L1" },
	["low-poly-city-bus"] = { "Body_WindowBand" },
	["low-poly-city-cafe"] = { "Awning_Red", "Awning_Rail", "Doorstep" },
	["low-poly-corner-shop"] = { "ShopFloor", "CornerShop", "Awning_Canvas", "ShopWindow_Glass", "Awning_Valance" },
	["low-poly-food-truck"] = { "Burger_BunBottom" },
	["low-poly-park-props"] = { "Bird_Beak" },
	["low-poly-playground-set"] = { "Seesaw" },
	["low-poly-rooftop-props"] = { "AC_Unit_A_Body" },
	["low-poly-taxi-cab"] = { "Door_FrontLeft" },
	["low-poly-traffic-props"] = { "PedestrianSignal_Head" },
	["park-fish-fountain"] = { "Fish_Sculpture" },
	["red-phone-booth"] = { "Booth_Body" },
	["roadside-billboard"] = { "CatwalkBeam_1" },
	["scaffolding-kit"] = { "Scaffold_Bay" },
	["street-hot-dog-cart"] = { "Bottle_Ketchup" },
	["street-market-tents"] = { "Tent_Produce_Canopy", "Chalkboard_Stand" },
	["street-vending-machine"] = { "RecyclingBin" },
	["subway-entrance"] = { "NewsPrint" },
}

local function hasSignature(model: Model, kitName: string): boolean
	local signatures = SIGNATURE[kitName]
	if not signatures then
		return false
	end
	for _, signature in signatures do
		if model:FindFirstChild(signature, true) then
			return true
		end
	end
	return false
end

local function modelName(model: Model): string?
	if SIGNATURE[model.Name] then
		return model.Name
	end
	for kitName in SIGNATURE do
		if hasSignature(model, kitName) then
			return kitName
		end
	end
	return nil
end

-- Os GLB importados chegam no Workspace com o nome Scene, soltos ou dentro de Folder.
-- O jogo tira eles da rua e guarda uma copia em ServerStorage.
local function adoptFrom(container: Instance, target: Folder)
	for _, child in container:GetChildren() do
		if child:IsA("Model") then
			local name = modelName(child)
			if not name then
				local sample = {}
				for _, desc in child:GetDescendants() do
					if #sample >= 8 then
						break
					end
					table.insert(sample, desc.Name)
				end
				warn("[Arena] solto " .. table.concat(sample, ","))
			end
			if name then
				if target:FindFirstChild(name) then
					child:Destroy()
				else
					child.Name = name
					paintModel(child, name)
					child.Parent = target
				end
			end
		elseif child:IsA("Folder") and child.Name == "Folder" then
			adoptFrom(child, target)
			if #child:GetChildren() == 0 then
				child:Destroy()
			end
		end
	end
end

local function adoptLooseKits()
	adoptFrom(workspace, liveKit())
end

local function findKitModel(name: string): Model?
	for _, folderName in { "CityKit", "CityKitLive" } do
		local kit = namedKit(folderName)
		if kit then
			local named = kit:FindFirstChild(name, true)
			if named and named:IsA("Model") then
				return named
			end
			if SIGNATURE[name] then
				for _, child in kit:GetDescendants() do
					if child:IsA("Model") and child.Parent and (child.Parent == kit or child.Parent:IsA("Folder")) and hasSignature(child, name) then
						return child
					end
				end
			end
		end
	end
	return nil
end

local FRONT = {
	["brick-city-apartment"] = { "Door" },
	["low-poly-city-cafe"] = { "Door", "Door_Glass", "Window_Glass", "Awning_Rail", "Doorstep", "Sign_Board" },
	["low-poly-corner-shop"] = { "ShopWindow_Glass", "Awning_Canvas", "SignBoard", "Door", "Curb_Front" },
	["brick-fire-station"] = { "GarageDoor_1", "GarageDoor_2", "Door" },
}

local function markerPosition(model: Model, name: string): Vector3?
	local inst = model:FindFirstChild(name, true)
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	local sum = Vector3.zero
	local count = 0
	for _, desc in inst:GetDescendants() do
		if desc:IsA("BasePart") then
			sum += desc.Position
			count += 1
		end
	end
	if count > 0 then
		return sum / count
	end
	if inst:IsA("Model") then
		return inst:GetPivot().Position
	end
	return nil
end

local function sitOnGround(model: Model, groundY: number)
	local boundsCf, boundsSize = model:GetBoundingBox()
	local bottom = boundsCf.Position.Y - boundsSize.Y / 2
	local lift = groundY - bottom
	if math.abs(lift) > 0.05 then
		model:PivotTo(model:GetPivot() + Vector3.new(0, lift, 0))
	end
end

-- A frente sai do centro da caixa ate a media das pecas da fachada.
-- Uma porta fora do eixo nao pode decidir sozinha para onde o predio olha.
local function frontPoint(model: Model): Vector3?
	local names = FRONT[model.Name]
	if not names then
		return nil
	end
	local center = model:GetBoundingBox().Position
	local sum = Vector3.zero
	local count = 0
	for _, name in names do
		local point = markerPosition(model, name)
		if point then
			local flat = Vector3.new(point.X - center.X, 0, point.Z - center.Z)
			if flat.Magnitude >= 1 then
				sum += Vector3.new(point.X, 0, point.Z)
				count += 1
			end
		end
	end
	if count == 0 then
		return nil
	end
	return sum / count
end

local function faceStreet(model: Model, faceDir: Vector3)
	local front = frontPoint(model)
	if not front then
		return
	end
	local pivot = model:GetPivot()
	local center = model:GetBoundingBox().Position
	local current = Vector3.new(front.X - center.X, 0, front.Z - center.Z)
	if current.Magnitude < 0.4 then
		return
	end
	local from = CFrame.lookAt(Vector3.zero, current.Unit)
	local to = CFrame.lookAt(Vector3.zero, faceDir)
	local turned = CFrame.new(pivot.Position) * (to * from:Inverse()) * (pivot - pivot.Position)
	model:PivotTo(turned)
end

local function placeKit(parent: Instance, name: string, cf: CFrame, breakable: boolean): Model?
	local template = findKitModel(name)
	if not template then
		return nil
	end
	local clone = template:Clone()
	clone.Name = name
	paintModel(clone, name)
	anchorModel(clone)
	clone.Parent = parent
	clone:PivotTo(cf)
	sitOnGround(clone, cf.Position.Y)
	if breakable then
		DestructionService.markModel(clone)
	end
	return clone
end

-- Predio do kit com a fachada na calcada, virada para a rua.
local function placeBuilding(parent: Instance, name: string, origin: Vector3, z: number, side: number, breakable: boolean): Model?
	local model = placeKit(parent, name, CFrame.new(origin + Vector3.new(side * 46, 0, z)), breakable)
	if not model then
		return nil
	end
	local faceDir = Vector3.new(-side, 0, 0)
	faceStreet(model, faceDir)
	local center = model:GetBoundingBox().Position
	local extents = model:GetExtentsSize()
	local frontX = center.X - side * (extents.X / 2)
	local targetX = origin.X + side * 28
	model:PivotTo(model:GetPivot() + Vector3.new(targetX - frontX, 0, (origin.Z + z) - center.Z))
	sitOnGround(model, origin.Y)
	return model
end

local WALL_PART = {
	Apt_Brick = true,
	Building = true,
	UpperWalls = true,
	Wall_Back = true,
	Wall_Left = true,
	Wall_Right = true,
	Station_Building = true,
	HoseBay = true,
	HoseTower = true,
}

local function applyLighting()
	Lighting.ClockTime = 14.4
	Lighting.GeographicLatitude = 12
	Lighting.Ambient = Color3.fromRGB(148, 142, 134)
	Lighting.OutdoorAmbient = Color3.fromRGB(186, 178, 166)
	Lighting.Brightness = 3.4
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.12
	Lighting.EnvironmentDiffuseScale = 0.9
	Lighting.EnvironmentSpecularScale = 0.5
	Lighting.ColorShift_Top = Color3.fromRGB(255, 246, 232)
	Lighting.ColorShift_Bottom = Color3.fromRGB(176, 168, 156)
	Lighting.FogColor = Color3.fromRGB(196, 204, 214)
	Lighting.FogStart = 620
	Lighting.FogEnd = 1400
	pcall(function()
		local lightingAny = Lighting :: any
		lightingAny.LightingStyle = Enum.LightingStyle.Realistic
		lightingAny.PrioritizeLightingQuality = true
	end)

	local bloom = Lighting:FindFirstChild("PulsoBloom")
	if bloom and bloom:IsA("BloomEffect") then
		bloom.Intensity = 0.18
		bloom.Size = 16
		bloom.Threshold = 1.6
	end

	local grade = Lighting:FindFirstChild("PulsoRuaCC")
	if not grade then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "PulsoRuaCC"
		cc.Parent = Lighting
		grade = cc
	end
	if grade and grade:IsA("ColorCorrectionEffect") then
		grade.TintColor = Color3.fromRGB(255, 248, 238)
		grade.Contrast = 0.12
		grade.Saturation = 0.08
		grade.Brightness = 0.04
	end

	local atmosphere = Lighting:FindFirstChild("PulsoAtmosphere")
	if not atmosphere then
		local created = Instance.new("Atmosphere")
		created.Name = "PulsoAtmosphere"
		created.Parent = Lighting
		atmosphere = created
	end
	if atmosphere and atmosphere:IsA("Atmosphere") then
		atmosphere.Density = 0.04
		atmosphere.Offset = 0.01
		atmosphere.Color = Color3.fromRGB(198, 206, 216)
		atmosphere.Decay = Color3.fromRGB(160, 166, 174)
		atmosphere.Glare = 0.08
		atmosphere.Haze = 0.04
		pcall(function()
			local atmosphereAny = atmosphere :: any
			atmosphereAny.StartDistance = 140
		end)
	end
end

function ArenaService.build()
	local cfg = StyleConfig.Arena
	if not cfg.Enabled then
		return
	end
	local o = cfg.Origin
	local length = cfg.Length or 248
	local width = cfg.Width or 92
	local halfL = length / 2
	local halfW = width / 2

	local previous = workspace:FindFirstChild("PulsoAstralArena")
	if previous then
		previous:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "PulsoAstralArena"
	folder.Parent = workspace

	local rua = group(folder, "Rua")
	local fachadas = group(folder, "Fachadas")
	local predios = group(folder, "Predios")
	local props = group(folder, "Props")
	local fundo = group(folder, "Fundo")

	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate.Transparency = 1
		baseplate.CanCollide = false
	end
	local hello = workspace:FindFirstChild("Script")
	if hello and hello:IsA("BaseScript") then
		hello:Destroy()
	end
	pcall(function()
		workspace.Terrain:Clear()
	end)

	adoptLooseKits()
	local leftover = workspace:FindFirstChild("Folder")
	if leftover and leftover:IsA("Folder") then
		leftover:Destroy()
	end
	for _, child in workspace:GetChildren() do
		if child.Name == "Scene" then
			child:Destroy()
		end
	end

	local streetHalf = 12
	local walk = 8
	local frontLine = streetHalf + walk
	part(rua, "Chao", Vector3.new(420, 1, 420), CFrame.new(o - Vector3.new(0, 0.5, 0)), Color3.fromRGB(86, 82, 76), Enum.Material.Concrete)
	part(rua, "Asfalto", Vector3.new(streetHalf * 2, 0.4, length), CFrame.new(o + Vector3.new(0, 0.05, 0)), ASFALTO, Enum.Material.Asphalt)
	part(rua, "CalcadaEsq", Vector3.new(walk, 0.45, length), CFrame.new(o + Vector3.new(-(streetHalf + walk / 2), 0.12, 0)), CALCADA, Enum.Material.Concrete)
	part(rua, "CalcadaDir", Vector3.new(walk, 0.45, length), CFrame.new(o + Vector3.new(streetHalf + walk / 2, 0.12, 0)), CALCADA, Enum.Material.Concrete)
	part(rua, "MeioFioEsq", Vector3.new(0.45, 0.5, length), CFrame.new(o + Vector3.new(-streetHalf - 0.1, 0.18, 0)), MEIOFIO, Enum.Material.Concrete)
	part(rua, "MeioFioDir", Vector3.new(0.45, 0.5, length), CFrame.new(o + Vector3.new(streetHalf + 0.1, 0.18, 0)), MEIOFIO, Enum.Material.Concrete)

	for z = -halfL + 10, halfL - 10, 10 do
		decor(rua, "Faixa", Vector3.new(0.4, 0.06, 4.2), CFrame.new(o + Vector3.new(0, 0.28, z)), FAIXA, Enum.Material.SmoothPlastic)
	end
	for x = -8, 8, 2.2 do
		decor(rua, "Zebra", Vector3.new(1.2, 0.06, 6.4), CFrame.new(o + Vector3.new(x, 0.28, 18)), Color3.fromRGB(226, 220, 206), Enum.Material.SmoothPlastic)
	end

	local placed = 0
	local function put(name: string, cf: CFrame, breakable: boolean)
		if placeKit(props, name, cf, breakable) then
			placed += 1
		end
	end

	local function plant(parent: Instance, name: string, side: number, z: number, breakable: boolean): Model?
		local model = placeKit(parent, name, CFrame.new(o + Vector3.new(side * 40, 0, z)), breakable)
		if not model then
			warn("[Arena] modelo ausente: " .. name)
			return nil
		end
		placed += 1
		faceStreet(model, Vector3.new(-side, 0, 0))
		sitOnGround(model, o.Y)
		local boundsCf, extents = model:GetBoundingBox()
		local frontX = boundsCf.Position.X - side * (extents.X / 2)
		local targetX = o.X + side * (frontLine + 0.4)
		model:PivotTo(model:GetPivot() + Vector3.new(targetX - frontX, 0, (o.Z + z) - boundsCf.Position.Z))
		sitOnGround(model, o.Y)
		return model
	end

	local function pack(side: number, names: { string })
		local cursor = -halfL + 16
		for _, name in names do
			local model = plant(predios, name, side, cursor + 12, false)
			if model then
				for _, inst in model:GetDescendants() do
					if inst:IsA("BasePart") and WALL_PART[inst.Name] then
						inst:SetAttribute("KitWall", true)
						DestructionService.mark(inst)
					end
				end
				DestructionService.markModel(model)
				local _, extents = model:GetBoundingBox()
				cursor += extents.Z + 1.4
			else
				cursor += 28
			end
		end
	end

	pack(-1, {
		"brick-city-apartment",
		"low-poly-city-cafe",
		"low-poly-corner-shop",
		"brick-city-apartment",
		"brick-fire-station",
		"brick-city-apartment",
	})
	pack(1, {
		"brick-city-apartment",
		"low-poly-corner-shop",
		"low-poly-city-cafe",
		"brick-city-apartment",
		"brick-city-apartment",
		"brick-fire-station",
	})

	for _, z in { -96, -48, 0, 48, 96 } do
		plant(fundo, "brick-city-apartment", -1, z, false)
		plant(fundo, "brick-city-apartment", 1, z, false)
	end
	for _, model in fundo:GetChildren() do
		if model:IsA("Model") then
			local side = if model:GetBoundingBox().Position.X < o.X then -1 else 1
			model:PivotTo(model:GetPivot() + Vector3.new(side * 28, 0, 0))
			sitOnGround(model, o.Y)
		end
	end

	put("low-poly-city-bus", CFrame.new(o + Vector3.new(9.3, 0, -46)) * CFrame.Angles(0, math.rad(180), 0), true)
	put("low-poly-taxi-cab", CFrame.new(o + Vector3.new(-9.2, 0, -16)), true)
	put("low-poly-taxi-cab", CFrame.new(o + Vector3.new(9.2, 0, 30)) * CFrame.Angles(0, math.rad(180), 0), true)
	put("ladder-fire-truck", CFrame.new(o + Vector3.new(-9.3, 0, 68)), true)
	put("low-poly-food-truck", CFrame.new(o + Vector3.new(9.3, 0, -82)) * CFrame.Angles(0, math.rad(180), 0), true)
	put("city-dumpster", CFrame.new(o + Vector3.new(-17.2, 0, -40)) * CFrame.Angles(0, math.rad(90), 0), true)
	put("city-dumpster", CFrame.new(o + Vector3.new(17.2, 0, 36)) * CFrame.Angles(0, math.rad(-90), 0), true)
	put("red-phone-booth", CFrame.new(o + Vector3.new(-17.2, 0, 14)), true)
	put("street-hot-dog-cart", CFrame.new(o + Vector3.new(17.2, 0, -12)) * CFrame.Angles(0, math.rad(-20), 0), true)
	put("street-vending-machine", CFrame.new(o + Vector3.new(-17.2, 0, 54)) * CFrame.Angles(0, math.rad(90), 0), true)
	put("green-newsstand-kiosk", CFrame.new(o + Vector3.new(17.2, 0, 62)) * CFrame.Angles(0, math.rad(-90), 0), true)
	put("subway-entrance", CFrame.new(o + Vector3.new(-17.4, 0, 92)), true)
	put("street-market-tents", CFrame.new(o + Vector3.new(17.4, 0, 96)), true)
	put("scaffolding-kit", CFrame.new(o + Vector3.new(-34, 0, -112)), true)
	put("construction-site-props", CFrame.new(o + Vector3.new(-28, 0, -112)), true)
	put("low-poly-traffic-props", CFrame.new(o + Vector3.new(0, 0, -118)), true)
	put("city-bike-props", CFrame.new(o + Vector3.new(17.4, 0, -58)), true)
	put("roadside-billboard", CFrame.new(o + Vector3.new(36, 0, -120)), true)
	put("basketball-half-court", CFrame.new(o + Vector3.new(-86, 0, 18)), true)
	put("low-poly-playground-set", CFrame.new(o + Vector3.new(86, 0, 22)), true)
	put("park-fish-fountain", CFrame.new(o + Vector3.new(86, 0, -24)), true)
	put("low-poly-park-props", CFrame.new(o + Vector3.new(-86, 0, -30)), true)

	folder:SetAttribute("KitModels", placed)

	destructible(props, "Caixote", Vector3.new(2.4, 2.4, 2.4), CFrame.new(o + Vector3.new(-10.5, 1.4, 6)), MADEIRA, Enum.Material.Wood)
	destructible(props, "Caixote", Vector3.new(2.2, 2.2, 2.2), CFrame.new(o + Vector3.new(10.5, 1.3, 6)), MADEIRA, Enum.Material.Wood)
	destructible(props, "Poste", Vector3.new(0.32, 11, 0.32), CFrame.new(o + Vector3.new(-13.2, 5.6, -28)), METAL, Enum.Material.Metal)
	destructible(props, "Poste", Vector3.new(0.32, 11, 0.32), CFrame.new(o + Vector3.new(13.2, 5.6, 28)), METAL, Enum.Material.Metal)
	destructible(props, "Poste", Vector3.new(0.32, 11, 0.32), CFrame.new(o + Vector3.new(-13.2, 5.6, 56)), METAL, Enum.Material.Metal)
	destructible(props, "Poste", Vector3.new(0.32, 11, 0.32), CFrame.new(o + Vector3.new(13.2, 5.6, -56)), METAL, Enum.Material.Metal)

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "SpawnTreino"
	spawnPad.Size = Vector3.new(8, 0.3, 8)
	spawnPad.CFrame = CFrame.new(o + Vector3.new(0, 0.28, 14))
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Color = CALCADA
	spawnPad.Material = Enum.Material.Concrete
	spawnPad.Transparency = 0.2
	spawnPad.Parent = folder

	if cfg.AdjustLighting then
		applyLighting()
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
