"""Gera AnimationData.luau e KeyframeSequences (.rbxmx) para publicar no Roblox.
Uso: python3 export_animations.py"""
import os
import numpy as np
from anim_spec import A
from rig import rot, sample
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.join(HERE,"..","..")

def n(v): return f"{v:g}"
L=["-- GERADO por assets/blender/export_animations.py. Edite anim_spec.py e rode de novo.",
   "-- Ângulos em graus. RootY = deslocamento vertical do quadril em studs.",
   'export type Key = { t: number, ease: string, pose: { [string]: Vector3 } }',
   'export type Anim = { length: number, loop: boolean, markers: { [string]: number }, keys: { Key } }',
   "","local Data: { [string]: Anim } = {"]
for name,a in A.items():
    mk=", ".join(f"{k} = {n(v)}" for k,v in a["markers"].items())
    L.append(f'\t{name} = {{\n\t\tlength = {n(a["length"])},\n\t\tloop = {str(a["loop"]).lower()},\n\t\tmarkers = {{ {mk} }},\n\t\tkeys = {{')
    for f in a["frames"]:
        p=", ".join(f"{j} = Vector3.new({', '.join(n(x) for x in v)})" for j,v in f["pose"].items())
        L.append(f'\t\t\t{{ t = {n(f["t"])}, ease = "{f["ease"]}", pose = {{ {p} }} }},')
    L.append("\t\t},\n\t},")
L+=["}","","return Data",""]
open(os.path.join(ROOT,"src","shared","Config","AnimationData.luau"),"w").write("\n".join(L))

TREE=("HumanoidRootPart",None,[("LowerTorso","Root",[
  ("UpperTorso","Waist",[("Head","Neck",[])]+[(s+"UpperArm",s+"Shoulder",[(s+"LowerArm",s+"Elbow",[(s+"Hand",s+"Wrist",[])])]) for s in ("Right","Left")])]
  +[(s+"UpperLeg",s+"Hip",[(s+"LowerLeg",s+"Knee",[])]) for s in ("Right","Left")])])
def pose_xml(node,pose):
    part,joint,kids=node
    R=rot(*pose.get(joint,(0,0,0))) if joint else np.eye(3)
    y=pose.get("RootY",(0,0,0))[0] if joint=="Root" else 0
    cf=f"<X>0</X><Y>{y:.4f}</Y><Z>0</Z>"+"".join(f"<R{i}{j}>{R[i,j]:.5f}</R{i}{j}>" for i in range(3) for j in range(3))
    return (f'<Item class="Pose"><Properties><string name="Name">{part}</string><CoordinateFrame name="CFrame">{cf}</CoordinateFrame>'
            f'<float name="Weight">{1 if joint else 0}</float></Properties>'+"".join(pose_xml(k,pose) for k in kids)+"</Item>")
for name,a in A.items():
    ts=sorted({round(i/20,3) for i in range(int(a["length"]*20)+1)}|{a["length"]})
    x=['<roblox version="4"><Item class="KeyframeSequence"><Properties>',
       f'<string name="Name">PulsoAstral_{name}</string><bool name="Loop">{str(a["loop"]).lower()}</bool></Properties>']
    for t in ts:
        x.append(f'<Item class="Keyframe"><Properties><string name="Name">Keyframe</string><float name="Time">{t}</float></Properties>{pose_xml(TREE,sample(a,t))}</Item>')
    x.append("</Item></roblox>")
    open(os.path.join(ROOT,"assets","animations",name+".rbxmx"),"w").write("".join(x))
    print(name,a["length"],"s",len(a["frames"]),"keyframes-chave")
