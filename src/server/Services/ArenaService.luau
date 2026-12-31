--!strict
-- Quarteirao de treino montado em blocos.
-- Referencias de organizacao: kit City da Shuriken (predio, loja, poste, veiculo)
-- e Fallstreet (fachada gasta, loja no terreo, rua reta). Os arquivos nao entram no jogo.
-- Eixo spawn-dummy fica livre. Pecas de combate levam a tag Destructible.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StyleConfig = require(Shared.Config.StyleConfig)
local EffectsConfig = require(Shared.Config.EffectsConfig)
local DestructionService = require(script.Parent.DestructionService)

local ArenaService = {}

local ASFALTO = Color3.fromRGB(42, 42, 44)
local CALCADA = Color3.fromRGB(118, 114, 108)
local CONCRETO = Color3.fromRGB(92, 88, 82)
local TIJOLO = Color3.fromRGB(98, 62, 52)
local METAL = Color3.fromRGB(58, 58, 60)
local FAIXA = Color3.fromRGB(196, 184, 92)
local AMBAR = Color3.fromRGB(232, 176, 92)
local VIDRO = Color3.fromRGB(48, 56, 62)
local CARVAO = Color3.fromRGB(28, 28, 30)
local VERMELHO = Color3.fromRGB(132, 42, 38)
local MADEIRA = Color3.fromRGB(104, 78, 50)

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
	local n = math.noise(cf.Position.X * 0.07, cf.Position.Y * 0.13, cf.Position.Z * 0.07)
	local wear = n * 0.045
	p.Color = Color3.new(
		math.clamp(color.R + wear, 0, 1),
		math.clamp(color.G + wear * 0.8, 0, 1),
		math.clamp(color.B + wear * 0.65, 0, 1)
	)
	if material == Enum.Material.Metal or material == Enum.Material.DiamondPlate then
		p.Reflectance = 0.16
	elseif material == Enum.Material.Glass then
		p.Reflectance = 0.28
	else
		p.Reflectance = 0.02
	end
	if size.Magnitude < 2.2 then
		p.CastShadow = false
	end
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

local function lamp(parent: Instance, cf: CFrame)
	local poste = destructible(parent, "Poste", Vector3.new(0.35, 12, 0.35), cf * CFrame.new(0, 6, 0), METAL, Enum.Material.Metal)
	local braco = decor(parent, "Braco", Vector3.new(2.4, 0.22, 0.22), cf * CFrame.new(1.1, 11.6, 0), METAL, Enum.Material.Metal)
	local cabeca = decor(parent, "Luminaria", Vector3.new(1.1, 0.35, 0.7), cf * CFrame.new(2.1, 11.4, 0), Color3.fromRGB(36, 34, 32), Enum.Material.Metal)
	local light = Instance.new("PointLight")
	light.Color = AMBAR
	light.Range = 28
	light.Brightness = 1.4
	light.Parent = cabeca
	poste.CanCollide = true
	part(parent, "BasePoste", Vector3.new(0.7, 0.35, 0.7), cf * CFrame.new(0, 0.18, 0), METAL, Enum.Material.Metal)
	return cabeca
end

local function cable(parent: Instance, from: Vector3, to: Vector3)
	local delta = to - from
	local mid = from + delta / 2
	local fio = decor(parent, "Fio", Vector3.new(0.08, 0.08, delta.Magnitude), CFrame.lookAt(mid, to), Color3.fromRGB(22, 22, 24), Enum.Material.SmoothPlastic)
	fio.CanCollide = false
end

local function graffiti(parent: Instance, cf: CFrame, color: Color3)
	decor(parent, "Grafite", Vector3.new(4.6, 2.2, 0.12), cf, color, Enum.Material.SmoothPlastic)
	decor(parent, "GrafiteRisco", Vector3.new(3.2, 0.18, 0.14), cf * CFrame.new(0.2, 0.4, -0.02), CARVAO, Enum.Material.SmoothPlastic)
	decor(parent, "GrafiteRisco", Vector3.new(2.4, 0.16, 0.14), cf * CFrame.new(-0.3, -0.35, -0.02) * CFrame.Angles(0, 0, math.rad(18)), Color3.fromRGB(210, 196, 168), Enum.Material.SmoothPlastic)
end

local function window(host: BasePart, offset: CFrame)
	local janela = decor(host, "Janela", Vector3.new(3.2, 2.4, 0.2), host.CFrame * offset, VIDRO, Enum.Material.Glass)
	janela.Transparency = 0.35
	decor(host, "Moldura", Vector3.new(3.5, 0.16, 0.22), host.CFrame * offset * CFrame.new(0, 1.25, 0), METAL, Enum.Material.Metal)
	decor(host, "Peitoril", Vector3.new(3.6, 0.18, 0.28), host.CFrame * offset * CFrame.new(0, -1.28, -0.04), CONCRETO, Enum.Material.Concrete)
	if host.Position.Y > 6 and (math.floor(host.Position.X + host.Position.Z) % 3 == 0) then
		janela.Color = Color3.fromRGB(186, 142, 78)
		janela.Material = Enum.Material.SmoothPlastic
		janela.Transparency = 0.2
		local light = Instance.new("PointLight")
		light.Color = AMBAR
		light.Range = 10
		light.Brightness = 0.55
		light.Parent = janela
	end
end

local function roofKit(parent: Instance, origin: Vector3, size: Vector3, roofY: number)
	part(parent, "CaixaDagua", Vector3.new(2.2, 2.4, 2.2),
		CFrame.new(origin + Vector3.new(-size.X * 0.22, roofY + 1.5, size.Z * 0.18)), Color3.fromRGB(86, 78, 62), Enum.Material.Metal)
	part(parent, "Antena", Vector3.new(0.12, 4.2, 0.12),
		CFrame.new(origin + Vector3.new(size.X * 0.28, roofY + 2.4, -size.Z * 0.2)), METAL, Enum.Material.Metal)
	decor(parent, "AntenaBraco", Vector3.new(1.4, 0.08, 0.08),
		CFrame.new(origin + Vector3.new(size.X * 0.28, roofY + 4.2, -size.Z * 0.2)), METAL, Enum.Material.Metal)
end

local function van(parent: Instance, cf: CFrame, color: Color3)
	destructible(parent, "Van", Vector3.new(8.4, 2.6, 3.6), cf * CFrame.new(0, 1.7, 0), color, Enum.Material.Metal)
	part(parent, "VanCabine", Vector3.new(2.6, 2.1, 3.4), cf * CFrame.new(3.2, 2.9, 0), color, Enum.Material.Metal)
	decor(parent, "VanVidro", Vector3.new(0.12, 1.3, 2.8), cf * CFrame.new(4.45, 3.15, 0), VIDRO, Enum.Material.Glass).Transparency = 0.3
	decor(parent, "Farol", Vector3.new(0.12, 0.28, 0.4), cf * CFrame.new(4.5, 1.7, 1.2), Color3.fromRGB(196, 184, 140), Enum.Material.SmoothPlastic)
	decor(parent, "Farol", Vector3.new(0.12, 0.28, 0.4), cf * CFrame.new(4.5, 1.7, -1.2), Color3.fromRGB(196, 184, 140), Enum.Material.SmoothPlastic)
	for _, wheel in {
		cf * CFrame.new(-2.6, 0.55, 1.7),
		cf * CFrame.new(-2.6, 0.55, -1.7),
		cf * CFrame.new(2.8, 0.55, 1.7),
		cf * CFrame.new(2.8, 0.55, -1.7),
	} do
		local tire = part(parent, "Roda", Vector3.new(0.45, 1.1, 1.1), wheel * CFrame.Angles(0, math.rad(90), 0), CARVAO, Enum.Material.Rubber)
		tire.Shape = Enum.PartType.Cylinder
	end
end

local function steam(host: BasePart)
	local e = Instance.new("ParticleEmitter")
	e.Texture = EffectsConfig.texture("Smoke")
	e.Color = ColorSequence.new(Color3.fromRGB(168, 160, 148))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.2) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(1.4, 2.2)
	e.Speed = NumberRange.new(1.2, 2.4)
	e.SpreadAngle = Vector2.new(18, 18)
	e.Rate = 4
	e.LightEmission = 0
	e.LightInfluence = 0.7
	e.Acceleration = Vector3.new(0, 1.4, 0)
	e.Parent = host
end

local function tree(parent: Instance, cf: CFrame)
	part(parent, "Canteiro", Vector3.new(2.4, 0.45, 2.4), cf * CFrame.new(0, 0.28, 0), Color3.fromRGB(78, 72, 64), Enum.Material.Concrete)
	part(parent, "Tronco", Vector3.new(0.38, 4.2, 0.38), cf * CFrame.new(0, 2.4, 0), Color3.fromRGB(78, 58, 40), Enum.Material.Wood)
	local copa = part(parent, "Copa", Vector3.new(3.6, 2.8, 3.6), cf * CFrame.new(0, 5.1, 0), Color3.fromRGB(52, 68, 46), Enum.Material.Grass)
	copa.Shape = Enum.PartType.Ball
	copa.CanCollide = false
end

local function trafficLight(parent: Instance, cf: CFrame)
	destructible(parent, "SemaforoPoste", Vector3.new(0.22, 8.4, 0.22), cf * CFrame.new(0, 4.2, 0), METAL, Enum.Material.Metal)
	part(parent, "SemaforoCaixa", Vector3.new(0.7, 2.1, 0.55), cf * CFrame.new(0, 8.1, 0), CARVAO, Enum.Material.Metal)
	decor(parent, "SemaforoLuz", Vector3.new(0.32, 0.32, 0.12), cf * CFrame.new(0, 8.7, -0.28), Color3.fromRGB(92, 36, 32), Enum.Material.SmoothPlastic)
	decor(parent, "SemaforoLuz", Vector3.new(0.32, 0.32, 0.12), cf * CFrame.new(0, 8.1, -0.28), Color3.fromRGB(168, 128, 52), Enum.Material.SmoothPlastic)
	decor(parent, "SemaforoLuz", Vector3.new(0.32, 0.32, 0.12), cf * CFrame.new(0, 7.5, -0.28), Color3.fromRGB(42, 78, 48), Enum.Material.SmoothPlastic)
end

local function shelter(parent: Instance, cf: CFrame)
	part(parent, "PontoOnibus", Vector3.new(6.4, 0.16, 2.6), cf * CFrame.new(0, 3.3, 0), METAL, Enum.Material.Metal)
	part(parent, "PontoPoste", Vector3.new(0.18, 3.2, 0.18), cf * CFrame.new(-2.9, 1.6, 1.1), METAL, Enum.Material.Metal)
	part(parent, "PontoPoste", Vector3.new(0.18, 3.2, 0.18), cf * CFrame.new(2.9, 1.6, 1.1), METAL, Enum.Material.Metal)
	decor(parent, "PontoVidro", Vector3.new(6.1, 2.4, 0.1), cf * CFrame.new(0, 1.7, 1.2), VIDRO, Enum.Material.Glass).Transparency = 0.45
	part(parent, "PontoBanco", Vector3.new(4.2, 0.18, 0.7), cf * CFrame.new(0, 1.05, 0.4), MADEIRA, Enum.Material.Wood)
end

function ArenaService.build()
	local cfg = StyleConfig.Arena
	if not cfg.Enabled then
		return
	end
	local o, s = cfg.Origin, cfg.Size
	local half = s / 2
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
	local postes = group(folder, "Postes")
	local props = group(folder, "Props")
	local fundo = group(folder, "Skyline")

	part(rua, "Asfalto", Vector3.new(s, 1, s), CFrame.new(o - Vector3.new(0, 0.5, 0)), ASFALTO, Enum.Material.Asphalt)

	-- calcadas e meio-fio
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		part(rua, "Calcada", Vector3.new(s, 0.35, 8), turn * CFrame.new(0, 0.18, half - 4), CALCADA, Enum.Material.Concrete)
		part(rua, "MeioFio", Vector3.new(s, 0.45, 0.4), turn * CFrame.new(0, 0.22, half - 8.1), Color3.fromRGB(96, 92, 86), Enum.Material.Concrete)
		decor(rua, "FaixaMeioFio", Vector3.new(s - 8, 0.06, 0.18), turn * CFrame.new(0, 0.46, half - 8.1), FAIXA, Enum.Material.SmoothPlastic)
	end

	-- faixa central gasta e faixa de pedestre perto do spawn
	for z = -half + 12, half - 12, 8 do
		decor(folder, "Faixa", Vector3.new(0.35, 0.06, 3.2), CFrame.new(o + Vector3.new(0, 0.04, z)), FAIXA, Enum.Material.SmoothPlastic)
	end
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		for x = -6, 6, 2 do
			decor(folder, "Zebra", Vector3.new(1.1, 0.06, 5.4), turn * CFrame.new(x, 0.05, 18), Color3.fromRGB(214, 210, 198), Enum.Material.SmoothPlastic)
		end
		part(folder, "Rampa", Vector3.new(3.2, 0.22, 2.4), turn * CFrame.new(0, 0.12, half - 7.2), CALCADA, Enum.Material.Concrete)
	end

	-- remendos, bueiro e poca
	decor(folder, "Remendo", Vector3.new(5.5, 0.05, 3.4), CFrame.new(o + Vector3.new(-9, 0.04, 4)), Color3.fromRGB(36, 36, 38), Enum.Material.Asphalt)
	decor(folder, "Remendo", Vector3.new(3.8, 0.05, 4.6), CFrame.new(o + Vector3.new(11, 0.04, -8)), Color3.fromRGB(34, 34, 36), Enum.Material.Asphalt)
	local bueiro = decor(folder, "Bueiro", Vector3.new(2.4, 0.08, 2.4), CFrame.new(o + Vector3.new(6, 0.05, 2)), METAL, Enum.Material.DiamondPlate)
	bueiro.Shape = Enum.PartType.Cylinder
	bueiro.CFrame = CFrame.new(o + Vector3.new(6, 0.05, 2)) * CFrame.Angles(0, 0, math.rad(90))
	steam(bueiro)
	local poca = decor(folder, "Poca", Vector3.new(4.2, 0.04, 2.6), CFrame.new(o + Vector3.new(-7, 0.04, -16)), Color3.fromRGB(38, 46, 52), Enum.Material.Glass)
	poca.Transparency = 0.35
	poca.Reflectance = 0.25
	local poca2 = decor(folder, "Poca", Vector3.new(3.1, 0.04, 2.2), CFrame.new(o + Vector3.new(13, 0.04, 9)), Color3.fromRGB(36, 44, 50), Enum.Material.Glass)
	poca2.Transparency = 0.4
	poca2.Reflectance = 0.2
	decor(folder, "Ralo", Vector3.new(1.8, 0.06, 0.7), CFrame.new(o + Vector3.new(-4, 0.05, 10)), METAL, Enum.Material.DiamondPlate)
	decor(folder, "Ralo", Vector3.new(1.8, 0.06, 0.7), CFrame.new(o + Vector3.new(5, 0.05, -20)), METAL, Enum.Material.DiamondPlate)
	local bueiro2 = decor(folder, "Bueiro", Vector3.new(2.1, 0.08, 2.1), CFrame.new(o + Vector3.new(-14, 0.05, 8)), METAL, Enum.Material.DiamondPlate)
	bueiro2.Shape = Enum.PartType.Cylinder
	bueiro2.CFrame = CFrame.new(o + Vector3.new(-14, 0.05, 8)) * CFrame.Angles(0, 0, math.rad(90))
	steam(bueiro2)
	for _, crack in {
		{ Vector3.new(-11, 0.04, -6), 0.4, 4.8 },
		{ Vector3.new(9, 0.04, 6), -0.7, 3.6 },
		{ Vector3.new(-3, 0.04, -22), 1.1, 5.2 },
		{ Vector3.new(15, 0.04, 18), 0.2, 3.1 },
	} do
		decor(folder, "RachaduraAsfalto", Vector3.new(0.12, 0.05, crack[3]), CFrame.new(o + crack[1]) * CFrame.Angles(0, crack[2], 0), Color3.fromRGB(24, 24, 26), Enum.Material.Slate)
	end
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		decor(folder, "Sarjeta", Vector3.new(s - 16, 0.08, 0.55), turn * CFrame.new(0, 0.06, half - 8.6), Color3.fromRGB(34, 34, 36), Enum.Material.Concrete)
	end

	local lampHeads: { BasePart } = {}

	-- fachadas em blocos: cada peca pode se soltar e virar destroco
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		local wallColor = if i % 2 == 0 then TIJOLO else CONCRETO
		local wallMat = if i % 2 == 0 then Enum.Material.Brick else Enum.Material.Concrete
		for col = -5, 5 do
			for row = 0, 4 do
				local bloco = destructible(fachadas, "Fachada", Vector3.new(8.6, 4.2, 2.2),
					turn * CFrame.new(col * 9.2, 2.2 + row * 4.4, half - 1.1), wallColor, wallMat)
				if row == 1 or row == 2 or row == 3 then
					window(bloco, CFrame.new(0, 0.2, -1.15))
					if row == 2 and col % 3 == 0 then
						decor(bloco, "ArJanela", Vector3.new(1.5, 0.7, 0.7), bloco.CFrame * CFrame.new(1.6, -1.3, -1.35), METAL, Enum.Material.Metal)
					end
				end
				if row == 0 and col % 2 == 0 then
					decor(bloco, "Vitrine", Vector3.new(4.4, 2.6, 0.16), bloco.CFrame * CFrame.new(0, -0.15, -1.16), VIDRO, Enum.Material.Glass).Transparency = 0.3
					decor(fachadas, "ToldoLoja", Vector3.new(5.2, 0.14, 2.4), bloco.CFrame * CFrame.new(0, 1.7, -2.2) * CFrame.Angles(math.rad(-14), 0, 0), VERMELHO, Enum.Material.Fabric)
				elseif row == 0 and col == -3 then
					decor(bloco, "Porta", Vector3.new(2.6, 3.6, 0.18), bloco.CFrame * CFrame.new(0, -0.2, -1.15), Color3.fromRGB(52, 38, 32), Enum.Material.Wood)
					decor(bloco, "Batente", Vector3.new(2.9, 0.16, 0.22), bloco.CFrame * CFrame.new(0, 1.7, -1.18), METAL, Enum.Material.Metal)
					part(fachadas, "DegrauPorta", Vector3.new(3.2, 0.28, 1.1), bloco.CFrame * CFrame.new(0, -1.95, -1.7), CALCADA, Enum.Material.Concrete)
				end
				if (row == 1 or row == 3) and col % 4 == 0 then
					decor(bloco, "Veneziana", Vector3.new(0.18, 2.2, 0.12), bloco.CFrame * CFrame.new(-1.7, 0.2, -1.22), Color3.fromRGB(62, 54, 46), Enum.Material.Wood)
					decor(bloco, "Veneziana", Vector3.new(0.18, 2.2, 0.12), bloco.CFrame * CFrame.new(1.7, 0.2, -1.22), Color3.fromRGB(62, 54, 46), Enum.Material.Wood)
				end
			end
		end
		-- cornija e toldo
		part(folder, "Cornija", Vector3.new(s - 4, 0.5, 2.6), turn * CFrame.new(0, 23.4, half - 1.1), Color3.fromRGB(74, 70, 66), Enum.Material.Concrete)
		if i == 0 or i == 2 then
			decor(folder, "Toldo", Vector3.new(10, 0.18, 3.2), turn * CFrame.new(-18, 8.4, half - 3.4) * CFrame.Angles(math.rad(-12), 0, 0), VERMELHO, Enum.Material.Fabric)
		end
		graffiti(folder, turn * CFrame.new(14, 3.4, half - 2.3), if i % 2 == 0 then Color3.fromRGB(46, 78, 72) else Color3.fromRGB(78, 48, 42))
		graffiti(folder, turn * CFrame.new(-22, 7.6, half - 2.3), if i % 2 == 0 then Color3.fromRGB(92, 54, 48) else Color3.fromRGB(48, 62, 78))
		table.insert(lampHeads, lamp(postes, turn * CFrame.new(half - 10, 0, half - 10)))
		table.insert(lampHeads, lamp(postes, turn * CFrame.new(-(half - 10), 0, half - 10)))
		table.insert(lampHeads, lamp(postes, turn * CFrame.new(half - 10, 0, 0)))
	end

	for i = 1, #lampHeads do
		local a = lampHeads[i]
		local b = lampHeads[(i % #lampHeads) + 1]
		cable(folder, a.Position, b.Position)
	end

	-- predios laterais em blocos, fora do eixo spawn-dummy
	for _, spec in {
		{ pos = Vector3.new(-32, 0, -24), size = Vector3.new(10, 4, 8), floors = 4, color = TIJOLO },
		{ pos = Vector3.new(32, 0, -22), size = Vector3.new(9, 4, 9), floors = 5, color = CONCRETO },
		{ pos = Vector3.new(-30, 0, 24), size = Vector3.new(8, 4, 8), floors = 3, color = CONCRETO },
		{ pos = Vector3.new(30, 0, 26), size = Vector3.new(11, 4, 7), floors = 4, color = TIJOLO },
		{ pos = Vector3.new(-18, 0, -34), size = Vector3.new(8, 4, 7), floors = 3, color = CONCRETO },
		{ pos = Vector3.new(20, 0, 36), size = Vector3.new(9, 4, 7), floors = 3, color = TIJOLO },
	} do
		for floor = 0, spec.floors - 1 do
			local predio = destructible(predios, "Predio", spec.size,
				CFrame.new(o + spec.pos + Vector3.new(0, spec.size.Y / 2 + floor * spec.size.Y, 0)),
				spec.color, Enum.Material.Brick)
			if floor > 0 then
				window(predio, CFrame.new(0, 0.15, -spec.size.Z / 2 - 0.05))
			end
		end
		local roofY = spec.floors * spec.size.Y
		part(folder, "Platibanda", spec.size + Vector3.new(0.6, 0.7, 0.6),
			CFrame.new(o + spec.pos + Vector3.new(0, roofY + 0.35, 0)), Color3.fromRGB(70, 66, 62), Enum.Material.Concrete)
		part(folder, "ArCondicionado", Vector3.new(2.4, 1.3, 1.8),
			CFrame.new(o + spec.pos + Vector3.new(1.6, roofY + 1.1, 0.8)), METAL, Enum.Material.Metal)
		part(folder, "Alcapao", Vector3.new(1.6, 0.18, 1.4),
			CFrame.new(o + spec.pos + Vector3.new(-1.4, roofY + 0.8, -1.2)), METAL, Enum.Material.Metal)
		roofKit(folder, o + spec.pos, spec.size, roofY)
		graffiti(folder, CFrame.new(o + spec.pos + Vector3.new(0, 3.2, -spec.size.Z / 2 - 0.2)), Color3.fromRGB(72, 54, 46))
		decor(folder, "AntenaPrato", Vector3.new(1.4, 1.4, 0.12),
			CFrame.new(o + spec.pos + Vector3.new(-spec.size.X * 0.2, roofY + 2.2, spec.size.Z * 0.22)) * CFrame.Angles(math.rad(-28), 0, 0),
			Color3.fromRGB(168, 164, 156), Enum.Material.Metal)
	end

	-- skyline de fundo, fora da area de luta
	for _, spec in {
		{ pos = Vector3.new(-70, 0, -18), size = Vector3.new(14, 28, 12), color = Color3.fromRGB(54, 50, 48) },
		{ pos = Vector3.new(72, 0, 10), size = Vector3.new(16, 34, 14), color = Color3.fromRGB(48, 46, 44) },
		{ pos = Vector3.new(-12, 0, -72), size = Vector3.new(18, 30, 12), color = Color3.fromRGB(58, 52, 48) },
		{ pos = Vector3.new(16, 0, 74), size = Vector3.new(20, 26, 12), color = Color3.fromRGB(50, 48, 46) },
		{ pos = Vector3.new(-68, 0, 40), size = Vector3.new(12, 22, 16), color = Color3.fromRGB(62, 54, 50) },
		{ pos = Vector3.new(66, 0, -42), size = Vector3.new(13, 24, 12), color = Color3.fromRGB(46, 44, 42) },
	} do
		part(fundo, "Skyline", spec.size, CFrame.new(o + spec.pos + Vector3.new(0, spec.size.Y / 2, 0)), spec.color, Enum.Material.Concrete)
		decor(fundo, "Outdoor", Vector3.new(spec.size.X * 0.55, 3.2, 0.16),
			CFrame.new(o + spec.pos + Vector3.new(0, spec.size.Y * 0.62, -spec.size.Z / 2 - 0.12)), Color3.fromRGB(86, 52, 44), Enum.Material.SmoothPlastic)
		for row = 1, 4 do
			local janela = decor(fundo, "SkylineJanela", Vector3.new(spec.size.X * 0.7, 1.4, 0.2),
				CFrame.new(o + spec.pos + Vector3.new(0, 4 + row * 5, -spec.size.Z / 2 - 0.05)), VIDRO, Enum.Material.Glass)
			janela.Transparency = 0.4
			if row % 2 == 0 then
				janela.Color = Color3.fromRGB(168, 128, 72)
				janela.Material = Enum.Material.SmoothPlastic
				janela.Transparency = 0.25
			end
		end
	end

	-- obstaculos urbanos no patio, fora do eixo spawn-dummy
	local cacambaA = destructible(props, "Cacamba", Vector3.new(6.5, 3.2, 3.2), CFrame.new(o + Vector3.new(-20, 1.6, -4)), Color3.fromRGB(62, 78, 58), Enum.Material.Metal)
	decor(cacambaA, "TampaCacamba", Vector3.new(6.6, 0.16, 3.3), cacambaA.CFrame * CFrame.new(0, 1.68, 0), Color3.fromRGB(52, 66, 50), Enum.Material.Metal)
	local cacambaB = destructible(props, "Cacamba", Vector3.new(5.8, 2.8, 3.0), CFrame.new(o + Vector3.new(22, 1.4, 14)), Color3.fromRGB(70, 58, 48), Enum.Material.Metal)
	decor(cacambaB, "TampaCacamba", Vector3.new(5.9, 0.16, 3.1), cacambaB.CFrame * CFrame.new(0, 1.48, 0), Color3.fromRGB(58, 48, 40), Enum.Material.Metal)
	destructible(folder, "Caixote", Vector3.new(2.4, 2.4, 2.4), CFrame.new(o + Vector3.new(-16, 1.2, 2)), Color3.fromRGB(112, 84, 52), Enum.Material.Wood)
	destructible(folder, "Caixote", Vector3.new(2.2, 2.2, 2.2), CFrame.new(o + Vector3.new(17, 1.1, -2)), MADEIRA, Enum.Material.Wood)
	destructible(folder, "Caixote", Vector3.new(1.8, 1.8, 1.8), CFrame.new(o + Vector3.new(-18, 0.9, 6)), Color3.fromRGB(96, 72, 46), Enum.Material.Wood)
	part(folder, "Banco", Vector3.new(6, 0.4, 1.6), CFrame.new(o + Vector3.new(18, 1.3, 8)), Color3.fromRGB(86, 64, 46), Enum.Material.Wood)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(15.4, 0.55, 8)), METAL, Enum.Material.Metal)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(20.6, 0.55, 8)), METAL, Enum.Material.Metal)
	part(folder, "Banco", Vector3.new(6, 0.4, 1.6), CFrame.new(o + Vector3.new(-18, 1.3, -18)), Color3.fromRGB(86, 64, 46), Enum.Material.Wood)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(-20.6, 0.55, -18)), METAL, Enum.Material.Metal)
	part(folder, "BancoPe", Vector3.new(0.3, 1.1, 1.4), CFrame.new(o + Vector3.new(-15.4, 0.55, -18)), METAL, Enum.Material.Metal)
	part(folder, "Mureta", Vector3.new(8, 1.4, 0.6), CFrame.new(o + Vector3.new(-14, 0.85, 28)), CONCRETO, Enum.Material.Concrete)
	part(folder, "Mureta", Vector3.new(8, 1.4, 0.6), CFrame.new(o + Vector3.new(14, 0.85, -30)), CONCRETO, Enum.Material.Concrete)
	part(folder, "Quiosque", Vector3.new(4.2, 3.4, 3.2), CFrame.new(o + Vector3.new(-26, 1.8, -16)), Color3.fromRGB(72, 58, 46), Enum.Material.Wood)
	decor(folder, "QuiosqueToldo", Vector3.new(4.8, 0.16, 3.8), CFrame.new(o + Vector3.new(-26, 3.7, -16)), VERMELHO, Enum.Material.Fabric)
	part(folder, "Escada", Vector3.new(0.25, 10, 2.2), CFrame.new(o + Vector3.new(-36.4, 5.2, -24)), METAL, Enum.Material.Metal)
	part(folder, "Corrimao", Vector3.new(0.12, 10, 0.12), CFrame.new(o + Vector3.new(-37.5, 5.2, -23.1)), METAL, Enum.Material.Metal)
	part(folder, "Corrimao", Vector3.new(0.12, 10, 0.12), CFrame.new(o + Vector3.new(-35.3, 5.2, -23.1)), METAL, Enum.Material.Metal)
	part(folder, "Patamar", Vector3.new(2.6, 0.16, 2.4), CFrame.new(o + Vector3.new(-36.4, 10.4, -24)), METAL, Enum.Material.Metal)
	for step = 0, 6 do
		part(folder, "Degrau", Vector3.new(2.2, 0.18, 0.7), CFrame.new(o + Vector3.new(-36.4, 1.1 + step * 1.35, -24)), METAL, Enum.Material.Metal)
	end
	van(folder, CFrame.new(o + Vector3.new(28, 0, -6)) * CFrame.Angles(0, math.rad(12), 0), Color3.fromRGB(78, 70, 58))
	van(folder, CFrame.new(o + Vector3.new(-30, 0, 8)) * CFrame.Angles(0, math.rad(-18), 0), Color3.fromRGB(62, 58, 54))
	part(folder, "CaixaCorreio", Vector3.new(0.7, 1.6, 0.5), CFrame.new(o + Vector3.new(16, 0.95, 20)), Color3.fromRGB(48, 62, 78), Enum.Material.Metal)
	part(folder, "Banca", Vector3.new(1.4, 1.8, 1.1), CFrame.new(o + Vector3.new(-16, 1.05, 20)), Color3.fromRGB(86, 64, 46), Enum.Material.Wood)
	part(folder, "Hidrante", Vector3.new(0.7, 1.5, 0.7), CFrame.new(o + Vector3.new(18, 0.9, -18)), VERMELHO, Enum.Material.Metal)
	part(folder, "HidranteTopo", Vector3.new(0.9, 0.28, 0.9), CFrame.new(o + Vector3.new(18, 1.75, -18)), Color3.fromRGB(96, 32, 30), Enum.Material.Metal)
	destructible(folder, "Grade", Vector3.new(8, 2.2, 0.22), CFrame.new(o + Vector3.new(-28, 1.1, -8)), METAL, Enum.Material.DiamondPlate)
	part(folder, "Cano", Vector3.new(0.28, 8, 0.28), CFrame.new(o + Vector3.new(-31.6, 4.2, -20)), Color3.fromRGB(92, 78, 62), Enum.Material.Metal)
	part(folder, "Cano", Vector3.new(0.28, 7.2, 0.28), CFrame.new(o + Vector3.new(-31.6, 3.8, -27.4)), Color3.fromRGB(86, 72, 58), Enum.Material.Metal)
	part(folder, "Cano", Vector3.new(0.28, 9, 0.28), CFrame.new(o + Vector3.new(31.8, 4.6, -18)), Color3.fromRGB(88, 74, 60), Enum.Material.Metal)
	part(folder, "Cano", Vector3.new(0.28, 8.4, 0.28), CFrame.new(o + Vector3.new(29.4, 4.3, 22.2)), Color3.fromRGB(90, 76, 62), Enum.Material.Metal)
	decor(folder, "FaixaOnibus", Vector3.new(7, 0.06, 2.2), CFrame.new(o + Vector3.new(0, 0.05, 24)), FAIXA, Enum.Material.SmoothPlastic)
	shelter(folder, CFrame.new(o + Vector3.new(22, 0, 22)))
	part(folder, "Lixeira", Vector3.new(1.1, 1.6, 1.1), CFrame.new(o + Vector3.new(-10, 0.95, 20)), Color3.fromRGB(48, 52, 46), Enum.Material.Metal)
	part(folder, "Lixeira", Vector3.new(1.1, 1.6, 1.1), CFrame.new(o + Vector3.new(10, 0.95, 20)), Color3.fromRGB(48, 52, 46), Enum.Material.Metal)
	part(folder, "CaixaLuz", Vector3.new(0.7, 1.3, 0.45), CFrame.new(o + Vector3.new(half - 10.6, 1.4, half - 10)), Color3.fromRGB(62, 64, 58), Enum.Material.Metal)
	part(folder, "CaixaLuz", Vector3.new(0.7, 1.3, 0.45), CFrame.new(o + Vector3.new(-(half - 10.6), 1.4, -(half - 10))), Color3.fromRGB(62, 64, 58), Enum.Material.Metal)
	for _, stall in { Vector3.new(26, 0.05, -10), Vector3.new(26, 0.05, -2), Vector3.new(-28, 0.05, 4), Vector3.new(-28, 0.05, 12) } do
		decor(folder, "Vaga", Vector3.new(0.12, 0.05, 5.4), CFrame.new(o + stall), Color3.fromRGB(196, 190, 168), Enum.Material.SmoothPlastic)
	end
	part(folder, "Andaime", Vector3.new(0.18, 10, 0.18), CFrame.new(o + Vector3.new(-36.8, 5.1, -20.2)), METAL, Enum.Material.Metal)
	part(folder, "Andaime", Vector3.new(0.18, 10, 0.18), CFrame.new(o + Vector3.new(-36.8, 5.1, -27.6)), METAL, Enum.Material.Metal)
	part(folder, "AndaimeTabua", Vector3.new(1.4, 0.14, 7.6), CFrame.new(o + Vector3.new(-36.2, 4.2, -24)), MADEIRA, Enum.Material.Wood)
	part(folder, "AndaimeTabua", Vector3.new(1.4, 0.14, 7.6), CFrame.new(o + Vector3.new(-36.2, 7.6, -24)), MADEIRA, Enum.Material.Wood)
	destructible(folder, "Palete", Vector3.new(2.4, 0.28, 2.2), CFrame.new(o + Vector3.new(-14, 0.3, -8)), MADEIRA, Enum.Material.Wood)
	destructible(folder, "Palete", Vector3.new(2.4, 0.28, 2.2), CFrame.new(o + Vector3.new(-14, 0.62, -8)), Color3.fromRGB(96, 74, 48), Enum.Material.Wood)
	part(folder, "Barreira", Vector3.new(3.4, 1.1, 0.28), CFrame.new(o + Vector3.new(8, 0.7, 10)), Color3.fromRGB(196, 92, 36), Enum.Material.SmoothPlastic)
	part(folder, "Barreira", Vector3.new(3.4, 1.1, 0.28), CFrame.new(o + Vector3.new(-8, 0.7, 10)), Color3.fromRGB(196, 92, 36), Enum.Material.SmoothPlastic)
	decor(folder, "PlacaLoja", Vector3.new(4.6, 1.1, 0.14), CFrame.new(o + Vector3.new(-18, 6.6, half - 2.4)), Color3.fromRGB(92, 48, 40), Enum.Material.SmoothPlastic)
	decor(folder, "PlacaLoja", Vector3.new(4.2, 1.0, 0.14), CFrame.new(o + Vector3.new(20, 6.4, -(half - 2.4))), Color3.fromRGB(48, 62, 58), Enum.Material.SmoothPlastic)
	part(folder, "Bicicletario", Vector3.new(3.2, 0.9, 0.12), CFrame.new(o + Vector3.new(14, 0.6, 21)), METAL, Enum.Material.Metal)
	tree(folder, CFrame.new(o + Vector3.new(-20, 0, 22)))
	tree(folder, CFrame.new(o + Vector3.new(20, 0, -22)))
	tree(folder, CFrame.new(o + Vector3.new(-22, 0, -20)))
	tree(folder, CFrame.new(o + Vector3.new(22, 0, 18)))
	trafficLight(folder, CFrame.new(o + Vector3.new(10, 0, 22)))
	trafficLight(folder, CFrame.new(o + Vector3.new(-10, 0, -22)) * CFrame.Angles(0, math.pi, 0))
	part(folder, "PlacaRuaPoste", Vector3.new(0.16, 3.6, 0.16), CFrame.new(o + Vector3.new(-12, 1.9, 22)), METAL, Enum.Material.Metal)
	decor(folder, "PlacaRua", Vector3.new(3.2, 0.7, 0.1), CFrame.new(o + Vector3.new(-12, 3.6, 22)), Color3.fromRGB(42, 58, 48), Enum.Material.Metal)
	part(folder, "Carrinho", Vector3.new(2.6, 1.5, 1.6), CFrame.new(o + Vector3.new(-24, 0.9, 18)), Color3.fromRGB(96, 72, 48), Enum.Material.Wood)
	decor(folder, "CarrinhoToldo", Vector3.new(2.9, 0.12, 1.9), CFrame.new(o + Vector3.new(-24, 1.8, 18)), VERMELHO, Enum.Material.Fabric)
	destructible(folder, "Grade", Vector3.new(14, 2.2, 0.2), CFrame.new(o + Vector3.new(-26, 1.15, half - 8.4)), METAL, Enum.Material.DiamondPlate)
	part(folder, "Doca", Vector3.new(6.4, 1.2, 3.2), CFrame.new(o + Vector3.new(32, 0.7, 8)), CONCRETO, Enum.Material.Concrete)
	part(folder, "Escada", Vector3.new(0.22, 8, 2.0), CFrame.new(o + Vector3.new(36.2, 4.2, 26)), METAL, Enum.Material.Metal)
	for step = 0, 5 do
		part(folder, "Degrau", Vector3.new(2.0, 0.16, 0.65), CFrame.new(o + Vector3.new(36.2, 1.0 + step * 1.3, 26)), METAL, Enum.Material.Metal)
	end
	local poca3 = decor(folder, "Poca", Vector3.new(2.8, 0.04, 1.8), CFrame.new(o + Vector3.new(-26, 0.04, -10)), Color3.fromRGB(36, 44, 50), Enum.Material.Glass)
	poca3.Transparency = 0.42
	poca3.Reflectance = 0.18
	for i = 0, 3 do
		local turn = CFrame.new(o) * CFrame.Angles(0, i * math.pi / 2, 0)
		for x = -half + 10, half - 10, 6 do
			decor(folder, "Lajota", Vector3.new(2.6, 0.04, 2.6), turn * CFrame.new(x, 0.38, half - 4), Color3.fromRGB(112, 108, 102), Enum.Material.Concrete)
		end
	end
	part(folder, "Parquimetro", Vector3.new(0.28, 1.5, 0.28), CFrame.new(o + Vector3.new(24, 0.9, -12)), METAL, Enum.Material.Metal)
	part(folder, "Parquimetro", Vector3.new(0.28, 1.5, 0.28), CFrame.new(o + Vector3.new(-26, 0.9, 2)), METAL, Enum.Material.Metal)
	decor(folder, "FaixaHidrante", Vector3.new(3.4, 0.05, 0.28), CFrame.new(o + Vector3.new(-12, 0.05, 16)), FAIXA, Enum.Material.SmoothPlastic)
	decor(folder, "FaixaHidrante", Vector3.new(3.4, 0.05, 0.28), CFrame.new(o + Vector3.new(18, 0.05, -18)), FAIXA, Enum.Material.SmoothPlastic)
	destructible(folder, "SacoLixo", Vector3.new(1.3, 1.4, 1.2), CFrame.new(o + Vector3.new(-22, 0.8, -6)), Color3.fromRGB(30, 32, 28), Enum.Material.SmoothPlastic)
	destructible(folder, "Caixote", Vector3.new(1.6, 1.6, 1.6), CFrame.new(o + Vector3.new(-23, 0.85, -3)), MADEIRA, Enum.Material.Wood)
	part(folder, "MuroBeco", Vector3.new(0.4, 3.2, 8), CFrame.new(o + Vector3.new(-38, 1.7, -8)), CONCRETO, Enum.Material.Concrete)
	graffiti(folder, CFrame.new(o + Vector3.new(-37.7, 2.2, -8)) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(70, 48, 42))
	part(folder, "MuroBeco", Vector3.new(0.4, 3.2, 8), CFrame.new(o + Vector3.new(38, 1.7, 6)), CONCRETO, Enum.Material.Concrete)
	graffiti(folder, CFrame.new(o + Vector3.new(37.7, 2.2, 6)) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(48, 62, 70))
	for _, bollard in { Vector3.new(-10, 0.7, 14), Vector3.new(10, 0.7, 14), Vector3.new(-10, 0.7, -16), Vector3.new(10, 0.7, -16) } do
		part(folder, "Frade", Vector3.new(0.38, 1.2, 0.38), CFrame.new(o + bollard), METAL, Enum.Material.Metal)
	end
	part(folder, "HidranteLado", Vector3.new(0.28, 0.28, 0.7), CFrame.new(o + Vector3.new(-12, 1.15, 16)), Color3.fromRGB(96, 32, 30), Enum.Material.Metal)
	part(folder, "HidranteLado", Vector3.new(0.28, 0.28, 0.7), CFrame.new(o + Vector3.new(18, 1.15, -18)), Color3.fromRGB(96, 32, 30), Enum.Material.Metal)
	decor(folder, "Jornal", Vector3.new(0.9, 0.08, 0.7), CFrame.new(o + Vector3.new(-16, 2.0, 20)), Color3.fromRGB(196, 188, 168), Enum.Material.SmoothPlastic)
	decor(folder, "AsfaltoMolhado", Vector3.new(7.2, 0.04, 4.4), CFrame.new(o + Vector3.new(4, 0.04, -4)), Color3.fromRGB(32, 36, 40), Enum.Material.Glass).Transparency = 0.55
	decor(folder, "AsfaltoMolhado", Vector3.new(5.4, 0.04, 3.6), CFrame.new(o + Vector3.new(-8, 0.04, 6)), Color3.fromRGB(30, 34, 38), Enum.Material.Glass).Transparency = 0.58
	part(folder, "Corrimao", Vector3.new(0.12, 8, 0.12), CFrame.new(o + Vector3.new(35.2, 4.2, 26.9)), METAL, Enum.Material.Metal)
	part(folder, "Corrimao", Vector3.new(0.12, 8, 0.12), CFrame.new(o + Vector3.new(37.2, 4.2, 26.9)), METAL, Enum.Material.Metal)
	decor(folder, "Toldo", Vector3.new(8, 0.16, 2.8), CFrame.new(o + Vector3.new(18, 8.2, half - 3.4)) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(72, 58, 46), Enum.Material.Fabric)
	local ar = Instance.new("Part")
	ar.Name = "PoeiraRua"
	ar.Size = Vector3.new(s - 20, 8, s - 20)
	ar.CFrame = CFrame.new(o + Vector3.new(0, 4, 0))
	ar.Anchored = true
	ar.CanCollide = false
	ar.CanQuery = false
	ar.Transparency = 1
	ar.Parent = folder
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = EffectsConfig.texture("Dirt")
	dust.Color = ColorSequence.new(Color3.fromRGB(150, 138, 118))
	dust.Size = NumberSequence.new(0.18, 0.05)
	dust.Transparency = NumberSequence.new(0.7, 1)
	dust.Lifetime = NumberRange.new(2.4, 4)
	dust.Speed = NumberRange.new(0.2, 0.8)
	dust.Rate = 8
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.LightEmission = 0
	dust.LightInfluence = 0.8
	dust.Parent = ar
	destructible(folder, "Grade", Vector3.new(12, 2.4, 0.25), CFrame.new(o + Vector3.new(-24, 1.2, 12)), METAL, Enum.Material.DiamondPlate)
	destructible(folder, "Grade", Vector3.new(10, 2.4, 0.25), CFrame.new(o + Vector3.new(24, 1.2, -14)), METAL, Enum.Material.DiamondPlate)
	part(folder, "Hidrante", Vector3.new(0.7, 1.5, 0.7), CFrame.new(o + Vector3.new(-12, 0.9, 16)), VERMELHO, Enum.Material.Metal)
	part(folder, "HidranteTopo", Vector3.new(0.9, 0.28, 0.9), CFrame.new(o + Vector3.new(-12, 1.75, 16)), Color3.fromRGB(96, 32, 30), Enum.Material.Metal)
	destructible(folder, "SacoLixo", Vector3.new(1.4, 1.5, 1.3), CFrame.new(o + Vector3.new(-21, 0.85, -1)), Color3.fromRGB(28, 30, 28), Enum.Material.SmoothPlastic)
	destructible(folder, "SacoLixo", Vector3.new(1.2, 1.3, 1.2), CFrame.new(o + Vector3.new(19, 0.75, -6)), Color3.fromRGB(32, 34, 30), Enum.Material.SmoothPlastic)
	part(folder, "Cone", Vector3.new(0.7, 1.3, 0.7), CFrame.new(o + Vector3.new(8, 0.75, 12)), Color3.fromRGB(196, 92, 36), Enum.Material.SmoothPlastic)
	part(folder, "Cone", Vector3.new(0.7, 1.3, 0.7), CFrame.new(o + Vector3.new(-8, 0.75, 12)), Color3.fromRGB(196, 92, 36), Enum.Material.SmoothPlastic)
	part(folder, "PlacaPoste", Vector3.new(0.18, 4.2, 0.18), CFrame.new(o + Vector3.new(12, 2.2, 16)), METAL, Enum.Material.Metal)
	decor(folder, "Placa", Vector3.new(2.4, 1.4, 0.12), CFrame.new(o + Vector3.new(12, 4.1, 16)), Color3.fromRGB(48, 52, 46), Enum.Material.Metal)

	-- circulo de treino pintado no asfalto
	local center = o + Vector3.new(0, 0.05, -12)
	for i = 1, 24 do
		local a = i / 24 * math.pi * 2
		decor(folder, "MarcaDummy", Vector3.new(1.6, 0.06, 0.22),
			CFrame.new(center) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 7), FAIXA, Enum.Material.SmoothPlastic)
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
		Lighting.Brightness = 1.45
		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.34
		Lighting.EnvironmentDiffuseScale = 0.4
		Lighting.EnvironmentSpecularScale = 0.22
		Lighting.ColorShift_Top = Color3.fromRGB(255, 214, 170)
		Lighting.FogColor = Color3.fromRGB(92, 84, 76)
		Lighting.FogStart = 90
		Lighting.FogEnd = 240
		pcall(function()
			local lightingAny = Lighting :: any
			lightingAny.LightingStyle = Enum.LightingStyle.Realistic
			lightingAny.PrioritizeLightingQuality = true
		end)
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
		local grade = Lighting:FindFirstChild("PulsoRuaCC")
		if not grade then
			local cc = Instance.new("ColorCorrectionEffect")
			cc.Name = "PulsoRuaCC"
			cc.TintColor = Color3.fromRGB(255, 236, 214)
			cc.Contrast = 0.08
			cc.Saturation = -0.06
			cc.Parent = Lighting
		end
		if not Lighting:FindFirstChild("PulsoAtmosphere") then
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Name = "PulsoAtmosphere"
			atmosphere.Density = 0.32
			atmosphere.Offset = 0.1
			atmosphere.Color = Color3.fromRGB(186, 168, 148)
			atmosphere.Decay = Color3.fromRGB(92, 84, 76)
			atmosphere.Glare = 0.28
			atmosphere.Haze = 1.6
			pcall(function()
				local atmosphereAny = atmosphere :: any
				atmosphereAny.StartDistance = 70
			end)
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
