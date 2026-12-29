"""Esculpe os três pets (leão, coruja e águia) com formas macias que se fundem, pinta, prende no esqueleto e grava em .glb.
Uso: python ferramentas/pets/pets.py assets/pets     (precisa de numpy, scipy, scikit-image e fast-simplification). Frente = -Z, metros."""
import sys, json, struct
import numpy as np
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
    def __init__(s): s.ossos = []; s.sup = {0: [], 1: []}
    def osso(s, nome, pai, pos): s.ossos.append((nome, pai, V(*pos))); return len(s.ossos) - 1
    def id(s, nome): return [o[0] for o in s.ossos].index(nome)

    def molda(s, pecas, res, k=.03, relevo=None, pinta=None, sup=0, tau=None, fica=.34):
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
        s.junta(v, N, C, P, t, sup)

    def junta(s, v, n, c, P, t, sup=0): s.sup[sup].append((v, n, np.clip(c, 0, 1), P, t))

    def pena(s, base, dire, normal, comp, larg, c0, c1, osso, faixas=0, curva=.12, sup=0):
        """pena chata, com a ponta arredondada, dos dois lados"""
        dire, normal = dire / np.linalg.norm(dire), normal / np.linalg.norm(normal); lado = np.cross(dire, normal); lado /= np.linalg.norm(lado)
        U = np.array([0, .18, .4, .62, .82, .94, 1.]); L = np.array([.42, .82, 1, 1, .84, .52, .1]); v = []; c = []; n = []
        for u, l in zip(U, L):
            m = base + dire * comp * u - normal * curva * comp * u * u; cor = c0 * (1 - u) + c1 * u
            if faixas: cor = cor * (1 - .32 * (np.sin(u * faixas * 2 * np.pi) > .15))
            for x, esc in ((-1, .9), (0, 1.), (1, .9)): v.append(m + lado * x * l * larg * .5 - normal * abs(x) * .06 * larg); c.append(cor * esc if x else cor * .8); n.append(normal + lado * x * .35)
        v, c, n = map(np.array, (v, c, n)); n /= np.linalg.norm(n, axis=1, keepdims=True); t = []
        for i in range(len(U) - 1):
            for j in range(2): a = i * 3 + j; t += [(a, a + 1, a + 3), (a + 1, a + 4, a + 3)]
        t = np.array(t); x = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]) @ normal
        if x.mean() > 0: t = t[:, ::-1]
        P = np.zeros((len(v), len(s.ossos)))
        if isinstance(osso, int): P[:, osso] = 1
        else: P[:, osso[0]], P[:, osso[1]] = 1 - osso[2], osso[2]
        s.junta(np.concatenate([v, v - normal * .002]), np.concatenate([n, -n]), np.concatenate([c, c * .82]), np.concatenate([P, P]), np.concatenate([t, t[:, ::-1] + len(v)]), sup)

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
        for q in (0, 1):
            if not s.sup[q]: continue
            o = 0; T = []
            for p in s.sup[q]: T.append(p[4] + o); o += len(p[0])
            v, n, c, P = (np.concatenate([p[i] for p in s.sup[q]]) for i in range(4)); t = np.concatenate(T); tris += len(t); assert len(v) < 65535
            J = np.argsort(-P, 1)[:, :4]; W = np.take_along_axis(P, J, 1); W[W < .02 * W[:, :1]] = 0; W /= W.sum(1, keepdims=True); J[W == 0] = 0
            cor8 = np.concatenate([np.round(np.clip(c, 0, 1) * 255), np.full((len(c), 1), 255)], 1).astype("B")
            prim.append({"material": q, "attributes": {"POSITION": poe(v.astype("f"), "VEC3", True), "NORMAL": poe(n.astype("f"), "VEC3"), "COLOR_0": poe(cor8, "VEC4"), "TEXCOORD_0": poe(v[:, :2].astype("f"), "VEC2"), "TEXCOORD_1": poe(np.stack([v[:, 2], n[:, 0]], 1).astype("f"), "VEC2"), "JOINTS_0": poe(J.astype("B"), "VEC4"), "WEIGHTS_0": poe(W.astype("f"), "VEC4")}, "indices": poe(t[:, ::1].reshape(-1).astype("H"), "SCALAR")})
        M = np.tile(np.eye(4), (len(s.ossos), 1, 1)); M[:, 3, :3] = [-o[2] for o in s.ossos]; ibm = poe(M.astype("f").reshape(-1, 16), "MAT4")
        nos = [{"name": n, "translation": (p - (s.ossos[pai][2] if pai >= 0 else 0)).tolist(), "children": [i for i, o in enumerate(s.ossos) if o[1] == k]} for k, (n, pai, p) in enumerate(s.ossos)]
        for n in nos:
            if not n["children"]: n.pop("children")
        nos.append({"name": "malha", "mesh": 0, "skin": 0})
        j = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0, len(nos) - 1]}], "nodes": nos, "meshes": [{"primitives": prim}], "materials": [{"name": "pelo"}, {"name": "brilho"}][:len(prim)],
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


def leao():
    b = Bicho(); o = b.osso
    quadril = o("quadril", -1, (0, .80, .42)); meio = o("meio", 0, (0, .82, .08)); peito = o("peito", 1, (0, .84, -.28)); pesc = o("pescoco", 2, (0, .95, -.48)); cab = o("cabeca", 3, (0, 1.10, -.66)); queixo = o("queixo", 4, (0, 1.055, -.78))
    pelo, claro, escuro = V(.78, .56, .30), V(.93, .83, .65), V(.52, .32, .15); J0, J1, J2 = V(.66, .37, .14), V(.45, .22, .09), V(.27, .13, .07); ouro, violeta = V(1., .74, .22), V(.62, .3, 1.)
    P = [O((0, .80, .36), (0, .81, .05), .215, .20, pelo, quadril), O((0, .81, .10), (0, .82, -.24), .205, .235, pelo, meio), O((0, .82, -.24), (0, .90, -.42), .235, .2, pelo, peito), O((0, .66, .2), (0, .66, -.25), .12, .16, claro, meio), O((0, .92, -.4), (0, 1.06, -.62), .18, .15, pelo, pesc)]
    for s, l in ((-1, "E"), (1, "D")):
        om = o("braco" + l, peito, (s * .14, .74, -.36)); an = o("ante" + l, om, (s * .155, .47, -.30)); ma = o("pata" + l, an, (s * .155, .14, -.33))
        P += [O((s * .13, .78, -.34), (s * .155, .48, -.30), .135, .083, pelo, om), O((s * .155, .47, -.30), (s * .155, .15, -.33), .08, .056, pelo, an), B((s * .155, .055, -.385), (.078, .06, .105), pelo, ma)]
        P += [B((s * .155 + x, .042, -.465), (.027, .038, .04), claro * .97, ma) for x in (-.045, 0, .045)]
        co = o("coxa" + l, quadril, (s * .13, .74, .40)); ca = o("canela" + l, co, (s * .17, .45, .30)); jr = o("jarrete" + l, ca, (s * .165, .25, .53)); pt = o("pe" + l, jr, (s * .165, .09, .48))
        P += [O((s * .125, .74, .40), (s * .165, .47, .31), .165, .092, pelo, co), O((s * .165, .45, .31), (s * .165, .25, .53), .083, .05, pelo, ca), O((s * .165, .25, .53), (s * .165, .10, .48), .049, .045, pelo, jr), B((s * .165, .05, .42), (.07, .054, .10), pelo, pt)]
        P += [B((s * .165 + x, .04, .34), (.025, .035, .038), claro * .97, pt) for x in (-.04, 0, .04)]
    r1 = o("rabo1", quadril, (0, .88, .60)); r2 = o("rabo2", r1, (0, .70, .84)); r3 = o("rabo3", r2, (0, .48, .98))
    P += [O((0, .87, .54), (0, .70, .84), .045, .032, pelo, r1), O((0, .70, .84), (0, .48, .98), .032, .026, pelo, r2), O((0, .48, .98), (0, .36, 1.10), .026, .03, escuro, r3), O((0, .38, 1.07), (0, .32, 1.20), .058, .018, J2, r3)]
    def pinta(v, C, N):
        n = ruido(v, 26, (1, 1, .3)); C = C * (1 + .13 * n[:, None]) * (1 + .12 * np.clip(N[:, 1:2], -1, 1)); m = np.clip((.62 - v[:, 1]) * 4, 0, 1) * (np.abs(v[:, 0]) < .1); return C * (1 - .35 * m[:, None]) + claro * .35 * m[:, None]
    b.molda(P, .021, .045, lambda q: .0045 * ruido(q, 26, (1, 1, .3)), pinta, fica=.42)
    # cabeça
    H = [B((0, 1.125, -.72), (.152, .135, .155), pelo, cab), O((0, 1.13, -.80), (0, 1.085, -.945), .062, .05, pelo, cab), B((0, 1.055, -.93), (.066, .046, .072), claro, cab), B((-.036, 1.047, -.962), (.040, .036, .042), claro, cab), B((.036, 1.047, -.962), (.040, .036, .042), claro, cab)]
    for s in (-1, 1): H += [B((s * .098, 1.06, -.775), (.06, .068, .085), pelo, cab), O((s * .038, 1.188, -.848), (s * .115, 1.184, -.79), .019, .019, pelo * .86, cab), B((s * .15, 1.275, -.66), (.06, .066, .03), pelo * .9, cab), B((s * .15, 1.272, -.685), (.035, .042, .022), V(.45, .25, .16), cab)]
    def pcab(v, C, N):
        C = C * (1 + .07 * ruido(v, 45, (1, 1, .4))[:, None])
        for s in (-1, 1):
            d = np.linalg.norm((v - V(s * .066, 1.135, -.853)) / V(1.25, .85, 1), axis=1); m = np.clip((.043 - d) / .012, 0, 1)[:, None]; C = C * (1 - m) + V(.16, .08, .04) * m
            for i in range(6): m = np.clip((.0085 - np.linalg.norm(v - V(s * (.035 + .017 * (i % 3)), 1.058 - .018 * (i // 3), -1.0 + .012 * (i % 3)), axis=1)) / .004, 0, 1)[:, None]; C = C * (1 - m * .6)
        m = np.clip((.007 - np.abs(v[:, 0])) / .005, 0, 1) * (v[:, 2] < -.96) * (v[:, 1] < 1.06); return C * (1 - .75 * m[:, None])
    b.molda(H, .0115, .03, None, pcab)
    b.molda([O((0, 1.03, -.78), (0, 1.0, -.935), .05, .036, claro, queixo), B((0, .99, -.94), (.024, .022, .024), claro, queixo)], .012, .03)
    b.molda([B((0, 1.036, -.88), (.045, .012, .075), V(.75, .2, .24), queixo)], .011, .01, sup=1)
    b.molda([B((0, 1.036, -.86), (.05, .012, .085), V(.32, .06, .08), cab)], .011, .01)
    b.molda([B((0, 1.090, -.996), (.031, .019, .02), V(.24, .11, .10), cab), B((0, 1.075, -1.005), (.015, .02, .016), V(.24, .11, .10), cab)], .0075, .012, sup=1)
    for s in (-1, 1):
        b.molda([B((s * .066, 1.136, -.842), (.030, .030, .030), V(1., .62, .08), cab)], .0065, .005, sup=1, pinta=lambda v, C, N, s=s: np.where((np.linalg.norm(v[:, :2] - V(s * .063, 1.135), axis=1) < .0125)[:, None], V(.03, .02, .02), C))
        b.molda([B((s * .066 - .008, 1.146, -.8685), (.0055, .0055, .004), V(1, 1, 1), cab)], .003, .002, sup=1)
        b.molda([O((s * .04, 1.045, -.975), (s * .04, 1.0, -.978), .009, .002, V(1, .97, .88), cab)], .005, .003, sup=1); b.molda([O((s * .028, 1.02, -.958), (s * .028, 1.05, -.962), .007, .002, V(1, .97, .88), queixo)], .005, .003, sup=1)
    # juba: mechas em volta do rosto, em anéis, caindo para trás e para baixo
    M = [B((0, 1.04, -.50), (.205, .235, .20), J0, pesc), B((0, .84, -.52), (.15, .2, .13), J1, peito)]
    for anel, (z, raio, comp, n, cor, os) in enumerate([(-.735, .155, .17, 17, J0 * 1.18, cab), (-.65, .185, .22, 17, J0, cab), (-.55, .20, .25, 16, J0 * .5 + J1 * .5, pesc), (-.44, .20, .27, 15, J1, pesc), (-.34, .19, .24, 13, J1 * .6 + J2 * .4, peito)]):
        for i in range(n):
            a = 2 * np.pi * (i + .5 * (anel % 2)) / n + rng.uniform(-.06, .06); baixo = max(0, -np.sin(a)); c = V(0, 1.10 - .055 * anel, z); d = V(np.cos(a), np.sin(a) * 1.04, 0)
            p0 = c + d * raio * .75; L = comp * (1 + .35 * baixo) * rng.uniform(.88, 1.12); p1 = p0 + d * L * .52 + V(0, -.02, .05 + .03 * anel); p2 = p1 + d * L * .34 + V(0, -.05 - .06 * abs(np.cos(a)), .07)
            cc = cor * rng.uniform(.82, 1.15); M += [O(p0, p1, .058, .046, cc, os), O(p1, p2, .046, .008, cc * .85, os)]
    b.molda(M, .0215, .016, lambda q: .004 * ruido(q, 34, (1, .4, .5)), lambda v, C, N: C * (1 + .17 * ruido(v, 40, (1, .35, .5))[:, None]), tau=.012)
    # coleira dourada com o cristal do tempo
    b.molda([B((0, .80, -.735), (.062, .062, .022), ouro, peito, 12)], .010, .01, sup=1)
    b.molda([O((0, .842, -.753), (0, .762, -.765), .012, .012, violeta * 1.1, peito), O((0, .822, -.757), (0, .782, -.763), .026, .026, violeta * 1.2, peito)], .007, .006, sup=1)
    b.molda([O((s * .052, .82, -.728), (s * .17, .93, -.665), .013, .013, ouro * .9, peito) for s in (-1, 1)], .009, .006, sup=1)
    return b


def ave(tipo):
    """parada em pé; as asas abertas ficam no plano do corpo (penas apontando para o rabo). As fechadas são outra peça, presa no osso 'fechada'."""
    cor = tipo == "coruja"; b = Bicho(); o = b.osso; ouro, violeta = V(1., .74, .22), V(.62, .3, 1.)
    if cor: D0, D1, claro, bico = V(.49, .36, .26), V(.29, .20, .15), V(.93, .86, .73), V(.95, .66, .2); H, cy, W, npr = .44, .23, .30, 8
    else: D0, D1, claro, bico = V(.42, .27, .17), V(.29, .19, .13), V(.95, .94, .91), V(1., .72, .1); H, cy, W, npr = .60, .33, .44, 9
    raiz = o("corpo", -1, (0, cy, 0)); cab = o("cabeca", 0, (0, H - .06, -.02)); rab = o("rabo", 0, (0, cy - (.13 if cor else .2), .07))
    asas = []
    for s, l in ((-1, "E"), (1, "D")): a = o("asa" + l, 0, (s * (.10 if cor else .11), cy + (.10 if cor else .13), .02)); asas.append((s, a, o("ponta" + l, a, (s * (.10 + W), cy + (.13 if cor else .19), .02))))
    fech = o("fechada", 0, (0, cy + .1, .02)); pes = o("pes", 0, (0, cy - (.15 if cor else .2), 0)); bic = o("bico", cab, (0, H, -.12))
    # corpo
    if cor: P = [B((0, .235, .0), (.135, .175, .125), D0, raiz), B((0, .22, -.045), (.108, .155, .1), claro * .92, raiz), B((0, .34, .0), (.12, .09, .11), D0, raiz)]
    else: P = [O((0, .23, .035), (0, .40, -.02), .10, .125, D0, raiz), B((0, .33, -.02), (.118, .15, .115), D0, raiz), O((0, .42, -.01), (0, .51, -.02), .085, .066, claro, cab), O((0, .2, .05), (0, .12, .09), .08, .04, D0, raiz)]
    for s in (-1, 1): P += [O((s * .055, .13 if cor else .18, 0), (s * .06, .055 if cor else .085, -.01), .048 if cor else .058, .024 if cor else .032, (claro * .85) if cor else D0 * .85, pes)]
    def pcorpo(v, C, N):
        esc = np.sin(v[:, 1] * (120 if cor else 85) + 2.2 * np.cos(np.arctan2(v[:, 0], -v[:, 2]) * (9 if cor else 8))); C = C * (1 + (.14 if cor else .16) * esc[:, None]) * (1 + .06 * ruido(v, 50, (1, .4, 1))[:, None])
        if cor:
            f = (v[:, 2] < -.05) & (v[:, 1] < .33); g = np.sin(v[:, 1] * 95) * np.sin(np.arctan2(v[:, 0], -v[:, 2]) * 11 + np.floor(v[:, 1] * 95 / np.pi) * np.pi / 2); m = (np.clip(g * 2 - .5, 0, 1) * f)[:, None]; C = C * (1 - .6 * m) + D1 * .6 * m
        return C
    b.molda(P, .0125 if cor else .0145, .03, lambda q: .0022 * np.sin(q[:, 1] * (120 if cor else 85) + 2.2 * np.cos(np.arctan2(q[:, 0], -q[:, 2]) * 9)), pcorpo)
    for s in (-1, 1): # pés
        x = s * .06; y = .05 if cor else .08; F = [O((x, y, -.01), (x, .018, -.01), .014, .012, bico * .95, pes)] + [O((x, .016, -.01), (x + dx, .012, dz), .012, .010, bico * .95, pes) for dx, dz in ((-.03, -.065), (0, -.075), (.03, -.065), (0, .045))]
        b.molda(F, .0075, .008); b.molda([O((x + dx, .014, dz), (x + dx * 1.35, .003, dz * 1.35), .008, .002, V(.1, .08, .08), pes) for dx, dz in ((-.03, -.065), (0, -.075), (.03, -.065), (0, .045))], .0055, .003, sup=1)
    # cabeça
    if cor:
        C0 = [B((0, .435, -.01), (.142, .118, .122), D0, cab)]
        for s in (-1, 1): C0 += [B((s * .055, .43, -.092), (.066, .072, .036), claro, cab), O((s * .085, .515, -.03), (s * .118, .60, .0), .034, .005, D1, cab), O((s * .012, .47, -.128), (s * .09, .53, -.09), .015, .011, D1, cab)]
        def pc(v, C, N):
            for s in (-1, 1):
                d = np.linalg.norm(v[:, :2] - V(s * .055, .43), axis=1); f = v[:, 2] < -.06; m = (np.clip(1 - np.abs(d - .069) / .009, 0, 1) * f)[:, None]; C = C * (1 - m) + D1 * m; C = C * (1 - .14 * ((np.sin(np.arctan2(v[:, 1] - .43, v[:, 0] - s * .055) * 18) > 0) & f & (d < .062) & (d > .04))[:, None]); m = (np.clip((.043 - d) / .006, 0, 1) * f)[:, None]; C = C * (1 - m) + V(.13, .07, .06) * m
            return C * (1 + .08 * ruido(v, 55)[:, None])
        b.molda(C0, .0095, .022, None, pc); olhos = (.055, .43, -.108, .034, V(1., .6, .06), .0165)
        b.molda([O((0, .412, -.135), (0, .372, -.142), .017, .004, bico, bic)], .0065, .008, sup=1)
        b.molda([O((0, .555, -.085), (0, .512, -.128), .009, .009, violeta * 1.15, cab), O((0, .543, -.1), (0, .523, -.12), .016, .016, violeta * 1.25, cab)], .0065, .006, sup=1)
    else:
        C0 = [B((0, .585, -.035), (.074, .07, .088), claro, cab), O((0, .56, .0), (0, .50, .03), .066, .07, claro, cab), O((-.05, .613, -.105), (-.05, .602, -.035), .014, .012, claro * .86, cab), O((.05, .613, -.105), (.05, .602, -.035), .014, .012, claro * .86, cab)]
        for i in range(9): a = np.pi * (i / 8) ; d = V(np.cos(a), 0, np.sin(a)); C0.append(O(V(0, .52, .0) + d * .06, V(0, .445, .015) + d * .108, .03, .006, claro * rng.uniform(.88, 1), cab))
        b.molda(C0, .0105, .014, None, lambda v, C, N: C * (1 + .06 * ruido(v, 50, (1, .4, .4))[:, None])); olhos = (.054, .592, -.088, .0185, V(1., .74, .12), .0088)
        b.molda([O((0, .583, -.115), (0, .575, -.165), .027, .021, bico, cab), O((0, .575, -.165), (0, .535, -.188), .02, .004, bico * .93, cab)], .0075, .012, sup=1); b.molda([O((0, .562, -.115), (0, .555, -.155), .015, .009, bico * .85, bic)], .0065, .008, sup=1)
        b.molda([O((.0 + .083 * np.sin(x), .47, -.02 - .083 * np.cos(x)), (.083 * np.sin(y), .47, -.02 - .083 * np.cos(y)), .012, .012, ouro, raiz) for x, y in zip(np.linspace(-1.6, 1.6, 11)[:-1], np.linspace(-1.6, 1.6, 11)[1:])], .009, .006, sup=1)
        b.molda([O((0, .46, -.115), (0, .415, -.14), .011, .008, V(.25, .95, .6), raiz), O((0, .447, -.121), (0, .428, -.132), .018, .017, V(.3, 1., .66), raiz)], .007, .006, sup=1)
    x, y, z, r, c, pu = olhos
    for s in (-1, 1):
        frente = V(s * (.18 if cor else .8), 0, -1); frente /= np.linalg.norm(frente); ce = V(s * x, y, z)
        b.molda([B(ce, (r, r, r), c, cab)], r / 4.6, .004, sup=1, pinta=lambda v, C, N, ce=ce, frente=frente: np.where((np.linalg.norm(np.cross(v - ce, frente), axis=1) < pu)[:, None] & ((v - ce) @ frente > 0)[:, None], V(.02, .02, .03), C))
        b.molda([B(ce + frente * r * .93 + V(-.25 * r, .36 * r, 0), (r * .2,) * 3, V(1, 1, 1), cab)], r * .11, .002, sup=1)
    # penas das asas abertas
    nrm = V(0, 0, 1) # costas da asa
    for s, a, p in asas:
        X = lambda u: V(s * ((.10) + W * 1.75 * u), cy + (.10 if cor else .13) + (.05 if cor else .085) * np.sin(np.pi * min(1, u * 1.15)) - .02 * u, .02)
        peso = lambda u: float(np.clip((u - .45) / .22, 0, 1))
        braco = [O(X(u), X(u + .1), .026 - .012 * u, .026 - .012 * (u + .1), D0, a if u < .5 else p) for u in np.arange(0, .95, .1)]; b.molda(braco, .0105, .012, tau=.03)
        for i in range(npr): # primárias: abrem em leque na ponta
            u = .60 + .40 * i / (npr - 1); ang = np.radians(-88 + 76 * (i / (npr - 1)) ** 1.25); L = (W * (.78 + .42 * np.sin(np.pi * (.25 + .6 * i / (npr - 1))))) * (1. if cor else 1.12); b.pena(X(u), V(s * np.cos(ang), np.sin(ang), 0), nrm, L, .062 if cor else .066, D0 if cor else D1 * 1.25, (claro * .72) if cor else D1 * .8, p, 4 if cor else 0, .10)
        for i in range(9): u = .03 + .58 * i / 8; ang = np.radians(-96 + 10 * i / 8); b.pena(X(u), V(s * np.cos(ang), np.sin(ang), 0), nrm, W * (.72 if cor else .70) * (1 + .1 * np.sin(i)), .07 if cor else .078, D0, (claro * .7) if cor else D1, (a, p, peso(u)), 4 if cor else 0, .08)
        for fila, (L, n, c0, dz) in enumerate([(.40, 12, D0 * .82, .012), (.24, 13, D0 * 1.15, .022)]): # coberteiras, por cima e por baixo
            for i in range(n):
                u = .02 + .93 * i / (n - 1); ang = np.radians(-94 + 42 * max(0, u - .5) / .5)
                for lado in (1, -1): b.pena(X(u) + V(0, .012, dz * lado), V(s * np.cos(ang), np.sin(ang), 0), nrm * lado, W * L, .062, c0 if lado > 0 else (claro * .8 if cor else D0 * 1.35), (c0 * 1.25 + claro * .1) if lado > 0 else (claro * .9 if cor else D0 * 1.1), (a, p, peso(u)), 0, .06)
    # asas fechadas, coladas no corpo
    for s in (-1, 1):
        k = 1. if cor else 1.3; bx, bz = (.125, .02) if cor else (.115, .03); top = cy + (.10 if cor else .13)
        b.molda([B((s * bx, top - .03 * k, bz), (.035, .085 * k, .085 * k), D0, fech), O((s * bx, top - .05, bz + .01), (s * bx * .75, top - .22 * k, bz + .075 * k), .045 * k, .015, D0 * .9, fech)], .0125, .03, lambda q: .002 * np.sin(q[:, 1] * 90), lambda v, C, N: C * (1 + .15 * np.sin(v[:, 1] * 90 + 2 * np.cos(v[:, 2] * 60))[:, None]))
        for i in range(7): f = i / 6; b.pena(V(s * (bx + .032 - .006 * f), top - .03 * k - .02 * f, bz - .055 * k + .11 * k * f), V(-s * (.12 + .1 * f), -1, .22 + .12 * f), V(s, .08, .1 + .5 * f), (.20 + .05 * f) * k, .05 * k, D0 * (1.1 - .2 * f), (claro * .7 if cor else D1), fech, 4 if cor else 0, .05)
        for i in range(6): f = i / 5; b.pena(V(s * (bx + .038 - .004 * f), top + .015 * k, bz - .05 * k + .1 * k * f), V(-s * .06, -1, .15), V(s, .1, .1 + .5 * f), .10 * k, .046 * k, D0 * 1.2, D0 * 1.35 + claro * .06, fech, 0, .05)
    nr = 7
    for i in range(nr): # rabo em leque
        f = (i / (nr - 1) - .5) * 2; b.pena(b.ossos[rab][2] + V(f * .03, .02, .012 * (1 - abs(f))), V(f * (.42 if cor else .5), -1, .42), V(f * .12, .4, 1), (.17 if cor else .27) * (1 - .1 * abs(f)), .055 if cor else .072, D0 if cor else claro * .95, claro * .7 if cor else claro, rab, 3 if cor else 0, .04)
    return b


def pelagem(arq):
    """textura cinza que se repete: fios compridos na vertical"""
    from PIL import Image
    x = np.random.default_rng(3).standard_normal((256, 256)); a = gaussian_filter(x, (9, .7), mode="wrap"); b = gaussian_filter(np.random.default_rng(4).standard_normal((256, 256)), (22, 2.6), mode="wrap"); x = a / a.std() + .8 * b / b.std()
    Image.fromarray(np.clip(128 + x * 36, 0, 255).astype("B")).save(arq)


if __name__ == "__main__":
    pelagem(sys.argv[1] + "/pelagem.png")
    leao().grava(sys.argv[1] + "/leao.glb"); ave("coruja").grava(sys.argv[1] + "/coruja.glb"); ave("aguia").grava(sys.argv[1] + "/aguia.glb")
