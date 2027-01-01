--!strict
-- Animações por keyframes aplicadas em Motor6D/AnimationConstraint.Transform.
-- Funciona sem publicar assets; cada cliente anima todos os personagens que vê.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimationData = require(Shared.Config.AnimationData)

local JOINTS = { "Root", "Waist", "Neck", "RightShoulder", "RightElbow", "RightWrist",
	"LeftShoulder", "LeftElbow", "LeftWrist", "RightHip", "RightKnee", "LeftHip", "LeftKnee" }

type Action = { name: string, start: number, nextName: string?, hold: boolean }
type Rig = {
	action: Action?,
	cf: { [string]: CFrame },
	w: { [string]: number },
	written: { [Instance]: CFrame },
	joints: { [string]: any },
	refresh: number,
	externalPoseCount: number,
}

local AnimationController = {}
local rigs: { [Model]: Rig } = {}

local animatedJoints: { [string]: { [string]: boolean } } = {}
for name, anim in AnimationData do
	local set = {}
	for _, key in anim.keys do
		for joint in key.pose do
			set[if joint == "RootY" then "Root" else joint] = true
		end
	end
	animatedJoints[name] = set
end

local function ease(a: number, style: string): number
	if style == "in" then
		return a * a * a
	elseif style == "out" then
		return 1 - (1 - a) ^ 3
	elseif style == "back" then
		local c = 1.70158
		return 1 + (c + 1) * (a - 1) ^ 3 + c * (a - 1) ^ 2
	end
	return a * a * (3 - 2 * a)
end

local function sample(name: string, t: number): { [string]: CFrame }
	local anim = AnimationData[name]
	local keys = anim.keys
	local a, b, alpha = keys[#keys], keys[#keys], 0
	for i = 1, #keys - 1 do
		if t >= keys[i].t and t <= keys[i + 1].t then
			a, b = keys[i], keys[i + 1]
			alpha = ease((t - a.t) / (b.t - a.t), b.ease)
			break
		end
	end
	local out = {}
	for joint in animatedJoints[name] do
		local va = a.pose[joint] or Vector3.zero
		local vb = b.pose[joint] or Vector3.zero
		local v = va + (vb - va) * alpha
		local cf = CFrame.Angles(math.rad(v.X), math.rad(v.Y), math.rad(v.Z))
		if joint == "Root" then
			local ya = a.pose.RootY and a.pose.RootY.X or 0
			local yb = b.pose.RootY and b.pose.RootY.X or 0
			cf = CFrame.new(0, ya + (yb - ya) * alpha, 0) * cf
		end
		out[joint] = cf
	end
	return out
end

local function getRig(character: Model): Rig
	local rig = rigs[character]
	if not rig then
		local created: Rig = { action = nil, cf = {}, w = {}, written = {}, joints = {}, refresh = 0, externalPoseCount = 0 }
		rigs[character] = created
		return created
	end
	return rig
end

local function findJoints(character: Model, rig: Rig)
	table.clear(rig.joints)
	for _, d in character:GetDescendants() do
		if (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) and table.find(JOINTS, d.Name) then
			rig.joints[d.Name] = d
		end
	end
end

function AnimationController.play(character: Model, name: string, nextName: string?, hold: boolean?)
	if not AnimationData[name] then
		return
	end
	getRig(character).action = { name = name, start = os.clock(), nextName = nextName, hold = hold == true }
end

-- hitstop: congela o golpe por um instante no acerto
function AnimationController.freeze(character: Model, duration: number)
	local rig = rigs[character]
	if rig and rig.action then
		rig.action.start += duration
	end
end

function AnimationController.stop(character: Model)
	local rig = rigs[character]
	if rig then
		rig.action = nil
	end
end

-- Dá controle exclusivo das juntas a uma animação procedural externa, como o Counter.
-- Evita que o ciclo normal de Idle/Hit sobrescreva as poses especiais no mesmo frame.
function AnimationController.suspend(character: Model)
	local rig = getRig(character)
	rig.externalPoseCount += 1
	if rig.externalPoseCount > 1 then
		return
	end
	-- Descarta qualquer ação anterior; eventos novos, como a reação do alvo, ainda podem iniciar outra.
	rig.action = nil
	for joint, last in rig.written do
		if joint.Parent and joint.Transform:FuzzyEq(last, 1e-4) then
			joint.Transform = CFrame.identity
		end
	end
	table.clear(rig.written)
	table.clear(rig.cf)
	table.clear(rig.w)
end

function AnimationController.resume(character: Model)
	local rig = rigs[character]
	if not rig then
		return
	end
	rig.externalPoseCount = math.max(rig.externalPoseCount - 1, 0)
	if rig.externalPoseCount == 0 then
		table.clear(rig.written)
		table.clear(rig.cf)
		table.clear(rig.w)
	end
end

local function step(character: Model, rig: Rig, dt: number)
	if rig.externalPoseCount > 0 then
		return
	end
	local now = os.clock()
	if now > rig.refresh then
		rig.refresh = now + 1
		findJoints(character, rig)
	end

	local isDummy = CollectionService:HasTag(character, "PulsoDummy")
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local moving = root ~= nil and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 1.5
	local airborne = humanoid ~= nil and humanoid.FloorMaterial == Enum.Material.Air and not isDummy

	local target: { [string]: CFrame } = {}
	local weight: { [string]: number } = {}

	local blocking = character:GetAttribute("Blocking") == true
	local baseName: string? = if isDummy then "DummyIdle"
		elseif blocking then "Block"
		elseif character:GetAttribute("PulsoEquipped") then "Idle"
		else nil
	if baseName then
		local length = AnimationData[baseName].length
		for joint, cf in sample(baseName, if blocking then length else now % length) do
			target[joint] = cf
			local w = 1
			if moving or airborne then
				-- andando: mantém os braços em guarda e deixa a caminhada padrão nas pernas
				w = if string.find(joint, "Shoulder") or string.find(joint, "Elbow") or string.find(joint, "Wrist") then 0.85
					elseif joint == "Waist" or joint == "Neck" then 0.35
					else 0
			end
			weight[joint] = w
		end
	end

	local action = rig.action
	if action then
		local anim = AnimationData[action.name]
		local t = now - action.start
		if t >= anim.length and not action.hold then
			if action.nextName then
				AnimationController.play(character, action.nextName)
				action = rig.action :: Action
				anim = AnimationData[action.name]
				t = 0
			else
				rig.action = nil
				action = nil
			end
		end
		if action then
			local pose = sample(action.name, math.min(t, anim.length))
			if action.hold and t > anim.length and pose.RightShoulder then
				local shake = CFrame.Angles(math.noise(now * 18) * 0.08, 0, math.noise(0, now * 18) * 0.08)
				pose.RightShoulder = (pose.RightShoulder :: CFrame) * shake
			end
			for joint, cf in pose do
				target[joint] = cf
				local leg = joint == "Root" or string.find(joint, "Hip") ~= nil or string.find(joint, "Knee") ~= nil
				weight[joint] = if leg and airborne and action.name ~= "Pulse4" and action.name ~= "Special" then 0 else 1
			end
		end
	end

	local alpha = 1 - math.exp(-dt * 40)
	for name, joint in rig.joints do
		local w = rig.w[name] or 0
		w += ((weight[name] or 0) - w) * alpha
		rig.w[name] = w
		if target[name] then
			rig.cf[name] = (rig.cf[name] or CFrame.identity):Lerp(target[name], alpha)
		end
		local last = rig.written[joint]
		-- se o Animator não reescreveu a junta, a base é neutra (evita acumular)
		local base: CFrame = if last and joint.Transform:FuzzyEq(last, 1e-4) then CFrame.identity else joint.Transform
		if w > 0.002 then
			local result = base:Lerp(rig.cf[name] or CFrame.identity, w)
			joint.Transform = result
			rig.written[joint] = result
		elseif last then
			joint.Transform = base
			rig.written[joint] = nil
		end
	end
end

function AnimationController.start()
	RunService.PreSimulation:Connect(function(dt)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character and character:GetAttribute("PulsoEquipped") then
				getRig(character)
			end
		end
		for _, model in CollectionService:GetTagged("PulsoDummy") do
			if model:IsA("Model") then
				getRig(model)
			end
		end
		for character, rig in rigs do
			if character.Parent then
				step(character, rig, dt)
			else
				rigs[character] = nil
			end
		end
	end)
end

return AnimationController
