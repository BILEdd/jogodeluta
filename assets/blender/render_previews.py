"""Renderiza o par de luvas e folhas de poses. Uso: blender -b -P render_previews.py -- <pasta> [--so-luvas]"""
import bpy, math, os, sys, mathutils
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
src=open(os.path.join(HERE,"build_assets.py")).read().split("def export")[0]
exec(src.replace("__file__",repr(os.path.join(HERE,"build_assets.py"))))
from anim_spec import A
from rig import fk, sample
OUT=sys.argv[sys.argv.index("--")+1]; os.makedirs(OUT,exist_ok=True)
C4=C.to_4x4()
def scene(res):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=20; s.cycles.use_denoising=False
    s.render.resolution_x,s.render.resolution_y=res
    w=bpy.data.worlds.new("w"); s.world=w; w.use_nodes=True
    w.node_tree.nodes["Background"].inputs[0].default_value=(0.16,0.17,0.22,1)
    for loc,e in (((6,6,8),1100),((-7,3,4),700),((3,-8,3),400)):
        l=bpy.data.lights.new("l",'AREA'); l.energy=e; l.size=4
        o=bpy.data.objects.new("l",l); s.collection.objects.link(o); o.location=loc
        o.rotation_euler=(-mathutils.Vector(loc)).to_track_quat('-Z','Y').to_euler()
def cam(loc,target,lens=60):
    c=bpy.data.cameras.new("c"); c.lens=lens; o=bpy.data.objects.new("c",c)
    bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera=o
    o.location=loc; o.rotation_euler=(mathutils.Vector(target)-mathutils.Vector(loc)).to_track_quat('-Z','Y').to_euler()
def shot(p): bpy.context.scene.render.filepath=p; bpy.ops.render.render(write_still=True)

def gloves_shot(YAW=48,PITCH=78,name="luvas.png"):
    clear(); scene((1200,800))
    for d in ALL:
        sg=1 if d["side"]=="D" else -1
        M=(mathutils.Matrix.Translation((sg*1.0,0,0))@mathutils.Matrix.Rotation(math.radians(sg*YAW),4,'Z')
           @mathutils.Matrix.Rotation(math.radians(PITCH),4,'X')@mathutils.Matrix.Translation((0,0,-(0.3 if d["on"]=="F" else -0.3))))
        o=piece(d); o.matrix_world=M@mathutils.Matrix.Translation((0,0,0.6 if d["on"]=="F" else 0))
    cam((0,8.0,2.6),(0,-0.1,0),70); shot(os.path.join(OUT,name))

def posed(pose,xoff):
    c,s=fk(pose)
    skin=bpy.data.materials.new("corpo"); skin.use_nodes=True
    skin.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(0.4,0.43,0.5,1)
    shift=mathutils.Matrix.Translation((xoff,0,0))
    for part,M in c.items():
        if part=="HRP": continue
        o=mesh(part,"box",s[part],"Grafite"); o.data.materials[0]=skin
        o.matrix_world=shift@C4@mathutils.Matrix(M.tolist())@C4.transposed()
    for d in ALL:
        M=c[("Right" if d["side"]=="D" else "Left")+("Hand" if d["on"]=="H" else "LowerArm")]
        o=piece(d); o.matrix_world=shift@C4@mathutils.Matrix(M.tolist())@C4.transposed()

gloves_shot(); gloves_shot(82,28,"luvas_perfil.png")
if "--so-luvas" not in sys.argv:
    SHEETS=dict(poses1=[("Idle",0),("Equip",0.9),("Pulse1",0.14),("Pulse2",0.17),("Pulse3",0.2),("Pulse4",0.38)],
                poses2=[("Charge",0.9),("Release",0.2),("BlackFlash",0.2),("Block",0.2),("Special",2.0),("Special",2.7)])
    for name,items in SHEETS.items():
        clear(); scene((1800,460))
        for i,(an,t) in enumerate(items): posed(sample(A[an],t),(i-2.5)*-4.6)
        cam((12,42,7),(0,0,-0.6),56); shot(os.path.join(OUT,name+".png"))
