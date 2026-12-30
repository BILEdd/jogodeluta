"""Fonte única das animações. Ângulos em graus (CFrame.Angles X,Y,Z) sobre o Transform do R15.
X+ no ombro/cotovelo leva o braço à frente; Z+ abre o braço direito (Z- abre o esquerdo)."""
def k(t, ease="inOut", **j):
    return dict(t=t, ease=ease, pose=j)

GUARD = dict(RightShoulder=(18,0,14), RightElbow=(72,0,0), RightWrist=(0,-15,0),
             LeftShoulder=(4,0,-9), LeftElbow=(14,0,0), Waist=(0,6,0), Neck=(-4,-5,0))
def g(t, ease="inOut", **over):
    d = dict(GUARD); d.update(over); return dict(t=t, ease=ease, pose=d)

A = {}
def anim(name, frames, loop=False, markers=None):
    A[name] = dict(frames=frames, loop=loop, markers=markers or {}, length=frames[-1]["t"])

anim("Idle", [g(0), g(0.8, RightShoulder=(21,0,16), RightElbow=(77,0,0), Waist=(2,7,0)),
    g(1.6, RightShoulder=(19,0,15), RightWrist=(0,-35,0), Waist=(3,6,0), Neck=(-7,-5,0)),
    g(2.4, RightShoulder=(16,0,13), RightElbow=(68,0,0)), g(3.2)], loop=True)

anim("Equip", [
    k(0),
    k(0.45, Waist=(-10,-18,0), Neck=(-18,10,0), RightShoulder=(-25,0,22), RightElbow=(30,0,0), LeftShoulder=(-10,0,-18), Root=(0,0,0), RootY=(-0.25,0,0), RightKnee=(-20,0,0), LeftKnee=(-20,0,0), RightHip=(10,0,0), LeftHip=(10,0,0)),
    k(1.1, "out", Waist=(2,14,0), Neck=(-14,-18,0), RightShoulder=(72,0,8), RightElbow=(68,0,0), RightWrist=(0,-80,0), LeftShoulder=(35,0,-10), LeftElbow=(70,0,0)),
    k(1.8, Waist=(3,18,0), Neck=(-10,-20,0), RightShoulder=(78,0,10), RightElbow=(60,0,0), RightWrist=(0,70,0), LeftShoulder=(30,0,-12), LeftElbow=(65,0,0)),
    k(2.3, "back", Waist=(8,-10,0), Neck=(10,8,0), RightShoulder=(-10,0,70), RightElbow=(20,0,0), LeftShoulder=(-10,0,-55), LeftElbow=(20,0,0)),
    g(3.0)], markers={"ignite": 1.1, "burst": 2.3})

anim("Charge", [g(0),
    k(0.3, Waist=(-6,-26,0), Neck=(-4,24,0), RootY=(-0.2,0,0), RightShoulder=(-28,0,26), RightElbow=(88,0,0), LeftShoulder=(55,0,4), LeftElbow=(40,0,0), RightHip=(-8,0,6), LeftHip=(20,0,-6), RightKnee=(-20,0,0), LeftKnee=(-34,0,0)),
    k(0.9, Waist=(-9,-34,0), Neck=(-2,30,0), RootY=(-0.38,0,0), RightShoulder=(-38,0,30), RightElbow=(102,0,0), RightWrist=(0,-30,0), LeftShoulder=(68,0,8), LeftElbow=(30,0,0), RightHip=(-12,0,8), LeftHip=(30,0,-8), RightKnee=(-32,0,0), LeftKnee=(-52,0,0))],
    markers={"gather": 0.05})

anim("Release", [
    k(0, Waist=(-9,-34,0), Neck=(-2,30,0), RootY=(-0.38,0,0), RightShoulder=(-38,0,30), RightElbow=(102,0,0), LeftShoulder=(68,0,8), LeftElbow=(30,0,0), RightHip=(-12,0,8), LeftHip=(30,0,-8), RightKnee=(-32,0,0), LeftKnee=(-52,0,0)),
    k(0.12, "in", Waist=(-4,-40,0), Neck=(0,36,0), RootY=(-0.42,0,0), RightShoulder=(-45,0,34), RightElbow=(110,0,0), LeftShoulder=(72,0,8), LeftElbow=(28,0,0), RightHip=(-12,0,8), LeftHip=(30,0,-8), RightKnee=(-34,0,0), LeftKnee=(-55,0,0)),
    k(0.3, "out", Waist=(-8,32,0), Neck=(4,-28,0), RootY=(-0.3,0,0), RightShoulder=(98,0,6), RightElbow=(4,0,0), RightWrist=(35,0,0), LeftShoulder=(-35,0,-30), LeftElbow=(35,0,0), RightHip=(20,0,4), LeftHip=(-10,0,-4), RightKnee=(-40,0,0), LeftKnee=(-20,0,0)),
    k(0.75, Waist=(-5,26,0), Neck=(2,-22,0), RootY=(-0.25,0,0), RightShoulder=(88,0,8), RightElbow=(10,0,0), LeftShoulder=(-28,0,-26), LeftElbow=(30,0,0), RightHip=(16,0,4), LeftHip=(-8,0,-4), RightKnee=(-32,0,0), LeftKnee=(-16,0,0))],
    markers={"impact": 0.3})

anim("Pulse1", [g(0),
    k(0.14, Waist=(-3,-28,0), Neck=(0,22,0), RightShoulder=(-15,0,20), RightElbow=(105,0,0), LeftShoulder=(40,0,-8), LeftElbow=(50,0,0)),
    k(0.26, "out", Waist=(-7,28,0), Neck=(2,-24,0), RightShoulder=(95,0,4), RightElbow=(2,0,0), RightWrist=(30,0,0), LeftShoulder=(-20,0,-18), LeftElbow=(60,0,0)),
    k(0.55, Waist=(-4,20,0), Neck=(0,-18,0), RightShoulder=(82,0,8), RightElbow=(18,0,0), LeftShoulder=(-10,0,-14), LeftElbow=(45,0,0))],
    markers={"impact": 0.26})

anim("Pulse2", [g(0),
    k(0.16, Waist=(0,36,0), Neck=(0,-30,0), RightShoulder=(78,0,-18), RightElbow=(95,0,0), LeftShoulder=(-15,0,-25), LeftElbow=(20,0,0)),
    k(0.3, "out", Waist=(0,-30,0), Neck=(0,26,0), RightShoulder=(50,0,85), RightElbow=(8,0,0), RightWrist=(0,-60,0), LeftShoulder=(35,0,-10), LeftElbow=(70,0,0)),
    k(0.6, Waist=(2,-22,0), Neck=(0,20,0), RightShoulder=(35,0,75), RightElbow=(22,0,0), LeftShoulder=(25,0,-10), LeftElbow=(55,0,0))],
    markers={"impact": 0.27})

anim("Pulse3", [g(0),
    k(0.2, Waist=(-20,-14,0), Neck=(-6,12,0), RootY=(-0.45,0,0), RightShoulder=(-35,0,24), RightElbow=(35,0,0), LeftShoulder=(45,0,-12), LeftElbow=(55,0,0), RightHip=(30,0,0), LeftHip=(30,0,0), RightKnee=(-60,0,0), LeftKnee=(-60,0,0)),
    k(0.4, "back", Waist=(14,14,0), Neck=(18,-10,0), RootY=(0.15,0,0), RightShoulder=(165,0,14), RightElbow=(10,0,0), LeftShoulder=(-30,0,-32), LeftElbow=(25,0,0)),
    k(0.78, Waist=(8,10,0), Neck=(12,-8,0), RightShoulder=(145,0,18), RightElbow=(22,0,0), LeftShoulder=(-20,0,-25), LeftElbow=(20,0,0))],
    markers={"impact": 0.36})

anim("Recovery", [k(0, Waist=(2,12,0), RightShoulder=(62,0,22), RightElbow=(30,0,0), LeftShoulder=(-10,0,-16), LeftElbow=(30,0,0)),
    g(0.35, RightShoulder=(12,0,18), RightElbow=(50,0,0), Waist=(-3,2,0)), g(0.7)])

anim("Special", [g(0),
    k(0.6, Waist=(-22,0,0), Neck=(-22,0,0), RootY=(-0.55,0,0), RightShoulder=(48,0,8), RightElbow=(75,0,0), LeftShoulder=(48,0,-8), LeftElbow=(75,0,0), RightHip=(40,0,8), LeftHip=(40,0,-8), RightKnee=(-75,0,0), LeftKnee=(-75,0,0)),
    k(1.5, Waist=(10,-12,0), Neck=(20,8,0), RootY=(0.25,0,0), RightShoulder=(165,0,20), RightElbow=(18,0,0), RightWrist=(0,-70,0), LeftShoulder=(20,0,-70), LeftElbow=(35,0,0), RightHip=(-6,0,8), LeftHip=(14,0,-8), LeftKnee=(-30,0,0)),
    k(2.3, Waist=(14,-24,0), Neck=(14,20,0), RootY=(0.5,0,0), RightShoulder=(150,0,35), RightElbow=(40,0,0), RightWrist=(0,70,0), LeftShoulder=(70,0,-40), LeftElbow=(55,0,0), RightHip=(-10,0,10), LeftHip=(26,0,-8), RightKnee=(-18,0,0), LeftKnee=(-55,0,0)),
    k(2.6, "in", Waist=(18,-34,0), Neck=(8,30,0), RootY=(0.55,0,0), RightShoulder=(140,0,48), RightElbow=(70,0,0), LeftShoulder=(80,0,-30), LeftElbow=(45,0,0), LeftHip=(30,0,-8), LeftKnee=(-60,0,0)),
    k(2.82, "out", Waist=(-26,30,0), Neck=(18,-24,0), RootY=(-0.6,0,0), RightShoulder=(78,0,6), RightElbow=(4,0,0), RightWrist=(25,0,0), LeftShoulder=(-45,0,-42), LeftElbow=(25,0,0), RightHip=(52,0,8), LeftHip=(-18,0,-10), RightKnee=(-80,0,0), LeftKnee=(-35,0,0)),
    k(3.6, Waist=(-20,24,0), Neck=(14,-20,0), RootY=(-0.5,0,0), RightShoulder=(74,0,10), RightElbow=(12,0,0), LeftShoulder=(-35,0,-35), LeftElbow=(22,0,0), RightHip=(46,0,8), LeftHip=(-15,0,-10), RightKnee=(-70,0,0), LeftKnee=(-30,0,0)),
    g(4.4)], markers={"gather": 0.6, "rise": 1.5, "impact": 2.82})

anim("DummyIdle", [k(0, RightShoulder=(0,0,8), LeftShoulder=(0,0,-8)),
    k(1.2, Waist=(2,3,0), Neck=(-3,-3,0), RightShoulder=(3,0,11), LeftShoulder=(3,0,-11)),
    k(2.4, RightShoulder=(0,0,8), LeftShoulder=(0,0,-8))], loop=True)
anim("DummyReact", [k(0, RightShoulder=(0,0,8), LeftShoulder=(0,0,-8)),
    k(0.1, "out", Waist=(20,8,0), Neck=(22,-8,0), RightShoulder=(-35,0,38), LeftShoulder=(-35,0,-38), RightElbow=(25,0,0), LeftElbow=(25,0,0)),
    k(0.35, Waist=(-8,-4,0), Neck=(-10,4,0), RightShoulder=(18,0,16), LeftShoulder=(18,0,-16)),
    k(0.7, RightShoulder=(0,0,8), LeftShoulder=(0,0,-8))])
