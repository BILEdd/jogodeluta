--!strict
local StyleConfig = {
	Name = "Pulso Astral",
	Description = "Uma luva-foco que converte vontade em pulsos de energia expressiva.",

	EnergyMax = 100,
	EnergyRegen = 9, -- por segundo

	Abilities = {
		Pulse = { name = "Pulso", key = Enum.KeyCode.Q, cost = 8, cooldown = 0.55,
			text = "Sequência de três pulsos: estocada, varredura e ascensão." },
		Charge = { name = "Carga Astral", key = Enum.KeyCode.E, cost = 28, cooldown = 3,
			text = "Segure para concentrar energia no núcleo; solte para liberar." },
		Special = { name = "Nova Interior", key = Enum.KeyCode.R, cost = 65, cooldown = 14,
			text = "Habilidade especial cinematográfica com grande manifestação." },
	},
	Order = { "Pulse", "Charge", "Special" },

	ComboWindow = 1.4,
	ChargeMin = 0.45,
	ChargeMax = 2.5,
	EquipLock = 3.0,

	-- alcance usado apenas para REGISTRAR o acerto no dummy (sem dano)
	Range = { Pulse = 18, Charge = 30, Special = 40 },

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
