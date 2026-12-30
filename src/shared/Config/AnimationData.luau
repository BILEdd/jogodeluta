-- GERADO por assets/blender/export_animations.py. Edite anim_spec.py e rode de novo.
-- Ângulos em graus. RootY = deslocamento vertical do quadril em studs.
export type Key = { t: number, ease: string, pose: { [string]: Vector3 } }
export type Anim = { length: number, loop: boolean, markers: { [string]: number }, keys: { Key } }

local Data: { [string]: Anim } = {
	Idle = {
		length = 3.2,
		loop = true,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.8, ease = "inOut", pose = { RightShoulder = Vector3.new(21, 0, 16), RightElbow = Vector3.new(77, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(2, 7, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 1.6, ease = "inOut", pose = { RightShoulder = Vector3.new(19, 0, 15), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -35, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(3, 6, 0), Neck = Vector3.new(-7, -5, 0) } },
			{ t = 2.4, ease = "inOut", pose = { RightShoulder = Vector3.new(16, 0, 13), RightElbow = Vector3.new(68, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 3.2, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
		},
	},
	Equip = {
		length = 3,
		loop = false,
		markers = { ignite = 1.1, burst = 2.3 },
		keys = {
			{ t = 0, ease = "inOut", pose = {  } },
			{ t = 0.45, ease = "inOut", pose = { Waist = Vector3.new(-10, -18, 0), Neck = Vector3.new(-18, 10, 0), RightShoulder = Vector3.new(-25, 0, 22), RightElbow = Vector3.new(30, 0, 0), LeftShoulder = Vector3.new(-10, 0, -18), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.25, 0, 0), RightKnee = Vector3.new(-20, 0, 0), LeftKnee = Vector3.new(-20, 0, 0), RightHip = Vector3.new(10, 0, 0), LeftHip = Vector3.new(10, 0, 0) } },
			{ t = 1.1, ease = "out", pose = { Waist = Vector3.new(2, 14, 0), Neck = Vector3.new(-14, -18, 0), RightShoulder = Vector3.new(72, 0, 8), RightElbow = Vector3.new(68, 0, 0), RightWrist = Vector3.new(0, -80, 0), LeftShoulder = Vector3.new(35, 0, -10), LeftElbow = Vector3.new(70, 0, 0) } },
			{ t = 1.8, ease = "inOut", pose = { Waist = Vector3.new(3, 18, 0), Neck = Vector3.new(-10, -20, 0), RightShoulder = Vector3.new(78, 0, 10), RightElbow = Vector3.new(60, 0, 0), RightWrist = Vector3.new(0, 70, 0), LeftShoulder = Vector3.new(30, 0, -12), LeftElbow = Vector3.new(65, 0, 0) } },
			{ t = 2.3, ease = "back", pose = { Waist = Vector3.new(8, -10, 0), Neck = Vector3.new(10, 8, 0), RightShoulder = Vector3.new(-10, 0, 70), RightElbow = Vector3.new(20, 0, 0), LeftShoulder = Vector3.new(-10, 0, -55), LeftElbow = Vector3.new(20, 0, 0) } },
			{ t = 3, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
		},
	},
	Charge = {
		length = 0.9,
		loop = false,
		markers = { gather = 0.05 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.3, ease = "inOut", pose = { Waist = Vector3.new(-6, -26, 0), Neck = Vector3.new(-4, 24, 0), RootY = Vector3.new(-0.2, 0, 0), RightShoulder = Vector3.new(-28, 0, 26), RightElbow = Vector3.new(88, 0, 0), LeftShoulder = Vector3.new(55, 0, 4), LeftElbow = Vector3.new(40, 0, 0), RightHip = Vector3.new(-8, 0, 6), LeftHip = Vector3.new(20, 0, -6), RightKnee = Vector3.new(-20, 0, 0), LeftKnee = Vector3.new(-34, 0, 0) } },
			{ t = 0.9, ease = "inOut", pose = { Waist = Vector3.new(-9, -34, 0), Neck = Vector3.new(-2, 30, 0), RootY = Vector3.new(-0.38, 0, 0), RightShoulder = Vector3.new(-38, 0, 30), RightElbow = Vector3.new(102, 0, 0), RightWrist = Vector3.new(0, -30, 0), LeftShoulder = Vector3.new(68, 0, 8), LeftElbow = Vector3.new(30, 0, 0), RightHip = Vector3.new(-12, 0, 8), LeftHip = Vector3.new(30, 0, -8), RightKnee = Vector3.new(-32, 0, 0), LeftKnee = Vector3.new(-52, 0, 0) } },
		},
	},
	Release = {
		length = 0.75,
		loop = false,
		markers = { impact = 0.3 },
		keys = {
			{ t = 0, ease = "inOut", pose = { Waist = Vector3.new(-9, -34, 0), Neck = Vector3.new(-2, 30, 0), RootY = Vector3.new(-0.38, 0, 0), RightShoulder = Vector3.new(-38, 0, 30), RightElbow = Vector3.new(102, 0, 0), LeftShoulder = Vector3.new(68, 0, 8), LeftElbow = Vector3.new(30, 0, 0), RightHip = Vector3.new(-12, 0, 8), LeftHip = Vector3.new(30, 0, -8), RightKnee = Vector3.new(-32, 0, 0), LeftKnee = Vector3.new(-52, 0, 0) } },
			{ t = 0.12, ease = "in", pose = { Waist = Vector3.new(-4, -40, 0), Neck = Vector3.new(0, 36, 0), RootY = Vector3.new(-0.42, 0, 0), RightShoulder = Vector3.new(-45, 0, 34), RightElbow = Vector3.new(110, 0, 0), LeftShoulder = Vector3.new(72, 0, 8), LeftElbow = Vector3.new(28, 0, 0), RightHip = Vector3.new(-12, 0, 8), LeftHip = Vector3.new(30, 0, -8), RightKnee = Vector3.new(-34, 0, 0), LeftKnee = Vector3.new(-55, 0, 0) } },
			{ t = 0.3, ease = "out", pose = { Waist = Vector3.new(-8, 32, 0), Neck = Vector3.new(4, -28, 0), RootY = Vector3.new(-0.3, 0, 0), RightShoulder = Vector3.new(98, 0, 6), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(35, 0, 0), LeftShoulder = Vector3.new(-35, 0, -30), LeftElbow = Vector3.new(35, 0, 0), RightHip = Vector3.new(20, 0, 4), LeftHip = Vector3.new(-10, 0, -4), RightKnee = Vector3.new(-40, 0, 0), LeftKnee = Vector3.new(-20, 0, 0) } },
			{ t = 0.75, ease = "inOut", pose = { Waist = Vector3.new(-5, 26, 0), Neck = Vector3.new(2, -22, 0), RootY = Vector3.new(-0.25, 0, 0), RightShoulder = Vector3.new(88, 0, 8), RightElbow = Vector3.new(10, 0, 0), LeftShoulder = Vector3.new(-28, 0, -26), LeftElbow = Vector3.new(30, 0, 0), RightHip = Vector3.new(16, 0, 4), LeftHip = Vector3.new(-8, 0, -4), RightKnee = Vector3.new(-32, 0, 0), LeftKnee = Vector3.new(-16, 0, 0) } },
		},
	},
	Pulse1 = {
		length = 0.55,
		loop = false,
		markers = { impact = 0.26 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.14, ease = "inOut", pose = { Waist = Vector3.new(-3, -28, 0), Neck = Vector3.new(0, 22, 0), RightShoulder = Vector3.new(-15, 0, 20), RightElbow = Vector3.new(105, 0, 0), LeftShoulder = Vector3.new(40, 0, -8), LeftElbow = Vector3.new(50, 0, 0) } },
			{ t = 0.26, ease = "out", pose = { Waist = Vector3.new(-7, 28, 0), Neck = Vector3.new(2, -24, 0), RightShoulder = Vector3.new(95, 0, 4), RightElbow = Vector3.new(2, 0, 0), RightWrist = Vector3.new(30, 0, 0), LeftShoulder = Vector3.new(-20, 0, -18), LeftElbow = Vector3.new(60, 0, 0) } },
			{ t = 0.55, ease = "inOut", pose = { Waist = Vector3.new(-4, 20, 0), Neck = Vector3.new(0, -18, 0), RightShoulder = Vector3.new(82, 0, 8), RightElbow = Vector3.new(18, 0, 0), LeftShoulder = Vector3.new(-10, 0, -14), LeftElbow = Vector3.new(45, 0, 0) } },
		},
	},
	Pulse2 = {
		length = 0.6,
		loop = false,
		markers = { impact = 0.27 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.16, ease = "inOut", pose = { Waist = Vector3.new(0, 36, 0), Neck = Vector3.new(0, -30, 0), RightShoulder = Vector3.new(78, 0, -18), RightElbow = Vector3.new(95, 0, 0), LeftShoulder = Vector3.new(-15, 0, -25), LeftElbow = Vector3.new(20, 0, 0) } },
			{ t = 0.3, ease = "out", pose = { Waist = Vector3.new(0, -30, 0), Neck = Vector3.new(0, 26, 0), RightShoulder = Vector3.new(50, 0, 85), RightElbow = Vector3.new(8, 0, 0), RightWrist = Vector3.new(0, -60, 0), LeftShoulder = Vector3.new(35, 0, -10), LeftElbow = Vector3.new(70, 0, 0) } },
			{ t = 0.6, ease = "inOut", pose = { Waist = Vector3.new(2, -22, 0), Neck = Vector3.new(0, 20, 0), RightShoulder = Vector3.new(35, 0, 75), RightElbow = Vector3.new(22, 0, 0), LeftShoulder = Vector3.new(25, 0, -10), LeftElbow = Vector3.new(55, 0, 0) } },
		},
	},
	Pulse3 = {
		length = 0.78,
		loop = false,
		markers = { impact = 0.36 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.2, ease = "inOut", pose = { Waist = Vector3.new(-20, -14, 0), Neck = Vector3.new(-6, 12, 0), RootY = Vector3.new(-0.45, 0, 0), RightShoulder = Vector3.new(-35, 0, 24), RightElbow = Vector3.new(35, 0, 0), LeftShoulder = Vector3.new(45, 0, -12), LeftElbow = Vector3.new(55, 0, 0), RightHip = Vector3.new(30, 0, 0), LeftHip = Vector3.new(30, 0, 0), RightKnee = Vector3.new(-60, 0, 0), LeftKnee = Vector3.new(-60, 0, 0) } },
			{ t = 0.4, ease = "back", pose = { Waist = Vector3.new(14, 14, 0), Neck = Vector3.new(18, -10, 0), RootY = Vector3.new(0.15, 0, 0), RightShoulder = Vector3.new(165, 0, 14), RightElbow = Vector3.new(10, 0, 0), LeftShoulder = Vector3.new(-30, 0, -32), LeftElbow = Vector3.new(25, 0, 0) } },
			{ t = 0.78, ease = "inOut", pose = { Waist = Vector3.new(8, 10, 0), Neck = Vector3.new(12, -8, 0), RightShoulder = Vector3.new(145, 0, 18), RightElbow = Vector3.new(22, 0, 0), LeftShoulder = Vector3.new(-20, 0, -25), LeftElbow = Vector3.new(20, 0, 0) } },
		},
	},
	Recovery = {
		length = 0.7,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { Waist = Vector3.new(2, 12, 0), RightShoulder = Vector3.new(62, 0, 22), RightElbow = Vector3.new(30, 0, 0), LeftShoulder = Vector3.new(-10, 0, -16), LeftElbow = Vector3.new(30, 0, 0) } },
			{ t = 0.35, ease = "inOut", pose = { RightShoulder = Vector3.new(12, 0, 18), RightElbow = Vector3.new(50, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(-3, 2, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.7, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
		},
	},
	Special = {
		length = 4.4,
		loop = false,
		markers = { gather = 0.6, rise = 1.5, impact = 2.82 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
			{ t = 0.6, ease = "inOut", pose = { Waist = Vector3.new(-22, 0, 0), Neck = Vector3.new(-22, 0, 0), RootY = Vector3.new(-0.55, 0, 0), RightShoulder = Vector3.new(48, 0, 8), RightElbow = Vector3.new(75, 0, 0), LeftShoulder = Vector3.new(48, 0, -8), LeftElbow = Vector3.new(75, 0, 0), RightHip = Vector3.new(40, 0, 8), LeftHip = Vector3.new(40, 0, -8), RightKnee = Vector3.new(-75, 0, 0), LeftKnee = Vector3.new(-75, 0, 0) } },
			{ t = 1.5, ease = "inOut", pose = { Waist = Vector3.new(10, -12, 0), Neck = Vector3.new(20, 8, 0), RootY = Vector3.new(0.25, 0, 0), RightShoulder = Vector3.new(165, 0, 20), RightElbow = Vector3.new(18, 0, 0), RightWrist = Vector3.new(0, -70, 0), LeftShoulder = Vector3.new(20, 0, -70), LeftElbow = Vector3.new(35, 0, 0), RightHip = Vector3.new(-6, 0, 8), LeftHip = Vector3.new(14, 0, -8), LeftKnee = Vector3.new(-30, 0, 0) } },
			{ t = 2.3, ease = "inOut", pose = { Waist = Vector3.new(14, -24, 0), Neck = Vector3.new(14, 20, 0), RootY = Vector3.new(0.5, 0, 0), RightShoulder = Vector3.new(150, 0, 35), RightElbow = Vector3.new(40, 0, 0), RightWrist = Vector3.new(0, 70, 0), LeftShoulder = Vector3.new(70, 0, -40), LeftElbow = Vector3.new(55, 0, 0), RightHip = Vector3.new(-10, 0, 10), LeftHip = Vector3.new(26, 0, -8), RightKnee = Vector3.new(-18, 0, 0), LeftKnee = Vector3.new(-55, 0, 0) } },
			{ t = 2.6, ease = "in", pose = { Waist = Vector3.new(18, -34, 0), Neck = Vector3.new(8, 30, 0), RootY = Vector3.new(0.55, 0, 0), RightShoulder = Vector3.new(140, 0, 48), RightElbow = Vector3.new(70, 0, 0), LeftShoulder = Vector3.new(80, 0, -30), LeftElbow = Vector3.new(45, 0, 0), LeftHip = Vector3.new(30, 0, -8), LeftKnee = Vector3.new(-60, 0, 0) } },
			{ t = 2.82, ease = "out", pose = { Waist = Vector3.new(-26, 30, 0), Neck = Vector3.new(18, -24, 0), RootY = Vector3.new(-0.6, 0, 0), RightShoulder = Vector3.new(78, 0, 6), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(25, 0, 0), LeftShoulder = Vector3.new(-45, 0, -42), LeftElbow = Vector3.new(25, 0, 0), RightHip = Vector3.new(52, 0, 8), LeftHip = Vector3.new(-18, 0, -10), RightKnee = Vector3.new(-80, 0, 0), LeftKnee = Vector3.new(-35, 0, 0) } },
			{ t = 3.6, ease = "inOut", pose = { Waist = Vector3.new(-20, 24, 0), Neck = Vector3.new(14, -20, 0), RootY = Vector3.new(-0.5, 0, 0), RightShoulder = Vector3.new(74, 0, 10), RightElbow = Vector3.new(12, 0, 0), LeftShoulder = Vector3.new(-35, 0, -35), LeftElbow = Vector3.new(22, 0, 0), RightHip = Vector3.new(46, 0, 8), LeftHip = Vector3.new(-15, 0, -10), RightKnee = Vector3.new(-70, 0, 0), LeftKnee = Vector3.new(-30, 0, 0) } },
			{ t = 4.4, ease = "inOut", pose = { RightShoulder = Vector3.new(18, 0, 14), RightElbow = Vector3.new(72, 0, 0), RightWrist = Vector3.new(0, -15, 0), LeftShoulder = Vector3.new(4, 0, -9), LeftElbow = Vector3.new(14, 0, 0), Waist = Vector3.new(0, 6, 0), Neck = Vector3.new(-4, -5, 0) } },
		},
	},
	DummyIdle = {
		length = 2.4,
		loop = true,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
			{ t = 1.2, ease = "inOut", pose = { Waist = Vector3.new(2, 3, 0), Neck = Vector3.new(-3, -3, 0), RightShoulder = Vector3.new(3, 0, 11), LeftShoulder = Vector3.new(3, 0, -11) } },
			{ t = 2.4, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
		},
	},
	DummyReact = {
		length = 0.7,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
			{ t = 0.1, ease = "out", pose = { Waist = Vector3.new(20, 8, 0), Neck = Vector3.new(22, -8, 0), RightShoulder = Vector3.new(-35, 0, 38), LeftShoulder = Vector3.new(-35, 0, -38), RightElbow = Vector3.new(25, 0, 0), LeftElbow = Vector3.new(25, 0, 0) } },
			{ t = 0.35, ease = "inOut", pose = { Waist = Vector3.new(-8, -4, 0), Neck = Vector3.new(-10, 4, 0), RightShoulder = Vector3.new(18, 0, 16), LeftShoulder = Vector3.new(18, 0, -16) } },
			{ t = 0.7, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
		},
	},
}

return Data
