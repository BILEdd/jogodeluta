"""Renderiza a luva para revisão visual.
Execute: blender -b -P assets/blender/render_previews.py"""
import bpy, math, os, sys
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
from build_assets import build_glove

build_glove()
scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.resolution_x = 1100
scene.render.resolution_y = 1100
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.film_transparent = False
scene.render.filepath = ""
scene.world.color = (0.025, 0.03, 0.05)

floor_mat = bpy.data.materials.new("PreviewFloor")
floor_mat.diffuse_color = (0.018, 0.025, 0.04, 1)
floor_mat.use_nodes = True
floor_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.018, 0.025, 0.04, 1)
floor_mat.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = 0.35
floor_mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.32
bpy.ops.mesh.primitive_plane_add(size=12, location=(0, 0, -1.0))
floor = bpy.context.object
floor.name = "PreviewFloor"
floor.data.materials.append(floor_mat)

def area(name, location, power, color, size):
    light_data = bpy.data.lights.new(name, "AREA")
    light_data.energy = power
    light_data.color = color
    light_data.shape = "DISK"
    light_data.size = size
    light = bpy.data.objects.new(name, light_data)
    scene.collection.objects.link(light)
    light.location = location
    light.rotation_euler = (Vector((0, 0, 0.1)) - light.location).to_track_quat("-Z", "Y").to_euler()

area("Key_Cyan", (4, -5, 5), 850, (0.25, 0.8, 1.0), 4)
area("Fill_Violet", (-4, -2, 3), 700, (0.48, 0.25, 1.0), 3.5)
area("Rim_Gold", (1, 4, 4), 900, (1.0, 0.64, 0.28), 3)

camera_data = bpy.data.cameras.new("PreviewCamera")
camera = bpy.data.objects.new("PreviewCamera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera
camera_data.lens = 68

os.makedirs(os.path.join(ROOT, "assets", "images"), exist_ok=True)
shots = {
    "LuvaAstral_frente.png": ((3.7, -6.8, 2.5), (0, 0, 0.1)),
    "LuvaAstral_lateral.png": ((7.0, -2.0, 2.3), (0, 0, 0.1)),
    "LuvaAstral_traseira.png": ((-3.0, 6.8, 2.6), (0, 0, 0.1)),
    "LuvaAstral_detalhe_nucleo.png": ((2.2, -3.2, 1.0), (0.35, 0, 0.1)),
}
for filename, (position, target) in shots.items():
    camera.location = position
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(ROOT, "assets", "images", filename)
    bpy.ops.render.render(write_still=True)
    print("[PulsoAstral] Render:", filename)
