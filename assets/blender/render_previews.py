"""Renderiza a luva e folhas de poses. Uso: blender -b -P render_previews.py -- <pasta>"""
import bpy, math, os, sys, mathutils
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
exec(open(os.path.join(HERE,"build_assets.py")).read().split("def export")[0].replace("__file__",repr(os.path.join(HERE,"build_assets.py"))))
from anim_spec import A
from rig import fk, sample
OUT=sys.argv[sys.argv.index("--")+1]
C4=C.to_4x4()
def scene(res):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=False
    s.render.resolution_x,s.render.resolution_y=res
    w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True
    bg=w.node_tree.nodes["Background"]; bg.inputs[0].default_value=(0.09,0.1,0.14,1)
    for loc,e in (((6,6,8),900),((-7,3,4),500),((3,-8,3),300)):
        l=bpy.data.lights.new("l",'AREA'); l.energy=e; l.size=4
        o=bpy.data.objects.new("l",l); s.collection.objects.link(o); o.location=loc
        o.rotation_euler=(-mathutils.Vector(loc)).to_track_quat('-Z','Y').to_euler()
def cam(loc,target,lens=60):
    c=bpy.data.cameras.new("c"); c.lens=lens; o=bpy.data.objects.new("c",c)
    bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera=o
    o.location=loc; o.rotation_euler=(mathutils.Vector(target)-mathutils.Vector(loc)).to_track_quat('-Z','Y').to_euler()
def shot(p): bpy.context.scene.render.filepath=p; bpy.ops.render.render(write_still=True)

clear(); glove(); scene((800,800)); cam((4.2,3.2,2.0),(0.2,0,0.4),80); shot(os.path.join(OUT,"luva.png"))

def posed(pose,xoff):
    c,s=fk(pose)
    for part,M in c.items():
        if part=="HRP": continue
        o=mesh(part,"box",s[part],"Grafite" if "Leg" in part else "Grafite",True)
        m=bpy.data.materials.get("corpo")
        if not m:
            m=bpy.data.materials.new("corpo"); m.use_nodes=True
            m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(0.45,0.47,0.52,1)
        o.data.materials[0]=m
        M2=C4@mathutils.Matrix(M.tolist())@C4.transposed()
        o.matrix_world=mathutils.Matrix.Translation((xoff,0,0))@M2
    for d in P:
        M=c["RightHand" if d["on"]=="H" else "RightLowerArm"]
        o=mesh(d["name"],d["shape"],d["size"],d["mat"])
        L=mathutils.Matrix.Translation(C@mathutils.Vector(d["pos"]))@rmat(d["rot"]).to_4x4()
        o.matrix_world=mathutils.Matrix.Translation((xoff,0,0))@C4@mathutils.Matrix(M.tolist())@C4.transposed()@L
SHEETS=dict(poses1=[("Idle",0),("Equip",1.1),("Equip",2.3),("Charge",0.9),("Release",0.3)],
            poses2=[("Pulse1",0.26),("Pulse2",0.3),("Pulse3",0.4),("Special",1.5),("Special",2.82)])
for name,items in SHEETS.items():
    clear(); scene((1600,520))
    for i,(an,t) in enumerate(items): posed(sample(A[an],t),(2-i)*5.2)
    cam((9,42,7),(0,0,-0.4),52); shot(os.path.join(OUT,name+".png"))
