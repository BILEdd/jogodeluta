"""Gera a Manopla de Rua e a biblioteca de VFX urbanos no Blender 4.x.
Execute na raiz do repositório: blender -b -P assets/blender/build_assets.py"""
import bpy, bmesh, math, os, sys
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from glove_spec import P
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "assets", "models")
os.makedirs(OUT, exist_ok=True)
C = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Roblox XYZ -> Blender XZY

PALETTE = {
    "Couro": ((0.19, 0.085, 0.038), 0.02, 0.82, "leather"),
    "CouroEscuro": ((0.075, 0.038, 0.024), 0.04, 0.88, "leather_dark"),
    "AcoGasto": ((0.105, 0.115, 0.12), 0.78, 0.48, "steel"),
    "AcoClaro": ((0.30, 0.29, 0.26), 0.72, 0.42, "steel_light"),
    "Linho": ((0.52, 0.48, 0.40), 0.0, 0.95, "cloth"),
    "Vermelho": ((0.28, 0.045, 0.035), 0.0, 0.90, "cloth_red"),
    "Bronze": ((0.34, 0.19, 0.085), 0.68, 0.52, "bronze"),
    "Poeira": ((0.42, 0.38, 0.32), 0.0, 1.0, "dust"),
    "Papel": ((0.76, 0.71, 0.61), 0.0, 0.92, "cloth"),
    "TintaVermelha": ((0.34, 0.045, 0.038), 0.0, 0.9, "paint"),
    "Asfalto": ((0.045, 0.048, 0.052), 0.0, 0.98, "asphalt"),
}

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def material(name):
    color, metal, rough, pattern = PALETTE[name]
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    nodes = m.node_tree.nodes
    links = m.node_tree.links
    shader = nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Roughness"].default_value = rough

    tex = nodes.new("ShaderNodeTexNoise")
    tex.inputs["Detail"].default_value = 4.0
    tex.inputs["Roughness"].default_value = 0.72
    tex.inputs["Scale"].default_value = 26.0
    if pattern == "cloth":
        tex.inputs["Scale"].default_value = 92.0
        tex.inputs["Detail"].default_value = 2.0
    elif pattern == "cloth_red":
        tex.inputs["Scale"].default_value = 64.0
        tex.inputs["Detail"].default_value = 3.0
    elif pattern in ("leather", "leather_dark"):
        tex.inputs["Scale"].default_value = 34.0
        tex.inputs["Detail"].default_value = 6.0
    elif pattern in ("steel", "steel_light", "bronze"):
        tex.inputs["Scale"].default_value = 19.0
        tex.inputs["Detail"].default_value = 5.0
    elif pattern == "asphalt":
        tex.inputs["Scale"].default_value = 48.0
        tex.inputs["Detail"].default_value = 3.0

    ramp = nodes.new("ShaderNodeValToRGB")
    if pattern == "leather":
        ramp.color_ramp.elements[0].position = 0.12
        ramp.color_ramp.elements[0].color = (0.045, 0.018, 0.009, 1)
        ramp.color_ramp.elements[1].position = 0.84
        ramp.color_ramp.elements[1].color = (0.30, 0.14, 0.065, 1)
    elif pattern == "leather_dark":
        ramp.color_ramp.elements[0].color = (0.018, 0.009, 0.006, 1)
        ramp.color_ramp.elements[1].color = (0.13, 0.065, 0.035, 1)
    elif pattern in ("steel", "steel_light", "bronze"):
        ramp.color_ramp.elements[0].color = (0.035, 0.038, 0.041, 1)
        ramp.color_ramp.elements[1].color = (*color, 1)
    elif pattern in ("cloth", "cloth_red"):
        ramp.color_ramp.elements[0].color = (color[0] * 0.62, color[1] * 0.62, color[2] * 0.62, 1)
        ramp.color_ramp.elements[1].color = (*color, 1)
    else:
        ramp.color_ramp.elements[0].color = (color[0] * 0.72, color[1] * 0.72, color[2] * 0.72, 1)
        ramp.color_ramp.elements[1].color = (*color, 1)
    bump = nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.24 if pattern not in ("steel", "steel_light", "bronze") else 0.12
    bump.inputs["Distance"].default_value = 0.035 if pattern in ("leather", "leather_dark", "cloth", "cloth_red") else 0.018
    links.new(tex.outputs["Fac"], ramp.inputs["Fac"])
    links.new(ramp.outputs["Color"], shader.inputs["Base Color"])
    links.new(tex.outputs["Fac"], bump.inputs["Height"])
    links.new(bump.outputs["Normal"], shader.inputs["Normal"])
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
        offset = min(dims) * (0.24 if shape == "plate" else 0.16)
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
        bevel = obj.modifiers.new("Worn edge bevel", "BEVEL")
        bevel.width = min(dims) * 0.07
        bevel.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=bevel.name)
    elif shape == "torus":
        bpy.ops.mesh.primitive_torus_add(major_segments=40, minor_segments=10, major_radius=0.38, minor_radius=0.12)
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
    print("[ManoplaRua] FBX", filename, "objetos", len(objects))

def write_glove_data():
    lines = ["-- Gerado por assets/blender/build_assets.py.", "return {"]
    for d in P:
        fmt = lambda values: ", ".join("{:.3f}".format(v) for v in values)
        size = d["size"]
        lines.append(
            '\t{ name = "' + d["name"] + '", on = "' + d["on"] + '", shape = "' + d["shape"] +
            '", size = Vector3.new(' + fmt(size) + '), pos = Vector3.new(' + fmt(d["pos"]) +
            '), rot = Vector3.new(' + fmt(d["rot"]) + '), mat = "' + d["mat"] +
            '", bbox = Vector3.new(' + fmt(size) + ') },'
        )
    lines.append("}")
    path = os.path.join(ROOT, "src", "shared", "Config", "GloveData.luau")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

def build_glove():
    clear()
    objects = []
    for d in P:
        obj = make_mesh(d["name"], d["shape"], d["size"], d["mat"])
        obj.data.transform(rotation(d["rot"]).to_4x4())
        point = Vector(d["pos"])
        if d["on"] == "F":
            point += Vector((0, 0.6, 0))
        obj.location = C @ point
        objects.append(obj)
    write_glove_data()
    export_fbx(objects, "LuvaAstral")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "LuvaAstral.blend"))
    print("[ManoplaRua] arquivo Blender salvo")

def make_curve(name, points, mat_name, thickness):
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 20
    curve.bevel_depth = thickness
    curve.bevel_resolution = 4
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

def make_ring(name, radius, thickness, mat_name, loc=(0, 0, 0), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_segments=56, minor_segments=8, major_radius=radius, minor_radius=thickness)
    obj = bpy.context.object
    obj.name = name
    obj.location = C @ Vector(loc)
    obj.rotation_euler = tuple(math.radians(v) for v in rot)
    obj.data.materials.append(material(mat_name))
    for face in obj.data.polygons:
        face.use_smooth = True
    return obj

def build_vfx():
    clear()
    objects = [
        make_curve("FX_HitArc", [(0, 0, -1.2), (0.45, 0.22, -0.7), (0.62, 0.30, 0), (0.36, 0.12, 0.7), (0, 0, 1.2)], "Papel", 0.055),
        make_curve("FX_HitAccent", [(-0.55, 0.1, -0.7), (-0.2, 0.16, 0), (0.35, 0.1, 0.65)], "TintaVermelha", 0.035),
        make_curve("FX_BlockGuard", [(0, 0, -0.45), (0.28, 0.15, -0.15), (0, 0.22, 0.1), (-0.25, 0.1, 0.42)], "Bronze", 0.045),
        make_curve("FX_DashRibbon", [(0, 0, 0), (0.18, 0.12, -0.65), (-0.13, 0.17, -1.3), (0.12, 0.04, -2.0)], "Papel", 0.075),
        make_curve("FX_Skill1", [(0, 0, -0.9), (0.7, 0.25, -0.4), (0.9, 0.3, 0.25), (0.3, 0.1, 0.8)], "Papel", 0.09),
        make_curve("FX_Skill2_A", [(-1.3, 0, -0.6), (-0.5, 0.22, -1.1), (0.55, 0.25, -0.7), (1.2, 0.1, 0.2)], "Papel", 0.065),
        make_curve("FX_Skill2_B", [(1.0, 0, -0.9), (0.2, 0.18, -1.2), (-0.65, 0.18, -0.7), (-1.1, 0.02, 0.1)], "TintaVermelha", 0.04),
        make_curve("FX_Skill3", [(0, 0, 0), (0.25, 0.15, -0.5), (-0.2, 0.2, -1.0), (0.1, 0.06, -1.7)], "Papel", 0.10),
        make_ring("FX_Skill4_Outer", 2.5, 0.06, "Poeira"),
        make_curve("FX_Skill4_Inner", [(-2, 0, -0.2), (-1, 0.12, 0.7), (0, 0.16, 1.5), (1, 0.10, 0.7), (2, 0, -0.2)], "Papel", 0.09),
        make_curve("FX_Skill4_Sigil", [(-1.2, 0, -1.0), (-0.4, 0.08, 0), (0.5, 0.06, 0.7), (1.4, 0, 1.1)], "TintaVermelha", 0.045),
    ]
    export_fbx(objects, "PulsoAstralVFX")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "PulsoAstralVFX.blend"))
    print("[ManoplaRua] biblioteca de VFX urbano salva")

if __name__ == "__main__":
    build_glove()
    build_vfx()
