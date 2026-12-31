"""Logo sombria "Aventura Multiversal": letras de aço rachado, aro de relógio quebrado e a Fenda atrás.
Uso: logo3d.py <fonte Cinzel Black .ttf> <saida.png> <largura> <amostras>"""
import bpy, sys, math, random
from mathutils import Vector
FONTE, SAIDA, LARG, AMOSTRAS, PARTE = sys.argv[-5], sys.argv[-4], int(sys.argv[-3]), int(sys.argv[-2]), sys.argv[-1] # parte: letras ou fundo
bpy.ops.wm.read_factory_settings(use_empty=True)
c = bpy.context.scene
c.render.engine = 'CYCLES'; c.cycles.device = 'CPU'; c.cycles.samples = AMOSTRAS; c.cycles.use_denoising = False
c.render.film_transparent = True; c.render.resolution_x = LARG; c.render.resolution_y = int(LARG * .74)
c.view_settings.view_transform = 'AgX' if 'AgX' in [i.identifier for i in c.view_settings.bl_rna.properties['view_transform'].enum_items] else 'Filmic'
c.view_settings.look = 'None'; c.render.image_settings.color_mode = 'RGBA'; c.render.filepath = SAIDA
c.cycles.max_bounces = 5
w = bpy.data.worlds.new('w'); c.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (.05, .06, .085, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .8

def aco(nome, cor, rug, racha, forca=9.0, esc=1.0):
    m = bpy.data.materials.new(nome); m.use_nodes = True; n = m.node_tree.nodes; l = m.node_tree.links
    b = n['Principled BSDF']; b.inputs['Metallic'].default_value = 1.0
    tc = n.new('ShaderNodeTexCoord'); geo = n.new('ShaderNodeNewGeometry')
    ru = n.new('ShaderNodeTexNoise'); ru.inputs['Scale'].default_value = 2.4 * esc; ru.inputs['Detail'].default_value = 9; ru.inputs['Roughness'].default_value = .68
    l.new(geo.outputs['Position'], ru.inputs['Vector'])
    r1 = n.new('ShaderNodeValToRGB'); r1.color_ramp.elements[0].position = .34; r1.color_ramp.elements[1].position = .7
    r1.color_ramp.elements[0].color = [v * .28 for v in cor] + [1]; r1.color_ramp.elements[1].color = list(cor) + [1]
    l.new(ru.outputs['Fac'], r1.inputs['Fac'])
    # quina gasta: mais clara
    po = n.new('ShaderNodeValToRGB'); po.color_ramp.elements[0].position = .52; po.color_ramp.elements[1].position = .6
    l.new(geo.outputs['Pointiness'], po.inputs['Fac'])
    mx = n.new('ShaderNodeMixRGB'); mx.inputs['Color2'].default_value = (.62, .64, .7, 1); l.new(r1.outputs['Color'], mx.inputs['Color1']); l.new(po.outputs['Color'], mx.inputs['Fac'])
    l.new(mx.outputs['Color'], b.inputs['Base Color'])
    rr = n.new('ShaderNodeMapRange'); rr.inputs['To Min'].default_value = rug - .13; rr.inputs['To Max'].default_value = rug + .22; l.new(ru.outputs['Fac'], rr.inputs['Value']); l.new(rr.outputs['Result'], b.inputs['Roughness'])
    # rachaduras
    en = n.new('ShaderNodeTexNoise'); en.inputs['Scale'].default_value = 1.7; en.inputs['Detail'].default_value = 5; l.new(geo.outputs['Position'], en.inputs['Vector'])
    som = n.new('ShaderNodeMixRGB'); som.inputs['Fac'].default_value = .3; l.new(geo.outputs['Position'], som.inputs['Color1']); l.new(en.outputs['Color'], som.inputs['Color2'])
    vo = n.new('ShaderNodeTexVoronoi'); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs['Scale'].default_value = racha; l.new(som.outputs['Color'], vo.inputs['Vector'])
    fino = n.new('ShaderNodeMapRange'); fino.inputs['From Max'].default_value = .02; fino.inputs['To Min'].default_value = 1; fino.inputs['To Max'].default_value = 0; l.new(vo.outputs['Distance'], fino.inputs['Value'])
    larga = n.new('ShaderNodeMapRange'); larga.inputs['From Max'].default_value = .045; l.new(vo.outputs['Distance'], larga.inputs['Value'])
    # a luz da Fenda só aparece perto do meio
    sx = n.new('ShaderNodeSeparateXYZ'); l.new(geo.outputs['Position'], sx.inputs[0])
    ab = n.new('ShaderNodeMath'); ab.operation = 'ABSOLUTE'; l.new(sx.outputs[0], ab.inputs[0])
    pe = n.new('ShaderNodeMapRange'); pe.inputs['From Min'].default_value = .2; pe.inputs['From Max'].default_value = 2.9; pe.inputs['To Min'].default_value = 1; pe.inputs['To Max'].default_value = 0.02; l.new(ab.outputs[0], pe.inputs['Value'])
    mu = n.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; l.new(fino.outputs['Result'], mu.inputs[0]); l.new(pe.outputs['Result'], mu.inputs[1])
    mf = n.new('ShaderNodeMath'); mf.operation = 'MULTIPLY'; mf.inputs[1].default_value = forca; l.new(mu.outputs[0], mf.inputs[0])
    b.inputs['Emission Color'].default_value = (.42, .1, 1, 1); l.new(mf.outputs[0], b.inputs['Emission Strength'])
    bu = n.new('ShaderNodeBump'); bu.inputs['Strength'].default_value = .5; bu.inputs['Distance'].default_value = .035; l.new(larga.outputs['Result'], bu.inputs['Height'])
    b2 = n.new('ShaderNodeBump'); b2.inputs['Strength'].default_value = .38; b2.inputs['Distance'].default_value = .03; l.new(ru.outputs['Fac'], b2.inputs['Height']); l.new(bu.outputs['Normal'], b2.inputs['Normal'])
    l.new(b2.outputs['Normal'], b.inputs['Normal'])
    return m

letra = aco('letra', (.74, .76, .82), .36, .62, 5.0)
anel = aco('anel', (.2, .16, .13), .42, 1.6, 6.0)
def brilho(nome, cor, f):
    m = bpy.data.materials.new(nome); m.use_nodes = True; n = m.node_tree.nodes; n.clear()
    e = n.new('ShaderNodeEmission'); e.inputs[0].default_value = (*cor, 1); e.inputs[1].default_value = f
    o = n.new('ShaderNodeOutputMaterial'); m.node_tree.links.new(e.outputs[0], o.inputs[0]); return m

ft = bpy.data.fonts.load(FONTE)
def texto(t, tam, z, larg, prof):
    cu = bpy.data.curves.new(t, 'FONT'); cu.body = t; cu.font = ft; cu.size = tam; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    cu.extrude = prof; cu.bevel_depth = .03 * tam; cu.bevel_resolution = 0; cu.offset = -.012 * tam; cu.space_character = 1.03; cu.resolution_u = 10
    o = bpy.data.objects.new(t, cu); c.collection.objects.link(o); bpy.context.view_layer.update()
    k = larg / o.dimensions.x
    o.scale = (k, k * 1.1, k); o.rotation_euler = (math.pi / 2, 0, 0); o.location = (0, 0, z)
    bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.convert(target='MESH'); o.select_set(False)
    o.data.materials.clear(); o.data.materials.append(letra); return o
if PARTE == 'letras':
    texto('AVENTURA', 1.6, -.2, 8.1, .16)
    texto('MULTIVERSAL', .9, -1.62, 7.1, .12)

def malha(nome, v, f, mat):
    me = bpy.data.meshes.new(nome); me.from_pydata(v, [], f); me.update(); o = bpy.data.objects.new(nome, me); c.collection.objects.link(o); me.materials.append(mat)
    me.validate(); return o
CZ = .55
def arco(a0, a1, r0, r1, esp, dx=0, dz=0, gira=0, y=.75):
    n = max(3, int((a1 - a0) / .035)); v = []; f = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        for r, yy in ((r0, -esp), (r1, -esp), (r1, esp), (r0, esp)): v.append((math.cos(a) * r, yy, math.sin(a) * r))
    for i in range(n):
        for k in range(4): f.append((i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k))
    f += [(3, 2, 1, 0), tuple(n * 4 + k for k in range(4))]
    o = malha('arco', v, f, anel); o.location = (dx, y, CZ + dz); o.rotation_euler = (0, gira, 0)
    b = o.modifiers.new('b', 'BEVEL'); b.width = .028; b.segments = 2; b.limit_method = 'ANGLE'
    return o
T = math.tau; g = math.radians
# aro partido em quatro pedaços que se afastam
for a0, a1, dx, dz, gi in ((-22, 74, .10, .02, 0), (82, 128, -.03, .16, .035), (133, 206, -.12, .02, -.02), (212, 330, 0, -.05, 0)):
    arco(g(a0), g(a1), 2.52, 2.78, .13, dx, dz, gi); arco(g(a0) + .02, g(a1) - .02, 2.2, 2.27, .07, dx, dz, gi)
    for k in range(60):
        a = k * 6
        if any(a0 + 2 < q < a1 - 2 for q in (a, a - 360)):
            b = g(a); cinco = k % 5 == 0; r0, r1, e = (2.24, 2.62, .05) if cinco else (2.4, 2.54, .016)
            d = Vector((math.cos(b), 0, math.sin(b))); s = Vector((-d.z, 0, d.x)) * e
            v = []
            for r in (r0, r1):
                for sy in (-.17, .17): v += [tuple(d * r - s + Vector((0, sy, 0))), tuple(d * r + s + Vector((0, sy, 0)))]
            o = malha('marca', v, [(0, 1, 5, 4), (2, 3, 7, 6), (0, 1, 3, 2), (4, 5, 7, 6), (0, 2, 6, 4), (1, 3, 7, 5)], anel); o.location = (dx, .72, CZ + dz); o.rotation_euler = (0, gi, 0)
# ponteiros parados às 11:58
for ang, comp, e in ((g(96), 2.1, .085), (g(121), 1.45, .11)):
    d = Vector((math.cos(ang), 0, math.sin(ang))); s = Vector((-d.z, 0, d.x))
    p = [d * -.35, d * comp * .55 + s * e, d * comp, d * comp * .55 - s * e]
    v = [tuple(q + Vector((0, -.05, 0))) for q in p] + [tuple(q + Vector((0, .05, 0))) for q in p]
    o = malha('ponteiro', v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], anel); o.location = (0, .62, CZ)
# lascas soltas
random.seed(4)
for i in range(46):
    a = random.uniform(0, T); r = random.uniform(2.6, 3.7) if i % 3 else random.uniform(.3, 2.0); t = random.uniform(.03, .13)
    v = [(random.uniform(-1, 1) * t, random.uniform(-1, 1) * t, random.uniform(-1, 1) * t * 1.8) for _ in range(5)]
    o = malha('lasca', v, [(0, 1, 2), (0, 2, 3), (0, 3, 1), (4, 2, 1), (4, 3, 2), (4, 1, 3)], anel); o.location = (math.cos(a) * r, random.uniform(-.3, .9), CZ + math.sin(a) * r)
# a Fenda: rasgo vertical
random.seed(11); pts = []
N = 17
for i in range(N):
    u = i / (N - 1); pts.append(((random.random() - .5) * .34 * (1 if i % 2 else -1) + (u - .5) * .5, CZ - 2.7 + u * 5.9, (math.sin(u * math.pi) ** .8) * random.uniform(.05, .11) + .002))
for k, y, cor, f in ((1.0, 1.0, (.8, .62, 1), 16), (2.0, 1.06, (.32, .05, 1), 6)):
    v = []; fs = []
    for x, z, l in pts: v += [(x - l * k, y, z), (x + l * k, y, z)]
    for i in range(N - 1): fs.append((i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2))
    malha('fenda', v, fs, brilho('fenda%d' % k, cor, f))
    for q in range(5): # galhos do raio
        i = 3 + q * 2 + (1 if k > 1 else 0) * 0; x, z, l = pts[i]; s = 1 if q % 2 else -1; w2 = .035 * k
        p = [(x, z)] + [(x + s * (.3 + .32 * j) , z + (.16 if j % 2 else -.08) + .1 * j * (1 if q > 2 else -1)) for j in range(1, 4)]
        v = []; fs = []
        for j, (px, pz) in enumerate(p): e = w2 * (1 - j / 3.0) + .003; v += [(px, y, pz - e), (px, y, pz + e)]
        for j in range(3): fs.append((j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2))
        malha('galho', v, fs, bpy.data.materials['fenda%d' % k])

def area(p, alvo, tam, cor, f):
    l = bpy.data.lights.new('l', 'AREA'); l.size = tam; l.color = cor; l.energy = f; o = bpy.data.objects.new('l', l); c.collection.objects.link(o)
    o.location = p; o.rotation_euler = (Vector(alvo) - Vector(p)).to_track_quat('-Z', 'Y').to_euler()
area((-5, -5, 6), (0, 0, 0), 3, (.8, .88, 1), 1500)
area((6, -3.5, 2.5), (0, 0, 0), 2, (1, .58, .3), 600)
area((0, -7, -5), (0, 0, -.6), 5, (.5, .6, .9), 420)
area((0, 3, 1), (0, 0, 0), 4, (.45, .15, 1), 260)
k = bpy.data.cameras.new('k'); o = bpy.data.objects.new('k', k); c.collection.objects.link(o); c.camera = o
if PARTE == 'letras':
    for q in list(c.objects):
        if q.type == 'MESH' and q.name.split('.')[0] in ('arco', 'marca', 'ponteiro', 'lasca', 'fenda', 'galho'): bpy.data.objects.remove(q)
k.lens = 70; o.location = (0, -16.8, .1); o.rotation_euler = (Vector((0, 0, .48)) - o.location).to_track_quat('-Z', 'Y').to_euler()
bpy.ops.render.render(write_still=True)
