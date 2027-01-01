--!strict
local StyleConfig = {
	Id = "PulsoAstral",
	Name = "Pulso Astral",
	Description = "Quatro técnicas especiais: Starter, Ender, Extender e Counter.",

	EnergyMax = 100,
	EnergyRegen = 11,

	Abilities = {
		Pulse = { name = "Combo", keyName = "M1", cost = 0, cooldown = 0.1,
			text = "Jab, cruzado, gancho e chute giratório. Segure para encadear." },
		Starter = { name = "Combo Starter", key = Enum.KeyCode.H, gamepadKey = Enum.KeyCode.ButtonR1,
			keyName = "H", cost = 0, cooldown = 8, slot = true, color = Color3.fromRGB(255, 135, 30),
			text = "Avança, agarra e inicia a sequência." },
		Ender = { name = "Combo Ender", key = Enum.KeyCode.G, gamepadKey = Enum.KeyCode.ButtonX,
			keyName = "G", cost = 0, cooldown = 14, slot = true, color = Color3.fromRGB(135, 75, 255),
			text = "Finalização com arremesso cinematográfico." },
		ComboExtender = { name = "Combo Extender", key = Enum.KeyCode.E, gamepadKey = Enum.KeyCode.ButtonY,
			keyName = "E", cost = 0, cooldown = 6, slot = true, color = Color3.fromRGB(70, 150, 255),
			text = "Soco carregado que lança o alvo." },
		Counter = { name = "Combo Counter", key = Enum.KeyCode.R, gamepadKey = Enum.KeyCode.ButtonL1,
			keyName = "R", cost = 0, cooldown = 4, slot = true, color = Color3.fromRGB(255, 45, 45),
			text = "Postura de contra-ataque e reversal." },
		Charge = { name = "Punho Eco", key = Enum.KeyCode.E, keyName = "E", cost = 25, cooldown = 4,
			text = "Golpe carregado." },
		Special = { name = "Rajada", key = Enum.KeyCode.R, keyName = "R", cost = 70, cooldown = 16,
			text = "Oito socos alternados e um gancho ascendente." },
		Extensor = { name = "Extensor", key = Enum.KeyCode.V, gamepadKey = Enum.KeyCode.ButtonY, keyName = "V",
			cost = 0, cooldown = 6,
			text = "Segure para carregar e solte para avançar; lança o alvo e abre janela de combo." },
		Dash = { name = "Investida", key = Enum.KeyCode.Q, keyName = "Q", cost = 10, cooldown = 1.8,
			text = "Avanço rápido na direção em que você anda." },
		Block = { name = "Defesa", key = Enum.KeyCode.F, keyName = "F", cost = 0, cooldown = 0.3,
			text = "Segure: reduz o dano vindo da frente." },
	},
	-- Punho Eco, Rajada e o Extensor legado ficam fora do conjunto ativo.
	Order = { "Starter", "Ender", "ComboExtender", "Counter", "Dash", "Block" },

	ComboWindow = 1.0,
	ComboRecovery = 0.55,
	ChargeMin = 0.35,
	ChargeMax = 2.0,
	FlashWindow = { 0.85, 1.1 },
	EquipLock = 1.7,

	Combat = {
		PvP = true,
		BlockFactor = 0.2,
		Pulse1 = { damage = 4, range = 7, cone = 0.4, stun = 0.35, knock = 6 },
		Pulse2 = { damage = 4, range = 7, cone = 0.4, stun = 0.35, knock = 6 },
		Pulse3 = { damage = 5, range = 7, cone = 0.3, stun = 0.45, knock = 6 },
		Pulse4 = { damage = 9, range = 9, cone = 0.1, stun = 0.6, knock = 48 },
		Punch = { damage = 10, range = 11, cone = 0.5, stun = 0.5, knock = 14 },
		Echo = { damage = 9, range = 14, cone = 0.4, stun = 0.6, knock = 40 },
		Flash = { damage = 32, range = 12, cone = 0.4, stun = 1.0, knock = 65, breaksBlock = true },
		Rush = { damage = 3, range = 9, cone = 0.3, stun = 0.35, knock = 3 },
		Upper = { damage = 16, range = 10, cone = 0.2, stun = 0.9, knock = 30, lift = 55 },
	},

	Keys = {
		Equip = Enum.KeyCode.T,
		Panel = Enum.KeyCode.J,
		Demo = Enum.KeyCode.C,
		Skip = Enum.KeyCode.Backspace,
	},

	Arena = {
		Enabled = true,
		Origin = Vector3.new(0, 1, 0),
		Size = 112,
		Length = 280,
		Width = 120,
		TeleportOnSpawn = true,
		AdjustLighting = true,
	},
}

return StyleConfig
