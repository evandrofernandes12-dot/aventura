"""Corpo humano a partir da malha e das formas do MakeHuman (dados CC0). Só numpy.
Unidades: metros, Y para cima, frente = +Z (como no MakeHuman)."""
import gzip, json, os
from functools import lru_cache
import numpy as np
RAIZ = os.environ.get("MPFB", "/home/user/makehumancommunity/mpfb2/src/mpfb/data")
ALVOS = RAIZ + "/targets"

@lru_cache(None)
def base():
    v, vt, f, ft, g, grupos, c = [], [], [], [], [], [], -1
    for l in open(RAIZ + "/3dobjs/base.obj"):
        p = l.split()
        if not p: continue
        if p[0] == "v": v.append([float(x) for x in p[1:4]])
        elif p[0] == "vt": vt.append([float(x) for x in p[1:3]])
        elif p[0] == "g": grupos.append(p[1]); c = len(grupos) - 1
        elif p[0] == "f":
            q = [x.split("/") for x in p[1:]]
            f.append([int(x[0]) - 1 for x in q]); ft.append([int(x[1]) - 1 for x in q]); g.append(c)
    return np.array(v), np.array(vt), f, ft, np.array(g), grupos

@lru_cache(None)
def alvo(nome):
    d = np.zeros_like(base()[0]); a = f"{ALVOS}/{nome}.target.gz"
    for l in gzip.open(a, "rt"):
        p = l.split()
        if len(p) == 4 and p[0][0] != "#": d[int(p[0])] += [float(x) for x in p[1:]]
    return d

def _partes(x, nomes):
    """peso de cada nome (igualmente espaçados em 0..1)"""
    n = len(nomes) - 1; i = min(int(x * n), n - 1); t = x * n - i
    return {nomes[i]: 1 - t, nomes[i + 1]: t}

def molda(genero=.5, idade=.5, musculo=.5, peso=.5, altura=.5, proporcao=.6, raca=None, busto=.5, detalhes=None):
    """genero 0=f 1=m; idade: 0 bebê, .19 criança, .5 jovem, 1 idoso."""
    v = base()[0].copy(); raca = raca or {"caucasian": 1.0}
    G = {"female": 1 - genero, "male": genero}
    I = ({"baby": 1 - idade / .1875, "child": idade / .1875} if idade < .1875 else {"child": 1 - (idade - .1875) / .3125, "young": (idade - .1875) / .3125} if idade < .5
         else {"young": 1 - (idade - .5) * 2, "old": (idade - .5) * 2})
    M = _partes(musculo, ["minmuscle", "averagemuscle", "maxmuscle"]); P = _partes(peso, ["minweight", "averageweight", "maxweight"])
    def soma(nome, w):
        if w > 1e-3 and os.path.exists(f"{ALVOS}/{nome}.target.gz"): v[:] += alvo(nome) * w
    for g, wg in G.items():
        for i, wi in I.items():
            for r, wr in raca.items(): soma(f"macrodetails/{r}-{g}-{i}", wg * wi * wr)
            for m, wm in M.items():
                for p, wp in P.items():
                    w = wg * wi * wm * wp
                    soma(f"macrodetails/universal-{g}-{i}-{m}-{p}", w)
                    a = "maxheight" if altura > .5 else "minheight"; soma(f"macrodetails/height/{g}-{i}-{m}-{p}-{a}", w * abs(altura - .5) * 2)
                    a = "idealproportions" if proporcao > .5 else "uncommonproportions"; soma(f"macrodetails/proportions/{g}-{i}-{m}-{p}-{a}", w * abs(proporcao - .5) * 2)
                    if g == "female":
                        a = "maxcup" if busto > .5 else "mincup"; soma(f"breast/{g}-{i}-{m}-{p}-{a}-averagefirmness", w * abs(busto - .5) * 2)
    for n, w in (detalhes or {}).items(): v += alvo(n) * w
    v *= .1
    v[:, 1] -= v[vgrupo("joint-ground")][:, 1].mean()
    return v

@lru_cache(None)
def vgrupo(nome):
    _, _, f, _, g, grupos = base(); i = grupos.index(nome)
    return np.unique([x for k in np.nonzero(g == i)[0] for x in f[k]])

def junta(v, nome): return v[vgrupo("joint-" + nome)].mean(0)

# osso do jogo <- ossos do rig "game_engine"
OSSOS = ["quadril", "tronco", "peito", "pescoco", "cabeca"] + [n + l for l in "ED" for n in ["ombro", "braco", "ante", "mao", "dedos", "pontas", "polegar", "coxa", "canela", "pe", "bico"]]
def _mapa():
    m = {"Root": "quadril", "pelvis": "quadril", "spine_01": "tronco", "spine_02": "peito", "spine_03": "peito", "neck_01": "pescoco", "head": "cabeca"}
    for a, l in (("l", "E"), ("r", "D")):
        m.update({f"clavicle_{a}": "ombro" + l, f"upperarm_{a}": "braco" + l, f"lowerarm_{a}": "ante" + l, f"hand_{a}": "mao" + l, f"thigh_{a}": "coxa" + l, f"calf_{a}": "canela" + l, f"foot_{a}": "pe" + l, f"ball_{a}": "bico" + l})
        for d in ("index", "middle", "ring", "pinky"): m.update({f"{d}_01_{a}": "dedos" + l, f"{d}_02_{a}": "pontas" + l, f"{d}_03_{a}": "pontas" + l})
        for k in "123": m[f"thumb_0{k}_{a}"] = "polegar" + l
    return m

@lru_cache(None)
def pesos():
    w = np.zeros((len(base()[0]), len(OSSOS))); m = _mapa()
    for osso, l in json.load(open(RAIZ + "/rigs/standard/weights.game_engine.json"))["weights"].items():
        k = OSSOS.index(m[osso])
        for i, p in l: w[i, k] += p
    s = w.sum(1, keepdims=True); w[s[:, 0] < 1e-6, 4] = 1; return w / w.sum(1, keepdims=True)

def juntas(v):
    """posição e direção de repouso de cada osso (cabeça, ponta)"""
    J = lambda n: junta(v, n); r = {}
    r["quadril"] = ((J("l-upper-leg") + J("r-upper-leg")) / 2, J("spine-3")); r["tronco"] = (J("spine-3"), J("spine-2"))
    r["peito"] = (J("spine-2"), J("neck")); r["pescoco"] = (J("neck"), J("head")); r["cabeca"] = (J("head"), J("head-2"))
    for a, l in (("l", "E"), ("r", "D")):
        K = lambda n: J(f"{a}-{n}")
        r["ombro" + l] = (K("clavicle"), K("shoulder")); r["braco" + l] = (K("shoulder"), K("elbow")); r["ante" + l] = (K("elbow"), K("hand"))
        r["mao" + l] = (K("hand"), K("finger-3-1")); r["dedos" + l] = (K("finger-3-1"), K("finger-3-2")); r["pontas" + l] = (K("finger-3-2"), K("finger-3-4"))
        r["polegar" + l] = (K("finger-1-2"), K("finger-1-4"))
        r["coxa" + l] = (K("upper-leg"), K("knee")); r["canela" + l] = (K("knee"), K("ankle")); r["pe" + l] = (K("ankle"), K("foot-1")); r["bico" + l] = (K("foot-1"), K("foot-2"))
    return r

if __name__ == "__main__":
    v = molda(genero=0, idade=.45, musculo=.65, peso=.45, raca={"african": .7, "caucasian": .3}); c = vgrupo("body")
    print("altura", np.ptp(v[c][:, 1]), "largura", np.ptp(v[c][:, 0])); [print(k, a.round(3), b.round(3)) for k, (a, b) in juntas(v).items() if k[-1] != "D"]
    print("sem peso:", (pesos().sum(1) < .99).sum())
