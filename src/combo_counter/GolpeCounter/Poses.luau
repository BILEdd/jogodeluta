-- ReplicatedStorage > GolpeExtensor > Poses (ModuleScript)
-- Animação 100% procedural: não precisa publicar nenhum asset de animação.
-- Funciona em R15 (Motor6D ou AnimationConstraint) e R6.
local V = Vector3.new

local P = {}

-- pos: deslocamento do quadril | ry/rx: giro/inclinação do quadril
-- wy/wx: cintura | hx: cabeça | bd/ed: direção do braço direito/esquerdo
-- be/ee: cotovelos | qd/qe: quadris | jd/je: joelhos (graus)
local function pose(t)
	local base = { pos = V(0,0,0), ry = 0, rx = 0, wy = 0, wx = 0, hx = 0, rz = 0,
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


-- ===== Poses do Ender =====
local function com(base, t)
	local n = table.clone(base)
	for k, v in t do n[k] = v end
	return n
end
P.Guarda = pose({ pos = V(0,-0.35,0), ry = -12, wy = -10, rx = -8, bd = V(0.2,-0.8,-0.5), be = 120,
	ed = V(-0.2,-0.75,-0.6), ee = 110, qe = 28, je = -30, qd = -20, jd = -18 })
P.Ativar = com(P.Guarda, { pos = V(0,-0.85,0), rx = -20, bd = V(0.75,-0.65,0.1), be = 75, ed = V(-0.75,-0.65,0.1), ee = 75, qe = 40, je = -60, qd = -10, jd = -40 })
P.Corrida = com(P.Guarda, { pos = V(0,-0.8,0), rx = -38, hx = 0, bd = V(0.3,-0.4,0.9), be = 30, ed = V(-0.2,-0.4,-0.9), ee = 70, qe = 60, je = -55, qd = -50, jd = -30 })
local G = P.Guarda
P.PrepJab    = com(G, { wy = 10, ed = V(-0.35,-0.7,-0.2), ee = 125 })
P.Jab        = com(G, { wy = -28, rx = -14, ed = V(0.22,0.08,-1), ee = 0, pos = V(0,-0.4,-0.3) })
P.PrepDireto = com(G, { wy = -35, bd = V(0.5,-0.3,0.45), be = 115 })
P.Direto     = com(G, { wy = 32, ry = 12, rx = -16, bd = V(-0.22,0.08,-1), be = 0, pos = V(0,-0.45,-0.45) })
P.PrepGanchoE= com(G, { wy = 40, ry = 18, ed = V(-1,-0.05,0.25), ee = 75 })
P.GanchoE    = com(G, { wy = -36, ry = -14, rx = -14, ed = V(0.55,0.05,-0.8), ee = 45, pos = V(0,-0.5,-0.35) })
P.PrepGanchoD= com(G, { wy = -36, ry = -18, bd = V(1,-0.05,0.25), be = 75 })
P.GanchoD    = com(G, { wy = 38, ry = 14, rx = -14, bd = V(-0.55,0.05,-0.8), be = 45, pos = V(0,-0.5,-0.35) })
P.PrepCorpo  = com(G, { pos = V(0,-0.9,0), wy = -38, rx = -18, bd = V(0.55,-0.7,0.5), be = 90 })
P.Corpo      = com(G, { pos = V(0,-0.95,-0.5), wy = 34, ry = 12, rx = -26, bd = V(-0.2,-0.38,-0.9), be = 20 })
P.PrepCorpoE = com(G, { pos = V(0,-1,0), wy = 40, rx = -18, ed = V(-0.9,-0.6,0.3), ee = 90 })
P.CorpoE     = com(G, { pos = V(0,-0.9,-0.55), wy = -38, ry = -14, rx = -24, ed = V(0.35,-0.3,-0.9), ee = 45 })
P.PrepBaixo  = com(G, { pos = V(0,-1.25,0), wy = 35, rx = -24, ed = V(-0.8,-0.6,0.1), ee = 70, qe = 60, je = -90, qd = -15, jd = -70 })
P.Baixo      = com(P.PrepBaixo, { wy = -22, rx = -32, ed = V(0.35,-0.8,-0.65), ee = 25, pos = V(0,-1.3,-0.4) })
P.PrepUpper  = com(G, { pos = V(0,-1.15,0), wy = -36, rx = -28, bd = V(0.35,-0.9,0.25), be = 90, je = -65, jd = -55 })
P.Upper      = com(G, { pos = V(0,0.25,-0.4), wy = 36, ry = 10, rx = 10, bd = V(-0.15,0.45,-0.9), be = 70, je = -5, jd = -5 })
P.PrepMartelo= com(G, { wy = -40, rx = 10, bd = V(0.55,0.8,0.4), be = 70 })
P.Martelo    = com(G, { pos = V(0,-0.8,-0.5), wy = 34, rx = -34, bd = V(-0.2,-0.2,-1), be = 20 })
-- golpe final
P.PrepFinal  = com(G, { pos = V(0,-1.05,0.4), ry = -38, wy = -45, rx = -10, bd = V(0.2,0.1,1), be = 5, ed = V(-0.15,0,-1), ee = 25, qe = 58, je = -72, qd = -44, jd = -24 })
P.Final      = com(G, { pos = V(0,-0.7,-0.9), ry = 28, wy = 34, rx = -28, bd = V(-0.08,0.03,-1), be = 0, ed = V(-0.6,-0.4,0.7), ee = 85, qe = 62, je = -52, qd = -52, jd = -6 })

-- Reações do adversário (ele olha para o atacante)
P.V_Guarda   = com(G, { rx = 2, bd = V(0.4,-0.9,-0.2), be = 70, ed = V(-0.4,-0.9,-0.2), ee = 70 })
local Vg = P.V_Guarda
P.R_Rosto    = com(Vg, { rx = 14, wx = 8, hx = 42, pos = V(0,-0.3,0.3), bd = V(0.7,-0.6,0.1), ed = V(-0.7,-0.6,0.1) })
P.R_CostelaD = com(Vg, { wy = 22, ry = 12, rx = -8, hx = -8, pos = V(0.3,-0.55,0.1), ed = V(-0.9,-0.3,0.2), bd = V(0.1,-0.9,-0.4) })
P.R_CostelaE = com(Vg, { wy = -22, ry = -12, rx = -8, hx = -8, pos = V(-0.3,-0.55,0.1), bd = V(0.9,-0.3,0.2), ed = V(-0.1,-0.9,-0.4) })
P.R_Estomago = com(Vg, { rx = -34, wx = -22, hx = -30, pos = V(0,-0.7,0.55), bd = V(0.1,-0.7,-0.7), be = 80, ed = V(-0.1,-0.7,-0.7), ee = 80, qe = 30, je = -55, qd = 0, jd = -45 })
P.R_Perna    = com(Vg, { rx = -10, ry = 16, pos = V(0.2,-1.1,0.1), hx = -15, qe = 10, je = -100, bd = V(0.9,-0.2,-0.2), ed = V(-0.9,-0.2,-0.2) })
P.R_CabecaE  = com(Vg, { wy = 40, ry = 20, rx = 10, hx = 20, pos = V(0.45,-0.45,0.2), bd = V(0.8,-0.2,0.5), ed = V(-0.9,0.1,-0.3) })
P.R_Queixo   = com(Vg, { rx = 30, wx = 18, hx = 55, pos = V(0,0.55,0.4), bd = V(0.8,0.4,0.4), be = 25, ed = V(-0.8,0.4,0.4), ee = 25, qe = 12, je = -10 })
P.R_Nuca     = com(Vg, { rx = -38, wx = -18, hx = -50, wy = -18, pos = V(-0.2,-1,0.3), bd = V(0.5,-0.9,0), be = 20, ed = V(-0.5,-0.9,0), ee = 20, qe = 35, je = -70, qd = 10, jd = -60 })
P.R_Voando   = pose({ pos = V(0,0,0), rx = 60, wx = 18, hx = 45, bd = V(0.55,0.3,-0.8), be = 25, ed = V(-0.6,0.45,-0.65), ee = 20, qd = 75, jd = -40, qe = 45, je = -70 })
P.R_Caido    = pose({ pos = V(0,-2.35,0.6), rx = 88, hx = 85, bd = V(1,0,0.25), be = 20, ed = V(-1,0,0.1), ee = 35, qd = 92, jd = -8, qe = 82, je = -30 })
P.R_Ajoelhado= pose({ pos = V(0,-1.45,0), rx = -28, hx = -20, bd = V(0.35,-1,-0.35), be = 25, ed = V(-0.3,-1,-0.2), ee = 45, qd = 65, jd = -100, qe = -5, je = -95 })


-- ===== Poses do agarrão =====
P.A_Alcancar = com(P.Guarda, { pos = V(0,-0.6,0), rx = -24, wy = 0, ry = 0, bd = V(0.2,0.05,-1), be = 15, ed = V(-0.2,0.05,-1), ee = 15, qe = 55, je = -50, qd = -45, jd = -20 })
P.A_Base     = com(P.Guarda, { pos = V(0,-0.5,0), ry = 0, wy = 0, rx = -10, bd = V(0.05,0.1,-1), be = 25, ed = V(-0.05,0.1,-1), ee = 25, qe = 35, je = -38, qd = -28, jd = -18 })
P.A_Erguer   = com(P.A_Base, { pos = V(0,0.15,0.3), rx = 16, hx = 25, bd = V(0.15,0.85,-0.55), be = 10, ed = V(-0.15,0.85,-0.55), ee = 10, je = -8, jd = -8 })
P.A_Lancar   = com(P.A_Base, { pos = V(0,-1.05,-0.6), rx = -38, wy = 18, ry = 8, bd = V(0.15,-0.25,-1), be = 5, ed = V(-0.25,-0.35,-1), ee = 5, qe = 70, je = -70, qd = -50, jd = -15 })

P.V_Preso    = com(P.V_Guarda, { pos = V(0,-0.3,0.15), rx = -7, hx = -6, bd = V(0.3,-0.8,-0.5), be = 45, ed = V(-0.3,-0.8,-0.5), ee = 45, qe = 18, je = -28, qd = -16, jd = -14 })
P.V_Soco     = com(P.V_Preso, { pos = V(0,-0.4,0.42), rx = -22, wx = -13, hx = -24, bd = V(0.55,-0.75,-0.25), be = 30, ed = V(-0.55,-0.75,-0.25), ee = 30, qe = 24, je = -52, qd = -10, jd = -44 })


-- ===== Poses do contra-ataque =====
P.B_Guarda  = com(P.Guarda, { pos = V(0,-0.55,0), ry = -18, wy = -12, rx = -14, bd = V(0.14,-0.82,-0.5), be = 132, ed = V(-0.1,-0.7,-0.62), ee = 122, qe = 36, je = -40, qd = -24, jd = -30 })
-- esquiva: cabeça e tronco saem para fora da linha do soco
P.B_Esquiva = com(P.B_Guarda, { pos = V(0.75,-1.05,-0.15), rz = -30, rx = -22, wy = -20, ry = -12, hx = 6, qe = 50, je = -60, qd = -12, jd = -55 })
P.B_Carga   = com(P.B_Guarda, { pos = V(0.5,-1.4,-0.4), rz = -17, rx = -30, wy = -44, ry = -22, bd = V(0.6,-0.8,0.15), be = 100, ed = V(-0.15,-0.45,-0.85), ee = 125, qe = 62, je = -80, qd = -28, jd = -60 })
P.B_Soco    = com(P.B_Guarda, { pos = V(-0.1,-0.45,-0.75), rz = 9, rx = -18, wy = 40, ry = 22, bd = V(-0.12,0.25,-1), be = 4, ed = V(-0.3,-0.75,-0.3), ee = 135, qe = 52, je = -34, qd = -44, jd = -8 })
P.B_Seguir  = com(P.B_Soco, { wy = 52, ry = 28, bd = V(-0.55,0.35,-0.75), be = 25, pos = V(-0.2,-0.35,-0.85) })
-- atacante: soco que passa no vazio
P.K_Prep    = com(P.Guarda, { wy = -30, bd = V(0.5,-0.4,0.6), be = 100 })
P.K_Soco    = com(P.Guarda, { pos = V(0,-0.45,-0.4), rx = -18, wy = 32, ry = 12, bd = V(-0.15,0,-1), be = 0 })
P.K_Rosto   = com(P.V_Guarda, { rx = 30, wx = 20, hx = 58, wy = -38, ry = -14, rz = 14, pos = V(-0.25,0.35,0.7), bd = V(0.85,0.2,0.5), be = 30, ed = V(-0.8,0.55,0.25), ee = 20, qe = 30, je = -10, qd = -20, jd = -5 })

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
	local cintura = CFrame.fromEulerAnglesYXZ(rad(p.wx), rad(p.wy), 0) * CFrame.Angles(0, 0, rad(p.rz))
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
	local comp = (r6 and math.abs(p.rx) < 60) and 0.4 or 1
	por("RightHip", quadril:Inverse() * CFrame.Angles(rad(p.qd * comp), 0, 0))
	por("LeftHip", quadril:Inverse() * CFrame.Angles(rad(p.qe * comp), 0, 0))
	por("RightKnee", CFrame.Angles(rad(p.jd), 0, 0))
	por("LeftKnee", CFrame.Angles(rad(p.je), 0, 0))
end

return P
