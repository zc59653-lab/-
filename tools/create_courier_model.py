"""Create an original low-poly courier character and export it for Godot."""
import bpy
import math
import os
from mathutils import Vector

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(PROJECT_DIR, "assets", "courier.glb")
os.makedirs(os.path.dirname(OUT), exist_ok=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name, color, roughness=0.82):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    return mat

navy = material("深海藍布料", (0.075, 0.20, 0.30))
teal = material("郵差青綠", (0.08, 0.48, 0.47))
orange = material("暖橘背包", (0.93, 0.38, 0.16))
cream = material("奶油膚色", (1.0, 0.72, 0.49))
dark = material("深棕頭髮", (0.16, 0.09, 0.075))
white = material("眼白", (1.0, 0.96, 0.83))
black = material("瞳孔", (0.035, 0.045, 0.05))
gold = material("金色徽章", (1.0, 0.72, 0.20))
shoe = material("栗色鞋子", (0.30, 0.15, 0.10))

def ico(name, location, scale, mat, subdivisions=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdivisions, radius=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    return obj

def cube(name, location, scale, mat, bevel=0.08):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    bevel_mod = obj.modifiers.new("柔和邊角", "BEVEL")
    bevel_mod.width = bevel
    bevel_mod.segments = 2
    obj.modifiers.new("邊角法線", "WEIGHTED_NORMAL")
    return obj

def between(name, start, end, radius, mat, vertices=10):
    a, b = Vector(start), Vector(end)
    direction = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=direction.length, location=(a+b)/2)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = direction.to_track_quat("Z", "Y")
    obj.data.materials.append(mat)
    return obj

# Z is vertical in Blender. The character faces toward the camera (-Y).
ico("Courier_Tunic", (0, 0, 1.22), (0.46, 0.34, 0.58), teal)
ico("Courier_Head", (0, -0.015, 2.03), (0.51, 0.47, 0.53), cream, 3)
ico("Courier_Hair", (0, 0.035, 2.35), (0.53, 0.46, 0.29), dark)
ico("Hair_Side_Left", (-0.43, 0.0, 2.12), (0.14, 0.30, 0.31), dark)
ico("Hair_Side_Right", (0.43, 0.0, 2.12), (0.14, 0.30, 0.31), dark)

# Cap, brim, and parcel badge.
ico("Courier_Cap", (0, -0.02, 2.50), (0.54, 0.45, 0.19), navy)
cube("Cap_Brim", (0, -0.39, 2.43), (0.74, 0.38, 0.09), navy, 0.04)
ico("Cap_Badge", (0, -0.475, 2.49), (0.105, 0.035, 0.105), gold)

# Eyes, nose, and a small friendly smile.
for x in (-0.19, 0.19):
    ico("Eye_White", (x, -0.438, 2.07), (0.105, 0.055, 0.135), white, 2)
    ico("Eye_Pupil", (x, -0.485, 2.065), (0.052, 0.028, 0.078), black, 2)
ico("Nose", (0, -0.50, 1.96), (0.07, 0.055, 0.055), orange)
smile = bpy.data.curves.new("Friendly_Smile", "CURVE")
smile.dimensions = "3D"
smile.bevel_depth = 0.018
smile.bevel_resolution = 2
spline = smile.splines.new("POLY")
spline.points.add(12)
for i, point in enumerate(spline.points):
    t = i / 12
    x = -0.13 + 0.26*t
    z = 1.88 - 0.045*math.sin(math.pi*t)
    point.co = (x, -0.472, z, 1)
mouth = bpy.data.objects.new("Friendly_Smile", smile)
bpy.context.collection.objects.link(mouth)
mouth.data.materials.append(dark)

# Scarf, satchel straps, and a large delivery bag.
ico("Scarf_Knot", (0, -0.33, 1.63), (0.22, 0.14, 0.16), orange)
between("Scarf_Tail", (0.12, -0.32, 1.62), (0.25, -0.33, 1.30), 0.09, orange, 8)
cube("Courier_Backpack", (0, 0.37, 1.30), (0.66, 0.37, 0.64), orange, 0.13)
cube("Backpack_Flap", (0, 0.39, 1.49), (0.56, 0.10, 0.19), gold, 0.06)
between("Strap_Left", (-0.34, 0.20, 1.53), (-0.23, -0.22, 1.06), 0.055, navy, 8)
between("Strap_Right", (0.34, 0.20, 1.53), (0.23, -0.22, 1.06), 0.055, navy, 8)

# Arms and mitten-like hands.
between("Sleeve_Left", (-0.36, 0, 1.48), (-0.62, -0.08, 1.02), 0.16, teal)
between("Sleeve_Right", (0.36, 0, 1.48), (0.62, -0.08, 1.02), 0.16, teal)
ico("Hand_Left", (-0.63, -0.09, 0.99), (0.15, 0.14, 0.14), cream)
ico("Hand_Right", (0.63, -0.09, 0.99), (0.15, 0.14, 0.14), cream)

# Short legs and sturdy shoes.
between("Leg_Left", (-0.20, 0.02, 0.80), (-0.21, -0.01, 0.34), 0.15, navy)
between("Leg_Right", (0.20, 0.02, 0.80), (0.21, -0.01, 0.34), 0.15, navy)
ico("Boot_Left", (-0.22, -0.08, 0.24), (0.23, 0.34, 0.17), shoe)
ico("Boot_Right", (0.22, -0.08, 0.24), (0.23, 0.34, 0.17), shoe)

# Center the model's footprint at ground level and export a single self-contained GLB.
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = bpy.data.objects.get("Courier_Tunic")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_apply=True, export_animations=False)
print("Created original courier model:", OUT)
