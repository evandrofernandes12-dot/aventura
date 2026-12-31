"""Trajes dos heróis multiversais: desenha padrões na roupa a partir da posição 3D de cada ponto do pano."""
import numpy as np
from PIL import Image
import corpo as C
B = {o: i for i, o in enumerate(C.OSSOS)}
def tri(f): return [(q[0], q[i], q[i + 1]) for q in f for i in range(1, len(q) - 1)]
def normais(p, t):
    t = np.array(t); n = np.zeros_like(p); c = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]])
    for k in range(3): np.add.at(n, t[:, k], c)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
def pinta(im, p, w, vt, f, ft, fn, jt, tam):
    T = max(tam, 1024); im = im.convert("RGBA").resize((T, T), Image.LANCZOS); a = np.asarray(im).astype(float) / 255
    lum = a[..., :3] @ [.3, .59, .11]; n = normais(p, tri(f)); at = np.concatenate([p, n, w], 1)
    M = np.zeros((T, T, at.shape[1])); ok = np.zeros((T, T), bool); uv = vt - np.floor(np.where((vt < -1e-4) | (vt > 1.0001), vt, 0)); uv = np.stack([uv[:, 0] * T, (1 - uv[:, 1]) * T], 1)
    for q, u in zip(tri(f), tri(ft)):
        A, B_, D = uv[list(u)]; lo = np.maximum(np.floor(np.min([A, B_, D], 0)) - 1, 0).astype(int); hi = np.minimum(np.ceil(np.max([A, B_, D], 0)) + 2, T).astype(int)
        if (hi <= lo).any(): continue
        den = (B_[1] - D[1]) * (A[0] - D[0]) + (D[0] - B_[0]) * (A[1] - D[1])
        if abs(den) < 1e-9: continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + .5, np.arange(lo[1], hi[1]) + .5)
        l0 = ((B_[1] - D[1]) * (X - D[0]) + (D[0] - B_[0]) * (Y - D[1])) / den; l1 = ((D[1] - A[1]) * (X - D[0]) + (A[0] - D[0]) * (Y - D[1])) / den; l2 = 1 - l0 - l1
        tol = -1.6 / max(1, np.sqrt(abs(den))); m = (l0 >= tol) & (l1 >= tol) & (l2 >= tol); m0 = (l0 >= 0) & (l1 >= 0) & (l2 >= 0)
        sub = ok[lo[1]:hi[1], lo[0]:hi[0]]; m &= (~sub) | m0
        val = l0[..., None] * at[q[0]] + l1[..., None] * at[q[1]] + l2[..., None] * at[q[2]]; M[lo[1]:hi[1], lo[0]:hi[0]][m] = val[m]; sub[m] = True
    med = np.median(lum[ok]); k = np.clip(1 + (lum[ok] / max(med, .04) - 1) * .35, .7, 1.3)
    V = M[ok]; V[:, 5] = np.clip((V[:, 2] - jt['peito'][2]) * 30, -1, 1); cor = fn(V[:, :3], V[:, 3:6], V[:, 6:], jt); a[..., :3] = cor.mean(0); a[ok, :3] = np.clip(cor * k[:, None], 0, 1); a[..., 3] = 1
    return Image.fromarray((a * 255).astype("uint8"), "RGBA")
def recorta(p, w, vt, f, ft, fn, jt):
    """fica só onde fn(p) > 0, com a borda lisa"""
    if fn.__name__ != "gola_baixa": f, ft = so_fora(p, w, f, ft, jt)
    p, w, vt = [list(x) for x in (p, w, vt)]; s = list(fn(np.array(p), np.array(w), jt)); F, FT = [], []; mem, memu = {}, {}
    for q, u in zip(tri(f), tri(ft)):
        if min(s[i] for i in q) >= 0: F.append(list(q)); FT.append(list(u)); continue
        if max(s[i] for i in q) < 0: continue
        nq, nu = [], []
        for k in range(3):
            a, b, ua, ub = q[k], q[(k + 1) % 3], u[k], u[(k + 1) % 3]
            if s[a] >= 0: nq.append(a); nu.append(ua)
            if (s[a] >= 0) != (s[b] >= 0):
                c = (min(a, b), max(a, b)); t = s[c[0]] / (s[c[0]] - s[c[1]])
                if c not in mem: mem[c] = len(p); p.append(p[c[0]] * (1 - t) + p[c[1]] * t); w.append(w[c[0]] * (1 - t) + w[c[1]] * t); s.append(0.0)
                x, y = (ua, ub) if a < b else (ub, ua); cu = (x, y, c)
                if cu not in memu: memu[cu] = len(vt); vt.append(vt[x] * (1 - t) + vt[y] * t)
                nq.append(mem[c]); nu.append(memu[cu])
        F.append(nq); FT.append(nu)
    return np.array(p), np.array(w), np.array(vt), F, FT
def so_fora(p, w, f, ft, jt):
    """tira o cordao e a camada de dentro do manto"""
    par = list(range(len(p)))
    def a(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for q in f:
        for i in q[1:]: par[a(i)] = a(q[0])
    g = {}
    for k, q in enumerate(f): g.setdefault(a(q[0]), []).append(k)
    fica = []; m = medidas(p, w, jt)
    for l in g.values():
        if len(l) < 700: continue
        c = np.array([p[f[k]].mean(0) for k in l]); n = np.array([np.cross(p[f[k][1]] - p[f[k][0]], p[f[k][2]] - p[f[k][0]]) for k in l]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        r = c - jt["tronco"]; r[:, 1] = 0; d = (n * r).sum(1) / np.maximum(np.linalg.norm(r, axis=1), 1e-6); br = np.array([m["braco"][f[k][0]] for k in l]); s = 1 if d.sum() >= 0 else -1
        if len(l) > 3000: print("casaco", len(l), "fora", (d * s > .1).sum(), "dentro", (d * s < -.1).sum())
        if len(l) < 3000: fica += l; continue
        from mathutils.bvhtree import BVHTree
        from mathutils import Vector
        t = BVHTree.FromPolygons(p.tolist(), [f[k] for k in l])
        for k, ci, ri, b in zip(l, c, r, br):
            u = ri / max(np.linalg.norm(ri), 1e-6)
            if b > .5 or ci[1] > jt["bracoE"][1] - .15 or t.ray_cast(Vector(ci + u * .002), Vector(u), .09)[0] is None: fica.append(k)
        print("fica", len(fica))
    return [f[k] for k in fica], [ft[k] for k in fica]
def forra(p, w, vt, f, ft, im, cor):
    """lado de dentro do casaco, de outra cor"""
    n = normais(p, tri(f)); m = len(p); mu = len(vt); a = np.asarray(im).copy(); T = a.shape[0]; a[:10, :10] = [int(c * 255) for c in cor] + [255]
    im = Image.fromarray(a); u = np.array([[4 / T, 1 - 4 / T]])
    return np.concatenate([p, p - n * .006]), np.concatenate([w, w]), np.concatenate([vt, u]), f + [[i + m for i in q[::-1]] for q in f], ft + [[mu] * len(q) for q in f], im
# ---------------------------------------------------------------- ajuda para desenhar
def mix(c, cor, m): m = np.clip(m, 0, 1)[:, None]; return c * (1 - m) + np.array(cor) * m
def faixa(d, larg, macio=.0016): return np.clip((larg - np.abs(d)) / macio + .5, 0, 1)
def dentro(d, macio=.0016): return np.clip(-d / macio + .5, 0, 1)
def seg(x, y, a, b):
    a, b = np.array(a), np.array(b); d = b - a; t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / (d @ d), 0, 1); return np.hypot(x - a[0] - t * d[0], y - a[1] - t * d[1])
def linha(x, y, pts): return np.min([seg(x, y, a, b) for a, b in zip(pts, pts[1:])], 0)
def poli(x, y, pts):
    d = linha(x, y, list(pts) + [pts[0]]); dent = np.zeros(len(x), bool)
    for (ax, ay), (bx, by) in zip(pts, list(pts[1:]) + [pts[0]]):
        c = ((ay > y) != (by > y)); dent ^= c & (x < (bx - ax) * (y - ay) / ((by - ay) if by != ay else 1e-9) + ax)
    return np.where(dent, -d, d)
def medidas(p, w, jt):
    H = jt["pescoco"][1]; braco = sum(w[:, B[k + l]] for k in ("braco", "ante", "mao") for l in "ED"); perna = sum(w[:, B[k + l]] for k in ("coxa", "canela", "pe") for l in "ED")
    return dict(x=p[:, 0], y=p[:, 1], z=p[:, 2], ax=abs(p[:, 0]), braco=braco, perna=perna, jt=jt, q=jt["quadril"][1], omb=jt["bracoE"][1], pes=H, joe=jt["canelaE"][1], cot=abs(jt["anteE"][0]), pul=abs(jt["maoE"][0]), obx=abs(jt["bracoE"][0]), xper=abs(jt["coxaE"][0]))
def ao_longo(p, jt, a, b):
    """0 no começo do osso, 1 no fim (lado mais perto)"""
    r = np.zeros(len(p))
    for l, s in (("E", p[:, 0] * jt["bracoE"][0] >= 0), ("D", p[:, 0] * jt["bracoD"][0] > 0)):
        d = jt[b + l] - jt[a + l]; r = np.where(s, (p - jt[a + l]) @ d / (d @ d), r)
    return r
# ---------------------------------------------------------------- os quatro
def trovoada(p, n, w, jt):
    m = medidas(p, w, jt); x, y, z, ax = m["x"], m["y"], m["z"], m["ax"]; fr = n[:, 2] > -.1
    base = np.tile([.055, .085, .24], (len(p), 1)); AM, CI, NU = (1.0, .82, .1), (.35, .85, 1.0), (.62, .7, .95)
    t = m["braco"] < .5; y0 = m["omb"] + .0
    # nuvens nos ombros, com borda de gominhos
    nu = np.min([np.hypot(ax - cx, (y - (y0 + cy))) - r for cx, cy, r in ((.02, .03, .05), (.07, -.005, .05), (.12, -.035, .05), (.165, -.075, .045))], 0); nu = np.where(y > y0 + .02, -1, nu)
    ab = ao_longo(p, jt, "braco", "ante"); ang = np.arctan2(p[:, 2] - jt["bracoE"][2], p[:, 1] - np.interp(ax, [m["obx"], m["cot"]], [m["omb"], jt["anteE"][1]]))
    nub = ab - .38 - .07 * np.abs(np.sin(ang * 2.5))
    c = mix(base, NU, np.where(t, dentro(nu), dentro(nub, .02))); c = mix(c, (.95, .97, 1), np.where(t, dentro(nu + .016), dentro(nub + .1, .02)))
    c = mix(c, CI, np.where(t, faixa(nu - .004, .003), 0))
    # raio que cruza o peito e desce
    pts = [(.085, y0 - .03), (.0, y0 - .125), (.045, y0 - .135), (-.055, y0 - .255), (-.012, y0 - .26), (-.075, m["q"] + .03)]
    if True:
        larg = np.interp(y, [m["q"], y0 - .05], [.006, .017]); d = linha(x, y, pts); c = mix(c, CI, np.where(t & fr, dentro(d - larg - .006), 0)); c = mix(c, AM, np.where(t & fr, dentro(d - larg), 0))
    lado = m["perna"] > .5; fora = (ax - np.interp(y, [0, m["joe"], m["q"]], [abs(jt["peE"][0]), abs(jt["canelaE"][0]), abs(jt["coxaE"][0])]))
    zig = z - jt["canelaE"][2] - .022 * (2 * np.abs((y * 7.5) % 1 - .5) - .5) * 2
    c = mix(c, AM, np.where((y < m["q"] + .02) & (fora > .02), faixa(zig, .009), 0))
    c = mix(c, AM, np.where(t, faixa(y - (m["q"] + .075 + .012 * np.cos(x * 22)), .013), 0)); c = mix(c, AM, np.where(t, dentro(y0 + .062 - y), 0))
    am = ao_longo(p, jt, "ante", "mao"); return mix(c, AM, np.where(~t, faixa(am - .12, .035, .02), 0))
def penas(u, v, pu, pv):
    """camadas de penas: devolve 0..1 dentro de cada pena e a borda"""
    lin = np.floor(v / pv); uu = (u / pu + .5 * (lin % 2)) % 1 - .5; vv = v / pv - lin; r = np.hypot(uu * 1.75, 1 - vv); return np.clip(1 - vv, 0, 1), np.where(np.abs(r - .87) < .13, 1.0, 0.0), r > 1
def labareda(p, n, w, jt):
    m = medidas(p, w, jt); x, y, z, ax = m["x"], m["y"], m["z"], m["ax"]; t = m["braco"] < .5; y0 = m["omb"]; fr = n[:, 2]
    ESC, VER, LAR, AM = (.15, .025, .055), (.78, .07, .05), (1.0, .42, .05), (1.0, .84, .3); c = np.tile(ESC, (len(p), 1))
    lado = np.arctan2(x, z - .0) * .13; s, borda, _ = penas(lado, y, .062, .05); alt = np.clip((y - (y0 - .27)) / .3, 0, 1)
    v = y - (y0 - .3 + .95 * np.minimum(ax, .2)) # peito em V
    cor = np.stack([np.interp(alt, [0, .5, 1], [VER[k], LAR[k], AM[k]]) for k in range(3)], 1) * (.72 + .4 * s[:, None]); M = np.where(t, dentro(-v, .003), 0)[:, None]; c = c * (1 - M) + cor * M
    c = mix(c, (.42, .03, .03), np.where(t & (v > 0), borda * .75, 0)); c = mix(c, AM, np.where(t, faixa(v, .006), 0))
    # sol no peito
    d = np.hypot(x, y - (y0 - .105)); a = np.arctan2(x, y - (y0 - .105)); sol = d - .026 - .016 * np.maximum(0, np.cos(a * 8)) ** 2; f = t & (fr > 0)
    c = mix(c, (.3, .02, .03), np.where(f, dentro(sol - .007), 0)); c = mix(c, (1, .93, .55), np.where(f, dentro(sol), 0)); c = mix(c, LAR, np.where(f, faixa(d - .019, .0025), 0))
    ab = ao_longo(p, jt, "braco", "ante"); s2, b2, _ = penas(np.arctan2(p[:, 2], p[:, 1] - y0) * .06, -ab * .28, .05, .045); g = np.clip(1 - ab, 0, 1)
    cb = np.stack([np.interp(g, [0, .5, 1], [ESC[k], VER[k], LAR[k]]) for k in range(3)], 1) * (.75 + .35 * s2[:, None]); c = np.where(t[:, None], c, cb); c = mix(c, (.3, .02, .03), np.where(~t & (ab < .95), b2 * .6, 0))
    # labaredas subindo das botas
    jo = m["joe"]; an = np.arctan2(p[:, 2] - jt["canelaE"][2], ax - abs(jt["canelaE"][0])); ch = jo + .1 + .07 * np.abs(np.sin(an * 2.5)) + .03 * np.sin(an * 3 + 1); dd = y - ch
    c = mix(c, VER, dentro(dd, .003)); c = mix(c, LAR, dentro(dd + .035, .003)); c = mix(c, AM, dentro(dd + .075, .003))
    q = y - (m["q"] + .075 - .25 * np.maximum(0, .05 - ax) * (fr > 0)); return mix(c, AM, np.where(t, faixa(q, .012), 0))
def valete_traje(p, n, w, jt):
    m = medidas(p, w, jt); x, y, z, ax = m["x"], m["y"], m["z"], m["ax"]; t = m["braco"] < .5; y0 = m["omb"]; fr = n[:, 2] > 0
    c = np.tile([.05, .05, .085], (len(p), 1)); CI, RO, BR = (.1, .95, 1.0), (1.0, .16, .62), (.9, .93, 1.0)
    q = y - (y0 - .13); ou = np.abs(x) / .052 + np.abs(q) / .072 - 1; c = mix(c, CI, np.where(t & fr, faixa(ou, .09, .05), 0)); c = mix(c, RO, np.where(t & fr, dentro(ou + .42, .05), 0))
    for a, b in ((.062, .0), (.085, .03)): c = mix(c, CI if b == 0 else RO, np.where(t & fr & (y > m["q"] + .08), faixa(np.abs(ax - a - .25 * np.maximum(0, y - y0 + .1)), .0035), 0))
    c = mix(c, (.2, .2, .28), np.where(t, faixa(y - m["q"] - .06, .02), 0)); c = mix(c, CI, np.where(t & fr & (ax < .03), faixa(y - m["q"] - .06, .013), 0))
    pern = y < m["q"] + .02; cx = np.interp(y, [0, m["joe"], m["q"]], [abs(jt["peE"][0]), abs(jt["canelaE"][0]), abs(jt["coxaE"][0])]); lat = ax - cx
    c = mix(c, RO, np.where(pern & (lat > .02), faixa(z - jt["canelaE"][2], .0045), 0)); return mix(c, (.13, .13, .19), np.where(pern & fr, dentro(np.hypot(lat, (y - m["joe"]) * .8) - .05), 0))
def casaco_aberto(p, w, jt):
    m = medidas(p, w, jt); y = m["y"]; larg = np.interp(y, [m["joe"], m["q"], m["omb"] - .16, m["omb"] + .02], [.15, .088, .072, .058])
    r = np.where((p[:, 2] > jt["peito"][2] - .02) & (m["braco"] < .5), m["ax"] - larg, 1.0); r = np.minimum(r, (y - (m["joe"] - .17)) * 1.0); am = ao_longo(p, jt, "ante", "mao"); return np.minimum(r, np.where(m["braco"] > .5, (.78 - am) * .25, 1.0))
def valete_casaco(p, n, w, jt):
    m = medidas(p, w, jt); y, ax = m["y"], m["ax"]; CI, RO = (.1, .95, 1.0), (1.0, .16, .62); g = np.clip((y - m["joe"]) / (m["omb"] - m["joe"]), 0, 1)
    c = np.stack([np.interp(g, [0, 1], [a, b]) for a, b in zip((.2, .06, .38), (.1, .1, .3))], 1); s = casaco_aberto(p, w, jt)
    c = mix(c, CI, dentro(s - .011)); c = mix(c, (.05, .04, .14), faixa(s - .019, .004)); 
    cos = (n[:, 2] < 0) & (m["braco"] < .5); yy = y - (m["omb"] - .17); ou = ax / .075 + np.abs(yy) / .105 - 1
    c = mix(c, RO, np.where(cos, faixa(ou, .07, .04), 0)); c = mix(c, CI, np.where(cos, faixa(ou + .3, .05, .04), 0))
    ab = ao_longo(p, jt, "braco", "ante"); return mix(c, RO, np.where(m["braco"] > .5, faixa(ab - .55, .03, .015) + faixa(ab - .68, .012, .015), 0))
def cabelo_fogo(p, n, w, jt):
    y = p[:, 1]; t = jt["cabeca"][1]; g = np.interp(y, [t - .3, t - .14, t, t + .16], [0, .4, .75, 1]); return np.stack([np.interp(g, [0, .4, .75, 1], [a, b, c, d]) for a, b, c, d in zip((.72, .36, .1), (.42, .11, .03), (.24, .045, .02), (.13, .025, .018))], 1)
def cabelo_valete(p, n, w, jt):
    z = p[:, 2] - jt["cabeca"][2]; y = p[:, 1] - jt["cabeca"][1]; g = np.interp(z + (y - .1) * .6 + .015 * np.sin(p[:, 0] * 160), [.1, .15], [0, .55]); return np.stack([np.interp(g, [0, 1], [a, b]) for a, b in zip((.045, .042, .05), (.06, .42, .5))], 1)

def _raiz_ponta(p, jt, alto, baixo, cores):
    g = np.interp(p[:, 1] - jt["cabeca"][1], [baixo, (alto + baixo) / 2, alto], [2, 1, 0]); return np.stack([np.interp(g, [0, 1, 2], [c[k] for c in cores]) for k in range(3)], 1)
def _mechas(p, jt, c, cor, freq, corte):
    a = np.arctan2(p[:, 0], p[:, 2] - jt["cabeca"][2]); m = np.clip((np.sin(a * freq + p[:, 1] * 9) - corte) / .12, 0, 1)[:, None]; return c * (1 - m) + np.array(cor) * m
# ---------------------------------------------------------------- mago das runas (letras inventadas: traços num quadro de -1 a 1)
RUNAS = [[[(0, 1), (0.6, 0), (-0.6, 0), (0, 1)], [(-0.6, -0.55), (0.6, -0.55)]], [[(0, 1), (0.6, 0), (0, -1), (-0.6, 0), (0, 1)], [(0, 0.35), (0, -0.35)]], [[(0.4, 1), (-0.3, 0.65), (-0.55, 0), (-0.3, -0.65), (0.4, -1)], [(0, 0), (0.6, 0)]], [[(-0.5, 1), (0.5, 1), (-0.5, -1), (0.5, -1), (-0.5, 1)]], [[(-0.5, 1), (0.5, 1), (0.5, 0.1), (-0.5, 0.1), (-0.5, 1)], [(0, 0.1), (0, -1)]], [[(0, 1), (0.45, 0.75), (0.6, 0.3), (0.45, -0.15), (0, -0.4), (-0.45, -0.15), (-0.6, 0.3), (-0.45, 0.75), (0, 1)], [(-0.5, -0.9), (0.5, -0.9)]], [[(-0.6, 0.2), (0, 0.9), (0.6, 0.2)], [(-0.6, -0.7), (0, 0), (0.6, -0.7)]], [[(-0.55, 1), (-0.55, -0.2), (0, -0.75), (0.55, -0.2), (0.55, 1)], [(0, 0.8), (0, 0)]]]
def runa(u, v, alt, passo, semente=0):
    """fila de runas ao longo de v; devolve a distância ao traço"""
    k = np.floor(v / passo).astype(int); y = (v / passo - k - .5) * passo / (alt / 2); x = u / (alt / 2); d = np.full(len(u), 9.0)
    for i, r in enumerate(RUNAS):
        m = (k * 3 + semente) % len(RUNAS) == i
        if m.any(): d[m] = np.min([linha(x[m], y[m], t) for t in r], 0)
    return d * alt / 2
def mago(p, n, w, jt):
    m = medidas(p, w, jt); x, y, z, ax = m["x"], m["y"], m["z"], m["ax"]; t = m["braco"] < .5; y0 = m["omb"]; q = m["q"]; fr = z > jt["tronco"][2]
    ESM, CLA, OU, LUZ, MAR = (.02, .15, .13), (.05, .34, .27), (.86, .66, .28), (.35, 1.0, .72), (.8, .75, .62)
    g = np.clip((y - .1) / (y0 - .1), 0, 1); c = np.stack([np.interp(g, [0, .55, 1], [CLA[k], ESM[k], CLA[k]]) for k in range(3)], 1)
    # duas faixas claras que descem do ombro, com runas acesas
    cx = np.interp(y, [q - .3, q + .1, y0 - .05, y0 + .05], [.115, .062, .075, .07]); u = ax - cx; f = t & fr; L = .031
    c = mix(c, OU, np.where(f, dentro(np.abs(u) - L - .007), 0)); c = mix(c, MAR, np.where(f, dentro(np.abs(u) - L), 0)); c = mix(c, (.02, .4, .3), np.where(f, dentro(runa(u, y, .042, .06, 1) - .0042), 0))
    # nas costas, um círculo com estrela
    e = t & ~fr; cy = y0 - .16; r = np.hypot(x, y - cy); pts = [(.1 * np.sin(k * 4 * np.pi / 7), cy + .1 * np.cos(k * 4 * np.pi / 7)) for k in range(8)]
    c = mix(c, OU, np.where(e, faixa(r - .118, .005) + faixa(r - .1, .0028), 0)); c = mix(c, LUZ, np.where(e, dentro(linha(x, y, pts) - .003), 0))
    # cinto e barra
    c = mix(c, (.3, .15, .09), np.where(t, faixa(y - q - .09, .04), 0)); c = mix(c, OU, np.where(t, faixa(np.abs(y - q - .09) - .036, .006), 0)); fiv = np.hypot(x, y - q - .09); c = mix(c, OU, np.where(f, dentro(fiv - .04), 0)); c = mix(c, LUZ, np.where(f, dentro(fiv - .026), 0))
    b = p[t, 1].min() if t.any() else 0; a = np.arctan2(x, z - jt["tronco"][2]) * .22
    c = mix(c, OU, np.where(t, faixa(y - b - .13, .006) + faixa(y - b - .018, .02), 0)); c = mix(c, LUZ, np.where(t, dentro(runa(y - b - .078, a, .062, .085) - .0045), 0))
    am = ao_longo(p, jt, "ante", "mao"); an = np.arctan2(z - jt["anteE"][2], y - np.interp(ax, [m["cot"], m["pul"]], [jt["anteE"][1], jt["maoE"][1]])) * .07; br = m["braco"] > .5; fim = am[br].max() if br.any() else 1
    c = mix(c, OU, np.where(br, dentro(fim - .07 - am, .01) + faixa(am - fim + .38, .02, .01), 0)); return mix(c, LUZ, np.where(br, dentro(runa((am - fim + .22) * .25, an, .045, .055) - .004), 0))
def mago_traje(p, n, w, jt):
    m = medidas(p, w, jt); c = np.tile([.05, .075, .08], (len(p), 1)); return mix(c, (.86, .66, .28), np.where(m["braco"] < .5, faixa(m["y"] - m["omb"] - .062, .008), 0))
def gola_baixa(p, w, jt):  # deixa o pescoço à mostra: a cabeça passa a pertencer ao corpo
    m = medidas(p, w, jt); return m["omb"] + .012 + .035 * np.clip(-(p[:, 2] - jt["pescoco"][2]) / .06, -.6, 1) - m["y"] + 1.4 * np.maximum(0, m["ax"] - .085)
def mago_corte(p, w, jt):
    m = medidas(p, w, jt); fenda = np.where((p[:, 2] > jt["tronco"][2]) & (m["y"] < m["q"] + .02), m["ax"] - np.interp(m["y"], [.1, m["q"] - .02, m["q"] + .02], [.12, .012, -.01]), 1.0); return np.minimum(fenda, m["y"] - .2)
def cabelo_mago(p, n, w, jt): return _raiz_ponta(p, jt, .16, -.02, ((.42, .43, .44), (.36, .37, .38), (.2, .21, .22)))

def cabelo_branco2(p, n, w, jt): return _raiz_ponta(p, jt, .06, -.12, ((.6, .61, .64), (.42, .48, .6), (.06, .14, .42)))
