-- GERADO por assets/blender/export_animations.py. Edite anim_spec.py e rode de novo.
-- Ângulos em graus. RootY = deslocamento vertical do quadril em studs.
export type Key = { t: number, ease: string, pose: { [string]: Vector3 } }
export type Anim = { length: number, loop: boolean, markers: { [string]: number }, keys: { Key } }

local Data: { [string]: Anim } = {
	Idle = {
		length = 1.6,
		loop = true,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.4, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(116, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(52, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.3, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-40, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-32, 0, 0) } },
			{ t = 0.8, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.2, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(60, -16, -8), LeftElbow = Vector3.new(80, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-7, -22, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.29, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-39, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.6, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Equip = {
		length = 2.4,
		loop = false,
		markers = { ignite = 0.9, burst = 1.6 },
		keys = {
			{ t = 0, ease = "inOut", pose = {  } },
			{ t = 0.55, ease = "inOut", pose = { RightShoulder = Vector3.new(58, 0, 48), RightElbow = Vector3.new(70, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(58, 0, -48), LeftElbow = Vector3.new(70, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-2, 0, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.3, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.9, ease = "in", pose = { RightShoulder = Vector3.new(68, 42, 4), RightElbow = Vector3.new(70, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(68, -42, -4), LeftElbow = Vector3.new(70, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-10, 0, 0), Neck = Vector3.new(-6, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.3, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.25, ease = "inOut", pose = { RightShoulder = Vector3.new(68, 42, 4), RightElbow = Vector3.new(70, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(68, -42, -4), LeftElbow = Vector3.new(70, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-16, 0, 0), Neck = Vector3.new(-6, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.42, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.6, ease = "out", pose = { RightShoulder = Vector3.new(-18, 0, 48), RightElbow = Vector3.new(35, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-18, 0, -48), LeftElbow = Vector3.new(35, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(6, 0, 0), Neck = Vector3.new(12, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.1, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 2, ease = "inOut", pose = { RightShoulder = Vector3.new(-14, 0, 44), RightElbow = Vector3.new(40, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-14, 0, -44), LeftElbow = Vector3.new(40, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(4, 0, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 2.4, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Pulse1 = {
		length = 0.42,
		loop = false,
		markers = { impact = 0.14 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.06, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(35, -18, -12), LeftElbow = Vector3.new(112, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-4, -8, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.14, ease = "out", pose = { RightShoulder = Vector3.new(38, 26, 6), RightElbow = Vector3.new(116, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(96, -4, 4), LeftElbow = Vector3.new(3, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-10, -38, 0), Neck = Vector3.new(2, 34, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(30, 0, -9), LeftKnee = Vector3.new(-42, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.22, ease = "inOut", pose = { RightShoulder = Vector3.new(38, 26, 6), RightElbow = Vector3.new(116, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(96, -4, 4), LeftElbow = Vector3.new(3, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-10, -38, 0), Neck = Vector3.new(2, 34, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(30, 0, -9), LeftKnee = Vector3.new(-42, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.42, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Pulse2 = {
		length = 0.5,
		loop = false,
		markers = { impact = 0.17 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.08, ease = "inOut", pose = { RightShoulder = Vector3.new(8, 20, 18), RightElbow = Vector3.new(122, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-4, -34, 0), Neck = Vector3.new(0, 30, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.17, ease = "out", pose = { RightShoulder = Vector3.new(98, 8, -6), RightElbow = Vector3.new(2, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(28, -24, -8), LeftElbow = Vector3.new(120, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-16, 38, 0), Neck = Vector3.new(4, -34, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.34, 0, 0), LeftHip = Vector3.new(34, 0, -9), LeftKnee = Vector3.new(-52, 0, 0), RightHip = Vector3.new(-24, 0, 10), RightKnee = Vector3.new(-14, 0, 0) } },
			{ t = 0.27, ease = "inOut", pose = { RightShoulder = Vector3.new(98, 8, -6), RightElbow = Vector3.new(2, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(28, -24, -8), LeftElbow = Vector3.new(120, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-16, 38, 0), Neck = Vector3.new(4, -34, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.34, 0, 0), LeftHip = Vector3.new(34, 0, -9), LeftKnee = Vector3.new(-52, 0, 0), RightHip = Vector3.new(-24, 0, 10), RightKnee = Vector3.new(-14, 0, 0) } },
			{ t = 0.5, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Pulse3 = {
		length = 0.55,
		loop = false,
		markers = { impact = 0.21 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.11, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(68, 6, -52), LeftElbow = Vector3.new(86, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-4, -46, 0), Neck = Vector3.new(0, 42, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.36, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.2, ease = "in", pose = { RightShoulder = Vector3.new(30, 26, 8), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(82, -46, -10), LeftElbow = Vector3.new(80, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-8, -8, 0), Neck = Vector3.new(0, 8, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-42, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.28, ease = "out", pose = { RightShoulder = Vector3.new(30, 26, 8), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(86, -58, -8), LeftElbow = Vector3.new(80, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-10, 30, 0), Neck = Vector3.new(2, -28, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-42, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.55, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Pulse4 = {
		length = 0.85,
		loop = false,
		markers = { impact = 0.38 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.14, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-10, 20, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 45, 0), RootY = Vector3.new(-0.45, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-60, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-55, 0, 0) } },
			{ t = 0.3, ease = "inOut", pose = { RightShoulder = Vector3.new(20, 0, 45), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -20, -25), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(0, 40, 0), Root = Vector3.new(0, -150, 0), RootY = Vector3.new(-0.1, 0, 0), LeftHip = Vector3.new(0, 0, -6), LeftKnee = Vector3.new(-12, 0, 0), RightHip = Vector3.new(30, 0, 45), RightKnee = Vector3.new(-95, 0, 0) } },
			{ t = 0.42, ease = "out", pose = { RightShoulder = Vector3.new(-30, 0, 30), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(50, -20, -35), LeftElbow = Vector3.new(70, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(0, -10, 10), Neck = Vector3.new(0, 20, -14), Root = Vector3.new(0, -285, 22), RootY = Vector3.new(0, 0, 0), LeftHip = Vector3.new(0, 0, -8), LeftKnee = Vector3.new(-12, 0, 0), RightHip = Vector3.new(8, 0, 92), RightKnee = Vector3.new(-4, 0, 0) } },
			{ t = 0.55, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, -330, 12), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-20, 0, 0), RightHip = Vector3.new(14, 0, 58), RightKnee = Vector3.new(-45, 0, 0) } },
			{ t = 0.85, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, -360, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Charge = {
		length = 0.9,
		loop = false,
		markers = { gather = 0.05 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.25, ease = "out", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -48, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.9, ease = "inOut", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-16, -54, 0), Neck = Vector3.new(8, 50, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.66, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
		},
	},
	Release = {
		length = 0.85,
		loop = false,
		markers = { impact = 0.2, echo = 0.42 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -48, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.08, ease = "in", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -56, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.2, ease = "out", pose = { RightShoulder = Vector3.new(108, 6, -4), RightElbow = Vector3.new(0, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-28, 0, -28), LeftElbow = Vector3.new(105, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-22, 44, 0), Neck = Vector3.new(10, -40, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.6, 0, 0), LeftHip = Vector3.new(58, 0, -10), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-36, 0, 10), RightKnee = Vector3.new(-10, 0, 0) } },
			{ t = 0.55, ease = "inOut", pose = { RightShoulder = Vector3.new(108, 6, -4), RightElbow = Vector3.new(0, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-28, 0, -28), LeftElbow = Vector3.new(105, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-20, 40, 0), Neck = Vector3.new(10, -40, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.6, 0, 0), LeftHip = Vector3.new(58, 0, -10), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-36, 0, 10), RightKnee = Vector3.new(-10, 0, 0) } },
			{ t = 0.85, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	BlackFlash = {
		length = 1,
		loop = false,
		markers = { impact = 0.2 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -48, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.14, ease = "inOut", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-18, -62, 0), Neck = Vector3.new(10, 56, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.72, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.2, ease = "out", pose = { RightShoulder = Vector3.new(108, 6, -4), RightElbow = Vector3.new(0, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-28, 0, -28), LeftElbow = Vector3.new(105, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-28, 52, 0), Neck = Vector3.new(10, -40, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.72, 0, 0), LeftHip = Vector3.new(58, 0, -10), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-36, 0, 10), RightKnee = Vector3.new(-10, 0, 0) } },
			{ t = 0.62, ease = "inOut", pose = { RightShoulder = Vector3.new(108, 6, -4), RightElbow = Vector3.new(0, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-45, 0, -38), LeftElbow = Vector3.new(105, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-30, 56, 0), Neck = Vector3.new(10, -40, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.75, 0, 0), LeftHip = Vector3.new(58, 0, -10), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-36, 0, 10), RightKnee = Vector3.new(-10, 0, 0) } },
			{ t = 1, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Special = {
		length = 3.5,
		loop = false,
		markers = { gather = 0.05, h1 = 0.74, h2 = 0.89, h3 = 1.04, h4 = 1.19, h5 = 1.34, h6 = 1.49, h7 = 1.64, h8 = 1.79, rise = 2.45, impact = 2.62 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.35, ease = "out", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -48, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.7, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.62, ease = "inOut", pose = { RightShoulder = Vector3.new(-42, 0, 22), RightElbow = Vector3.new(118, 0, 0), RightWrist = Vector3.new(0, -25, 0), LeftShoulder = Vector3.new(82, -26, -4), LeftElbow = Vector3.new(28, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-12, -48, 0), Neck = Vector3.new(6, 44, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.74, 0, 0), LeftHip = Vector3.new(46, 0, -12), LeftKnee = Vector3.new(-72, 0, 0), RightHip = Vector3.new(-22, 0, 16), RightKnee = Vector3.new(-48, 0, 0) } },
			{ t = 0.74, ease = "out", pose = { RightShoulder = Vector3.new(94, 8, -8), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(20, -20, -10), LeftElbow = Vector3.new(124, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 34, 0), Neck = Vector3.new(3, -30, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.4, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.89, ease = "out", pose = { RightShoulder = Vector3.new(14, 18, 12), RightElbow = Vector3.new(124, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(94, -6, 8), LeftElbow = Vector3.new(4, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, -40, 0), Neck = Vector3.new(3, 36, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.44, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.04, ease = "out", pose = { RightShoulder = Vector3.new(94, 8, -8), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(20, -20, -10), LeftElbow = Vector3.new(124, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 34, 0), Neck = Vector3.new(3, -30, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.48, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.19, ease = "out", pose = { RightShoulder = Vector3.new(14, 18, 12), RightElbow = Vector3.new(124, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(94, -6, 8), LeftElbow = Vector3.new(4, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, -40, 0), Neck = Vector3.new(3, 36, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.4, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.34, ease = "out", pose = { RightShoulder = Vector3.new(94, 8, -8), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(20, -20, -10), LeftElbow = Vector3.new(124, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 34, 0), Neck = Vector3.new(3, -30, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.44, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.49, ease = "out", pose = { RightShoulder = Vector3.new(14, 18, 12), RightElbow = Vector3.new(124, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(94, -6, 8), LeftElbow = Vector3.new(4, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, -40, 0), Neck = Vector3.new(3, 36, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.48, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.64, ease = "out", pose = { RightShoulder = Vector3.new(94, 8, -8), RightElbow = Vector3.new(4, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(20, -20, -10), LeftElbow = Vector3.new(124, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 34, 0), Neck = Vector3.new(3, -30, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.4, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 1.79, ease = "out", pose = { RightShoulder = Vector3.new(14, 18, 12), RightElbow = Vector3.new(124, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(94, -6, 8), LeftElbow = Vector3.new(4, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, -40, 0), Neck = Vector3.new(3, 36, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.44, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 2.25, ease = "inOut", pose = { RightShoulder = Vector3.new(-20, 0, 24), RightElbow = Vector3.new(95, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(60, -30, -4), LeftElbow = Vector3.new(95, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-30, -30, 0), Neck = Vector3.new(20, 26, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.85, 0, 0), LeftHip = Vector3.new(62, 0, -12), LeftKnee = Vector3.new(-100, 0, 0), RightHip = Vector3.new(20, 0, 14), RightKnee = Vector3.new(-92, 0, 0) } },
			{ t = 2.45, ease = "inOut", pose = { RightShoulder = Vector3.new(-20, 0, 24), RightElbow = Vector3.new(95, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(60, -30, -4), LeftElbow = Vector3.new(95, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-30, -30, 0), Neck = Vector3.new(20, 26, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.92, 0, 0), LeftHip = Vector3.new(62, 0, -12), LeftKnee = Vector3.new(-100, 0, 0), RightHip = Vector3.new(20, 0, 14), RightKnee = Vector3.new(-92, 0, 0) } },
			{ t = 2.62, ease = "out", pose = { RightShoulder = Vector3.new(168, 0, 6), RightElbow = Vector3.new(22, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-24, 0, -30), LeftElbow = Vector3.new(80, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(14, 34, 0), Neck = Vector3.new(14, -28, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(0.65, 0, 0), LeftHip = Vector3.new(60, 0, -8), LeftKnee = Vector3.new(-92, 0, 0), RightHip = Vector3.new(-10, 0, 8), RightKnee = Vector3.new(-16, 0, 0) } },
			{ t = 3.05, ease = "inOut", pose = { RightShoulder = Vector3.new(168, 0, 6), RightElbow = Vector3.new(22, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-24, 0, -30), LeftElbow = Vector3.new(80, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(14, 34, 0), Neck = Vector3.new(14, -28, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(0.5, 0, 0), LeftHip = Vector3.new(60, 0, -8), LeftKnee = Vector3.new(-92, 0, 0), RightHip = Vector3.new(-10, 0, 8), RightKnee = Vector3.new(-16, 0, 0) } },
			{ t = 3.5, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Block = {
		length = 0.2,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.1, ease = "out", pose = { RightShoulder = Vector3.new(72, 34, 2), RightElbow = Vector3.new(108, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(72, -34, -2), LeftElbow = Vector3.new(108, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 0, 0), Neck = Vector3.new(-14, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.4, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-46, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-38, 0, 0) } },
			{ t = 0.2, ease = "inOut", pose = { RightShoulder = Vector3.new(72, 34, 2), RightElbow = Vector3.new(108, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(72, -34, -2), LeftElbow = Vector3.new(108, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-14, 0, 0), Neck = Vector3.new(-14, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.4, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-46, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-38, 0, 0) } },
		},
	},
	Dash = {
		length = 0.4,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.08, ease = "out", pose = { RightShoulder = Vector3.new(-55, 0, 22), RightElbow = Vector3.new(40, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-55, 0, -22), LeftElbow = Vector3.new(40, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-32, 0, 0), Neck = Vector3.new(24, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(58, 0, -6), LeftKnee = Vector3.new(-70, 0, 0), RightHip = Vector3.new(-30, 0, 8), RightKnee = Vector3.new(-35, 0, 0) } },
			{ t = 0.24, ease = "inOut", pose = { RightShoulder = Vector3.new(-55, 0, 22), RightElbow = Vector3.new(40, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(-55, 0, -22), LeftElbow = Vector3.new(40, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-32, 0, 0), Neck = Vector3.new(24, 0, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.55, 0, 0), LeftHip = Vector3.new(58, 0, -6), LeftKnee = Vector3.new(-70, 0, 0), RightHip = Vector3.new(-30, 0, 8), RightKnee = Vector3.new(-35, 0, 0) } },
			{ t = 0.4, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Hit = {
		length = 0.35,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.07, ease = "out", pose = { RightShoulder = Vector3.new(5, 0, 30), RightElbow = Vector3.new(60, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(12, 0, -34), LeftElbow = Vector3.new(60, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(22, 10, 0), Neck = Vector3.new(26, -10, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.35, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	Recovery = {
		length = 0.3,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
			{ t = 0.3, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), RightElbow = Vector3.new(112, 0, 0), RightWrist = Vector3.new(0, 0, 0), LeftShoulder = Vector3.new(55, -16, -8), LeftElbow = Vector3.new(88, 0, 0), LeftWrist = Vector3.new(0, 0, 0), Waist = Vector3.new(-6, -18, 0), Neck = Vector3.new(-2, 16, 0), Root = Vector3.new(0, 0, 0), RootY = Vector3.new(-0.22, 0, 0), LeftHip = Vector3.new(22, 0, -9), LeftKnee = Vector3.new(-32, 0, 0), RightHip = Vector3.new(-12, 0, 10), RightKnee = Vector3.new(-24, 0, 0) } },
		},
	},
	DummyIdle = {
		length = 2.4,
		loop = true,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
			{ t = 1.2, ease = "inOut", pose = { RightShoulder = Vector3.new(3, 0, 11), LeftShoulder = Vector3.new(3, 0, -11), Waist = Vector3.new(2, 3, 0), Neck = Vector3.new(-3, -3, 0) } },
			{ t = 2.4, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
		},
	},
	DummyReact = {
		length = 0.6,
		loop = false,
		markers = {  },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
			{ t = 0.07, ease = "out", pose = { RightShoulder = Vector3.new(-35, 0, 38), LeftShoulder = Vector3.new(-35, 0, -38), Waist = Vector3.new(24, 10, 0), Neck = Vector3.new(26, -10, 0), RightElbow = Vector3.new(25, 0, 0), LeftElbow = Vector3.new(25, 0, 0) } },
			{ t = 0.3, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8), Waist = Vector3.new(-8, -4, 0), Neck = Vector3.new(-10, 4, 0) } },
			{ t = 0.6, ease = "inOut", pose = { RightShoulder = Vector3.new(0, 0, 8), LeftShoulder = Vector3.new(0, 0, -8) } },
		},
	},
	Arrasto = {
		length = 0.7,
		loop = false,
		markers = { impact = 0.28 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8), Waist = Vector3.new(-6, -18, 0) } },
			{ t = 0.18, ease = "in", pose = { RightShoulder = Vector3.new(78, 8, 12), RightElbow = Vector3.new(18, 0, 0), LeftShoulder = Vector3.new(40, -10, -16), Waist = Vector3.new(-4, 8, 0), Neck = Vector3.new(-4, 10, 0) } },
			{ t = 0.38, ease = "out", pose = { RightShoulder = Vector3.new(20, -28, 18), RightElbow = Vector3.new(70, 0, 0), LeftShoulder = Vector3.new(48, -8, -10), Waist = Vector3.new(-10, -22, 0), RootY = Vector3.new(-0.18, 0, 0) } },
			{ t = 0.7, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8), Waist = Vector3.new(-6, -18, 0) } },
		},
	},
	Cratera = {
		length = 0.85,
		loop = false,
		markers = { impact = 0.36 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
			{ t = 0.2, ease = "in", pose = { RightShoulder = Vector3.new(-20, 0, 40), LeftShoulder = Vector3.new(-20, 0, -40), Waist = Vector3.new(-18, 0, 0), RootY = Vector3.new(0.2, 0, 0) } },
			{ t = 0.36, ease = "out", pose = { RightShoulder = Vector3.new(70, 0, 20), LeftShoulder = Vector3.new(70, 0, -20), Waist = Vector3.new(22, 0, 0), RootY = Vector3.new(-0.45, 0, 0), LeftKnee = Vector3.new(-40, 0, 0), RightKnee = Vector3.new(-40, 0, 0) } },
			{ t = 0.85, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
		},
	},
	Orbe = {
		length = 0.62,
		loop = false,
		markers = { impact = 0.22 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
			{ t = 0.14, ease = "in", pose = { RightShoulder = Vector3.new(50, 30, 8), RightElbow = Vector3.new(80, 0, 0), LeftShoulder = Vector3.new(62, -20, -8), Waist = Vector3.new(-8, -12, 0) } },
			{ t = 0.28, ease = "out", pose = { RightShoulder = Vector3.new(92, -6, 4), RightElbow = Vector3.new(8, 0, 0), LeftShoulder = Vector3.new(36, -8, -12), Waist = Vector3.new(-6, -28, 0) } },
			{ t = 0.62, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
		},
	},
	Colapso = {
		length = 1.4,
		loop = false,
		markers = { impact = 0.4 },
		keys = {
			{ t = 0, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
			{ t = 0.28, ease = "in", pose = { RightShoulder = Vector3.new(-30, 0, 50), LeftShoulder = Vector3.new(-30, 0, -50), Waist = Vector3.new(-12, 0, 0), Neck = Vector3.new(-16, 0, 0), RootY = Vector3.new(0.1, 0, 0) } },
			{ t = 0.7, ease = "inOut", pose = { RightShoulder = Vector3.new(-10, 10, 36), LeftShoulder = Vector3.new(-10, -10, -36), Waist = Vector3.new(-8, 0, 0), Neck = Vector3.new(-10, 0, 0) } },
			{ t = 1.4, ease = "inOut", pose = { RightShoulder = Vector3.new(32, 20, 8), LeftShoulder = Vector3.new(55, -16, -8) } },
		},
	},
}

return Data
