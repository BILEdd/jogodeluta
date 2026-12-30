--!strict
-- Direção visual urbana: concreto, couro gasto, aço escurecido, tecido cru e vermelho oxidado.
local EffectsConfig = {
	Colors = {
		Asfalto = Color3.fromRGB(28, 29, 31),
		Grafite = Color3.fromRGB(48, 45, 41),
		Couro = Color3.fromRGB(104, 61, 37),
		CouroEscuro = Color3.fromRGB(48, 30, 22),
		AcoGasto = Color3.fromRGB(78, 79, 76),
		AcoClaro = Color3.fromRGB(145, 139, 126),
		Linho = Color3.fromRGB(190, 178, 153),
		Papel = Color3.fromRGB(239, 229, 207),
		Vermelho = Color3.fromRGB(139, 43, 37),
		Bronze = Color3.fromRGB(139, 99, 57),
		Poeira = Color3.fromRGB(134, 123, 107),
		TintaVermelha = Color3.fromRGB(124, 38, 34),
		-- Aliases mantidos para módulos antigos ainda presentes no projeto.
		Ciano = Color3.fromRGB(239, 229, 207),
		Violeta = Color3.fromRGB(139, 43, 37),
		Ouro = Color3.fromRGB(139, 99, 57),
		Branco = Color3.fromRGB(239, 229, 207),
	},
	Quality = {
		Alta = { particles = 1, segments = 18, flashes = true, highlight = false, lines = 18, filaments = 0, ambient = 0 },
		Baixa = { particles = 0.4, segments = 10, flashes = false, highlight = false, lines = 8, filaments = 0, ambient = 0 },
	},
	Textures = {
		Spark = "rbxasset://textures/particles/sparkles_main.dds",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
	},
}
return EffectsConfig
