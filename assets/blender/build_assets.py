"""Gera luva e modelos VFX no Blender 4.x.
Execute na raiz do repo: blender -b -P assets/blender/build_assets.py"""
import bpy, bmesh, math, os, sys
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from glove_spec import P
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "assets", "models")
os.makedirs(OUT, exist_ok=True)
C = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Roblox XYZ para Blender XZY
PALETTE = {
    "Grafite": ((0.025, 0.035, 0.055), 0.82, 0.27, 0.0),
    "Ciano": ((0.025, 0.62, 0.78), 0.35, 0.22, 5.0),
    "Violeta": ((0.22, 0.07, 0.64), 0.38, 0.24, 3.2),
    "Ouro": ((0.72, 0.43, 0.13), 0.88, 0.24, 0.18),
    "Branco": ((0.72, 0.83, 0.9), 0.55, 0.2, 0.0),
}

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def material(name):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    color, metal, rough, emission = PALETTE[name]
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    shader = m.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Roughness"].default_value = rough
    if emission:
        shader.inputs["Emission Color"].default_value = (*color, 1)
        shader.inputs["Emission Strength"].default_value = emission
    return m

def rotation(values):
    x, y, z = (math.radians(v) for v in values)
    return C @ Matrix.Rotation(x, 3, "X") @ Matrix.Rotation(y, 3, "Y") @ Matrix.Rotation(z, 3, "Z") @ C.transposed()

def make_mesh(name, shape, size, mat_name):
    sx, sy, sz = size
    dims = (sx, sz, sy)
    if shape in ("box", "plate"):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=Vector(dims), verts=bm.verts)
        offset = min(dims) * (0.27 if shape == "plate" else 0.19)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=offset, segments=5, affect="EDGES", profile=0.72)
        mesh = bpy.data.meshes.new(name)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
    elif shape == "sphere":
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=0.5)
        obj = bpy.context.object
        obj.name = name
        obj.dimensions = dims
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    elif shape == "capsule":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=0.5)
        obj = bpy.context.object
        obj.name = name
        obj.dimensions = dims
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    elif shape == "cylinder":
        bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.5, depth=1)
        obj = bpy.context.object
        obj.name = name
        obj.dimensions = dims
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        bevel = obj.modifiers.new("Precision bevel", "BEVEL")
        bevel.width = min(dims) * 0.08
        bevel.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=bevel.name)
    elif shape == "torus":
        bpy.ops.mesh.primitive_torus_add(major_segments=48, minor_segments=12, major_radius=0.38, minor_radius=0.12)
        obj = bpy.context.object
        obj.name = name
        obj.dimensions = dims
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    else:
        raise ValueError("Forma desconhecida: " + shape)
    obj.data.materials.append(material(mat_name))
    for face in obj.data.polygons:
        face.use_smooth = shape in ("sphere", "capsule", "cylinder", "torus")
    if shape in ("box", "plate"):
        normal = obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=normal.name)
    return obj

def export_fbx(objects, filename):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.fbx(
        filepath=os.path.join(OUT, filename + ".fbx"), use_selection=True,
        apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z", axis_up="Y", object_types={"MESH"}, add_leaf_bones=False,
    )
    print("[PulsoAstral] FBX", filename, "objetos", len(objects))

def build_glove():
    clear()
    objects = []
    lines = ["-- Gerado por assets/blender/build_assets.py.", "return {"]
    for d in P:
        obj = make_mesh(d["name"], d["shape"], d["size"], d["mat"])
        obj.data.transform(rotation(d["rot"]).to_4x4())
        p = Vector(d["pos"])
        if d["on"] == "F":
            p += Vector((0, 0.6, 0))
        obj.location = C @ p
        objects.append(obj)
        verts = [v.co for v in obj.data.vertices]
        ext = tuple(max(v[i] for v in verts) - min(v[i] for v in verts) for i in range(3))
        bbox = (ext[0], ext[2], ext[1])
        fmt = lambda values: ", ".join("{:.3f}".format(v) for v in values)
        lines.append(
            '\t{ name = "' + d["name"] + '", on = "' + d["on"] + '", shape = "' + d["shape"] +
            '", size = Vector3.new(' + fmt(d["size"]) + '), pos = Vector3.new(' + fmt(d["pos"]) +
            '), rot = Vector3.new(' + fmt(d["rot"]) + '), mat = "' + d["mat"] +
            '", bbox = Vector3.new(' + fmt(bbox) + ') },'
        )
    lines.append("}")
    cfg = os.path.join(ROOT, "src", "shared", "Config", "GloveData.luau")
    with open(cfg, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    export_fbx(objects, "LuvaAstral")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "LuvaAstral.blend"))

def make_ring(name, radius, thickness, mat_name, loc=(0, 0, 0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=64, minor_segments=12, major_radius=radius, minor_radius=thickness)
    obj = bpy.context.object
    obj.name = name
    obj.location = C @ Vector(loc)
    obj.rotation_euler = tuple(math.radians(v) for v in rot)
    obj.data.materials.append(material(mat_name))
    for face in obj.data.polygons:
        face.use_smooth = True
    return obj

def make_curve(name, points, mat_name, thickness):
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 20
    curve.bevel_depth = thickness
    curve.bevel_resolution = 5
    spline = curve.splines.new("POLY")
    spline.points.add(len(points) - 1)
    for i, point in enumerate(points):
        p = C @ Vector(point)
        spline.points[i].co = (p.x, p.y, p.z, 1)
    obj = bpy.data.objects.new(name, curve)
    bpy.context.scene.collection.objects.link(obj)
    obj.data.materials.append(material(mat_name))
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    obj.name = name
    obj.select_set(False)
    return obj

def build_vfx():
    clear()
    objects = [
        make_curve("FX_HitArc", [(0, 0, -1.2), (0.4, 0.2, -0.8), (0.7, 0.34, 0), (0.4, 0.2, 0.8), (0, 0, 1.2)], "Ciano", 0.055),
        make_ring("FX_BlockGuard", 1.0, 0.075, "Ciano", rot=(90, 0, 0)),
        make_curve("FX_DashRibbon", [(0, 0, 0), (0.2, 0.18, -0.7), (-0.1, 0.28, -1.5), (0.15, 0.1, -2.3)], "Violeta", 0.085),
        make_ring("FX_Skill1", 1.0, 0.06, "Ciano"),
        make_ring("FX_Skill2_A", 1.35, 0.045, "Ciano", rot=(35, 0, 0)),
        make_ring("FX_Skill2_B", 1.7, 0.04, "Violeta", rot=(-35, 0, 0)),
        make_curve("FX_Skill3", [(0, 0, 0), (0.35, 0.25, -0.5), (-0.3, 0.45, -1.1), (0, 0.2, -1.8)], "Ciano", 0.11),
        make_ring("FX_Skill4_Outer", 3.2, 0.075, "Violeta"),
        make_ring("FX_Skill4_Inner", 2.35, 0.06, "Ciano", rot=(90, 0, 0)),
        make_curve("FX_Skill4_Sigil", [(0, 0, -2.6), (1.8, 0, -1.3), (1.8, 0, 1.3), (0, 0, 2.6), (-1.8, 0, 1.3), (-1.8, 0, -1.3), (0, 0, -2.6)], "Ouro", 0.035),
    ]
    for index, obj in enumerate(objects):
        obj.location += C @ Vector((index * 4.5, 0, 0))
    export_fbx(objects, "PulsoAstralVFX")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "PulsoAstralVFX.blend"))

if __name__ == "__main__":
    build_glove()
    build_vfx()
