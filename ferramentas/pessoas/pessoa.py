"""Monta uma pessoa do jogo: corpo + pele + olhos + cabelo + roupas -> um .glb leve (3 malhas, esqueleto, piscar e falar).
Uso: pessoa.py <pasta de saída> <nome> [nome...]   (veja receitas.py; materiais CC0 do MakeHuman)"""
import re
import sys, os, glob, json, struct, io, math
import numpy as np
import bpy  # traz o mathutils junto
from PIL import Image, ImageFilter
import corpo as C
PAC = os.environ.get("PACOTES", "trabalho/pac/x")
VIRA = np.array([-1.0, 1.0, -1.0])  # frente do jogo = -Z

def acha(nome):
    r = [d for d in glob.glob(f"{PAC}/*/*/*") if os.path.basename(d) == nome]
    assert r, nome; return r[0]

def le_obj(a):
    v, vt, f, ft = [], [], [], []
    for l in open(a, errors="ignore"):
        p = l.split()
        if not p: continue
        if p[0] == "v": v.append([float(x) for x in p[1:4]])
        elif p[0] == "vt": vt.append([float(x) for x in p[1:3]])
        elif p[0] == "f":
            q = [x.split("/") for x in p[1:]]; f.append([int(x[0]) - 1 for x in q]); ft.append([int(x[1]) - 1 if len(x) > 1 and x[1] else 0 for x in q])
    return np.array(v), np.array(vt if vt else [[0, 0]]), f, ft

def le_mhclo(d):
    a = [x for x in glob.glob(d + "/*.mhclo")][0]; r = {"apaga": set(), "ref": [], "w": [], "d": []}; modo = ""
    for l in open(a, errors="ignore"):
        p = l.split()
        if not p or p[0][0] == "#": continue
        if p[0] in ("x_scale", "y_scale", "z_scale"): r[p[0]] = (int(p[1]), int(p[2]), float(p[3]))
        elif p[0] == "obj_file": r["obj"] = os.path.join(d, p[1])
        elif p[0] == "material": r["mat"] = p[1]
        elif p[0] == "verts": modo = "v"
        elif p[0] == "delete_verts": modo = "a"
        elif modo == "v" and p[0].lstrip("-").isdigit():
            if len(p) == 1: r["ref"].append([int(p[0])] * 3); r["w"].append([1, 0, 0]); r["d"].append([0, 0, 0])
            elif len(p) >= 9: r["ref"].append([int(x) for x in p[:3]]); r["w"].append([float(x) for x in p[3:6]]); r["d"].append([float(x) for x in p[6:9]])
        elif modo == "a":
            t = " ".join(p).replace(" - ", "-").split()
            for x in t:
                if "-" in x: i, j = x.split("-"); r["apaga"].update(range(int(i), int(j) + 1))
                elif x.isdigit(): r["apaga"].add(int(x))
        elif not p[0].lstrip("-").isdigit(): modo = ""
    for k in ("ref", "w", "d"): r[k] = np.array(r[k])
    return r

def textura(d, nome=None):
    l = [x for x in glob.glob(d + "/*") if x.lower().endswith((".png", ".jpg", ".jpeg", ".tif")) and not any(k in x.lower() for k in ("norm", "bump", "spec", "rough", "metal", "disp", "_ao"))]
    if nome: l = [x for x in l if nome in x]
    for a in glob.glob(d + "/*.mhmat"):
        for q in open(a, errors="ignore"):
            if q.strip().startswith("diffuseTexture") and not nome:
                t = os.path.join(d, q.split(None, 1)[1].strip())
                if os.path.exists(t): return Image.open(t).convert("RGBA")
    return Image.open(sorted(l)[0]).convert("RGBA") if l else Image.new("RGBA", (64, 64), (200, 200, 200, 255))

def pinta(im, cor, forca=1.0, contraste=1.0):
    """troca a cor guardando as dobras e o desenho do pano"""
    a = np.asarray(im).astype(float); lum = a[..., :3] @ [.3, .59, .11]; op = a[..., 3] > 40
    m = np.median(lum[op]) if op.any() else 128.0
    k = np.clip(1 + (lum / max(m, 8) - 1) * contraste, .15, 2.4)[..., None]
    novo = np.clip(np.array(cor) * 255 * k, 0, 255); a[..., :3] = a[..., :3] * (1 - forca) + novo * forca
    return Image.fromarray(a.astype("uint8"), "RGBA")

def degrade(im, cores, forca=1.0):
    """três cores: sombra, meio e detalhe claro (vira o dourado das bordas)"""
    a = np.asarray(im).astype(float); lum = a[..., :3] @ [.3, .59, .11]; op = a[..., 3] > 40; lo, me, hi = np.percentile(lum[op], [8, 50, 96])
    t = np.interp(lum, [lo, me, max(hi, me + 1)], [0, .5, 1]); c = np.stack([np.interp(t, [0, .5, .66, .8, 1], [cores[0][k], cores[1][k], cores[1][k] * 1.15, cores[2][k], min(1, cores[2][k] * 1.15)]) for k in range(3)], -1) * 255
    a[..., :3] = a[..., :3] * (1 - forca) + c * forca; return Image.fromarray(a.astype("uint8"), "RGBA")

class Peca:
    def __init__(s, nome, v, vt, f, ft, w, im, ref=None, rw=None, tam=512, cortes=None):
        s.nome, s.v, s.vt, s.f, s.ft, s.w, s.im, s.tam = nome, v, vt, f, ft, w, im, tam
        s.ref, s.rw = ref, rw  # de onde vem no corpo (para o rosto mexer junto)

def veste(v, d, cor=None, forca=1.0, tex=None, tam=512, incha=0.0, contraste=1.0, cores=None, acima=None, abaixo=None, desenho=None, corta=None, forro=None, visual=None, placas=3000):
    r = le_mhclo(d); esc = []
    for k, i in (("x_scale", 0), ("y_scale", 1), ("z_scale", 2)):
        a, b, den = r.get(k, (0, 0, 0)); esc.append(abs(v[a][i] - v[b][i]) / den if den else .1)
    p = (v[r["ref"]] * r["w"][..., None]).sum(1) + r["d"] * np.array(esc)
    w = (C.pesos()[r["ref"]] * r["w"][..., None]).sum(1); w = np.clip(w, 0, None); w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
    ov, vt, f, ft = le_obj(r["obj"]); n = min(len(ov), len(p)); assert n == len(ov), (d, len(ov), len(p))
    im = textura(d, tex)
    if cor: im = pinta(im, cor, forca, contraste)
    if cores: im = degrade(im, cores, forca)
    if incha: p = p + normais(p, f) * incha
    if acima is not None or abaixo is not None:  # calça para dentro da bota, luva sem cano...
        h = C.junta(v, "l-knee")[1]; k = [i for i, q in enumerate(f) if (acima is None or max(p[x][1] for x in q) > h * acima) and (abaixo is None or min(p[x][1] for x in q) < h * abaixo)]
        f, ft = [f[i] for i in k], [ft[i] for i in k]
    if visual:
        return arma(v, d, p, w, vt, f, ft, tam, corta, forro, visual, placas), (set() if corta != "gola_baixa" else {x for x in r["apaga"] if v[x][1] < C.juntas(v)["bracoE"][0][1] - .075}) if corta else r["apaga"]
    if corta or desenho:
        import trajes
        jt = {o: a for o, (a, b) in C.juntas(v).items()}
        if corta: p, w, vt, f, ft = trajes.recorta(p, w, vt, f, ft, getattr(trajes, corta), jt)
        if desenho: im = trajes.pinta(im, p, w, vt, f, ft, getattr(trajes, desenho), jt, tam)
        if forro: p, w, vt, f, ft, im = trajes.forra(p, w, vt, f, ft, im, forro)
        q = Peca(os.path.basename(d), p, vt, f, ft, w, im, None, None, tam)
        return q, set() if corta else r["apaga"]
    return Peca(os.path.basename(d), p, vt, f, ft, w, im, r["ref"], r["w"], tam), r["apaga"]

def arma(v, d, p, w, vt, f, ft, tam, corta, forro, visual, placas):
    """roupa de herói: pano ou couro pintado com relevo e, por cima, as placas com volume"""
    import trajes, armadura as A
    from visuais import VISUAL
    vis = VISUAL[visual]; jt = {o: a for o, (a, b) in C.juntas(v).items()}; nome = os.path.basename(d); pl = None
    if corta: p, w, vt, f, ft = trajes.recorta(p, w, vt, f, ft, getattr(trajes, corta), jt)
    ims = A.pintura(p, w, vt, f, ft, jt, vis, tam, vis.get("tinta"))
    if vis["placas"]:
        q, qw, qt, qf, qft = A.ergue(p, w, vt, f, ft, jt, vis["placas"]); pl = Peca(nome + "_placas", q, qt, qf, qft, qw, ims[0], None, None, tam); pl.alvo = placas; print(nome, "placas", len(qf), flush=True)
    if forro: p, w, vt, f, ft, im = trajes.forra(p, w, vt, f, ft, ims[0], forro); ims = (im,) + tuple(ims[1:])
    pano = Peca(nome, p, vt, f, ft, w, ims[0], None, None, tam); pano.mapas = ims[1:]
    if pl: pl.mesmo = pano; pano.placas = pl
    return pano

def barba(v, cor, comp=.03, larga=1.0):
    """casca do queixo e das bochechas, com fios desenhados"""
    bv, vt, f, ft, g, grupos = C.base(); boca = C.junta(v, "mouth") - [0, .0145 * np.ptp(v[C.vgrupo("body")][:, 1]) / 1.74, 0]; alt = C.junta(v, "head-2")[1] - C.junta(v, "head")[1]; p = v.copy(); cab = C.pesos()[:, 4]
    lab = v[C.vgrupo("body")]; perto = lab[(abs(lab[:, 0]) < .003) & (abs(lab[:, 1] - boca[1]) < .006)]; z = perto[:, 2].max(); esc = np.ptp(v[C.vgrupo("body")][:, 1]) / 1.74
    d = (v - [0, boca[1], z]) / esc; olho = C.junta(v, "l-eye"); orelha = olho[2] - .085 * esc
    m = np.interp(d[:, 1], [-.075, -.06, .02, .03], [0, 1, 1, 0]) * np.interp(v[:, 2], [orelha, orelha + .02], [0, 1]) * (cab > .3)
    m *= np.interp(np.hypot(d[:, 0] / .031, (d[:, 1] + .002) / .0155), [1.0, 1.25], [0, 1])  # lábios livres
    m *= np.interp(d[:, 1] + .35 * np.maximum(0, .05 - abs(d[:, 0])) * (abs(d[:, 0]) > .03), [-1, .012, .03], [1, 1, 0]); n = normais(v, f)
    baixo = np.clip(-d[:, 1] / .05, 0, 1.2) * np.clip(1 - abs(d[:, 0]) / .07, 0, 1); p = v + n * (.0025 + .008 * m)[:, None] * esc + np.array([0, -1, .25]) * (baixo * comp * m)[:, None] * esc
    bi = grupos.index("body"); F_, T_ = [], []; uv = []
    global SOMBRA_BARBA  # barba por fazer, pintada na pele, para a borda dos fios sumir
    ms = np.interp(d[:, 1] + .5 * np.maximum(0, abs(d[:, 0]) - .04) * -1, [-.09, -.07, .002, .02], [0, 1, 1, 0]) * np.interp(v[:, 2], [orelha - .01, orelha + .02], [0, 1]) * (cab > .3) * np.interp(np.hypot(d[:, 0] / .03, (d[:, 1] + .002) / .0125), [1.15, 1.7], [0, 1])
    SOMBRA_BARBA = (cor, [([vt[k] for k in qt], float(np.mean(ms[q]))) for q, qt, gg in zip(f, ft, g) if gg == bi and max(ms[q]) > .02])
    for q, qt, gg in zip(f, ft, g):
        if gg == bi and all(m[x] > .04 for x in q): F_.append(q)
    u = np.unique([x for q in F_ for x in q]); mp = {x: i for i, x in enumerate(u)}
    uvs = np.stack([.5 + d[u, 0] * 5.2 + np.sign(d[u, 0]) * (z - v[u, 2]) / esc * 2.2, .95 + d[u, 1] * 5.5], 1); q = np.array([m[u]]).T
    rng = np.random.default_rng(3); im = np.zeros((256, 256, 4)); fio = np.asarray(Image.fromarray((rng.random((20, 256)) * 255).astype("uint8")).resize((256, 256), Image.BICUBIC)) / 255.0
    im[..., :3] = np.array(cor) * 255 * (.55 + .8 * fio[..., None]); im[..., 3] = 255; borda = np.linspace(0, 1, 256)[::-1]; im[..., 3] = np.where(fio > np.interp(np.arange(256), [0, 26, 215, 255], [.95, .1, .05, .95])[:, None], 255, 0)
    pc = Peca("barba", p[u], np.clip(uvs, .01, .99), [[mp[x] for x in q] for q in F_], [[mp[x] for x in q] for q in F_], C.pesos()[u], Image.fromarray(np.clip(im, 0, 255).astype("uint8"), "RGBA"), u[:, None].repeat(3, 1), np.tile([1.0, 0, 0], (len(u), 1)), 256); pc.alvo = 700; return pc

def tri(f): return np.array([[q[0], q[i], q[i + 1]] for q in f for i in range(1, len(q) - 1)]).reshape(-1, 3)
def normais(v, f):
    t = tri(f) if not isinstance(f, np.ndarray) else f; n = np.zeros_like(v); c = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
    for k in range(3): np.add.at(n, t[:, k], c)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)

def coberto(v, n, pecas, fora=.045, dentro=0.0):
    """vértices que ficam escondidos embaixo de outra peça"""
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    r = np.zeros(len(v), bool)
    for p in pecas:
        t = BVHTree.FromPolygons(p.v.tolist(), p.f)
        for i in np.nonzero(~r)[0]:
            a, b = Vector(v[i]), Vector(n[i])
            if t.ray_cast(a, b, fora)[0] is not None or (dentro and t.ray_cast(a, -b, dentro)[0] is not None): r[i] = True
    return r

def reduz(p, alvo_tris, proteje=None, suave=False):
    """diminui triângulos no Blender guardando UV e pesos"""
    n = sum(len(q) - 2 for q in p.f)
    if n <= alvo_tris and not suave: return p
    import bpy
    me = bpy.data.meshes.new(p.nome); me.from_pydata(p.v.tolist(), [], p.f); 
    uv = me.uv_layers.new(name="u"); uv.data.foreach_set("uv", np.array([p.vt[i] for q in p.ft for i in q]).ravel())
    ob = bpy.data.objects.new(p.nome, me); bpy.context.scene.collection.objects.link(ob)
    idx = me.attributes.new("orig", "FLOAT_VECTOR", "POINT"); idx.data.foreach_set("vector", p.v.ravel())
    for k in range(p.w.shape[1]):
        c = np.nonzero(p.w[:, k] > .004)[0]
        if len(c):
            g = ob.vertex_groups.new(name=str(k))
            for i in c: g.add([int(i)], float(p.w[i, k]), "REPLACE")
    if suave:  # solda as pontas soltas e arredonda
        m = ob.modifiers.new("w", "WELD"); m.merge_threshold = 1e-4; m = ob.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 1; alvo_tris = n
    if not suave: m = ob.modifiers.new("d", "DECIMATE"); m.ratio = alvo_tris / n; m.use_collapse_triangulate = True
    if proteje is not None:
        g = ob.vertex_groups.new(name="prot")
        for i, x in enumerate(proteje):
            if x > 0: g.add([i], float(x), "REPLACE")
        m.vertex_group = "prot"; m.vertex_group_factor = 1.0; m.invert_vertex_group = True
    dg = bpy.context.evaluated_depsgraph_get(); e = ob.evaluated_get(dg); q = e.to_mesh()
    v = np.empty(len(q.vertices) * 3); q.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
    f = [list(x.vertices) for x in q.polygons]; u = np.empty(len(q.loops) * 2); q.uv_layers[0].data.foreach_get("uv", u); u = u.reshape(-1, 2)
    ft, k = [], 0
    for x in f: ft.append(list(range(k, k + len(x)))); k += len(x)
    w = np.zeros((len(v), p.w.shape[1])); nomes = {g.index: g.name for g in ob.vertex_groups}
    for i, x in enumerate(q.vertices):
        for g in x.groups:
            if nomes[g.group] != "prot": w[i, int(nomes[g.group])] = g.weight
    w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
    r = Peca(p.nome, v, u, f, ft, w, p.im, tam=p.tam); r.antes = p; e.to_mesh_clear(); bpy.data.objects.remove(ob); return r

def leva(p, delta):
    """deslocamento do rosto para os vértices reduzidos: média dos 4 vizinhos originais"""
    o = getattr(p, "antes", p); d0 = delta if o.ref is None else (delta[o.ref] * o.rw[..., None]).sum(1)
    if o is p: return d0
    from mathutils import kdtree
    t = kdtree.KDTree(len(o.v)); [t.insert(x, i) for i, x in enumerate(o.v)]; t.balance(); r = np.zeros_like(p.v)
    for i, x in enumerate(p.v):
        l = t.find_n(x, 4); q = np.array([1 / (y[2] + 1e-5) for y in l]); r[i] = sum(d0[y[1]] * z for y, z in zip(l, q)) / q.sum()
    return r

def atlas(pecas, lado):
    """junta as texturas em uma só; UV fora de 0..1 é enrolado"""
    ordem = sorted([p for p in pecas if not hasattr(p, "mesmo")], key=lambda p: -p.tam); ims = Image.new("RGBA", (lado, lado)); extra = [Image.new("RGB", (lado, lado), c) for c in ((128, 128, 255), (255, 158, 0), (0, 0, 0))]; livres = [(0, 0, lado)]; pos = {}
    for p in ordem:
        livres.sort(key=lambda q: q[2]); q = next(q for q in livres if q[2] >= p.tam); livres.remove(q); x, y, t = q
        while t > p.tam: t //= 2; livres += [(x + t, y, t), (x, y + t, t), (x + t, y + t, t)]
        pos[id(p)] = (x, y, t); im = p.im.convert("RGBA")
        a = np.asarray(im).astype(float)
        im = im.resize((t, t), Image.LANCZOS); ims.paste(im, (x, y))
        for e, m in zip(extra, getattr(p, "mapas", ())): e.paste(m.resize((t, t), Image.LANCZOS), (x, y))
    for p in pecas:
        x, y, t = pos[id(getattr(p, "mesmo", p))]; u = p.vt.copy(); u = np.where((u < -1e-4) | (u > 1.0001), u - np.floor(u), u); m = .75 / t; u = np.clip(u, m, 1 - m)
        p.uv = np.stack([(x + u[:, 0] * t) / lado, (y + (1 - u[:, 1]) * t) / lado], 1)
    ims.extra = extra; return ims

SOLTA = {}
def malha(pecas, formas=None):
    """junta peças em vértices únicos (posição+uv)"""
    P, N, U, J, W, I, F = [], [], [], [], [], [], {k: [] for k in (formas or {})}; base = 0; PANO = []
    for p in pecas:
        n = normais(p.v, p.f); mapa = {}; idx = []; quem = []
        for q, qt in zip(p.f, p.ft):
            c = []
            for a, b in zip(q, qt):
                if (a, b) not in mapa: mapa[(a, b)] = len(quem); quem.append((a, b))
                c.append(mapa[(a, b)])
            for i in range(1, len(c) - 1): idx.append([c[0], c[i], c[i + 1]])
        quem = np.array(quem); P.append(p.v[quem[:, 0]]); N.append(n[quem[:, 0]]); U.append(p.uv[quem[:, 1]])
        w = p.w[quem[:, 0]]; o = np.argsort(-w, 1)[:, :4]; x = np.take_along_axis(w, o, 1); x /= x.sum(1, keepdims=True); J.append(o); W.append(x)
        for k in F: F[k].append(leva(p, formas[k])[quem[:, 0]])
        PANO.append(np.clip((.98 - p.v[quem[:, 0], 1]) / .8, 0, 1) if re.search("robe|kimono", p.nome) else np.zeros(len(quem))); I.append(np.array(idx) + base); base += len(quem)
    SOLTA[base] = np.concatenate(PANO)  # quanto a barra do casaco balança
    r = [np.concatenate(x) for x in (P, N, U, J, W, I)]; return r + [{k: np.concatenate(x) for k, x in F.items()}]

def alinha(d):
    """giro que leva 'para baixo' até a direção d"""
    a = np.array([0, -1.0, 0]); d = d / np.linalg.norm(d); c = np.cross(a, d); s = np.dot(a, d); K = np.array([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]])
    return np.eye(3) + K + K @ K / (1 + s)

PAIS = {"quadril": None, "tronco": "quadril", "peito": "tronco", "pescoco": "peito", "cabeca": "pescoco"}
for l in "ED": PAIS.update({"ombro" + l: "peito", "braco" + l: "ombro" + l, "ante" + l: "braco" + l, "mao" + l: "ante" + l, "dedos" + l: "mao" + l, "pontas" + l: "dedos" + l, "polegar" + l: "mao" + l,
                            "coxa" + l: "quadril", "canela" + l: "coxa" + l, "pe" + l: "canela" + l, "bico" + l: "pe" + l})
RETOS = ("braco", "ante", "mao", "dedos", "pontas", "polegar", "coxa", "canela")

def glb(saida, corpo_m, rosto_m, cabelo_m, tex, tex_cab, jt, extra):
    import base64
    buf = bytearray(); vis, acc = [], []
    def poe(a, tipo, comp, alvo=None, mm=False):
        while len(buf) % 4: buf.append(0)
        b = a.tobytes(); v = {"buffer": 0, "byteOffset": len(buf), "byteLength": len(b)}
        if alvo: v["target"] = alvo
        vis.append(v); buf.extend(b); x = {"bufferView": len(vis) - 1, "componentType": comp, "count": len(a), "type": tipo}
        if mm: x["min"], x["max"] = a.min(0).tolist(), a.max(0).tolist()
        acc.append(x); return len(acc) - 1
    R, pos = {}, {}
    for o in C.OSSOS: a, b = jt[o]; pos[o] = a; R[o] = alinha(b - a) if o.startswith(RETOS) else np.eye(3)
    nos = []; inv = []
    def quat(m):
        w = math.sqrt(max(0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2; return [(m[2, 1] - m[1, 2]) / (4 * w), (m[0, 2] - m[2, 0]) / (4 * w), (m[1, 0] - m[0, 1]) / (4 * w), w]
    neutro = {}
    for o in C.OSSOS:
        p = PAIS[o]; Rl = R[o] if p is None else R[p].T @ R[o]; t = pos[o] if p is None else R[p].T @ (pos[o] - pos[p]); neutro[o] = [round(float(x), 4) for x in t]
        nos.append({"name": o, "translation": t.tolist(), "rotation": quat(Rl), "children": [C.OSSOS.index(q) for q in C.OSSOS if PAIS[q] == o]})
        m = np.eye(4); m[:3, :3] = R[o].T; m[:3, 3] = -R[o].T @ pos[o]; inv.append(m.T.ravel())
    for n in nos:
        if not n["children"]: del n["children"]
    ib = poe(np.array(inv, dtype="<f4"), "MAT4", 5126)
    ims, texs = [], []
    for im, q in ((tex, 88), (tex_cab, 88)):
        o = io.BytesIO(); im.save(o, "PNG", optimize=False)
        while len(buf) % 4: buf.append(0)
        vis.append({"buffer": 0, "byteOffset": len(buf), "byteLength": o.tell()}); buf.extend(o.getvalue()); ims.append({"bufferView": len(vis) - 1, "mimeType": "image/png", "name": ["pele", "cabelo"][len(ims)]}); texs.append({"source": len(ims) - 1})
    mats = [{"name": "corpo", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": .78}},
            {"name": "cabelo", "alphaMode": "MASK", "alphaCutoff": .42, "doubleSided": True, "pbrMetallicRoughness": {"baseColorTexture": {"index": 1}, "metallicFactor": 0, "roughnessFactor": .6}}]
    malhas = []; ks = len(C.OSSOS)
    for nome, m, mt in (("corpo", corpo_m, 0), ("rosto", rosto_m, 0), ("cabelo", cabelo_m, 1)):
        P, N, U, J, W, I, F = m; f4 = lambda a: a.astype("<f4")
        pr = {"attributes": {"POSITION": poe(f4(P), "VEC3", 5126, 34962, True), "NORMAL": poe(f4(N), "VEC3", 5126, 34962), "TEXCOORD_0": poe(f4(U), "VEC2", 5126, 34962), "JOINTS_0": poe(J.astype("<u2"), "VEC4", 5123, 34962), "WEIGHTS_0": poe(f4(W), "VEC4", 5126, 34962)},
              "indices": poe(I.astype("<u4").ravel(), "SCALAR", 5125, 34963), "material": mt}
        if nome == "corpo": c = SOLTA[len(P)]; pr["attributes"]["COLOR_0"] = poe(f4(np.stack([c, c, c, c * 0 + 1], 1)), "VEC4", 5126, 34962)
        me = {"name": nome, "primitives": [pr]}
        if F:
            pr["targets"] = []
            for k, d in F.items():
                pr["targets"].append({"POSITION": poe(f4(d), "VEC3", 5126, 34962, True)})
            me["extras"] = {"targetNames": list(F)}
        malhas.append(me); nos.append({"name": nome, "mesh": len(malhas) - 1, "skin": 0})
    g = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0, ks, ks + 1, ks + 2]}], "nodes": nos, "meshes": malhas, "materials": mats, "textures": texs, "images": ims,
         "skins": [{"joints": list(range(ks)), "inverseBindMatrices": ib, "skeleton": 0}], "accessors": acc, "bufferViews": vis, "buffers": [{"byteLength": len(buf)}]}
    js = json.dumps(g).encode(); js += b" " * (-len(js) % 4); 
    while len(buf) % 4: buf.append(0)
    open(saida, "wb").write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(buf)) + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(buf), 0x004E4942) + bytes(buf))
    return neutro

def faz(nome, r, pasta):
    cv = {k: r[k] for k in ("genero", "idade", "musculo", "peso", "altura", "proporcao", "raca", "busto", "detalhes") if k in r}
    v = C.molda(**cv); bv, vt, f, ft, g, grupos = C.base(); corpo_ids = C.vgrupo("body")
    k = r.get("metros", 1.74) / np.ptp(v[corpo_ids][:, 1]); v = v * k
    U = f"{C.ALVOS}/expression/units/caucasian"
    def forma(l): return sum(C.alvo("expression/units/caucasian/" + n) * w for n, w in l) * .1 * k
    formas = {"pisca": forma([("eye-left-closure", 1), ("eye-right-closure", 1)]), "fala": forma([("mouth-open", .55)]), "sorri": forma([("mouth-corner-puller", .8)]), "bravo": forma([("eyebrows-left-down", .9), ("eyebrows-right-down", .9)])}
    for q in formas.values(): q *= VIRA
    r.setdefault("expr", [("mouth-corner-puller", .28), ("eyebrows-left-up", .12), ("eyebrows-right-up", .12)])
    if "expr" in r: v = v + forma(r["expr"])
    # roupas
    opacas, apaga, alfa = [], set(), []
    for it in r["roupas"]:
        it = dict(it); d = acha(it.pop("n")); tris = it.pop("tris", 2200); some = it.pop("apaga", True); so_alfa = it.pop("alfa", False); sob_ = it.pop("sob", False)
        p, a = veste(v, d, **it); p.alvo = tris; p.sob = sob_; (alfa if so_alfa else opacas).append(p)
        if hasattr(p, "placas"): p.placas.sob = False; opacas.append(p.placas)
        if some: apaga |= a
    c = dict(r["cabelo"]); ct = c.pop("tris", 2600); sv = c.pop("suave", False); cab, _ = veste(v, acha(c.pop("n")), **({"tam": 1024} | c)); cab.alvo = ct; cab.suave = sv
    if r.get("sem_cabelo"): cab = None
    sob, _ = veste(v, acha(r.get("sobrancelha", "eyebrow001")), cor=r.get("cor_sob", r["cabelo"].get("cor")), tam=256); sob.alvo = 300
    cil, _ = veste(v, acha(r.get("cilios", "eyelashes02")), tam=256); cil.alvo = 200
    olho, _ = veste(v, f"{PAC}/makehuman_system_assets/eyes/low-poly", tam=256); olho.im = textura(f"{PAC}/makehuman_system_assets/eyes/materials", r["olho"] + "_eye"); olho.alvo = 400
    alfa += [p for p in (cab, sob, cil) if p]
    if "barba" in r:
        b_ = barba(v, *r["barba"])
        if not r.get("rala"): alfa.append(b_)
    # pele: rosto separado do corpo, sem o que a roupa esconde
    pele = textura(acha(r["pele"]))
    if r.get("sombra"):
        from PIL import ImageDraw as _D
        cb, fs_ = SOMBRA_BARBA; W0, H0 = pele.size; mk = Image.new("L", pele.size); dd = _D.Draw(mk)
        for q, x in fs_: dd.polygon([(a * W0, (1 - b) * H0) for a, b in q], fill=int(255 * min(1, x)))
        k = np.asarray(mk.filter(ImageFilter.GaussianBlur(W0 / 260))).astype(float)[..., None] / 255 * .62; a = np.asarray(pele).astype(float); rr = np.random.default_rng(5).random((H0, W0, 1)) * .5 + .75
        a[..., :3] = a[..., :3] * (1 - k) + np.array(cb) * 255 * rr * k; pele = Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA")
    if "tom" in r:
        a = np.asarray(pele).astype(float); m_ = np.median(a[..., :3].reshape(-1, 3), 0); b_ = np.asarray(pele.convert("RGB").filter(ImageFilter.GaussianBlur(pele.size[0] / 90))).astype(float)
        a[..., :3] = b_ + (a[..., :3] - b_) * 1.7; l_ = a[..., :3] @ np.array([.3, .59, .11]); a[..., :3] = l_[..., None] * .22 + a[..., :3] * .78  # poros e marcas mais fortes, cor menos boneca
        a[..., :3] = np.clip(a[..., :3] * (np.clip(l_ / max(1, m_ @ np.array([.3, .59, .11])), .2, 1.4) ** .5)[..., None] * np.array(r["tom"]), 0, 255); pele = Image.fromarray(a.astype("uint8"), "RGBA")
    bi = grupos.index("body"); cabeca = C.pesos()[:, C.OSSOS.index("cabeca")] > .35
    nb = normais(v, [q for q, gg in zip(f, g) if gg == bi]); cob = np.zeros(len(v), bool); ids = corpo_ids[C.pesos()[corpo_ids, 4] < .5]
    cob[ids] = coberto(v[ids], nb[ids], opacas, .05, .014); apaga = {x for x in apaga if x < 13380 and C.pesos()[x, 4] < .5} | set(np.nonzero(cob)[0].tolist())
    for p in opacas:
        o = [q for q in opacas if q is not p]; c_ = coberto(p.v, normais(p.v, p.f), [q for q in o if not (q.sob and not p.sob)], .035, .02 if p.sob else 0.0) if o else np.zeros(len(p.v), bool)
        k_ = [i for i, q in enumerate(p.f) if not all(c_[x] for x in q)]; p.f, p.ft = [p.f[i] for i in k_], [p.ft[i] for i in k_]
    F = {0: ([], []), 1: ([], [])}
    for q, qt, gg in zip(f, ft, g):
        if gg != bi or all(x in apaga for x in q): continue
        h = all(cabeca[x] for x in q); F[int(h)][0].append(q); F[int(h)][1].append(qt)
    def recorta(par, nm, pele=pele):
        fs, fts = par; u = np.unique([x for q in fs for x in q]); m = {x: i for i, x in enumerate(u)}
        p = Peca(nm, v[u], vt, [[m[x] for x in q] for q in fs], fts, C.pesos()[u], pele, u[:, None].repeat(3, 1), np.tile([1.0, 0, 0], (len(u), 1)), r.get("pele_tam", 1024)); return p
    from PIL import ImageDraw  # a textura só guarda a pele que aparece
    msk = Image.new("L", pele.size); dr = ImageDraw.Draw(msk); W_, H_ = pele.size
    for par in F.values():
        for qt in par[1]: dr.polygon([(vt[i][0] * W_, (1 - vt[i][1]) * H_) for i in qt], fill=255)
    msk = msk.filter(ImageFilter.MaxFilter(9)); med = Image.new("RGBA", pele.size, tuple(int(x) for x in np.median(np.asarray(pele)[np.asarray(msk) > 0], 0))); med.paste(pele, (0, 0), msk); pele = med
    ros, cor = recorta(F[1], "rosto", pele), recorta(F[0], "corpo", pele) if F[0][0] else None
    borda = None
    pecas_c = ([cor] if cor else []) + opacas; q = r.get("qualidade", 1.0)
    if cor: cor.alvo = 2600
    ros.alvo = 4200
    red = lambda p: reduz(p, int(p.alvo * q), None, getattr(p, 'suave', False))
    def leve(p):
        q = red(p)
        for k in ("mapas",):
            if hasattr(p, k): setattr(q, k, getattr(p, k))
        q.velha = p; return q
    pecas_c = [leve(p) for p in pecas_c]
    for p in pecas_c:
        if hasattr(p.velha, "mesmo"): p.mesmo = next(q for q in pecas_c if q.velha is p.velha.mesmo)
    ros = red(ros); olho = red(olho); alfa = [red(p) for p in alfa]
    ims = [ros] + pecas_c + [olho]
    for p in pecas_c:
        if p.nome == "corpo": pass
    # pele do corpo usa o mesmo pedaço do atlas do rosto
    comp = [p for p in ims if p.nome != "corpo"]; lado = r.get("atlas", 2048); tex = atlas(comp, lado)
    pc = [p for p in pecas_c if p.nome == "corpo"]
    if pc:
        t = ros.tam; atlas_pos = ros.uv; pc[0].im = ros.im; x0 = _origem(ros, lado); u = np.clip(pc[0].vt, .5 / t, 1 - .5 / t); pc[0].uv = np.stack([(x0[0] + u[:, 0] * t) / lado, (x0[1] + (1 - u[:, 1]) * t) / lado], 1)
    tc = atlas(alfa, r.get("atlas_cabelo", 1024 if max(p.tam for p in alfa) < 1024 else 2048))
    fundo = np.asarray(tex.convert("RGBA")).copy(); fundo[..., 3] = 255
    for p in pecas_c + [ros, olho] + alfa: p.v = p.v * VIRA; 
    for p in [ros, olho] + alfa:
        if hasattr(p, "antes"): p.antes.v = p.antes.v * VIRA
    jt = {o: (a * VIRA, b * VIRA) for o, (a, b) in C.juntas(v).items()}
    mc, mr, mh = malha(pecas_c), malha([ros, olho], formas), malha(alfa, formas)
    sai = f"{pasta}/{nome}.glb"; reduz_tex = r.get("reduz_tex", 1024)
    tx = Image.fromarray(fundo).convert("RGB"); tx = tx.resize((reduz_tex, reduz_tex), Image.LANCZOS) if tx.width > reduz_tex else tx
    if any(hasattr(p, "mapas") for p in pecas_c):
        for k, (e, l) in enumerate(zip(tex.extra, (r.get("lado_relevo", 1024), 1024, 512))): e.resize((l, l), Image.LANCZOS).save(f"{pasta}/{nome}_{('relevo', 'metal', 'luz')[k]}.png")
    tc = sangra(tc); lc = r.get("tex_cabelo", 512); tc = tc.resize((lc, lc), Image.LANCZOS)
    neutro = glb(sai, mc, mr, mh, tx, tc, jt, {})
    topo = max(p.v[:, 1].max() for p in [ros] + alfa)
    print(nome, "tris", [len(m[5]) for m in (mc, mr, mh)], "KB", os.path.getsize(sai) // 1024, "topo", round(topo, 2), "quadril", neutro["quadril"], flush=True); return neutro

def _origem(p, lado):
    t = p.tam; u = np.clip(p.vt[0], .75 / t, 1 - .75 / t); return (round(p.uv[0, 0] * lado - u[0] * t), round(p.uv[0, 1] * lado - (1 - u[1]) * t))

def sangra(im):
    """espalha a cor do cabelo por baixo do transparente, para não aparecer borda clara"""
    a = np.asarray(im).astype(float); al = a[..., 3:] / 255; cor = a[..., :3] * al; w = al.copy(); s = 1
    pre = Image.fromarray(np.concatenate([cor, al * 255], 2).astype("uint8"), "RGBA"); fim, fw = cor.copy(), w.copy()
    for r in (2, 6, 18):
        b = np.asarray(pre.filter(ImageFilter.GaussianBlur(r))).astype(float); k = (1 - np.clip(fw * 4, 0, 1)); fim += b[..., :3] * k; fw += b[..., 3:] / 255 * k
    a[..., :3] = np.clip(fim / np.maximum(fw, 1e-3), 0, 255); return Image.fromarray(a.astype("uint8"), "RGBA")

if __name__ == "__main__":
    from receitas import RECEITAS
    from herois import HEROIS
    RECEITAS = RECEITAS | HEROIS
    pasta = sys.argv[1]; os.makedirs(pasta, exist_ok=True)
    for n in sys.argv[2:]: json.dump(faz(n, RECEITAS[n], pasta), open(f"{pasta}/{n}.json", "w"))
