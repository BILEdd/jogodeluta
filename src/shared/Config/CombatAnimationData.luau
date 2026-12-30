--!strict
-- Keyframes R15 autorais para o núcleo de combate. Ângulos em graus.
local function v(x: number, y: number?, z: number?): Vector3
	return Vector3.new(x, y or 0, z or 0)
end

local GUARD = {
	RightShoulder = v(24, 0, 15), RightElbow = v(68), RightWrist = v(0, -8, 0),
	LeftShoulder = v(18, 0, -18), LeftElbow = v(58), Waist = v(0, 5, 0), Neck = v(-3, -4, 0),
}
local function pose(overrides: { [string]: Vector3 }?): { [string]: Vector3 }
	local result = table.clone(GUARD)
	if overrides then
		for joint, value in overrides do result[joint] = value end
	end
	return result
end
local function key(t: number, p: { [string]: Vector3 }, ease: string?)
	return { t = t, ease = ease or "inOut", pose = p }
end
local function anim(length: number, impact: number, keys: { any }, looped: boolean?)
	return { length = length, loop = looped == true, markers = { impact = impact }, keys = keys }
end

local Data = {
	M1_1 = anim(0.38, 0.14, {
		key(0, pose()),
		key(0.09, pose({ Waist = v(-5, -12), RightShoulder = v(-32, 0, 22), RightElbow = v(94), LeftShoulder = v(12, 0, -12) }), "in"),
		key(0.14, pose({ Waist = v(2, 18), RightShoulder = v(92, 0, 4), RightElbow = v(8), RightWrist = v(8), LeftShoulder = v(-8, 0, -24) }), "out"),
		key(0.38, pose({ Waist = v(0, 6), RightShoulder = v(32, 0, 14), RightElbow = v(52) })),
	}),
	M1_2 = anim(0.42, 0.16, {
		key(0, pose()),
		key(0.1, pose({ Waist = v(-2, 26), Neck = v(-4, -12), LeftShoulder = v(-28, 0, -26), LeftElbow = v(88), RightShoulder = v(12, 0, 12) }), "in"),
		key(0.16, pose({ Waist = v(4, -30), Neck = v(2, 16), LeftShoulder = v(88, 0, -6), LeftElbow = v(10), RightShoulder = v(38, 0, 18) }), "out"),
		key(0.42, pose({ Waist = v(1, 5), LeftShoulder = v(25, 0, -18), LeftElbow = v(52) })),
	}),
	M1_3 = anim(0.46, 0.18, {
		key(0, pose()),
		key(0.12, pose({ Waist = v(-8, -20), Neck = v(-6, 12), RightShoulder = v(-38, 0, 28), RightElbow = v(105), LeftShoulder = v(42, 0, -18), LeftElbow = v(70) }), "in"),
		key(0.18, pose({ Waist = v(10, 35), Neck = v(4, -18), RightShoulder = v(102, 0, 0), RightElbow = v(4), LeftShoulder = v(-18, 0, -28) }), "out"),
		key(0.46, pose({ Waist = v(1, 8), RightShoulder = v(40, 0, 15), RightElbow = v(48) })),
	}),
	M1_4 = anim(0.58, 0.25, {
		key(0, pose()),
		key(0.16, pose({ Waist = v(-15, -28), Neck = v(-8, 18), RightShoulder = v(-48, 0, 32), RightElbow = v(112), LeftShoulder = v(52, 0, -22), LeftElbow = v(72), RightKnee = v(-18), LeftKnee = v(-12) }), "in"),
		key(0.25, pose({ Waist = v(18, 32), Neck = v(10, -24), RightShoulder = v(118, 0, 4), RightElbow = v(2), LeftShoulder = v(-34, 0, -38), LeftElbow = v(32), RootY = v(-0.12) }), "out"),
		key(0.58, pose({ Waist = v(-4, 15), RightShoulder = v(68, 0, 10), RightElbow = v(24), LeftShoulder = v(5, 0, -20) })),
	}),
	Uppercut = anim(0.66, 0.28, {
		key(0, pose()),
		key(0.18, pose({ Waist = v(-14, -22), Neck = v(-10, 12), RightShoulder = v(-48, 0, 28), RightElbow = v(104), LeftShoulder = v(48, 0, -18), LeftElbow = v(62), RightKnee = v(-28), LeftKnee = v(-22), RootY = v(-0.18) }), "in"),
		key(0.28, pose({ Waist = v(24, 22), Neck = v(18, -18), RightShoulder = v(150, 0, 8), RightElbow = v(8), LeftShoulder = v(-12, 0, -25), LeftElbow = v(42), RootY = v(0.35), RightKnee = v(-35), LeftKnee = v(-30) }), "out"),
		key(0.66, pose({ Waist = v(8, 10), RightShoulder = v(68, 0, 14), RightElbow = v(42), RootY = v(0.12) })),
	}),
	Downslam = anim(0.7, 0.3, {
		key(0, pose()),
		key(0.18, pose({ Waist = v(-28, -10), Neck = v(-12, 5), RightShoulder = v(150, 0, 12), RightElbow = v(24), LeftShoulder = v(140, 0, -12), LeftElbow = v(26), RootY = v(0.18) }), "in"),
		key(0.3, pose({ Waist = v(38, 12), Neck = v(18, -5), RightShoulder = v(-28, 0, 8), RightElbow = v(6), LeftShoulder = v(-22, 0, -8), LeftElbow = v(8), RootY = v(-0.42), RightKnee = v(-24), LeftKnee = v(-24) }), "out"),
		key(0.7, pose({ Waist = v(10, 8), RightShoulder = v(30, 0, 12), RightElbow = v(48), RootY = v(-0.1) })),
	}),
	Block = anim(0.72, 0.72, {
		key(0, pose({ Waist = v(0, -6), RightShoulder = v(62, 0, 26), RightElbow = v(88), LeftShoulder = v(68, 0, -26), LeftElbow = v(92), Neck = v(-5) })),
		key(0.36, pose({ Waist = v(1, -8), RightShoulder = v(66, 0, 24), RightElbow = v(92), LeftShoulder = v(72, 0, -24), LeftElbow = v(96), Neck = v(-5) })),
		key(0.72, pose({ Waist = v(0, -6), RightShoulder = v(62, 0, 26), RightElbow = v(88), LeftShoulder = v(68, 0, -26), LeftElbow = v(92), Neck = v(-5) })),
	}),
	DashForward = anim(0.34, 0.1, {
		key(0, pose({ Waist = v(-22), Neck = v(-8), RightShoulder = v(38, 0, 18), LeftShoulder = v(32, 0, -18), RightKnee = v(-22), LeftKnee = v(-8) })),
		key(0.1, pose({ Waist = v(-32), Neck = v(-12), RightShoulder = v(42, 0, 24), LeftShoulder = v(40, 0, -24), RightKnee = v(-38), LeftKnee = v(-24) }), "in"),
		key(0.34, pose(), "out"),
	}),
	DashBack = anim(0.34, 0.1, {
		key(0, pose({ Waist = v(16), Neck = v(8), RightShoulder = v(12, 0, 34), LeftShoulder = v(12, 0, -34) })),
		key(0.12, pose({ Waist = v(22), Neck = v(12), RightShoulder = v(-8, 0, 42), LeftShoulder = v(-8, 0, -42) }), "in"),
		key(0.34, pose(), "out"),
	}),
	DashLeft = anim(0.32, 0.1, {
		key(0, pose({ Waist = v(0, -22), RightShoulder = v(35, 0, 28), LeftShoulder = v(22, 0, -28) })),
		key(0.1, pose({ Waist = v(0, -32), RightShoulder = v(48, 0, 35), LeftShoulder = v(30, 0, -32), RightHip = v(0, 0, 18), LeftHip = v(0, 0, -18) }), "in"),
		key(0.32, pose(), "out"),
	}),
	DashRight = anim(0.32, 0.1, {
		key(0, pose({ Waist = v(0, 22), RightShoulder = v(22, 0, 28), LeftShoulder = v(35, 0, -28) })),
		key(0.1, pose({ Waist = v(0, 32), RightShoulder = v(30, 0, 32), LeftShoulder = v(48, 0, -35), RightHip = v(0, 0, -18), LeftHip = v(0, 0, 18) }), "in"),
		key(0.32, pose(), "out"),
	}),
	Skill1 = anim(0.78, 0.28, {
		key(0, pose()),
		key(0.2, pose({ Waist = v(-10, -25), RightShoulder = v(-38, 0, 26), RightElbow = v(98), LeftShoulder = v(36, 0, -16), LeftElbow = v(64) }), "in"),
		key(0.28, pose({ Waist = v(8, 28), RightShoulder = v(108, 0, 2), RightElbow = v(4), RightWrist = v(18), LeftShoulder = v(-18, 0, -24) }), "out"),
		key(0.78, pose()),
	}),
	Skill2 = anim(1.15, 0.55, {
		key(0, pose()),
		key(0.28, pose({ Waist = v(-12, -32), Neck = v(-8), RightShoulder = v(70, 0, 45), RightElbow = v(80), LeftShoulder = v(72, 0, -45), LeftElbow = v(82) }), "in"),
		key(0.55, pose({ Waist = v(0, 42), Neck = v(8), RightShoulder = v(115, 0, 48), RightElbow = v(24), LeftShoulder = v(112, 0, -48), LeftElbow = v(22) }), "out"),
		key(1.15, pose()),
	}),
	Skill3 = anim(0.9, 0.26, {
		key(0, pose()),
		key(0.16, pose({ Waist = v(-18, -16), Neck = v(-8), RightShoulder = v(38, 0, 28), RightElbow = v(90), LeftShoulder = v(28, 0, -28), LeftElbow = v(62), RightKnee = v(-28), LeftKnee = v(-18) }), "in"),
		key(0.26, pose({ Waist = v(14, 22), RightShoulder = v(96, 0, 5), RightElbow = v(8), LeftShoulder = v(-18, 0, -20) }), "out"),
		key(0.9, pose()),
	}),
	Skill4 = anim(4.4, 2.35, {
		key(0, pose()),
		key(0.6, pose({ Waist = v(-22, -18), Neck = v(-14), RootY = v(-0.35), RightShoulder = v(-30, 0, 32), RightElbow = v(96), LeftShoulder = v(52, 0, -24), LeftElbow = v(72), RightKnee = v(-26), LeftKnee = v(-30) }), "in"),
		key(1.5, pose({ Waist = v(12, -10), Neck = v(16), RootY = v(0.2), RightShoulder = v(154, 0, 12), RightElbow = v(10), LeftShoulder = v(48, 0, -38), LeftElbow = v(48) }), "out"),
		key(2.35, pose({ Waist = v(22, 28), Neck = v(18, -18), RightShoulder = v(150, 0, 42), RightElbow = v(26), LeftShoulder = v(95, 0, -35), LeftElbow = v(30), RootY = v(-0.28) }), "out"),
		key(4.4, pose()),
	}),
	HitReact = anim(0.42, 0.12, {
		key(0, pose()),
		key(0.12, pose({ Waist = v(18, -14), Neck = v(18, 12), RightShoulder = v(-22, 0, 28), LeftShoulder = v(-22, 0, -28) }), "out"),
		key(0.42, pose()),
	}),
}
return Data
