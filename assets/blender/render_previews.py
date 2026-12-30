"""Renderiza vistas de revisão da braçadeira Manopla de Rua.
Execute na raiz: blender -b -P assets/blender/render_previews.py"""
import bpy, os, sys
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
from build_assets import build_glove

build_glove()
scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.resolution_x = 1200
scene.render.resolution_y = 1200
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.film_transparent = False
scene.world.color = (0.035, 0.03, 0.026)
scene.render.image_settings.color_mode = "RGBA"

floor_mat = bpy.data.materials.new("Backdrop_Asphalt")
floor_mat.diffuse_color = (0.045, 0.045, 0.043, 1)
floor_mat.use_nodes = True
floor_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.045, 0.045, 0.043, 1)
floor_mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.92
bpy.ops.mesh.primitive_plane_add(size=14, location=(0, 0, -1.1))
floor = bpy.context.object
floor.name = "Preview_Asphalt"
floor.data.materials.append(floor_mat)

def area(name, location, power, color, size):
    data = bpy.data.lights.new(name, "AREA")
    data.energy = power
    data.color = color
    data.shape = "DISK"
    data.size = size
    light = bpy.data.objects.new(name, data)
    scene.collection.objects.link(light)
    light.location = location
    light.rotation_euler = (Vector((0, 0, 0.1)) - light.location).to_track_quat("-Z", "Y").to_euler()

area("Warm_Key", (4, -5, 5), 760, (1.0, 0.77, 0.56), 4)
area("Soft_Fill", (-4, -2, 3), 470, (0.72, 0.76, 0.82), 3.5)
area("Red_Rim", (1, 4, 4), 620, (0.52, 0.18, 0.14), 3)

camera_data = bpy.data.cameras.new("ReviewCamera")
camera = bpy.data.objects.new("ReviewCamera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera
camera_data.lens = 66

os.makedirs(os.path.join(ROOT, "assets", "images"), exist_ok=True)
shots = {
    "ManoplaRua_frente.png": ((3.7, -6.8, 2.5), (0.15, 0.1, 0.1)),
    "ManoplaRua_lateral.png": ((7.0, -2.0, 2.2), (0.15, 0.1, 0.1)),
    "ManoplaRua_traseira.png": ((-3.0, 6.8, 2.5), (0.15, 0.1, 0.1)),
    "ManoplaRua_detalhe_aco.png": ((2.4, -3.4, 1.2), (0.55, 0.14, 0.0)),
}
for filename, (position, target) in shots.items():
    camera.location = position
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(ROOT, "assets", "images", filename)
    bpy.ops.render.render(write_still=True)
    print("[ManoplaRua] Render:", filename)
