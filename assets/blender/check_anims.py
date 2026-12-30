"""Verifica se a mão/antebraço da luva entram no tronco ou na cabeça (60 amostras/s)."""
import numpy as np
from anim_spec import A
from rig import fk, sample
bad={}
for n,a in A.items():
    for i in range(int(a["length"]*60)+1):
        t=min(i/60,a["length"]); c,s=fk(sample(a,t))
        for limb in ("RightHand","RightLowerArm","LeftHand"):
            for body in ("UpperTorso","Head","LowerTorso"):
                p=(np.linalg.inv(c[body])@c[limb])[:3,3]
                depth=min(np.array(s[body])/2+0.2-np.abs(p))
                if depth>0 and depth>bad.get((n,limb,body),(0,0))[0]: bad[(n,limb,body)]=(round(float(depth),2),round(t,2))
print("colisões:",bad if bad else "nenhuma")
