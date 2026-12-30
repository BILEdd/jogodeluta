--!strict
-- Monta a barra de habilidades. Leia CLAUDE.md antes de mudar.
export type Slot = { ability: string?, keyName: string }

local HudConfig = {
	-- 4 vagas. As duas últimas estão RESERVADAS para as próximas habilidades.
	Slots = {
		{ ability = "Charge", keyName = "E" },
		{ ability = "Special", keyName = "R" },
		{ ability = nil, keyName = "V" }, -- VAGA LIVRE 1
		{ ability = nil, keyName = "B" }, -- VAGA LIVRE 2
	} :: { Slot },

	-- Ações básicas: aparecem só como dica de tecla. NÃO colocar na barra.
	KeyHints = {
		{ ability = "Pulse", keyName = "Clique", text = "Combo" },
		{ ability = "Dash", keyName = "Q", text = "Investida" },
		{ ability = "Block", keyName = "F", text = "Defesa" },
	},
}

return HudConfig
