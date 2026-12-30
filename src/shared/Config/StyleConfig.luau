--!strict
local StyleConfig = {
	Name = "Pulso Astral",
	Description = "Um estilo de combate que canaliza energia por uma luva modular e um núcleo ressonante.",
	EnergyMax = 100,
	EnergyRegen = 10,

	Abilities = {
		Skill1 = { name = "Pulso Ressonante", key = Enum.KeyCode.One, cost = 10, cooldown = 5, text = "Pulso frontal rápido que abre a sequência." },
		Skill2 = { name = "Órbita Condutora", key = Enum.KeyCode.Two, cost = 20, cooldown = 8, text = "Uma órbita energética se expande ao redor do usuário." },
		Skill3 = { name = "Passo de Sobrecarga", key = Enum.KeyCode.Three, cost = 22, cooldown = 9, text = "Avanço curto com um rastro de energia." },
		Skill4 = { name = "Colapso Astral", key = Enum.KeyCode.Four, cost = 55, cooldown = 24, text = "Sequência cinematográfica com uma grande expansão de energia." },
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
