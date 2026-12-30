"""Gera a Luva Astral e componentes (.blend + FBX) e o GloveData.luau.
Uso: blender -b -P build_assets.py"""
import bpy, bmesh, math, os, sys, mathutils
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from glove_spec import P
ROOT=os.path.abspath(os.path.join(HERE,"..","..")); OUT=os.path.join(ROOT,"assets","models")
C=mathutils.Matrix(((1,0,0),(0,0,-1),(0,1,0)))  # Roblox -> Blender
COL=dict(Grafite=((0.035,0.04,0.055),1.0,0.32,0),Ciano=((0.0,0.75,1.0),0.0,0.2,6),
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
def mesh(name,shape,size,m,bevel=True):
    bm=bmesh.new(); s=(size[0],size[2],size[1])
    if shape=="box": bmesh.ops.create_cube(bm,size=1)
    elif shape=="sphere": bmesh.ops.create_icosphere(bm,subdivisions=3,radius=0.5)
    bmesh.ops.scale(bm,vec=s,verts=bm.verts)
    if shape=="box" and bevel:
        bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(s)*0.22,segments=2,affect='EDGES',profile=0.6)
    me=bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat(m))
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o)
    uv=me.uv_layers.new(name="UVMap")
    for poly in me.polygons:  # projeção cúbica
        ax=max(range(3),key=lambda i:abs(poly.normal[i])); a,b=[i for i in range(3) if i!=ax]
        for li in poly.loop_indices:
            co=me.vertices[me.loops[li].vertex_index].co; uv.data[li].uv=(co[a]+0.5,co[b]+0.5)
    return o
def ring(name,r,th,m):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=th,major_segments=48,minor_segments=8)
    o=bpy.context.object; o.name=name; o.data.materials.append(mat(m)); return o

def glove():
    objs=[]
    for d in P:
        o=mesh(d["name"],d["shape"],d["size"],d["mat"])
        o.data.transform(rmat(d["rot"]).to_4x4())
        p=mathutils.Vector(d["pos"])+mathutils.Vector(OFF[d["on"]]); o.location=C@p
        o["attach"]=d["on"]; objs.append(o)
    return objs
def export(objs,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT,name+".fbx"),use_selection=True,
        axis_forward='-Z',axis_up='Y',apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',object_types={'MESH'})
    tris=sum(len(p.vertices)-2 for o in objs for p in o.data.polygons)
    print("EXPORT",name,len(objs),"objetos",tris,"triângulos")

# --- luva
clear(); objs=glove(); bpy.context.view_layer.update()
lines=["-- GERADO por assets/blender/build_assets.py. Edite glove_spec.py e rode de novo.","return {"]
for d,o in zip(P,objs):
    ys=[v.co for v in o.data.vertices]
    ext=[max(v[i] for v in ys)-min(v[i] for v in ys) for i in range(3)]
    bbox=(ext[0],ext[2],ext[1])
    f=lambda t:", ".join(f"{v:.3f}" for v in t)
    lines.append(f'\t{{ name = "{d["name"]}", on = "{d["on"]}", shape = "{d["shape"]}", size = Vector3.new({f(d["size"])}), pos = Vector3.new({f(d["pos"])}), rot = Vector3.new({f(d["rot"])}), mat = "{d["mat"]}", bbox = Vector3.new({f(bbox)}) }},')
lines.append("}")
open(os.path.join(ROOT,"src","shared","Config","GloveData.luau"),"w").write("\n".join(lines)+"\n")
export(objs,"LuvaAstral")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"LuvaAstral.blend"))
# --- componentes
clear()
comps=[ring("AnelPequeno",0.6,0.035,"Ciano"),ring("AnelMedio",1.2,0.05,"Violeta"),ring("AnelGrande",2.4,0.08,"Ciano"),
       mesh("NucleoEnergia","sphere",(1,1,1),"Ciano"),mesh("ModuloFlutuante","box",(0.18,0.36,0.1),"Ouro"),
       mesh("ModuloNucleo","box",(0.08,0.14,0.08),"Violeta")]
for i,o in enumerate(comps): o.location=(i*3,0,0)
export(comps,"ComponentesAstrais")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"ComponentesAstrais.blend"))
