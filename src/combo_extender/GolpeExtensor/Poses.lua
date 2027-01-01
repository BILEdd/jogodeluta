-- ReplicatedStorage > GolpeExtensor > Poses (ModuleScript)
-- Animação 100% procedural: não precisa publicar nenhum asset de animação.
-- Funciona em R15 (Motor6D ou AnimationConstraint) e R6.
local V = Vector3.new

local P = {}

-- pos: deslocamento do quadril | ry/rx: giro/inclinação do quadril
-- wy/wx: cintura | hx: cabeça | bd/ed: direção do braço direito/esquerdo
-- be/ee: cotovelos | qd/qe: quadris | jd/je: joelhos (graus)
local function pose(t)
	local base = { pos = V(0,0,0), ry = 0, rx = 0, wy = 0, wx = 0, hx = 0,
		bd = V(0.12,-1,0), be = 8, ed = V(-0.12,-1,0), ee = 8,
		qd = 0, jd = 0, qe = 0, je = 0 }
	for k, v in t do base[k] = v end
	return base
end

P.Neutro = pose({})
P.Preparo = pose({ pos = V(0,-0.35,0), ry = -15, wy = -18, rx = -5,
	bd = V(0.5,-0.5,0.7), be = 35, ed = V(-0.3,-0.6,-0.7), ee = 50,
	qe = 22, je = -28, qd = -18, jd = -15 })
-- Braço direito totalmente estendido para trás
P.Carga = pose({ pos = V(0,-0.7,0.15), ry = -28, wy = -30, rx = -10, wx = -5,
	bd = V(0.1,0,1), be = 0, ed = V(-0.2,-0.12,-1), ee = 35,
	qe = 45, je = -55, qd = -35, jd = -18 })
P.Maximo = pose({ pos = V(0,-0.98,0.35), ry = -36, wy = -40, rx = -16, wx = -8,
	bd = V(0.18,0.14,1), be = 0, ed = V(-0.15,0,-1), ee = 20,
	qe = 58, je = -72, qd = -44, jd = -24 })
-- Meio do arco: o braço passa pela lateral, nunca atravessa o corpo
P.Arranque = pose({ pos = V(0,-0.75,-0.2), ry = -5, wy = -5, rx = -28,
	bd = V(1,-0.3,0), be = 25, ed = V(-0.7,-0.5,0), ee = 50,
	qe = 55, je = -55, qd = -45, jd = -20 })
P.Soco = pose({ pos = V(0,-0.65,-0.5), ry = 24, wy = 30, rx = -22, wx = -8,
	bd = V(-0.05,0.02,-1), be = 0, ed = V(-0.5,-0.45,0.75), ee = 80,
	qe = 60, je = -48, qd = -50, jd = -8 })
P.Seguir = pose({ pos = V(0,-0.5,-0.3), ry = 30, wy = 34, rx = -12,
	bd = V(-0.4,-0.15,-1), be = 18, ed = V(-0.55,-0.6,0.5), ee = 70,
	qe = 40, je = -38, qd = -30, jd = -12 })
P.Atingido = pose({ rx = 38, wx = 18, hx = 25, bd = V(0.8,0.25,0.55), be = 30,
	ed = V(-0.8,0.45,0.5), ee = 25, qd = 45, jd = -60, qe = 10, je = -35 })

function P.misturar(a, b, t)
	local r = {}
	for k, va in a do
		local vb = b[k]
		if typeof(va) == "Vector3" then
			r[k] = va:Lerp(vb, t)
		else
			r[k] = va + (vb - va) * t
		end
	end
	return r
end

local ALVO = Vector3.new(0, -1, 0)
local function apontar(dir)
	if dir.Magnitude < 1e-3 then return CFrame.identity end
	dir = dir.Unit
	local eixo = ALVO:Cross(dir)
	local ang = math.acos(math.clamp(ALVO:Dot(dir), -1, 1))
	if eixo.Magnitude < 1e-4 then eixo = Vector3.xAxis end
	return CFrame.fromAxisAngle(eixo.Unit, ang)
end

local R6 = { RootJoint = "Root", ["Right Shoulder"] = "RightShoulder", ["Left Shoulder"] = "LeftShoulder",
	["Right Hip"] = "RightHip", ["Left Hip"] = "LeftHip" }

function P.mapearJuntas(personagem)
	local juntas, r6 = {}, false
	for _, d in personagem:GetDescendants() do
		if d:IsA("Motor6D") or d.ClassName == "AnimationConstraint" then
			if d.Name == "RootJoint" then r6 = true end
			juntas[R6[d.Name] or d.Name] = d
		end
	end
	return juntas, r6
end

local function rotC0(j)
	if j:IsA("Motor6D") then return j.C0.Rotation end
	local a = j.Attachment0
	return a and a.CFrame.Rotation or CFrame.identity
end

-- Escreve a pose (chamar em RunService.PreSimulation)
function P.aplicar(juntas, r6, p, peso)
	local rad = math.rad
	local quadril = CFrame.fromEulerAnglesYXZ(rad(p.rx), rad(p.ry), 0)
	local cintura = CFrame.fromEulerAnglesYXZ(rad(p.wx), rad(p.wy), 0)
	local torso = quadril * cintura
	local cabeca = CFrame.fromEulerAnglesYXZ(rad(p.hx), 0, 0)

	local function por(nome, rot, pos)
		local j = juntas[nome]
		if not j then return end
		local c = rotC0(j)
		local alvo = c:Inverse() * (CFrame.new(pos or Vector3.zero) * rot) * c
		j.Transform = j.Transform:Lerp(alvo, peso)
	end

	if r6 then
		por("Root", torso, p.pos * 0.6)
	else
		por("Root", quadril, p.pos)
		por("Waist", cintura)
	end
	por("Neck", torso:Inverse() * cabeca)
	por("RightShoulder", apontar(torso:Inverse() * p.bd))
	por("LeftShoulder", apontar(torso:Inverse() * p.ed))
	por("RightElbow", CFrame.Angles(rad(p.be), 0, 0))
	por("LeftElbow", CFrame.Angles(rad(p.ee), 0, 0))
	-- as pernas compensam a inclinação do quadril
	local comp = r6 and 0.4 or 1
	por("RightHip", quadril:Inverse() * CFrame.Angles(rad(p.qd * comp), 0, 0))
	por("LeftHip", quadril:Inverse() * CFrame.Angles(rad(p.qe * comp), 0, 0))
	por("RightKnee", CFrame.Angles(rad(p.jd), 0, 0))
	por("LeftKnee", CFrame.Angles(rad(p.je), 0, 0))
end

return P
