--!strict
-- Segundo estilo: Manto Nulo. Nomes e coreografia proprios.
local GravityConfig = {
	Id = "MantoNulo",
	Name = "Manto Nulo",
	Description = "Manipula peso e destroços: puxa, esmaga, lança orbes e ergue um núcleo.",

	EnergyMax = 100,
	EnergyRegen = 11,

	Abilities = {
		Pulse = { name = "Combo", keyName = "M1", cost = 0, cooldown = 0.1,
			text = "Jab, cruzado, gancho e chute giratório. Segure para encadear." },
		Arrasto = { name = "Arrasto", key = Enum.KeyCode.H, gamepadKey = Enum.KeyCode.ButtonR1,
			keyName = "H", cost = 15, cooldown = 7, slot = true, color = Color3.fromRGB(168, 92, 255),
			text = "Estende a mão e puxa o alvo e destroços próximos." },
		Cratera = { name = "Cratera", key = Enum.KeyCode.G, gamepadKey = Enum.KeyCode.ButtonX,
			keyName = "G", cost = 25, cooldown = 12, slot = true, color = Color3.fromRGB(92, 48, 140),
			text = "Aumenta o peso numa área, esmaga o chão e solta blocos." },
		Orbe = { name = "Orbe", key = Enum.KeyCode.E, gamepadKey = Enum.KeyCode.ButtonY,
			keyName = "E", cost = 12, cooldown = 5, slot = true, color = Color3.fromRGB(120, 60, 200),
			text = "Lança uma esfera roxa e negra que puxa e quebra o cenário." },
		Colapso = { name = "Colapso", key = Enum.KeyCode.R, gamepadKey = Enum.KeyCode.ButtonL1,
			keyName = "R", cost = 55, cooldown = 22, slot = true, color = Color3.fromRGB(48, 20, 72),
			text = "Ergue um núcleo que atrai destroços e prende quem estiver perto." },
		Dash = { name = "Investida", key = Enum.KeyCode.Q, keyName = "Q", cost = 10, cooldown = 1.8,
			text = "Avanço rápido na direção em que você anda." },
		Block = { name = "Defesa", key = Enum.KeyCode.F, keyName = "F", cost = 0, cooldown = 0.3,
			text = "Segure: reduz o dano vindo da frente." },
	},
	Order = { "Arrasto", "Cratera", "Orbe", "Colapso", "Dash", "Block" },

	ComboWindow = 1.0,
	ComboRecovery = 0.55,
	ChargeMin = 0.35,
	ChargeMax = 2.0,
	FlashWindow = { 0.85, 1.1 },
	EquipLock = 1.4,

	Combat = {
		PvP = true,
		BlockFactor = 0.2,
	},

	Keys = {
		Equip = Enum.KeyCode.T,
		Panel = Enum.KeyCode.J,
		Demo = Enum.KeyCode.C,
		Skip = Enum.KeyCode.Backspace,
	},
}

return GravityConfig
