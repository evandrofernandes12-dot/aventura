"""Passa a captura de movimento (CMU, uso livre) para as juntas do jogo.
Uso: movimentos.py <pasta do cmu-mocap> <saida.json>. Ângulos em graus na ordem YXZ do Godot; repouso = braços e pernas para baixo, frente = -Z."""
import sys, json, math
import numpy as np
RAIZ, SAIDA = sys.argv[1:3]
MAPA = {"quadril": "Hips", "tronco": "Spine1", "cabeca": "Head"}
for a, l in (("Left", "E"), ("Right", "D")): MAPA.update({"braco" + l: a + "Arm", "ante" + l: a + "ForeArm", "mao" + l: a + "Hand", "coxa" + l: a + "UpLeg", "canela" + l: a + "Leg", "pe" + l: a + "Foot"})
PAI = {"quadril": None, "tronco": "quadril", "cabeca": "tronco"}
for l in "ED": PAI.update({"braco" + l: "tronco", "ante" + l: "braco" + l, "mao" + l: "ante" + l, "coxa" + l: "quadril", "canela" + l: "coxa" + l, "pe" + l: "canela" + l})
def eixo(a, i):
    c, s = np.cos(a), np.sin(a); o, u = np.zeros_like(a), np.ones_like(a)
    m = {0: [[u, o, o], [o, c, -s], [o, s, c]], 1: [[c, o, s], [o, u, o], [-s, o, c]], 2: [[c, -s, o], [s, c, o], [o, o, u]]}[i]; return np.moveaxis(np.array(m), -1, 0)
def le(arq):
    L = open(f"{RAIZ}/data/{arq}").read().split("\n"); nos, pilha, i = [], [], 0; fim = False
    while not L[i].startswith("MOTION"):
        p = L[i].split(); i += 1
        if not p: continue
        if p[0] in ("ROOT", "JOINT"): nos.append({"n": p[1], "p": pilha[-1] if pilha else None}); atual = len(nos) - 1; fim = False
        elif p[0] == "End": fim = True
        elif p[0] == "{": pilha.append(atual if not fim else -1)
        elif p[0] == "}": pilha.pop(); fim = False
        elif p[0] == "OFFSET":
            o = np.array([float(x) for x in p[1:4]])
            if fim: nos[pilha[-2]].setdefault("ponta", o)
            else: nos[atual]["o"] = o
        elif p[0] == "CHANNELS": nos[atual]["c"] = p[2:]
    D = np.array([[float(x) for x in l.split()] for l in L[i + 3:] if l.strip()])[1:]; k = 0; G = {}
    for q, n in enumerate(nos):
        R = np.tile(np.eye(3), (len(D), 1, 1))
        for c in n["c"]:
            if "rot" in c: R = R @ eixo(np.radians(D[:, k]), "XYZ".index(c[0]))
            elif n["p"] is None: n.setdefault("pos", []).append(D[:, k])
            k += 1
        n["G"] = R if n["p"] is None else nos[n["p"]]["G"] @ R; n["P"] = np.stack(n["pos"], 1) if n["p"] is None else nos[n["p"]]["P"] + np.einsum("nij,j->ni", nos[n["p"]]["G"], n["o"]); G[n["n"]] = n
    for q, n in enumerate(nos):
        f = [m for m in nos if m["p"] == q]; n["dir"] = f[0]["o"] if f and np.linalg.norm(f[0]["o"]) > 0 else n.get("ponta", np.array([0, 1.0, 0]))
    return G
def alinha(d):
    a = np.array([0, -1.0, 0]); d = d / np.linalg.norm(d); c = np.cross(a, d); s = a @ d; K = np.array([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]]); return np.eye(3) + K + K @ K / (1 + s)
VIRA = np.diag([-1.0, 1, -1])
def euler(m):
    x = np.arcsin(np.clip(-m[:, 1, 2], -1, 1)); return np.degrees(np.stack([x, np.arctan2(m[:, 0, 2], m[:, 2, 2]), np.arctan2(m[:, 1, 0], m[:, 1, 1])], 1))
def converte(arq, a=0, b=None, reto=True):
    G = le(arq); s = slice(a, b); perna = np.linalg.norm(G["LeftLeg"]["o"]) + np.linalg.norm(G["LeftFoot"]["o"]); M = {}
    hip = G["Hips"]["P"][s]; frente = np.einsum("nij,j->ni", G["Hips"]["G"][s], np.array([0, 0, 1.0])); v = hip[-1] - hip[0] if reto else frente.mean(0); y = math.atan2(v[0], v[2]); Y = eixo(np.array([-y]), 1)[0]
    for j, n in MAPA.items():
        A = np.eye(3) if j in ("quadril", "tronco", "cabeca") or j.startswith("pe") else alinha(G[n]["dir"] if not j.startswith("mao") else G[n.replace("Hand", "ForeArm")]["dir"])
        M[j] = VIRA @ Y @ G[n]["G"][s] @ A @ VIRA
    loc = {j: (M[j] if PAI[j] is None else np.swapaxes(M[PAI[j]], 1, 2) @ M[j]) for j in MAPA}
    return loc, hip / perna
def vet(loc): return np.concatenate([loc[j].reshape(len(loc[j]), 9) for j in loc], 1)
def orto(m): u, _, vt = np.linalg.svd(m); return u @ vt
def passada(arq, lo, hi, n=32):
    loc, hip = converte(arq); X = vet(loc); T = len(X); m = None
    for a in range(T // 8, T - lo - 4):
        for c in range(lo, min(hi, T - a - 2)):
            e = np.abs(X[a] - X[a + c]).mean() + np.abs((X[a + 1] - X[a]) - (X[a + c + 1] - X[a + c])).mean() * 4
            if m is None or e < m[0]: m = (e, a, c)
    e, a, c = m; r = {}
    ang = euler(loc["coxaE"][a:a + c])[:, 0]; ang2 = euler(loc["coxaD"][a:a + c])[:, 0]; t = np.arange(c) / c * math.tau; s = ang - ang2; f = math.atan2((s * np.cos(t)).sum(), (s * np.sin(t)).sum())  # s ~ sin(t + f)
    q = a + ((np.arange(n) / n - f / math.tau) % 1) * c
    def pega(A):
        i = np.floor(q).astype(int); k = (q - i).reshape((-1,) + (1,) * (A.ndim - 1)); x = A[i] * (1 - k) + A[np.minimum(i + 1, T - 1)] * k
        z = ((q - a) / c).reshape(k.shape); p = np.minimum(np.maximum(i + c, 0), T - 1); w = np.clip((.12 - z) / .12, 0, 1) * .5  # costura
        return x * (1 - w) + A[p] * w
    for j in loc: r[j] = euler(orto(pega(loc[j]))).round(1).tolist()
    y = pega(hip[:, 1:2])[:, 0]; d = np.linalg.norm((hip[a + c] - hip[a])[[0, 2]])
    print(arq, "ciclo", c, "erro", round(e, 4), "passada/perna", round(d, 2)); return {"q": r, "y": (y - y.mean()).round(4).tolist(), "passada": round(float(d), 3)}
def trecho(arq, a, b, passo=6, costura=30):
    loc, hip = converte(arq, a, b + costura, reto=False); n = b - a; r = {}
    for j in loc:
        x = loc[j][:n].copy(); w = np.linspace(0, 1, costura)[:, None, None]; x[:costura] = loc[j][n:n + costura] * (1 - w) + x[:costura] * w if len(loc[j]) >= n + costura else x[:costura]
        r[j] = euler(orto(x[::passo])).round(1).tolist()
    return {"q": r, "fps": 120 / passo}
if __name__ == "__main__":
    o = {"anda": passada("007/07_01.bvh", 95, 170), "corre": passada("009/09_01.bvh", 65, 110), "trota": passada("016/16_35.bvh", 70, 110)}
    CIMA = ("quadril", "tronco", "cabeca", "bracoE", "bracoD", "anteE", "anteD", "maoE", "maoD")  # as pernas ficam paradas no jogo
    for n, arq, a, b in (("conversa", "018/18_08.bvh", 10.5, 16.8), ("conversa2", "019/19_08.bvh", 3.5, 14.5), ("ri", "013/13_14.bvh", 1.0, 13.0)):
        o[n] = trecho(arq, int(a * 120), int(b * 120), 8); o[n]["q"] = {k: v for k, v in o[n]["q"].items() if k in CIMA}
    json.dump(o, open(SAIDA, "w"), separators=(",", ":"))
