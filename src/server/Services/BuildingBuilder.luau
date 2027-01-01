--!strict
-- Prédios de blocos, no mesmo padrão para o mapa todo. Cada parede é feita de
-- peças simples, que o DestructionService consegue recortar.
local DestructionService = require(script.Parent.DestructionService)

export type Style = { wall: Color3, trim: Color3, floors: number, garage: boolean? }

local FLOOR = 9
local THICK = 1
local INNER = Color3.fromRGB(168, 168, 170)
local GLASS = Color3.fromRGB(150, 190, 214)

local BuildingBuilder = {}

local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, breakable: boolean): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	if breakable then
		DestructionService.mark(p)
	end
	return p
end

-- uma parede: piso 0..floors-1, com janelas, portas e portões
local function wall(model: Model, base: CFrame, length: number, style: Style, front: boolean)
	local bays = math.max(1, math.floor(length / 7))
	local bay = length / bays
	for level = 0, style.floors - 1 do
		local y = level * FLOOR
		local ground = level == 0 and front
		local garage = ground and style.garage == true
		local sill, open = 2.6, 3.8 -- altura do peitoril e do vão
		local width = math.min(3.8, bay - 2)
		if garage then
			sill, open, width = 0, 7, bay - 1.4
		end
		local door = if ground and not garage then math.ceil(bays / 2) else 0
		local previous = -length / 2
		for i = 1, bays do
			local center = -length / 2 + (i - 0.5) * bay
			local low, high = sill, sill + open
			if i == door then
				low, high = 0, sill + open
			end
			local left = center - width / 2
			block(model, "Parede", Vector3.new(left - previous, FLOOR, THICK),
				base * CFrame.new((previous + left) / 2, y + FLOOR / 2, 0), style.wall, true)
			if low > 0 then
				block(model, "Parede", Vector3.new(width, low, THICK),
					base * CFrame.new(center, y + low / 2, 0), style.wall, true)
			end
			block(model, "Parede", Vector3.new(width, FLOOR - high, THICK),
				base * CFrame.new(center, y + (high + FLOOR) / 2, 0), style.wall, true)
			if i ~= door and not garage then
				local glass = block(model, "Vidro", Vector3.new(width, high - low, 0.2),
					base * CFrame.new(center, y + (low + high) / 2, 0), GLASS, true)
				glass.Transparency = 0.45
			end
			previous = center + width / 2
		end
		block(model, "Parede", Vector3.new(length / 2 - previous, FLOOR, THICK),
			base * CFrame.new((previous + length / 2) / 2, y + FLOOR / 2, 0), style.wall, true)
	end
end

-- frame: centro da base; a fachada é a face -Z
function BuildingBuilder.build(parent: Instance, frame: CFrame, width: number, depth: number, style: Style): Model
	local model = Instance.new("Model")
	model.Name = "Predio"
	wall(model, frame * CFrame.new(0, 0, -depth / 2 + THICK / 2), width, style, true)
	wall(model, frame * CFrame.new(0, 0, depth / 2 - THICK / 2) * CFrame.Angles(0, math.pi, 0), width, style, false)
	for _, side in { -1, 1 } do
		wall(model, frame * CFrame.new(side * (width / 2 - THICK / 2), 0, 0) * CFrame.Angles(0, -side * math.pi / 2, 0),
			depth - THICK * 2, style, false)
	end
	for level = 1, style.floors do
		block(model, "Laje", Vector3.new(width - THICK * 2, 0.8, depth - THICK * 2),
			frame * CFrame.new(0, level * FLOOR - 0.4, 0), INNER, true)
	end
	-- platibanda do telhado
	local top = style.floors * FLOOR + 0.6
	for _, side in { -1, 1 } do
		block(model, "Telhado", Vector3.new(width + 0.8, 1.2, 1.4), frame * CFrame.new(0, top, side * (depth / 2 - 0.5)), style.trim, true)
		block(model, "Telhado", Vector3.new(1.4, 1.2, depth - 2), frame * CFrame.new(side * (width / 2 - 0.3), top, 0), style.trim, true)
	end
	model.Parent = parent
	return model
end

-- prédio de fundo: fora do alcance, sem destruição e com poucas peças
function BuildingBuilder.backdrop(parent: Instance, frame: CFrame, width: number, height: number, color: Color3)
	block(parent, "Fundo", Vector3.new(width, height, 14), frame * CFrame.new(0, height / 2, 0), color, false)
	for y = 5, height - 4, FLOOR do
		block(parent, "JanelaFundo", Vector3.new(width - 4, 3.4, 0.2), frame * CFrame.new(0, y, -7.05), GLASS, false)
	end
end

return BuildingBuilder
