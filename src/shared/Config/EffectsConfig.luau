--!strict
local EffectsConfig = {
	Colors = {
		Grafite = Color3.fromRGB(34, 37, 48),
		Ciano = Color3.fromRGB(60, 230, 255),
		Violeta = Color3.fromRGB(150, 90, 255),
		Ouro = Color3.fromRGB(222, 184, 105),
		Branco = Color3.fromRGB(245, 250, 255),
	},
	Quality = {
		Alta = { particles = 1, segments = 28, flashes = true, highlight = true, lines = 26, filaments = 4, ambient = 7 },
		Baixa = { particles = 0.35, segments = 14, flashes = false, highlight = false, lines = 10, filaments = 2, ambient = 2 },
	},
	Textures = {
		Spark = "rbxasset://textures/particles/sparkles_main.dds",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
	},
}

return EffectsConfig
