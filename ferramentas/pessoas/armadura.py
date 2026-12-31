"""Armadura moldada no corpo: recorta pedaços do próprio traje, engrossa com chanfro e pinta metal, couro e pano.
Cada herói é um dicionário em VISUAL; cada placa é uma função que diz a distância (em metros) até a borda, positiva por dentro."""
import numpy as np
from PIL import Image, ImageFilter
import trajes as T
from trajes import medidas, linha, tri, normais
_r = np.random.default_rng(7); TAB = _r.random((32, 32, 32))
def ruido(p, f, o=3):
    s = np.zeros(len(p)); a = .5
    for k in range(o):
        q = p * f + 7.3 * k; i = np.floor(q).astype(int); u = q - i; u = u * u * (3 - 2 * u); r = 0
        for d in np.ndindex(2, 2, 2):
            r = r + TAB[tuple(((i + d) % 32).T)] * np.prod([u[:, k] if d[k] else 1 - u[:, k] for k in range(3)], 0)
        s += a * r; a *= .5; f *= 2.1
    return s / (1 - .5 ** o)
def poli(x, y, pts):  # positivo por dentro
    return -T.poli(x, y, pts)
def degrau(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

class Co:
    """coordenadas do corpo para desenhar placas"""
    def __init__(s, p, n, w, jt):
        s.p, s.n, s.jt, s.w = p, n, jt, w; m = s.m = medidas(p, w, jt); s.y, s.ax = m["y"], m["ax"]; s.L = m["omb"] - m["q"]; zc = (jt["tronco"][2] + jt["peito"][2]) / 2
        s.v = (s.y - m["q"]); s.u = s.v / s.L; s.lx = np.arctan2(s.ax, p[:, 2] - zc); s.X = s.lx * .15; s.fr = p[:, 2] > zc; s.z = p[:, 2] - zc
        s.br = s.tubo("braco", "ante", (0, 1, 0)); s.an = s.tubo("ante", "mao", (0, 1, 0)); s.co = s.tubo("coxa", "canela", (0, 0, 1)); s.ca = s.tubo("canela", "pe", (0, 0, 1)); s.braco = m["braco"]; s.perna = m["perna"]
    def tubo(s, a, b, cima):
        """(ao longo em metros, volta em radianos com 0 = 'cima', comprimento, raio)"""
        r = [np.zeros(len(s.p)) for _ in range(4)]
        for l in "ED":
            A, B = s.jt[a + l], s.jt[b + l]; d = B - A; c = np.linalg.norm(d); d = d / c; k = s.p[:, 0] * A[0] > 0; q = s.p - A; t = q @ d; e = q - t[:, None] * d
            c1 = np.array(cima, float); c1 -= d * (c1 @ d); c1 /= np.linalg.norm(c1); c2 = np.cross(d, c1); c2 *= np.sign(c2 @ (np.array([A[0], 0, 0]) if cima[2] else np.array([0, 0, 1])) + 1e-9)
            for i, x in enumerate((t, np.arctan2(e @ c2, e @ c1), np.full(len(t), c), np.linalg.norm(e, axis=1))): r[i] = np.where(k, x, r[i])
        return r
    # ---- placas: cada uma devolve distância
    def torso(s, pts, folga=.2): return np.minimum(poli(s.X, s.u * .5, [(a * .15, b * .5) for a, b in pts]), folga - s.ax)

def P(nome, **k): return dict(nome=nome) | k
def peito_m(c): return c.torso([(.04, .93), (.5, 1.02), (1.0, .98), (1.28, .84), (1.22, .70), (.8, .60), (.3, .60), (.04, .66)])
def abd(i):
    y = [(.545, .44), (.41, .31), (.28, .18)][i]; return lambda c: c.torso([(.045, y[0]), (.42, y[0] - .012), (.56 - .03 * i, y[0] - .05), (.52 - .03 * i, y[1] - .01), (.045, y[1] + .012)])
def lado(c): return c.torso([(.72, .55), (1.2, .64), (1.62, .60), (1.6, .38), (1.45, .2), (.85, .24), (.66, .4)], .17)
def lombo(c): return c.torso([(2.0, .98), (2.6, 1.05), (3.05, 1.0), (3.05, .56), (2.5, .52), (1.95, .68)])
def rins(c): return c.torso([(1.95, .5), (2.9, .46), (2.95, .22), (2.2, .2), (1.85, .3)])
def espinha(c): return np.maximum.reduce([c.torso([(3.02 - .16, y), (3.2, y), (3.2, y - .06), (3.02 - .12, y - .06)]) for y in np.arange(.98, .2, -.085)])
def cinto(c): return np.where(c.braco < .5, .022 - np.abs(c.v - .05 - .018 * np.cos(c.lx)), -1)
def fivela(c): return np.where(c.fr, np.minimum(.04 - c.ax, .03 - np.abs(c.v - .067)) , -1)
def gola(c): return np.where(c.ax < .1, c.y - c.m["omb"] - .055, -1)
def ombro(a, b, bico=.25, volta=1.75):
    def f(c):
        t, g, L, r = c.br; g = np.abs(g); return np.minimum(np.minimum(np.minimum(t - a, b + .04 * bico * np.cos(np.minimum(g * 1.6, 3.14)) - t), (volta - g) * .055), .125 - r)
    return f
def antebraco(a, b, volta=2.3):
    def f(c):
        t, g, L, r = c.an; return np.minimum(np.minimum(t - a * L, b * L - t), (volta - np.abs(g)) * .035) - 9 * (r > .1)
    return f
def coxa(c): t, g, L, r = c.co; g = g - .45; return np.minimum(poli(t, g * .08, [(.13, -.055), (.1, .02), (.16, .085), (.3, .07), (.335, 0), (.3, -.05)]), .15 - r)
def joelho(c): t, g, L, r = c.co; return np.minimum(poli(t - L, g * .055, [(-.075, 0), (-.04, .05), (.03, .05), (.075, 0), (.03, -.05), (-.04, -.05)]), .12 - r)
def canela(a=.16, b=.8):
    def f(c):
        t, g, L, r = c.ca; return np.minimum(poli(t / L, g * .05, [(a, 0), (a + .05, .06), (.5, .066), (b, .035), (b + .05, 0), (b, -.035), (.5, -.066), (a + .05, -.06)]), .1 - r)
    return f
def busto(c): return c.torso([(.0, .86), (.35, .99), (.95, 1.0), (1.3, .86), (1.3, .66), (.95, .55), (.4, .51), (.0, .47)])
def esterno(c): return c.torso([(0, .97), (.13, .9), (.2, .78), (0, .62)])

# ---------------------------------------------------------------- corte e volume
def fatia(p, w, n, vt, f, ft, s):
    """divide os triângulos na linha s = 0, guardando os dois lados"""
    p, w, n, vt, s = [list(x) for x in (p, w, n, vt, s)]; F, FT = [], []; mem, mu = {}, {}
    for q, u in zip(f, ft):
        a = [s[i] for i in q]
        if min(a) >= 0 or max(a) <= 0: F.append(q); FT.append(u); continue
        lados = {1: ([], []), -1: ([], [])}
        for k in range(len(q)):
            i, j_, ui, uj = q[k], q[(k + 1) % len(q)], u[k], u[(k + 1) % len(q)]
            for sg, (nq, nu) in lados.items():
                if s[i] * sg >= 0: nq.append(i); nu.append(ui)
            if s[i] * s[j_] < 0:
                c = (min(i, j_), max(i, j_)); t = s[c[0]] / (s[c[0]] - s[c[1]])
                if c not in mem:
                    mem[c] = len(p)
                    for l in (p, w, n): l.append(l[c[0]] * (1 - t) + l[c[1]] * t)
                    s.append(0.0)
                x, y = (ui, uj) if i < j_ else (uj, ui); cu = (x, y, c)
                if cu not in mu: mu[cu] = len(vt); vt.append(vt[x] * (1 - t) + vt[y] * t)
                for nq, nu in lados.values(): nq.append(mem[c]); nu.append(mu[cu])
        for nq, nu in lados.values():
            for k in range(1, len(nq) - 1): F.append((nq[0], nq[k], nq[k + 1])); FT.append((nu[0], nu[k], nu[k + 1]))
    return [np.array(x) for x in (p, w, n, vt)] + [F, FT]

def ergue(p, w, vt, f, ft, jt, placas):
    """uma malha com todas as placas, já com volume"""
    n0 = normais(p, tri(f)); P_, W_, F_, FT_, U_ = [], [], [], [], []; b = bu = 0; f0, ft0 = tri(f), tri(ft)
    for pl in placas:
        s0 = pl["f"](Co(p, n0, w, jt)); k = [i for i, q in enumerate(f0) if max(s0[x] for x in q) > -.02]
        if not k: print("vazia", pl["nome"]); continue
        q, wq, nq, vq, fq, uq = p, w, n0, vt, [f0[i] for i in k], [ft0[i] for i in k]; ch = pl.get("chanfro", .006)
        for nivel in (0.0, ch, ch * 2.6):
            s = pl["f"](Co(q, nq, wq, jt)); q, wq, nq, vq, fq, uq = fatia(q, wq, nq, vq, fq, uq, s - nivel)
        s = pl["f"](Co(q, nq, wq, jt)); m = [i for i, x in enumerate(fq) if np.mean([s[y] for y in x]) > 1e-5]; fq, uq = [fq[i] for i in m], [uq[i] for i in m]
        if not fq: print("vazia", pl["nome"]); continue
        nq = nq / np.maximum(np.linalg.norm(nq, axis=1, keepdims=True), 1e-9); h = pl.get("h", .01)
        alt = -.002 + (h + .002) * np.clip(s / ch, 0, 1) ** .7 + pl.get("bojo", .004) * degrau(ch, ch + .05, s)
        if "quina" in pl: alt = alt + pl["quina"](Co(q, nq, wq, jt)) * np.clip(s / ch, 0, 1)
        q = q + nq * alt[:, None]; us = np.unique([x for y in fq for x in y]); mp = {x: i + b for i, x in enumerate(us)}; uu = np.unique([x for y in uq for x in y]); mu = {x: i + bu for i, x in enumerate(uu)}
        P_.append(q[us]); W_.append(wq[us]); U_.append(vq[uu]); F_ += [[mp[x] for x in y] for y in fq]; FT_ += [[mu[x] for x in y] for y in uq]; b += len(us); bu += len(uu)
    return np.concatenate(P_), np.concatenate(W_), np.concatenate(U_), F_, FT_

# ---------------------------------------------------------------- pintura: cor, relevo, aspereza+metal e luz
def quadro(p, w, vt, f, ft, tam):
    n = normais(p, tri(f)); at = np.concatenate([p, n, w], 1); M = np.zeros((tam, tam, at.shape[1]), np.float32); ok = np.zeros((tam, tam), bool)
    uv = vt - np.floor(np.where((vt < -1e-4) | (vt > 1.0001), vt, 0)); uv = np.stack([uv[:, 0] * tam, (1 - uv[:, 1]) * tam], 1); a3 = a2 = 0
    for q, u in zip(tri(f), tri(ft)):
        A, B_, D = uv[list(u)]; lo = np.maximum(np.floor(np.min([A, B_, D], 0)) - 1, 0).astype(int); hi = np.minimum(np.ceil(np.max([A, B_, D], 0)) + 2, tam).astype(int)
        if (hi <= lo).any(): continue
        den = (B_[1] - D[1]) * (A[0] - D[0]) + (D[0] - B_[0]) * (A[1] - D[1])
        if abs(den) < 1e-9: continue
        a2 += abs(den) / 2; a3 += np.linalg.norm(np.cross(p[q[1]] - p[q[0]], p[q[2]] - p[q[0]])) / 2
        X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + .5, np.arange(lo[1], hi[1]) + .5)
        l0 = ((B_[1] - D[1]) * (X - D[0]) + (D[0] - B_[0]) * (Y - D[1])) / den; l1 = ((D[1] - A[1]) * (X - D[0]) + (A[0] - D[0]) * (Y - D[1])) / den; l2 = 1 - l0 - l1
        tol = -2.2 / max(1, np.sqrt(abs(den))); m = (l0 >= tol) & (l1 >= tol) & (l2 >= tol); m0 = (l0 >= 0) & (l1 >= 0) & (l2 >= 0); sub = ok[lo[1]:hi[1], lo[0]:hi[0]]; m &= (~sub) | m0
        val = l0[..., None] * at[q[0]] + l1[..., None] * at[q[1]] + l2[..., None] * at[q[2]]; M[lo[1]:hi[1], lo[0]:hi[0]][m] = val[m]; sub[m] = True
    return M, ok, np.sqrt(a3 / max(a2, 1))
def mistura(a, b, m):
    m = np.clip(m, 0, 1); return a * (1 - m[:, None]) + np.asarray(b) * m[:, None] if a.ndim == 2 else a * (1 - m) + b * m
MAT = {  # cor vem do herói; aqui a aspereza, o metal e o jeito de gastar
    "aco": (.36, .92), "bronze": (.4, .9), "couro": (.62, .0), "pano": (.85, .0), "malha": (.6, .25), "laca": (.28, .35)}
def pintura(p, w, vt, f, ft, jt, vis, tam, tinta=None):
    M, ok, mpt = quadro(p, w, vt, f, ft, tam); V = M[ok].astype(float); c = Co(V[:, :3], V[:, 3:6], V[:, 6:], jt); N = len(V); q = V[:, :3]
    r1, r2, r3 = ruido(q, 9), ruido(q, 38), ruido(q, 150, 2); cor = np.tile(np.array(vis["base"], float), (N, 1)); rg, mt = MAT[vis.get("tipo", "pano")]; rug = np.full(N, rg); met = np.full(N, mt); luz = np.zeros((N, 3)); alt = r3 * .0006
    cor *= (.72 + .56 * r1)[:, None] * (.85 + .3 * r3)[:, None]
    if tinta: cor, rug, met, alt, luz = tinta(c, cor, rug, met, alt, luz, (r1, r2, r3))
    for pl in vis["placas"]:
        s = pl["f"](c); ch = pl.get("chanfro", .006); d = np.clip(s / .0015 + .5, 0, 1); cp = np.array(pl["cor"], float); rg, mt = MAT[pl.get("mat", "aco")]
        cor = mistura(cor, cor * .28, np.where(s < 0, np.exp(s / .009), 0))  # sombra encostada na borda
        k = (.66 + .68 * r1) * (.86 + .28 * r2); x = cp * k[:, None]; risco = np.clip((ruido(q * [1, .16, 1], 260, 1) - .77) / .08, 0, 1) * (r1 > .47)
        gasto = np.clip(np.exp(-np.abs(s - ch) / .0028) * 1.5 * (r2 + .25) - .35, 0, 1); suj = np.exp(-np.clip(s, 0, 1) / .02) * .4 * r1
        x = x * (1 - suj)[:, None]; metal = mt > .5; x = mistura(x, cp * 1.9 + .1 if metal else cp * 1.7 + .05, np.maximum(gasto * .85, risco * .4)); rr = np.clip(rg + .3 * (r2 - .45) + .12 * suj - .1 * gasto, .16, 1)
        filete = pl.get("filete"); a = r3 * .0003 - risco * .0004 + r2 * pl.get("amassa", .0012)
        if filete is not None: g = np.clip((.0028 - np.abs(s - ch * 2.6 - .003)) / .0012 + .5, 0, 1); x = mistura(x, filete, g); rr = mistura(rr, .3, g); a = a + g * .0012
        if "risca" in pl:  # sulcos desenhados na placa
            l = pl["risca"](c); g = np.exp(-(l / .0022) ** 2); x = mistura(x, x * .3, g); a = a - g * .0018
        if "luz" in pl: g = np.exp(-(pl["luz"](c) / pl.get("larg", .0026)) ** 2) * (s > ch); x = mistura(x, np.array(pl["cor_luz"]) * .8, g); luz = mistura(luz * (1 - d)[:, None], pl["cor_luz"], g * d); a = a - g * .0012
        else: luz = luz * (1 - d)[:, None]
        cor = mistura(cor, x, d); rug = mistura(rug, rr, d); met = mistura(met, np.where(risco > .5, mt, mt), d); alt = mistura(alt, a + .001, d)
    def img(v, fundo):
        a = np.zeros((tam, tam) + v.shape[1:]); a[:] = fundo; a[ok] = v; return a
    H = img(alt, alt.mean()); H = np.asarray(Image.fromarray(H.astype(np.float32)).filter(ImageFilter.GaussianBlur(.5)) if False else H); gy, gx = np.gradient(H); k = vis.get("relevo", 1.0) / mpt
    nx, ny = -gx * k, gy * k; borda = np.asarray(Image.fromarray((ok * 255).astype("uint8")).filter(ImageFilter.MinFilter(5))) > 0; nx, ny = np.clip(nx, -1.2, 1.2) * borda, np.clip(ny, -1.2, 1.2) * borda; ln = np.sqrt(nx ** 2 + ny ** 2 + 1)
    nm = np.stack([nx / ln, ny / ln, 1 / ln], -1) * .5 + .5; u8 = lambda a: Image.fromarray((np.clip(a, 0, 1) * 255).astype("uint8"))
    return u8(np.concatenate([img(cor, cor.mean(0)), np.ones((tam, tam, 1))], -1)), u8(nm), u8(np.stack([np.ones((tam, tam)), img(rug, .7), img(met, 0)], -1)), u8(img(luz + np.clip(cor * .6 + .01, 0, .11), 0))
