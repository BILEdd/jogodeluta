# Malhas originais do Pulso Astral. Nao copia assets de outro jogo.
import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parent


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def export_fbx(name: str):
    path = OUT / f"{name}.fbx"
    bpy.ops.export_scene.fbx(
        filepath=str(path),
        use_selection=False,
        apply_scale_options="FBX_SCALE_ALL",
        axis_forward="-Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
    )


def make_crescent():
    reset()
    mesh = bpy.data.meshes.new("PulsoCrescente")
    obj = bpy.data.objects.new("PulsoCrescente", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    segs = 14
    outer = 1.0
    inner = 0.62
    thick = 0.08
    verts_a = []
    verts_b = []
    for i in range(segs + 1):
        t = math.radians(-70 + 140 * i / segs)
        c, s = math.cos(t), math.sin(t)
        verts_a.append(bm.verts.new(Vector((c * outer, s * outer, -thick))))
        verts_b.append(bm.verts.new(Vector((c * inner, s * inner, -thick))))
    verts_c = []
    verts_d = []
    for i in range(segs + 1):
        t = math.radians(-70 + 140 * i / segs)
        c, s = math.cos(t), math.sin(t)
        verts_c.append(bm.verts.new(Vector((c * outer, s * outer, thick))))
        verts_d.append(bm.verts.new(Vector((c * inner, s * inner, thick))))
    bm.verts.ensure_lookup_table()
    for i in range(segs):
        bm.faces.new((verts_a[i], verts_a[i + 1], verts_b[i + 1], verts_b[i]))
        bm.faces.new((verts_c[i + 1], verts_c[i], verts_d[i], verts_d[i + 1]))
        bm.faces.new((verts_a[i], verts_c[i], verts_c[i + 1], verts_a[i + 1]))
        bm.faces.new((verts_b[i + 1], verts_d[i + 1], verts_d[i], verts_b[i]))
    bm.faces.new((verts_a[0], verts_b[0], verts_d[0], verts_c[0]))
    bm.faces.new((verts_a[-1], verts_c[-1], verts_d[-1], verts_b[-1]))
    bm.to_mesh(mesh)
    bm.free()
    export_fbx("pulso-crescente")


def make_shard():
    reset()
    mesh = bpy.data.meshes.new("PulsoLasca")
    obj = bpy.data.objects.new("PulsoLasca", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    tip = bm.verts.new(Vector((0, 0, 0.55)))
    tail = bm.verts.new(Vector((0, 0, -0.35)))
    ring = [
        bm.verts.new(Vector((0.06, 0.0, 0.08))),
        bm.verts.new(Vector((0.0, 0.025, 0.08))),
        bm.verts.new(Vector((-0.06, 0.0, 0.08))),
        bm.verts.new(Vector((0.0, -0.025, 0.08))),
    ]
    for i in range(4):
        a, b = ring[i], ring[(i + 1) % 4]
        bm.faces.new((tip, a, b))
        bm.faces.new((tail, b, a))
    bm.to_mesh(mesh)
    bm.free()
    export_fbx("pulso-lasca")


if __name__ == "__main__":
    make_crescent()
    make_shard()
