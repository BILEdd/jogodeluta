--!strict
-- Configuração da HUD. Os nomes, teclas e habilidades vêm de StyleConfig.
local HudConfig = {}

-- Layout base em pixels de design (referência 1920x1080, escala no HUD.luau)
HudConfig.Layout = {
	ReferenceWidth = 1920,
	ReferenceHeight = 1080,
	FallbackScale = 0.62,
}

-- Ações básicas (Soco M1, Defesa F, Esquiva Q) e suas teclas visíveis
HudConfig.Combat = {
	Soco = { ability = "Pulse", keyName = "M1", title = "Soco" },
	Defesa = { ability = "Block", keyName = "F", title = "Defesa" },
	Esquiva = { ability = "Dash", keyName = "Q", title = "Esquiva" },
}

-- Paleta extraída da imagem de referência (fundo escuro, texto branco, leve translucidez)
HudConfig.Colors = {
	Placa = Color3.fromRGB(10, 12, 16),
	Cartao = Color3.fromRGB(22, 25, 31),
	Anel = Color3.fromRGB(56, 61, 69),
	Contorno = Color3.fromRGB(210, 214, 218),
	Thumb = Color3.fromRGB(70, 75, 83),
	Texto = Color3.fromRGB(245, 248, 250),
	Suave = Color3.fromRGB(158, 164, 169),
	Foco = Color3.fromRGB(255, 255, 255),
	Escuro = Color3.fromRGB(18, 20, 25),
}

return HudConfig
