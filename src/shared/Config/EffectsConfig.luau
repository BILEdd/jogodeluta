--!strict
local EffectsConfig = {
	Colors = {
		Grafite = Color3.fromRGB(34, 37, 48),
		Ciano = Color3.fromRGB(60, 230, 255),
		Violeta = Color3.fromRGB(150, 90, 255),
		Ouro = Color3.fromRGB(222, 184, 105),
		Branco = Color3.fromRGB(245, 250, 255),
		Couro = Color3.fromRGB(24, 22, 30),
		Faixa = Color3.fromRGB(208, 200, 182),
		Preto = Color3.fromRGB(6, 4, 10),
		Vermelho = Color3.fromRGB(255, 30, 60),
		Poeira = Color3.fromRGB(168, 154, 132),
		Concreto = Color3.fromRGB(112, 106, 98),
		Ambar = Color3.fromRGB(232, 176, 92),
		Faisca = Color3.fromRGB(255, 214, 150),
	},
	Quality = {
		Alta = { particles = 1, segments = 28, flashes = true, highlight = true, lines = 26, ambient = 7 },
		Baixa = { particles = 0.35, segments = 14, flashes = false, highlight = false, lines = 10, ambient = 2 },
	},
	Textures = {
		Spark = "rbxasset://textures/particles/sparkles_main.dds",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
		Fire = "rbxasset://textures/particles/fire_main.dds",
	},
}

return EffectsConfig
