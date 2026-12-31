--!strict
local StyleConfig = {
	Name = "Pulso Astral",
	Description = "Manoplas de combate que convertem vontade em impacto: combos, golpe de eco e a Fenda Negra.",

	EnergyMax = 100,
	EnergyRegen = 11, -- por segundo

	Abilities = {
		Pulse = { name = "Combo", keyName = "M1", cost = 0, cooldown = 0.1,
			text = "Jab, cruzado, gancho e chute giratório. Segure para encadear." },
		Charge = { name = "Punho Eco", key = Enum.KeyCode.E, keyName = "E", cost = 25, cooldown = 4,
			text = "Segure e solte: acerta duas vezes. Solte na faixa dourada para a Fenda Negra." },
		Special = { name = "Rajada", key = Enum.KeyCode.R, keyName = "R", cost = 70, cooldown = 16,
			text = "Oito socos alternados e um gancho ascendente." },
		Extensor = { name = "Soco Extensor", key = Enum.KeyCode.V, keyName = "V", cost = 0, cooldown = 6,
			text = "Segure para carregar e solte para avançar. O acerto lança o alvo e abre janela de combo." },
		Dash = { name = "Investida", key = Enum.KeyCode.Q, keyName = "Q", cost = 10, cooldown = 1.8,
			text = "Avanço rápido na direção em que você anda." },
		Block = { name = "Defesa", key = Enum.KeyCode.F, keyName = "F", cost = 0, cooldown = 0.3,
			text = "Segure: reduz o dano vindo da frente. A Fenda Negra atravessa." },
	},
	Order = { "Pulse", "Charge", "Special", "Extensor", "Dash", "Block" },

	ComboWindow = 1.0,
	ComboRecovery = 0.55, -- pausa extra depois do 4º golpe
	ChargeMin = 0.35,
	ChargeMax = 2.0,
	FlashWindow = { 0.85, 1.1 }, -- segundos segurados para a Fenda Negra
	EquipLock = 1.7,

	Combat = {
		PvP = true, -- false = só o dummy leva dano
		BlockFactor = 0.2,
		-- range em studs; cone = cosseno mínimo entre a frente e o alvo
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
		Equip = Enum.KeyCode.G,
		Panel = Enum.KeyCode.H,
		Demo = Enum.KeyCode.C,
		Skip = Enum.KeyCode.Backspace,
	},

	Arena = {
		Enabled = true, -- false = não cria arena, dummy continua sendo criado
		Origin = Vector3.new(0, 1, 0), -- altura do piso
		Size = 90,
		TeleportOnSpawn = true,
		AdjustLighting = true,
	},
}

return StyleConfig
