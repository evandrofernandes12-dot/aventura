"""Foto de conferência: ver.py saida.png a.glb b.glb ... (lado a lado, de frente)"""
import bpy, sys, math
from mathutils import Vector
out = sys.argv[1]; R = 'rosto' in out; PASSO = .4 if R else 1.15; fs = sys.argv[2:]; bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene
for i, f in enumerate(fs):
    g = f.split(":"); a = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=g[0]); e = bpy.data.objects.new("e", None); s.collection.objects.link(e)
    for o in set(bpy.data.objects) - a - {e}:
        if o.name.startswith("Icosphere"): o.hide_render = True
        if o.parent is None: o.parent = e
    e.location.x = (i - (len(fs) - 1) / 2) * PASSO; e.rotation_euler.z = math.radians(180 + float(g[1]) if len(g) > 1 else 180)
c = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(c); s.camera = c; c.location = (0, -6, 1.15); c.rotation_euler = (math.radians(88), 0, 0); c.data.type = "ORTHO"; c.data.ortho_scale = max(2.1, 1.15 * len(fs))
for r, e in (((50, 0, 30), 3.5), ((60, 0, -60), 1.5)):
    l = bpy.data.objects.new("l", bpy.data.lights.new("l", "SUN")); l.data.energy = e; l.rotation_euler = [math.radians(x) for x in r]; s.collection.objects.link(l)
w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; n = w.node_tree.nodes.get("Background"); n.inputs[0].default_value = (.45, .55, .7, 1); n.inputs[1].default_value = .7
s.render.engine = "CYCLES"; s.cycles.samples = 12; s.cycles.use_denoising = False; s.view_settings.view_transform = "Standard"
s.render.resolution_x = min(1900, 560 * len(fs)); s.render.resolution_y = int(s.render.resolution_x * 2.1 / c.data.ortho_scale) if len(fs) > 1 else 1000; 
if len(fs) == 1: s.render.resolution_x = 1000
if R: c.data.ortho_scale = .4 * len(fs); c.location.z = 1.76; s.render.resolution_x = 330 * len(fs); s.render.resolution_y = 370
s.render.filepath = out; bpy.ops.render.render(write_still=True)
