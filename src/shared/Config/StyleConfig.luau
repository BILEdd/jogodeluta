--!strict
local StyleConfig = {
	Name = "Manopla de Rua",
	Description = "Combate corpo a corpo de ritmo rápido, com uma braçadeira artesanal de couro, tecido e metal gasto.",
	EnergyMax = 100,
	EnergyRegen = 10,

	Abilities = {
		Skill1 = { name = "Soco Pesado", key = Enum.KeyCode.One, cost = 10, cooldown = 5, text = "Um golpe curto e direto com impacto seco." },
		Skill2 = { name = "Varredura", key = Enum.KeyCode.Two, cost = 20, cooldown = 8, text = "Uma sequência giratória de golpes com amplo arco visual." },
		Skill3 = { name = "Avanço Rápido", key = Enum.KeyCode.Three, cost = 22, cooldown = 9, text = "Um avanço curto para encurtar distância." },
		Skill4 = { name = "Sequência Final", key = Enum.KeyCode.Four, cost = 55, cooldown = 24, text = "Uma sequência cinematográfica de combate corpo a corpo." },
	},
	Order = { "Skill1", "Skill2", "Skill3", "Skill4" },

	Keys = {
		Equip = Enum.KeyCode.G,
		Block = Enum.KeyCode.F,
		Dash = Enum.KeyCode.Q,
		Panel = Enum.KeyCode.H,
		Demo = Enum.KeyCode.C,
		Skip = Enum.KeyCode.Backspace,
	},

	Arena = {
		Enabled = true,
		Origin = Vector3.new(0, 1, 0),
		Size = 90,
		TeleportOnSpawn = true,
		AdjustLighting = true,
	},
}
return StyleConfig
