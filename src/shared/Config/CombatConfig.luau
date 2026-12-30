--!strict
-- Números centrais do combate. Ajuste aqui sem espalhar constantes pelos scripts.
local CombatConfig = {
	Combo = {
		ResetWindow = 1.05,
		BufferWindow = 0.16,
		Steps = {
			{ animation = "M1_1", duration = 0.38, lock = 0.22, hitAt = 0.14, damage = 4, stun = 0.22, range = 5.2, width = 4.2, height = 4.5, y = 0.1 },
			{ animation = "M1_2", duration = 0.42, lock = 0.24, hitAt = 0.16, damage = 4, stun = 0.24, range = 5.4, width = 4.6, height = 4.5, y = 0.1 },
			{ animation = "M1_3", duration = 0.46, lock = 0.26, hitAt = 0.18, damage = 5, stun = 0.26, range = 5.8, width = 4.8, height = 4.8, y = 0.15 },
			{ animation = "M1_4", duration = 0.58, lock = 0.34, hitAt = 0.25, damage = 7, stun = 0.34, range = 6.2, width = 5.1, height = 5.0, y = 0.15, launch = 24, lift = 7 },
		},
		Uppercut = { animation = "Uppercut", hitAt = 0.28, damage = 7, stun = 0.32, range = 5.5, width = 4.5, height = 5.0, y = 0.7, launch = 5, lift = 27, lock = 0.42 },
		Downslam = { animation = "Downslam", hitAt = 0.3, damage = 7, stun = 0.36, range = 5.8, width = 5.0, height = 5.5, y = -0.8, launch = 4, lift = -10, lock = 0.44 },
	},
	Block = { FrontDot = 0.28, WalkSpeedMultiplier = 0.55 },
	Dash = {
		Cooldown = 0.85,
		Duration = 0.18,
		Speed = { Forward = 54, Back = 42, Left = 46, Right = 46 },
	},
	Skills = {
		Skill1 = {
			name = "Pulso Ressonante", key = Enum.KeyCode.One, cost = 10, cooldown = 5,
			animation = "Skill1", hitAt = 0.28, duration = 0.78, damage = 9, stun = 0.28,
			range = 9, width = 5.5, height = 5.5, y = 0.1, kind = "Front",
			description = "Pulso frontal rápido que abre a sequência.",
		},
		Skill2 = {
			name = "Órbita Condutora", key = Enum.KeyCode.Two, cost = 20, cooldown = 8,
			animation = "Skill2", hitAt = 0.55, duration = 1.15, damage = 10, stun = 0.3,
			radius = 8, kind = "Radius",
			description = "Uma órbita energética se expande ao redor do usuário.",
		},
		Skill3 = {
			name = "Passo de Sobrecarga", key = Enum.KeyCode.Three, cost = 22, cooldown = 9,
			animation = "Skill3", hitAt = 0.26, duration = 0.9, damage = 11, stun = 0.34,
			range = 7.5, width = 5, height = 5, y = 0, kind = "Dash",
			dashSpeed = 68, description = "Avanço curto com um rastro de energia.",
		},
		Skill4 = {
			name = "Colapso Astral", key = Enum.KeyCode.Four, cost = 55, cooldown = 24,
			animation = "Skill4", hitAt = 2.35, duration = 4.4, damage = 18, stun = 0.5,
			radius = 15, kind = "Radius",
			description = "Sequência cinematográfica com uma grande expansão de energia.",
		},
	},
	Energy = { Max = 100, RegenPerSecond = 10 },
	Input = {
		Equip = Enum.KeyCode.G,
		Block = Enum.KeyCode.F,
		Dash = Enum.KeyCode.Q,
		Panel = Enum.KeyCode.H,
		SkipCutscene = Enum.KeyCode.Backspace,
	},
	Gamepad = {
		M1 = Enum.KeyCode.ButtonR2,
		Block = Enum.KeyCode.ButtonL2,
		Dash = Enum.KeyCode.ButtonB,
		Skill1 = Enum.KeyCode.ButtonX,
		Skill2 = Enum.KeyCode.ButtonY,
		Skill3 = Enum.KeyCode.ButtonA,
		Skill4 = Enum.KeyCode.ButtonR1,
	},
}
return CombatConfig
