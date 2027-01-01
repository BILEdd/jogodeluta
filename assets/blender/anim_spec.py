"""Fonte única das animações. Ângulos em graus (CFrame.Angles X,Y,Z) sobre o Transform do R15.
X+ no ombro/cotovelo leva o braço à frente; Z+ abre o braço direito (Z- o esquerdo).
Y+ no ombro direito (Y- no esquerdo) gira o antebraço para dentro. Waist Y+ avança o ombro direito.
Referências de movimento: boxe/karatê/taido, no ritmo de anime (antecipa, estala, segura)."""
def pose(base=None, **j):
    d = dict(base or {}); d.update(j); return d
def k(t, p, ease="inOut"):
    return dict(t=t, ease=ease, pose=p)

# guarda: perna esquerda à frente, punhos na altura do queixo
G = dict(RightShoulder=(32,20,8), RightElbow=(112,0,0), RightWrist=(0,0,0),
         LeftShoulder=(55,-16,-8), LeftElbow=(88,0,0), LeftWrist=(0,0,0),
         Waist=(-6,-18,0), Neck=(-2,16,0), Root=(0,0,0), RootY=(-0.22,0,0),
         LeftHip=(22,0,-9), LeftKnee=(-32,0,0), RightHip=(-12,0,10), RightKnee=(-24,0,0))

A = {}
def anim(name, frames, loop=False, markers=None):
    A[name] = dict(frames=frames, loop=loop, markers=markers or {}, length=frames[-1]["t"])

# balanço de boxeador
anim("Idle", [k(0, G),
    k(0.4, pose(G, RootY=(-0.30,0,0), RightElbow=(116,0,0), LeftShoulder=(52,-16,-8), LeftKnee=(-40,0,0), RightKnee=(-32,0,0))),
    k(0.8, G),
    k(1.2, pose(G, RootY=(-0.29,0,0), Waist=(-7,-22,0), LeftShoulder=(60,-16,-8), LeftElbow=(80,0,0), LeftKnee=(-39,0,0))),
    k(1.6, G)], loop=True)

# bate os punhos, o núcleo acende, abre e cai em guarda
CLASH = pose(G, Waist=(-10,0,0), Neck=(-6,0,0), RightShoulder=(68,42,4), LeftShoulder=(68,-42,-4), RightElbow=(70,0,0), LeftElbow=(70,0,0), RootY=(-0.3,0,0))
OPEN = pose(G, Waist=(-2,0,0), RightShoulder=(58,0,48), LeftShoulder=(58,0,-48), RightElbow=(70,0,0), LeftElbow=(70,0,0), RootY=(-0.3,0,0))
anim("Equip", [k(0, {}),
    k(0.55, OPEN), k(0.9, CLASH, "in"), k(1.25, pose(CLASH, RootY=(-0.42,0,0), Waist=(-16,0,0))),
    k(1.6, pose(G, Waist=(6,0,0), Neck=(12,0,0), RightShoulder=(-18,0,48), LeftShoulder=(-18,0,-48), RightElbow=(35,0,0), LeftElbow=(35,0,0), RootY=(-0.1,0,0)), "out"),
    k(2.0, pose(G, Waist=(4,0,0), RightShoulder=(-14,0,44), LeftShoulder=(-14,0,-44), RightElbow=(40,0,0), LeftElbow=(40,0,0))),
    k(2.4, G)], markers={"ignite": 0.9, "burst": 1.6})

# --- combo de 4 golpes
JAB = pose(G, Waist=(-10,-38,0), Neck=(2,34,0), LeftShoulder=(96,-4,4), LeftElbow=(3,0,0), RightShoulder=(38,26,6), RightElbow=(116,0,0), LeftKnee=(-42,0,0), LeftHip=(30,0,-9))
anim("Pulse1", [k(0, G), k(0.06, pose(G, LeftShoulder=(35,-18,-12), LeftElbow=(112,0,0), Waist=(-4,-8,0))),
    k(0.14, JAB, "out"), k(0.22, JAB), k(0.42, G)], markers={"impact": 0.14})

CROSS = pose(G, Waist=(-16,38,0), Neck=(4,-34,0), RootY=(-0.34,0,0), RightShoulder=(98,8,-6), RightElbow=(2,0,0), LeftShoulder=(28,-24,-8), LeftElbow=(120,0,0),
             RightHip=(-24,0,10), RightKnee=(-14,0,0), LeftHip=(34,0,-9), LeftKnee=(-52,0,0))
anim("Pulse2", [k(0, G), k(0.08, pose(G, Waist=(-4,-34,0), Neck=(0,30,0), RightShoulder=(8,20,18), RightElbow=(122,0,0))),
    k(0.17, CROSS, "out"), k(0.27, CROSS), k(0.5, G)], markers={"impact": 0.17})

HOOK = pose(G, Waist=(-8,-8,0), Neck=(0,8,0), LeftShoulder=(82,-46,-10), LeftElbow=(80,0,0), RightShoulder=(30,26,8), RightElbow=(118,0,0), LeftKnee=(-42,0,0))
HOOKEND = pose(HOOK, Waist=(-10,30,0), Neck=(2,-28,0), LeftShoulder=(86,-58,-8))
anim("Pulse3", [k(0, G), k(0.11, pose(G, Waist=(-4,-46,0), Neck=(0,42,0), LeftShoulder=(68,6,-52), LeftElbow=(86,0,0), RootY=(-0.36,0,0))),
    k(0.2, HOOK, "in"), k(0.28, HOOKEND, "out"), k(0.55, G)], markers={"impact": 0.21})

# chute giratório: gira 360° no quadril e solta a perna direita na altura do tronco
anim("Pulse4", [k(0, G),
    k(0.14, pose(G, Root=(0,45,0), Waist=(-10,20,0), RootY=(-0.45,0,0), RightKnee=(-55,0,0), LeftKnee=(-60,0,0))),
    k(0.3, pose(G, Root=(0,-150,0), Neck=(0,40,0), RootY=(-0.1,0,0), RightHip=(30,0,45), RightKnee=(-95,0,0), LeftHip=(0,0,-6), LeftKnee=(-12,0,0), RightShoulder=(20,0,45), LeftShoulder=(55,-20,-25))),
    k(0.42, pose(G, Root=(0,-285,22), Waist=(0,-10,10), Neck=(0,20,-14), RootY=(0,0,0), RightHip=(8,0,92), RightKnee=(-4,0,0), LeftHip=(0,0,-8), LeftKnee=(-12,0,0), RightShoulder=(-30,0,30), LeftShoulder=(50,-20,-35), LeftElbow=(70,0,0)), "out"),
    k(0.55, pose(G, Root=(0,-330,12), RightHip=(14,0,58), RightKnee=(-45,0,0), LeftKnee=(-20,0,0))),
    k(0.85, pose(G, Root=(0,-360,0)))], markers={"impact": 0.38})

# --- punho carregado: recolhe o punho direito no quadril em base baixa
CH = pose(G, Waist=(-12,-48,0), Neck=(6,44,0), RootY=(-0.55,0,0), RightShoulder=(-42,0,22), RightElbow=(118,0,0), RightWrist=(0,-25,0),
          LeftShoulder=(82,-26,-4), LeftElbow=(28,0,0), LeftHip=(46,0,-12), LeftKnee=(-72,0,0), RightHip=(-22,0,16), RightKnee=(-48,0,0))
anim("Charge", [k(0, G), k(0.25, CH, "out"), k(0.9, pose(CH, RootY=(-0.66,0,0), Waist=(-16,-54,0), Neck=(8,50,0)))], markers={"gather": 0.05})

LUNGE = pose(G, Waist=(-22,44,0), Neck=(10,-40,0), RootY=(-0.6,0,0), RightShoulder=(108,6,-4), RightElbow=(0,0,0), RightWrist=(0,0,0),
             LeftShoulder=(-28,0,-28), LeftElbow=(105,0,0), LeftHip=(58,0,-10), LeftKnee=(-72,0,0), RightHip=(-36,0,10), RightKnee=(-10,0,0))
anim("Release", [k(0, CH), k(0.08, pose(CH, Waist=(-12,-56,0)), "in"), k(0.2, LUNGE, "out"), k(0.55, pose(LUNGE, Waist=(-20,40,0))), k(0.85, G)],
     markers={"impact": 0.2, "echo": 0.42})

# golpe perfeito: congela um instante antes e atravessa o alvo
anim("BlackFlash", [k(0, CH), k(0.14, pose(CH, Waist=(-18,-62,0), Neck=(10,56,0), RootY=(-0.72,0,0))),
    k(0.2, pose(LUNGE, Waist=(-28,52,0), RootY=(-0.72,0,0)), "out"),
    k(0.62, pose(LUNGE, Waist=(-30,56,0), RootY=(-0.75,0,0), LeftShoulder=(-45,0,-38))),
    k(1.0, G)], markers={"impact": 0.2})

# --- especial: rajada alternada, agachamento e gancho ascendente
def hitR(y=0): return pose(G, Waist=(-14,34,0), Neck=(3,-30,0), RootY=(-0.4+y,0,0), RightShoulder=(94,8,-8), RightElbow=(4,0,0), LeftShoulder=(20,-20,-10), LeftElbow=(124,0,0))
def hitL(y=0): return pose(G, Waist=(-14,-40,0), Neck=(3,36,0), RootY=(-0.4+y,0,0), LeftShoulder=(94,-6,8), LeftElbow=(4,0,0), RightShoulder=(14,18,12), RightElbow=(124,0,0))
frames = [k(0, G), k(0.35, pose(CH, RootY=(-0.7,0,0)), "out"), k(0.62, pose(CH, RootY=(-0.74,0,0)))]
marks = {"gather": 0.05}
for i in range(8):
    t = round(0.74 + i*0.15, 2)
    frames.append(k(t, hitL(-0.04*(i%3)) if i % 2 else hitR(-0.04*(i%3)), "out"))
    marks[f"h{i+1}"] = t
CROUCH = pose(G, Waist=(-30,-30,0), Neck=(20,26,0), RootY=(-0.85,0,0), RightShoulder=(-20,0,24), RightElbow=(95,0,0), LeftShoulder=(60,-30,-4), LeftElbow=(95,0,0),
              LeftHip=(62,0,-12), LeftKnee=(-100,0,0), RightHip=(20,0,14), RightKnee=(-92,0,0))
UPPER = pose(G, Waist=(14,34,0), Neck=(14,-28,0), RootY=(0.65,0,0), RightShoulder=(168,0,6), RightElbow=(22,0,0), LeftShoulder=(-24,0,-30), LeftElbow=(80,0,0),
             LeftHip=(60,0,-8), LeftKnee=(-92,0,0), RightHip=(-10,0,8), RightKnee=(-16,0,0))
frames += [k(2.25, CROUCH), k(2.45, pose(CROUCH, RootY=(-0.92,0,0))), k(2.62, UPPER, "out"), k(3.05, pose(UPPER, RootY=(0.5,0,0))), k(3.5, G)]
marks.update(rise=2.45, impact=2.62)
anim("Special", frames, markers=marks)

# --- defesa, esquiva, dano
BL = pose(G, Waist=(-14,0,0), Neck=(-14,0,0), RootY=(-0.4,0,0), RightShoulder=(72,34,2), RightElbow=(108,0,0), LeftShoulder=(72,-34,-2), LeftElbow=(108,0,0), LeftKnee=(-46,0,0), RightKnee=(-38,0,0))
anim("Block", [k(0, G), k(0.1, BL, "out"), k(0.2, BL)])
DA = pose(G, Waist=(-32,0,0), Neck=(24,0,0), RootY=(-0.55,0,0), RightShoulder=(-55,0,22), RightElbow=(40,0,0), LeftShoulder=(-55,0,-22), LeftElbow=(40,0,0), LeftHip=(58,0,-6), LeftKnee=(-70,0,0), RightHip=(-30,0,8), RightKnee=(-35,0,0))
anim("Dash", [k(0, G), k(0.08, DA, "out"), k(0.24, DA), k(0.4, G)])
anim("Hit", [k(0, G), k(0.07, pose(G, Waist=(22,10,0), Neck=(26,-10,0), RightShoulder=(5,0,30), LeftShoulder=(12,0,-34), RightElbow=(60,0,0), LeftElbow=(60,0,0)), "out"), k(0.35, G)])
anim("Recovery", [k(0, G), k(0.3, G)])

D = dict(RightShoulder=(0,0,8), LeftShoulder=(0,0,-8))
anim("DummyIdle", [k(0, D), k(1.2, pose(D, Waist=(2,3,0), Neck=(-3,-3,0), RightShoulder=(3,0,11), LeftShoulder=(3,0,-11))), k(2.4, D)], loop=True)
anim("DummyReact", [k(0, D), k(0.07, pose(D, Waist=(24,10,0), Neck=(26,-10,0), RightShoulder=(-35,0,38), LeftShoulder=(-35,0,-38), RightElbow=(25,0,0), LeftElbow=(25,0,0)), "out"),
    k(0.3, pose(D, Waist=(-8,-4,0), Neck=(-10,4,0))), k(0.6, D)])
