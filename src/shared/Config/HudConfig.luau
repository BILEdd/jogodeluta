--!strict
-- Configuracao da HUD.
-- Nomes, teclas e habilidades vem de src/shared/Config/StyleConfig.luau.
-- Este arquivo guarda so o layout e as cores, para todos os estilos usarem o mesmo padrao.
local HudConfig = {}

HudConfig.Layout = {
	ReferenceWidth = 1920,
	ReferenceHeight = 1080,
	FallbackScale = 0.62,
}

-- Acoes basicas fora da barra de habilidades
HudConfig.Combat = {
	Soco = { ability = "Pulse", keyName = "M1", title = "Soco" },
	Defesa = { ability = "Block", keyName = "F", title = "Defesa" },
	Esquiva = { ability = "Dash", keyName = "Q", title = "Esquiva" },
}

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

-- Monta as vagas da barra a partir da ordem do estilo (adapta-se a estilos com mais ou menos habilidades).
function HudConfig.buildSlots(style: any): { { ability: string, keyName: string } }
	local slots = {}
	for _, ability in style.Order do
		local info = style.Abilities[ability]
		if info and info.slot then
			table.insert(slots, { ability = ability, keyName = info.keyName or ability })
		end
	end
	return slots
end

return HudConfig
