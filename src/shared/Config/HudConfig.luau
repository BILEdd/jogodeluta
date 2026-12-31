--!strict
-- Monta a barra de habilidades. Leia CLAUDE.md antes de mudar.
export type Slot = { ability: string?, keyName: string }

local HudConfig = {
	-- Punho Eco, Rajada, Soco Extensor e uma vaga futura.
	Slots = {
		{ ability = "Charge", keyName = "E" },
		{ ability = "Special", keyName = "R" },
		{ ability = "Extensor", keyName = "V" },
		{ ability = nil, keyName = "B" }, -- VAGA FUTURA
	} :: { Slot },

	-- Ações básicas: aparecem só como dica de tecla. NÃO colocar na barra.
	KeyHints = {
		{ ability = "Pulse", keyName = "Clique", text = "Combo" },
		{ ability = "Dash", keyName = "Q", text = "Investida" },
		{ ability = "Block", keyName = "F", text = "Defesa" },
	},
}

return HudConfig
