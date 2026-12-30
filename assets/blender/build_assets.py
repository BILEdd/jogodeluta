"""Gera a Luva Astral e componentes (.blend + FBX) e o GloveData.luau.
Uso: blender -b -P build_assets.py"""
import bpy, bmesh, math, os, sys, mathutils
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from glove_spec import ALL
ROOT=os.path.abspath(os.path.join(HERE,"..","..")); OUT=os.path.join(ROOT,"assets","models")
C=mathutils.Matrix(((1,0,0),(0,0,-1),(0,1,0)))  # Roblox -> Blender
COL=dict(Grafite=((0.045,0.052,0.072),0.85,0.3,0),Couro=((0.012,0.011,0.017),0.0,0.6,0),Faixa=((0.62,0.57,0.47),0.0,0.85,0),Ciano=((0.0,0.75,1.0),0.0,0.2,6),
         Violeta=((0.25,0.06,0.9),0.0,0.25,4),Ouro=((0.75,0.52,0.18),1.0,0.28,0))
OFF=dict(H=(0,0,0),F=(0,0.6,0))  # punho -> antebraço no arquivo-fonte

def clear(): bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n):
    if n in bpy.data.materials: return bpy.data.materials[n]
    c,met,rough,em=COL[n]; m=bpy.data.materials.new(n); m.use_nodes=True
    b=m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value=(*c,1); b.inputs["Metallic"].default_value=met
    b.inputs["Roughness"].default_value=rough
    if em: b.inputs["Emission Color"].default_value=(*c,1); b.inputs["Emission Strength"].default_value=em
    return m
def rmat(r):
    x,y,z=(math.radians(v) for v in r)
    R=mathutils.Matrix.Rotation(x,3,'X')@mathutils.Matrix.Rotation(y,3,'Y')@mathutils.Matrix.Rotation(z,3,'Z')
    return C@R@C.transposed()
def mesh(name,shape,size,m,taper=1.0,mirror=False):
    bm=bmesh.new(); s=(size[0],size[2],size[1])  # Blender: Z para cima
    if shape=="box":
        bmesh.ops.create_cube(bm,size=1)
        for v in bm.verts:
            if v.co.z>0: v.co.x*=taper; v.co.y*=taper
    elif shape=="sphere": bmesh.ops.create_icosphere(bm,subdivisions=3,radius=0.5)
    else: bmesh.ops.create_cone(bm,cap_ends=True,segments=16,radius1=0.5,radius2=0.5,depth=1,
            matrix=mathutils.Matrix.Rotation(math.pi/2,4,'Y'))
    bmesh.ops.scale(bm,vec=s,verts=bm.verts)
    if shape!="sphere":
        edges=[e for e in bm.edges if e.calc_face_angle(0)>0.5]
        bmesh.ops.bevel(bm,geom=edges,offset=min(s)*(0.3 if m=="Couro" else 0.16),segments=2,affect='EDGES',profile=0.6)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat(m))
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o)
    return o
def ring(name,r,th,m):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=th,major_segments=48,minor_segments=8)
    o=bpy.context.object; o.name=name; o.data.materials.append(mat(m)); return o
def local(d):
    return mathutils.Matrix.Translation(C@mathutils.Vector(d["pos"]))@rmat(d["rot"]).to_4x4()
def piece(d):
    o=mesh(d["name"],d["shape"],d["size"],d["mat"],d["taper"]); o.data.transform(local(d)); return o

def export(objs,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT,name+".fbx"),use_selection=True,
        axis_forward='-Z',axis_up='Y',apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',object_types={'MESH'})
    tris=sum(len(p.vertices)-2 for o in objs for p in o.data.polygons)
    print("EXPORT",name,len(objs),"objetos",tris,"triângulos")

# --- luvas: um mesh por (lado, parte do corpo, material); o núcleo fica separado
clear(); groups={}
for d in ALL:
    key=("Nucleo" if d["side"]=="D" else "Nucleo_E") if d["name"].startswith("Nucleo") else f'M_{d["side"]}_{d["on"]}_{d["mat"]}'
    groups.setdefault(key,(d,[]))[1].append(piece(d))
merged=[]; info=[]
for key,(d,objs) in groups.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    if len(objs)>1: bpy.ops.object.join()
    o=objs[0]; o.name=key; o.data.name=key
    vs=[v.co for v in o.data.vertices]
    lo=[min(v[i] for v in vs) for i in range(3)]; hi=[max(v[i] for v in vs) for i in range(3)]
    c=mathutils.Vector([(a+b)/2 for a,b in zip(lo,hi)]); o.data.transform(mathutils.Matrix.Translation(-c))
    o.location=c+mathutils.Vector((0 if d["side"]=="D" else -2.4,0,0.6 if d["on"]=="F" else 0))
    ext=[b-a for a,b in zip(lo,hi)]
    info.append((key,d,(c.x,c.z,-c.y),(ext[0],ext[2],ext[1]))); merged.append(o)
f=lambda t:", ".join(f"{v:.3f}" for v in t)
lines=["-- GERADO por assets/blender/build_assets.py. Edite glove_spec.py e rode de novo.","return {","\tParts = {"]
for d in ALL:
    lines.append(f'\t\t{{ name = "{d["name"]}", side = "{d["side"]}", on = "{d["on"]}", shape = "{d["shape"]}", size = Vector3.new({f(d["size"])}), pos = Vector3.new({f(d["pos"])}), rot = Vector3.new({f(d["rot"])}), mat = "{d["mat"]}" }},')
lines+=["\t},","\tMeshes = {"]
for key,d,pos,size in info:
    lines.append(f'\t\t{{ name = "{key}", side = "{d["side"]}", on = "{d["on"]}", mat = "{d["mat"]}", pos = Vector3.new({f(pos)}), size = Vector3.new({f(size)}) }},')
lines+=["\t},","}"]
open(os.path.join(ROOT,"src","shared","Config","GloveData.luau"),"w").write("\n".join(lines)+"\n")
export(merged,"LuvaAstral")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"LuvaAstral.blend"))
# --- componentes
clear()
comps=[ring("AnelPequeno",0.6,0.035,"Ciano"),ring("AnelMedio",1.2,0.05,"Violeta"),ring("AnelGrande",2.4,0.08,"Ciano"),
       mesh("NucleoEnergia","sphere",(1,1,1),"Ciano"),mesh("ModuloFlutuante","box",(0.18,0.36,0.1),"Ouro"),
       mesh("ModuloNucleo","box",(0.08,0.14,0.08),"Violeta")]
for i,o in enumerate(comps): o.location=(i*3,0,0)
export(comps,"ComponentesAstrais")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"ComponentesAstrais.blend"))
