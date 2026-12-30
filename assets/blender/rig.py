"""Rig R15 em blocos para conferir poses (mesma convenção de rotação do Roblox)."""
import math, numpy as np
def rot(x,y,z):
    x,y,z = (math.radians(v) for v in (x,y,z))
    Rx=np.array([[1,0,0],[0,math.cos(x),-math.sin(x)],[0,math.sin(x),math.cos(x)]])
    Ry=np.array([[math.cos(y),0,math.sin(y)],[0,1,0],[-math.sin(y),0,math.cos(y)]])
    Rz=np.array([[math.cos(z),-math.sin(z),0],[math.sin(z),math.cos(z),0],[0,0,1]])
    return Rx@Ry@Rz
def T(R=None,p=(0,0,0)):
    M=np.eye(4); M[:3,:3]=np.eye(3) if R is None else R; M[:3,3]=p; return M
# junta: (pai, parte, pivô no pai, centro da parte a partir do pivô, tamanho)
J = [("Root","HRP","LowerTorso",(0,-1,0),(0,0.2,0),(2,0.4,1)),
 ("Waist","LowerTorso","UpperTorso",(0,0.2,0),(0,0.8,0),(2,1.6,1)),
 ("Neck","UpperTorso","Head",(0,0.8,0),(0,0.6,0),(1.2,1.2,1.2))]
for s,sg in (("Right",1),("Left",-1)):
    J += [(s+"Shoulder","UpperTorso",s+"UpperArm",(sg*1.0,0.45,0),(sg*0.5,-0.3,0),(1,1.17,1)),
          (s+"Elbow",s+"UpperArm",s+"LowerArm",(0,-0.43,0),(0,-0.4,0),(1,1.05,1)),
          (s+"Wrist",s+"LowerArm",s+"Hand",(0,-0.45,0),(0,-0.15,0),(1,0.35,1)),
          (s+"Hip","LowerTorso",s+"UpperLeg",(sg*0.5,-0.2,0),(0,-0.45,0),(1,1.2,1)),
          (s+"Knee",s+"UpperLeg",s+"LowerLeg",(0,-0.8,0),(0,-0.45,0),(1,1.2,1))]
def fk(pose):
    # pivot[parte] = frame do pivô; center[parte] = frame do centro da parte
    center={"HRP":T()}; size={}
    todo=list(J)
    while todo:
        for e in list(todo):
            name,par,part,piv,off,sz=e
            if par not in center: continue
            R=rot(*pose.get(name,(0,0,0)))
            y=pose.get("RootY",(0,0,0))[0] if name=="Root" else 0
            center[part]=center[par]@T(p=piv)@T(p=(0,y,0))@T(R)@T(p=off); size[part]=sz
            todo.remove(e)
    return center,size
def ease(a,e):
    if e=="in": return a*a*a
    if e=="out": return 1-(1-a)**3
    if e=="back":
        c=1.70158; return 1+(c+1)*(a-1)**3+c*(a-1)**2
    return a*a*(3-2*a)
def sample(anim,t):
    f=anim["frames"]
    for a,b in zip(f,f[1:]):
        if a["t"]<=t<=b["t"]:
            al=ease((t-a["t"])/(b["t"]-a["t"]),b["ease"])
            names=set(a["pose"])|set(b["pose"])
            return {n:tuple(x+(y-x)*al for x,y in zip(a["pose"].get(n,(0,0,0)),b["pose"].get(n,(0,0,0)))) for n in names}
    return f[-1]["pose"]
