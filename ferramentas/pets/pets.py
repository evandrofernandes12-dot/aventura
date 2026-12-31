"""Faz os quatro pets (morcego, coruja, águia e fênix): corpo esculpido, coberto pena por pena (ou tufo por tufo de pelo), preso no esqueleto e gravado em .glb.
Uso: python ferramentas/pets/pets.py assets/pets     (precisa de numpy, scipy, scikit-image e fast-simplification). Frente = -Z, metros.
Três materiais: "pele" (corpo por baixo; UV e UV2.x = posição de repouso; alfa = sombra), "pena" (cartões; UV = pela largura e pelo comprimento, UV2 = semente e
tipo: 0..9 barras da pena, 10 = pelo; alfa = sombra) e "duro" (bico, garra e olho; alfa = aspereza)."""
import sys, json, struct
import numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates
from skimage.measure import marching_cubes
from fast_simplification import simplify
V = lambda *a: np.array(a, float)
rng = np.random.default_rng(7)
_g = gaussian_filter(rng.standard_normal((48, 48, 48)), 1.0, mode="wrap"); _g /= _g.std()


def ruido(p, f, eixo=(1, 1, 1)):
    """ruído suave; eixo < 1 estica os pelos naquela direção"""
    q = (p * np.array(eixo) * f).T
    return map_coordinates(_g, q, order=1, mode="grid-wrap")


class Bicho:
    def __init__(s): s.ossos = []; s.sup = {0: [], 1: [], 2: []}
    def osso(s, nome, pai, pos): s.ossos.append((nome, pai, V(*pos))); return len(s.ossos) - 1
    def id(s, nome): return [o[0] for o in s.ossos].index(nome)

    def molda(s, pecas, res, k=.03, relevo=None, pinta=None, sup=0, tau=None, fica=.34, alfa=1.):
        """pecas = [(tipo, dados, cor, osso)]; tudo se funde com raio k; cor e peso vêm das peças mais próximas"""
        lo = np.min([_caixa(p)[0] for p in pecas], 0) - .05 - k
        hi = np.max([_caixa(p)[1] for p in pecas], 0) + .05 + k
        n = np.ceil((hi - lo) / res).astype(int) + 1
        G = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * res for i in range(3)], indexing="ij"), -1).reshape(-1, 3)
        def campo(q):
            d = np.full(len(q), 9.)
            for p in pecas:
                e = _dist(p, q); h = np.clip(.5 + .5 * (d - e) / k, 0, 1); d = d * (1 - h) + e * h - k * h * (1 - h)
            return d + (relevo(q) if relevo else 0)
        v, t, _, _ = marching_cubes(campo(G).reshape(n), 0, spacing=(res,) * 3); v = v + lo
        if len(t) > 150: v, t = simplify(v.astype('f'), t.astype(np.int32), 1 - max(fica, 120 / len(t))); v = v.astype(float)
        e = res * .4; N = np.stack([campo(v + e * np.eye(3)[i]) - campo(v - e * np.eye(3)[i]) for i in range(3)], 1); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9
        a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
        if (np.einsum("ij,ij->i", np.cross(b - a, c - a), N[t[:, 0]]) > 0).mean() < .5: t = t[:, ::-1]
        D = np.stack([_dist(p, v) for p in pecas], 1); D -= D.min(1, keepdims=True); tau = tau or k * .6
        W = np.exp(-D / tau); W /= W.sum(1, keepdims=True); C = W @ np.array([p[2] for p in pecas], float)
        P = np.zeros((len(v), len(s.ossos))); W2 = np.exp(-D / (tau * 1.5))
        for i, p in enumerate(pecas): P[:, p[3]] += W2[:, i]
        if pinta: C = pinta(v, C, N)
        s.junta(v, N, C, P, t, sup, alfa); return v, N, P / P.sum(1, keepdims=True), t

    def junta(s, v, n, c, P, t, sup=0, alfa=1., uv=None, uv2=None):
        if uv is None: uv, uv2 = v[:, :2], np.stack([v[:, 2], n[:, 0]], 1)
        s.sup[sup].append((v, n, np.column_stack([np.clip(c, 0, 1), np.broadcast_to(np.asarray(alfa, float), len(v))]), P, t, uv, uv2))

    def pena(s, base, dire, normal, comp, larg, cor, peso, barras=0, curva=.12, nu=4, fundo=.45, pele=None):
        """cartão com a pena desenhada pelo shader; cor = (raiz, ponta); peso = índice do osso ou vetor de pesos"""
        dire = dire / np.linalg.norm(dire); normal = normal - dire * (normal @ dire); normal /= np.linalg.norm(normal) + 1e-9; lado = np.cross(dire, normal)
        v, c, n, uv, A = [], [], [], [], []
        for i in range(nu):
            u = i / (nu - 1); m = base + dire * comp * u - normal * curva * comp * u * u
            for x in (-1, 0, 1): v.append(m + lado * x * larg * .5 - normal * abs(x) * .10 * larg); c.append(cor[0] * (1 - u) + cor[1] * u); n.append(normal + lado * x * .35 + dire * curva * u); uv.append((x * .5 + .5, u)); A.append(fundo + (1 - fundo) * min(1, u * 1.5))
        v, c, n = map(np.array, (v, c, n))
        if pele is not None: # assenta por cima do corpo: nenhuma pena afunda
            arv, pv, pn, alto = pele; q = arv.query(v)[1]; h = np.einsum('ij,ij->i', v - pv[q], pn[q]); quer = alto * (.12 + .75 * np.array(uv)[:, 1]); v = v + pn[q] * np.maximum(0, quer - h)[:, None]; n = n * .5 + pn[q]
        n /= np.linalg.norm(n, axis=1, keepdims=True); T = []
        for i in range(nu - 1):
            for k in range(2): a = i * 3 + k; T += [(a, a + 1, a + 3), (a + 1, a + 4, a + 3)]
        P = np.zeros((len(v), len(s.ossos)))
        if isinstance(peso, (int, np.integer)): P[:, peso] = 1
        else: P[:, :len(peso)] = peso
        s.junta(v, n, c, P, np.array(T), 1, np.array(A), np.array(uv), np.tile([rng.uniform(0, 1), barras], (len(v), 1)))

    def cobre(s, malha, passo, fluxo, cor, comp=2.6, larg=1.7, barras=0, ergue=.2, curva=.12, onde=None, nu=4):
        """espalha penas (ou tufos) por cima de uma malha esculpida, no sentido de fluxo(p, n)"""
        v, N, P, t = malha; q = v[t]; area = np.linalg.norm(np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]), axis=1); e = rng.choice(len(t), 9000, p=area / area.sum()); w = rng.dirichlet((1, 1, 1), 9000)[:, :, None]; v, N, P = ((x[t[e]] * w).sum(1) for x in (v, N, P)); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9 # sorteia lugares na pele inteira
        ordem = rng.permutation(len(v)); r = np.array([passo(p) for p in v]); arv = cKDTree(v); livre = np.ones(len(v), bool); usados = 0
        if onde is not None: livre &= np.array([onde(p, n) for p, n in zip(v, N)])
        for i in ordem:
            if not livre[i]: continue
            livre[arv.query_ball_point(v[i], r[i])] = False
            f = fluxo(v[i], N[i]) + rng.normal(0, .10, 3); f = f - N[i] * (f @ N[i])
            if np.linalg.norm(f) < 1e-3: continue
            f /= np.linalg.norm(f); k = rng.uniform(.85, 1.2); cc = cor(v[i], N[i]); cc = cc if isinstance(cc, tuple) else (cc * .75, cc); q = rng.uniform(.82, 1.15)
            s.pena(v[i] - N[i] * r[i] * .15, f + N[i] * ergue, N[i], r[i] * comp * k, r[i] * larg * k, (cc[0] * q, cc[1] * q), P[i], barras, curva, nu, .5, (arv, v, N, r[i] * .30)); usados += 1
        return usados

    def olho(s, c, r, frente, iris, osso, pupila=.42, tampa=.8):
        """globo brilhante com íris raiada; tampa = até onde vai a íris"""
        f = np.array(frente, float); f /= np.linalg.norm(f); a = np.cross(f, V(0, 1, 0)); a /= np.linalg.norm(a); b = np.cross(a, f); v, C, T = [], [], []
        for i in range(13):
            t = i / 12 * np.pi * .62
            for k in range(20):
                p = k / 20 * 2 * np.pi; d = f * np.cos(t) + (a * np.cos(p) + b * np.sin(p)) * np.sin(t); v.append(d); q = np.sin(t) if t < np.pi / 2 else 1; q /= tampa
                C.append(V(.006, .006, .008) if q < pupila else iris * (.55 + .5 * rng.uniform()) * (1.15 - .55 * q) if q < .93 else V(.02, .015, .012))
        for i in range(12):
            for k in range(20): x, y = i * 20 + k, i * 20 + (k + 1) % 20; T += [(x, y, x + 20), (y, y + 20, x + 20)]
        v, C, T = np.array(v), np.array(C), np.array(T); W = np.zeros((len(v), len(s.ossos))); W[:, osso] = 1
        if (np.einsum("ij,ij->i", np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]]), v[T[:, 0]]) > 0).mean() < .5: T = T[:, ::-1]
        s.junta(V(*c) + v * r, v, C, W, T, 2, .04)

    def grava(s, arq):
        dados, vis, acc, prim = bytearray(), [], [], []
        def poe(x, tipo, mm=False):
            while len(dados) % 4: dados.append(0)
            vis.append({"buffer": 0, "byteOffset": len(dados), "byteLength": x.nbytes}); dados.extend(x.tobytes())
            a = {"bufferView": len(vis) - 1, "componentType": {"f": 5126, "H": 5123, "B": 5121}[x.dtype.char], "count": len(x), "type": tipo}
            if mm: a["min"], a["max"] = x.min(0).tolist(), x.max(0).tolist()
            if x.dtype.char == "B" and tipo == "VEC4" and x is cor8: a["normalized"] = True
            acc.append(a); return len(acc) - 1
        tris = 0
        for q in (0, 1, 2):
            if not s.sup[q]: continue
            o = 0; T = []
            for p in s.sup[q]: T.append(p[4] + o); o += len(p[0])
            v, n, c, P, uv, uv2 = (np.concatenate([p[i] for p in s.sup[q]]) for i in (0, 1, 2, 3, 5, 6)); t = np.concatenate(T); tris += len(t); assert len(v) < 65535
            J = np.argsort(-P, 1)[:, :4]; W = np.take_along_axis(P, J, 1); W[W < .02 * W[:, :1]] = 0; W /= W.sum(1, keepdims=True); J[W == 0] = 0
            cor8 = np.round(np.clip(c, 0, 1) * 255).astype("B")
            prim.append({"material": q, "attributes": {"POSITION": poe(v.astype("f"), "VEC3", True), "NORMAL": poe(n.astype("f"), "VEC3"), "COLOR_0": poe(cor8, "VEC4"), "TEXCOORD_0": poe(uv.astype("f"), "VEC2"), "TEXCOORD_1": poe(uv2.astype("f"), "VEC2"), "JOINTS_0": poe(J.astype("B"), "VEC4"), "WEIGHTS_0": poe(W.astype("f"), "VEC4")}, "indices": poe(t.reshape(-1).astype("H"), "SCALAR")})
        M = np.tile(np.eye(4), (len(s.ossos), 1, 1)); M[:, 3, :3] = [-o[2] for o in s.ossos]; ibm = poe(M.astype("f").reshape(-1, 16), "MAT4")
        nos = [{"name": n, "translation": (p - (s.ossos[pai][2] if pai >= 0 else 0)).tolist(), "children": [i for i, o in enumerate(s.ossos) if o[1] == k]} for k, (n, pai, p) in enumerate(s.ossos)]
        for n in nos:
            if not n["children"]: n.pop("children")
        nos.append({"name": "malha", "mesh": 0, "skin": 0})
        j = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0, len(nos) - 1]}], "nodes": nos, "meshes": [{"primitives": prim}], "materials": [{"name": x} for x in ("pele", "pena", "duro")],
             "skins": [{"joints": list(range(len(s.ossos))), "inverseBindMatrices": ibm, "skeleton": 0}], "accessors": acc, "bufferViews": vis, "buffers": [{"byteLength": len(dados)}]}
        while len(dados) % 4: dados.append(0)
        j["buffers"][0]["byteLength"] = len(dados); t = json.dumps(j, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
        open(arq, "wb").write(struct.pack("<III", 0x46546C67, 2, 28 + len(t) + len(dados)) + struct.pack("<II", len(t), 0x4E4F534A) + t + struct.pack("<II", len(dados), 0x004E4942) + dados)
        print(arq, tris, "triângulos", (28 + len(t) + len(dados)) // 1024, "KB")


def _caixa(p):
    t, d = p[0], p[1]
    if t == "o": r = max(d[2], d[3]); return np.minimum(d[0], d[1]) - r, np.maximum(d[0], d[1]) + r
    r = max(d[1]); return d[0] - r, d[0] + r
def _dist(p, q):
    t, d = p[0], p[1]
    if t == "o": # membro de a até b com raios ra e rb
        a, b, ra, rb = d; ba = b - a; h = np.clip((q - a) @ ba / (ba @ ba + 1e-12), 0, 1); return np.linalg.norm(q - a - h[:, None] * ba, axis=1) - (ra + (rb - ra) * h)
    c, r = d[0], np.array(d[1]); x = q - c # bola achatada, com giro opcional em X (graus)
    if len(d) > 2:
        a = np.radians(d[2]); y, z = x[:, 1].copy(), x[:, 2].copy(); x = np.stack([x[:, 0], y * np.cos(a) + z * np.sin(a), -y * np.sin(a) + z * np.cos(a)], 1)
    k0 = np.linalg.norm(x / r, axis=1); k1 = np.linalg.norm(x / r ** 2, axis=1); return np.where(k1 > 1e-9, k0 * (k0 - 1) / (k1 + 1e-9), -r.min())
def O(a, b, ra, rb, cor, osso): return ("o", (V(*a), V(*b), ra, rb), cor, osso)
def B(c, r, cor, osso, giro=None): return ("b", (V(*c), r) + ((giro,) if giro is not None else ()), cor, osso)


def plano(v): return v / (np.linalg.norm(v) + 1e-9)


def ave(tipo):
    """asas abertas no plano do corpo, penas apontando para o rabo (o corpo deita no voo)"""
    cor = tipo == "coruja"; fogo = tipo == "fenix"; b = Bicho(); o = b.osso
    # costas claras, costas escuras, barriga, cabeça, ponta das asas, bico, pata, íris
    costa, escuro, barriga, cabeca, ponta, bico, pata, iris = {
        "coruja": (V(.33, .27, .20), V(.17, .135, .105), V(.47, .42, .34), V(.35, .29, .22), V(.32, .27, .21), V(.16, .15, .13), V(.42, .38, .30), V(.80, .62, .10)),
        "aguia": (V(.30, .235, .185), V(.17, .135, .115), V(.27, .21, .165), V(.43, .42, .395), V(.19, .155, .135), V(.52, .39, .15), V(.50, .39, .17), V(.72, .66, .36)),
        "fenix": (V(.29, .13, .085), V(.14, .075, .06), V(.37, .17, .09), V(.33, .14, .08), V(.17, .08, .06), V(.13, .10, .09), V(.17, .12, .09), V(1., .48, .06))}[tipo]
    if cor: H, cy, W, npr = .445, .25, .33, 10
    else: H, cy, W, npr = .575, .33, .46, 10
    raiz = o("corpo", -1, (0, cy, 0)); cab = o("cabeca", 0, (0, H - .07, -.01)); rab = o("rabo", 0, (0, cy - (.15 if cor else .19), .045))
    oy = cy + (.09 if cor else .12); asas = []
    for s, l in ((-1, "E"), (1, "D")): a = o("asa" + l, 0, (s * .075, oy, .02)); asas.append((s, a, o("ponta" + l, a, (s * (.075 + W * .95), oy + (.05 if cor else .075), .02))))
    pes = o("pes", 0, (0, cy - (.13 if cor else .17), -.03)); bic = o("bico", cab, (0, H, -.09))
    # corpo por baixo das penas
    if cor: P = [O((0, .16, .015), (0, .33, -.005), .075, .098, costa * .8, raiz), B((0, .27, -.03), (.088, .11, .075), barriga * .8, raiz), O((0, .33, .0), (0, .41, -.01), .092, .088, costa * .8, cab)]
    else: P = [O((0, .16, .02), (0, .36, -.015), .060, .098, costa * .8, raiz), B((0, .37, -.03), (.092, .10, .082), barriga * .8, raiz), O((0, .42, -.015), (0, .525, -.02), .078, .050, cabeca * .8, cab)]
    for s in (-1, 1): P += [O((s * .045, cy - .10, -.025), (s * .05, cy - (.175 if cor else .22), -.045), .042, .019, barriga * .5, pes)]
    corpo = b.molda(P, .0095, .03, fica=.5, alfa=.75)
    # cabeça
    if cor: C0 = [B((0, H, -.005), (.108, .092, .092), cabeca * .8, cab), B((-.043, H - .008, -.060), (.052, .058, .034), barriga * .8, cab), B((.043, H - .008, -.060), (.052, .058, .034), barriga * .8, cab), O((0, H + .035, -.080), (0, H - .02, -.098), .013, .012, cabeca * .8, cab)]
    else: C0 = [B((0, H, -.030), (.050, .046, .062), cabeca * .8, cab), O((0, H - .005, -.055), (0, H - .008, -.092), .036, .026, cabeca * .8, cab), O((0, H - .03, .0), (0, H - .08, .01), .048, .056, cabeca * .8, cab)] + [O((s * .036, H + .020, -.080), (s * .040, H + .018, -.035), .010, .012, cabeca * .8, cab) for s in (-1, 1)]
    cabe = b.molda(C0, .0065, .014, fica=.7, alfa=.75)
    # olhos fundos, debaixo da sobrancelha
    for s in (-1, 1):
        if cor: ce, fr, r = V(s * .043, H - .001, -.083), V(s * .22, .0, -1), .0185
        else: ce, fr, r = V(s * .0385, H + .006, -.066), V(s * 1., .02, -.62), .0112
        b.olho(ce, r, fr, iris, cab, .50 if cor else .42)
        if not cor: b.molda([O(ce + V(s * .003, .012, -.013), ce + V(s * .006, .0115, .013), .0045, .005, cabeca * .55, cab)], .003, .003, sup=2, alfa=.8) # sobrancelha dura
        n = 18 # pálpebra escura
        b.molda([O(ce + (plano(np.cross(fr, V(0, 1, 0))) * np.cos(x) + V(0, 1, 0) * np.sin(x)) * r * .98 + plano(fr) * r * .30, ce + (plano(np.cross(fr, V(0, 1, 0))) * np.cos(x + .35) + V(0, 1, 0) * np.sin(x + .35)) * r * .98 + plano(fr) * r * .30, r * .16, r * .16, V(.035, .03, .028), cab) for x in np.arange(n) * 2 * np.pi / n], r * .16, .001, sup=2, alfa=.6)
    # bico em gancho
    y, z = (H - .022, -.093) if cor else (H - .008, -.088); k = .62 if cor else 1.
    if not cor: b.molda([O((0, y + .002, z), (0, y, z - .012), .0195, .0175, V(.55, .42, .16) if tipo == "aguia" else bico * 1.5, cab)], .004, .01, sup=2, alfa=.5) # cera
    b.molda([O((0, y, z - .008 * k), (0, y - .004 * k, z - .034 * k), .0172 * k, .0145 * k, bico, cab), O((0, y - .004 * k, z - .034 * k), (0, y - .020 * k, z - .048 * k), .0145 * k, .008 * k, bico * .9, cab), O((0, y - .020 * k, z - .048 * k), (0, y - .040 * k, z - .047 * k), .008 * k, .0012, bico * .55, cab)], .0032, .008, sup=2, alfa=.42)
    b.molda([O((0, y - .015 * k, z), (0, y - .020 * k, z - .030 * k), .012 * k, .006 * k, bico * .7, bic)], .003, .005, sup=2, alfa=.35)
    for s in (-1, 1): b.molda([O((s * .013 * k, y + .008 * k, z - .012 * k), (s * .012 * k, y + .006 * k, z - .018 * k), .0032 * k, .0028 * k, V(.01, .01, .01), cab)], .0014, .002, sup=2, alfa=.9) # narina
    # patas recolhidas, dedos fechados
    py = cy - (.17 if cor else .215)
    for s in (-1, 1):
        x = s * .05; b.molda([O((x, py, -.045), (x, py - .045, -.052), .0115, .010, pata, pes)] + [q for dx in (-.016, 0, .016) for q in (O((x, py - .045, -.052), (x + dx, py - .066, -.066), .009, .0075, pata, pes), O((x + dx, py - .066, -.066), (x + dx * 1.15, py - .086, -.054), .0075, .0062, pata * .9, pes))], .0042, .006, lambda q: .0009 * np.sin(q[:, 1] * 700), sup=2, alfa=.7)
        b.molda([q for dx in (-.0184, 0, .0184) for q in (O((x + dx, py - .086, -.054), (x + dx * 1.1, py - .097, -.040), .0055, .0035, V(.03, .028, .03), pes), O((x + dx * 1.1, py - .097, -.040), (x + dx * 1.1, py - .096, -.026), .0035, .0006, V(.03, .028, .03), pes))], .0024, .002, sup=2, alfa=.25)
    # plumagem do corpo
    def desce(p, n): return V(p[0] * .4, -1, .10)
    def cc(p, n):
        costas = np.clip(n[2] * 1.4 + .45, 0, 1); m = .85 + .3 * ruido(p[None] * 1., 9)[0]; c = barriga * (1 - costas) + costa * costas
        if tipo == "aguia": f = np.clip((p[1] - .425) / .03, 0, 1); c = c * (1 - f) + cabeca * f
        if fogo: f = np.clip((p[1] - .40) / .1, 0, 1); c = c * (1 - f) + cabeca * f; return (escuro * m, c * m)
        if cor: return (escuro * (.6 + .8 * (1 - costas)) * m, c * m) if rng.uniform() < .75 else (escuro * m, escuro * 1.5 * m)
        return (c * .62 * m, c * 1.12 * m)
    b.cobre(corpo, lambda p: .0145 if p[1] < cy + .1 else .0115, desce, cc, 3.0, 2.0, barras=3 if cor else .25, ergue=.16)
    if cor: # disco do rosto: as penas saem dos olhos para fora
        olhos = [V(s * .043, H - .001, -.083) for s in (-1, 1)]
        def dist(p): return min(np.linalg.norm(p - q) for q in olhos)
        def frente(p, n): return p[2] < -.050 and dist(p) < .066
        def fluxo(p, n): q = min(olhos, key=lambda q: np.linalg.norm(p - q)); return p - q
        def corrosto(p, n): d = dist(p); c = V(.40, .325, .235) * (1.05 - 9 * max(0, d - .028)) if d < .052 else escuro * .8; return (c * .62, c) if abs(p[0]) > .012 else (V(.30, .28, .24), V(.42, .39, .34))
        b.cobre(cabe, lambda p: .0044, fluxo, corrosto, 5.2, 2.6, barras=10, ergue=.12, onde=lambda p, n: frente(p, n) and dist(p) > .017)
        b.cobre(cabe, lambda p: .0092, lambda p, n: V(p[0] * .8, -.25 if p[1] < H + .03 else .1, 1.), cc, 3.0, 1.9, barras=2, ergue=.14, onde=lambda p, n: not frente(p, n))
        for s in (-1, 1): # tufos em cima da cabeça
            for i in range(9): f = i / 8; b.pena(V(s * (.050 + .024 * f), H + .070 - .012 * f, -.045 + .010 * f), V(s * (.38 + .25 * f), 1, .18 + .5 * f), V(s * .3, .2, -1), .070 - .022 * f, .017, (escuro, costa), cab, 0, .05)
            for i in range(7): f = i / 6; b.pena(V(s * (.010 + .040 * f), H + .012 + .030 * f, -.092 + .012 * f), V(s * .9, .75, .15), V(0, .2, -1), .040, .012, (V(.30, .26, .20), V(.40, .36, .29)), cab, 0, .1) # sobrancelha clara
        for i in range(16): x = rng.uniform(-1, 1); b.pena(V(x * .010, H - .008, -.100), V(x * .9, -.9, -.25), V(0, .3, -1), .030, .006, (V(.30, .27, .22), V(.42, .39, .33)), cab, 10, .2) # cerdas em volta do bico
    else:
        c2 = (lambda p, n: (cabeca * .8, cabeca * 1.05)) if not fogo else (lambda p, n: (escuro, cabeca * (1.2 if rng.uniform() < .5 else .8)))
        b.cobre(cabe, lambda p: .0052 if p[2] < -.05 else .0075, lambda p, n: V(p[0] * .3, -.35 - 2.2 * max(0, .01 + p[2]), 1.), c2, 3.6, 1.5, barras=.25, ergue=.10, onde=lambda p, n: p[2] > -.090 and min(np.linalg.norm(p - V(s * .0385, H + .006, -.066)) for s in (-1, 1)) > .0135)
        for i in range(46 if not fogo else 30): # penas pontudas da nuca
            x = rng.uniform(-1.35, 1.35); y0 = rng.uniform(H - .085, H - .005); r = np.interp(y0, [H - .09, H - .02, H], [.068, .050, .046]); n = V(np.sin(x), 0, np.cos(x)); b.pena(V(0, y0, -.012) + n * r, V(n[0] * .25, -1, .22), n, .062, .017, c2(None, None), cab, .25, .04)
    # asas
    nrm = V(0, 0, 1)
    for s, a, p in asas:
        def X(u): return V(s * (.075 + W * 1.72 * u), oy + (.062 if cor else .095) * np.sin(np.pi * min(1, u * 1.12)) - .035 * u * u, .02)
        def peso(u): g = float(np.clip((u - .46) / .16, 0, 1)); w = np.zeros(len(b.ossos)); w[a], w[p] = 1 - g, g; return w
        for q, i in ((a, 0), (p, 5)): b.molda([O(X(u), X(u + .1), .021 - .012 * u, .021 - .012 * (u + .1), escuro, a if u < .5 else p) for u in np.arange(i * .1, i * .1 + .5, .1)], .007, .012, tau=.03, alfa=.4)
        bar = 6 if cor else 0
        for i in range(12): # secundárias
            u = .0 + .60 * i / 11; ang = np.radians(-93 + 9 * i / 11); L = W * (.80 if cor else .74) * (1 - .07 * np.cos(i * .5)); b.pena(X(u) + V(0, 0, -.0012 * (i % 3)), V(s * np.cos(ang), np.sin(ang), 0), nrm, L, .062 if cor else .068, (escuro, costa * .85 if not fogo else ponta), peso(u), bar, .09, 6)
        for i in range(npr): # primárias: dedos abertos na ponta da asa
            f = i / (npr - 1); u = .60 + .40 * f; ang = np.radians(-84 + (74 if cor else 80) * f ** 1.2); L = W * ((.86 + .16 * np.sin(np.pi * (.15 + .7 * f))) if cor else (.86 + .34 * np.sin(np.pi * (.12 + .66 * f)))); b.pena(X(u) + V(0, 0, .0014 * i - .006), V(s * np.cos(ang), np.sin(ang), 0), nrm, L, (.056 if cor else .050) - .008 * f, (escuro, ponta), peso(1), bar, .13, 7)
        for fila, (L, n, q, dz) in enumerate([(.44, 17, .72, .008), (.30, 20, .9, .014), (.19, 24, 1.08, .019), (.11, 30, 1.2, .023)]): # coberteiras em quatro fileiras, por cima e por baixo
            for i in range(n):
                u = .0 + .985 * i / (n - 1); ang = np.radians(-95 + (50 if fila < 2 else 34) * max(0, u - .5) / .5 + rng.normal(0, 2.5)); m = rng.uniform(.82, 1.18)
                for lado in (1, -1):
                    c1 = costa * q * m if lado > 0 else ((barriga * .85 if cor else costa * (.75 if fila < 3 else 1.)) * m); c0 = escuro * m
                    b.pena(X(u) + V(0, .010 + .006 * fila, dz * lado), V(s * np.cos(ang), np.sin(ang), -.05 if lado > 0 else -.10), nrm * lado, W * L * rng.uniform(.93, 1.07), (.050, .042, .032, .024)[fila], (c0, c1), peso(u), 2 if cor and fila < 3 else (.25 if fila else 0), .05 if lado > 0 else -.02, 4 if fila < 2 else 3)
        for i in range(5): f = i / 4; b.pena(X(.50 + .02 * f) + V(0, .012, .012), V(s * (.75 - .35 * f), -.15 - .4 * f, .02), nrm, W * .20, .020, (escuro, ponta), peso(.6), 0, .05) # álula
    # rabo em leque
    nr = 11
    for i in range(nr):
        f = (i / (nr - 1) - .5) * 2; L = ((.19 if cor else .25) * (1 - .10 * abs(f))) if not fogo else .30 + .42 * (1 - abs(f)) ** .8
        c = (escuro, costa) if cor else (cabeca * .75, cabeca) if tipo == "aguia" else (escuro, costa)
        b.pena(b.ossos[rab][2] + V(f * .028, .02, .010 * (1 - abs(f)) + .001 * i), V(f * (.42 if cor else .50 if not fogo else .34), -1, .10), V(f * .10, .15, 1), L, .050 if cor else .056 if not fogo else .046, c, rab, 5 if cor else 0, .05 if not fogo else -.10, 5 if not fogo else 8)
    for i in range(26): x = rng.uniform(-1, 1); q = rng.choice([-1, 1]); b.pena(b.ossos[rab][2] + V(x * .035, .045, .018 * q), V(x * .4, -1, .1), V(0, .1, q), .085, .030, (escuro, (costa if q > 0 else barriga)) if tipo != "aguia" else (cabeca * .7, cabeca), rab, 2 if cor else 0, .04)
    for i in range(34): s = 1 if i % 2 else -1; x = rng.uniform(0, 2 * np.pi); f = rng.uniform(0, 1); n = V(np.cos(x), 0, np.sin(x)); b.pena(V(s * .048, cy - .10 - .09 * f, -.035) + n * (.040 - .018 * f), V(0, -1, -.12), n, .058, .022, (barriga * .6, barriga), pes, 0, .02) # calças
    if fogo: # crista
        for i in range(9): f = i / 8; b.pena(V(rng.uniform(-.008, .008), H + .042 - .035 * f, -.055 + .062 * f), V(rng.uniform(-.18, .18), .75 - .75 * f, .55 + .5 * f), V(1, .1, 0) if i % 2 else V(.3, 1, -.5), .125 - .045 * f, .017, (escuro, costa * 1.3), cab, 0, -.10, 6)
    return b


def morcego():
    """raposa-voadora: focinho comprido, juba ruiva, asa de couro com dedos e veias"""
    b = Bicho(); o = b.osso; cy = .24; pelo, juba, nu, couro = V(.20, .16, .135), V(.32, .24, .175), V(.24, .19, .165), V(.215, .165, .15)
    raiz = o("corpo", -1, (0, cy, 0)); cab = o("cabeca", 0, (0, .375, -.02)); rab = o("rabo", 0, (0, .12, .03)); asas = []
    for s, l in ((-1, "E"), (1, "D")): a = o("asa" + l, 0, (s * .06, cy + .075, .02)); asas.append((s, a, o("ponta" + l, a, (s * .33, cy + .17, .02))))
    pes = o("pes", 0, (0, .12, 0)); bic = o("bico", cab, (0, .395, -.06))
    corpo = b.molda([O((0, .15, .01), (0, .29, .0), .040, .070, pelo, raiz), B((0, .30, -.015), (.070, .062, .058), juba * .6, raiz), O((0, .32, .0), (0, .375, -.02), .056, .044, juba * .6, cab)] + [O((s * .03, .15, .01), (s * .045, .085, .015), .022, .009, pelo, pes) for s in (-1, 1)], .007, .02, fica=.6, alfa=.45)
    def rcab(q): return .0012 * ruido(q, 90)
    C = [B((0, .405, -.035), (.041, .038, .046), pelo, cab), O((0, .402, -.060), (0, .391, -.112), .027, .0145, nu, cab), O((0, .398, -.108), (0, .391, -.121), .0125, .0095, nu, cab)] + [B((s * .021, .394, -.072), (.016, .017, .026), nu * 1.1, cab) for s in (-1, 1)]
    cabe = b.molda(C, .004, .010, rcab, fica=.8, alfa=.6)
    b.molda([O((0, .386, -.055), (0, .379, -.102), .017, .0075, nu, bic)], .0035, .006, rcab, alfa=.5)
    for s in (-1, 1):
        b.molda([B((s * .0062, .3915, -.1285), (.0052, .0058, .0045), V(.022, .018, .018), cab)], .0018, .003, sup=2, alfa=.2) # nariz úmido
        b.molda([O((s * .0075, .386, -.106), (s * .0070, .377, -.107), .0021, .0004, V(.80, .76, .62), cab)], .0011, .001, sup=2, alfa=.3)
        ce = V(s * .0265, .4115, -.071); fr = V(s * 1., .12, -.85); b.olho(ce, .0085, fr, V(.20, .085, .025), cab, .55, .95)
        b.molda([O(ce + V(s * .001, .0075, -.007), ce + V(s * .003, .007, .007), .0028, .003, nu, cab)], .0018, .002, sup=2, alfa=.8)
        # orelha em concha, fina e com veias (material da asa)
        eixo = plano(V(s * .48, 1, .12)); lado = plano(np.cross(eixo, V(-s * .35, 0, -1))); fundo = np.cross(lado, eixo); fundo *= np.sign(fundo[2]); base = V(s * .030, .432, -.026); v, uv, n, T = [], [], [], []
        for i in range(9):
            u = i / 8; larg = .0215 * np.sin(np.pi * min(1, .24 + u * .76)) ** .75 + .0004
            for x in np.linspace(-1, 1, 7): v.append(base + eixo * .066 * u + lado * x * larg + fundo * (.013 * (1 - x * x) * (1 - .5 * u))); n.append(-fundo + lado * x * .7); uv.append((x * .5 + .5, u))
        for i in range(8):
            for k in range(6): q = i * 7 + k; T += [(q, q + 1, q + 7), (q + 1, q + 8, q + 7)]
        v, n, uv, T = map(np.array, (v, n, uv, T)); n /= np.linalg.norm(n, axis=1, keepdims=True); Wt = np.zeros((len(v), len(b.ossos))); Wt[:, cab] = 1
        if (np.einsum('ij,ij->i', np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]]), n[T[:, 0]]) > 0).mean() < .5: T = T[:, ::-1]
        b.junta(v, n, np.tile(V(.24, .155, .135), (len(v), 1)), Wt, T, 1, .55 + .45 * np.abs(uv[:, 0] * 2 - 1), uv, np.tile([.3 + .1 * s, 20.], (len(v), 1)))
    # pelo: tufos no corpo, juba em volta do pescoço, pelo curto na cabeça
    def cp(p, n): f = np.exp(-((p[1] - .325) / .042) ** 2); c = pelo * (1 - f) + juba * f; return (c * .45, c * 1.25)
    b.cobre(corpo, lambda p: .0088, lambda p, n: V(p[0] * .5, -1, .12), cp, 4.4, 2.3, barras=10, ergue=.34, curva=.10)
    b.cobre(corpo, lambda p: .0070, lambda p, n: V(p[0] * .9, -.7, .25), cp, 5.6, 2.4, barras=10, ergue=.62, curva=.22, onde=lambda p, n: p[1] > .285)
    b.cobre(cabe, lambda p: .0046 if p[2] > -.06 else .0036, lambda p, n: V(p[0] * .5, .1, 1.), lambda p, n: (pelo * .5, pelo * (1.5 if p[2] > -.05 else 1.1)), 3.8, 2.2, barras=10, ergue=.22, onde=lambda p, n: p[2] > -.092 and min(np.linalg.norm(p - V(s * .0265, .4115, -.071)) for s in (-1, 1)) > .0115)
    for s, a, p in asas:
        Z = .02; ombro, cot, pul, quad = V(s * .055, cy + .072, Z), V(s * .185, cy + .035, Z), V(s * .33, cy + .17, Z), V(s * .035, cy - .115, Z)
        dedos = [V(s * .80, cy + .10, Z), V(s * .66, cy - .15, Z), V(s * .43, cy - .23, Z), V(s * .235, cy - .19, Z)]
        def osseo(pts, r0, r1, osso): 
            n = len(pts) - 1; b.molda([O(pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, r0 + (r1 - r0) * (i + 1) / n, couro * .95, osso) for i in range(n)], .0036, .005, lambda q: .0006 * ruido(q, 120), alfa=.8)
        osseo([ombro, cot], .0135, .010, a); osseo([cot, pul], .010, .0075, a)
        b.molda([O(pul, pul + V(s * .004, .034, -.012), .0055, .0035, couro, p), O(pul + V(s * .004, .034, -.012), pul + V(s * .014, .050, -.024), .0035, .0006, V(.05, .045, .04), p)], .0028, .003, sup=2, alfa=.35) # polegar com garra
        curvas = []
        for d in dedos[:3]: # dedos: dois ossos com junta
            m = pul + (d - pul) * .52 + V(s * .012, .020, 0); curvas.append(m); osseo([pul, pul + (m - pul) * .5 + V(0, .004, 0), m, m + (d - m) * .5 + V(0, .005, 0), d], .0062, .0016, p); b.molda([B(m, (.0068,) * 3, couro, p)], .003, .003, alfa=.8)
        def linha(i, u): m, d = curvas[i], dedos[i]; q = u * 2; return pul + (m - pul) * q if q < 1 else m + (d - m) * (q - 1)
        def pano(cima, baixo, corte, semente): # membrana entre duas linhas; cede no meio, com a barra recortada
            nu, nv = 10, 9; v, P, T, uv, c, L = [], [], [], [], [], []
            for i in range(nu):
                for k in range(nv):
                    u, w = i / (nu - 1), k / (nv - 1); A, B_ = cima(w), baixo(w); q = A + (B_ - A) * u * (1 - corte * np.sin(np.pi * w) * u); q = q + V(0, 0, .030 * np.sin(np.pi * u ** .8) * np.sin(np.pi * w)); v.append(q); g = float(np.clip((abs(q[0]) - .27) / .10, 0, 1)); x = np.zeros(len(b.ossos)); x[a], x[p] = 1 - g, g; P.append(x); uv.append((q[0] * 3.2, q[1] * 3.2)); c.append(couro * (1.15 - .25 * u)); L.append(.6 + .4 * np.sin(np.pi * w))
            for i in range(nu - 1):
                for k in range(nv - 1): q = i * nv + k; T += [(q, q + 1, q + nv), (q + 1, q + nv + 1, q + nv)]
            v, P, T, uv, c, L = map(np.array, (v, P, T, uv, c, L)); n = np.zeros_like(v); f = np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]])
            for i in range(3): np.add.at(n, T[:, i], f)
            n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9; q = f[:, 2].mean() < 0; T = T[:, ::-1] if q else T; n = -n if q else n; b.junta(v, n, c, P, T, 1, L, uv, np.tile([semente, 30.], (len(v), 1)))
        # entre os dedos: a linha de cima é um dedo e a de baixo o outro
        def leque(i, j, sem): # abre do pulso para fora
            pano(lambda w: pul * 1., lambda w: linha(i, 1.) * (1 - w) + linha(j, 1.) * w, .20, sem)
        leque(0, 1, .1); leque(1, 2, .2)
        pano(lambda w: pul * (1 - w) + cot * w, lambda w: dedos[2] * (1 - w) + dedos[3] * w, .16, .3)
        pano(lambda w: cot * (1 - w) + ombro * w, lambda w: dedos[3] * (1 - w) + quad * w, .16, .4)
        pano(lambda w: ombro * (1 - w) + pul * w, lambda w: cot * 1., .10, .5)
    for s in (-1, 1):
        x = s * .046; b.molda([O((x, .088, .015), (x + dx, .066, .006), .0042, .003, nu, pes) for dx in (-.010, -.004, .003, .009)], .0022, .003, alfa=.6)
        b.molda([O((x + dx, .066, .006), (x + dx * 1.2, .056, -.004), .0028, .0005, V(.04, .035, .03), pes) for dx in (-.010, -.004, .003, .009)], .0015, .001, sup=2, alfa=.3)
    return b


def pelagem(arq):
    """textura cinza que se repete: fios compridos na vertical"""
    from PIL import Image
    x = np.random.default_rng(3).standard_normal((256, 256)); a = gaussian_filter(x, (9, .7), mode="wrap"); b = gaussian_filter(np.random.default_rng(4).standard_normal((256, 256)), (22, 2.6), mode="wrap"); x = a / a.std() + .8 * b / b.std()
    Image.fromarray(np.clip(128 + x * 36, 0, 255).astype("B")).save(arq)


if __name__ == "__main__":
    pelagem(sys.argv[1] + "/pelagem.png")
    morcego().grava(sys.argv[1] + "/morcego.glb")
    for q in ("coruja", "aguia", "fenix"): ave(q).grava(sys.argv[1] + "/" + q + ".glb")
