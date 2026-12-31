#!/usr/bin/env python3
"""Cria todos os sons e músicas do jogo por código (originais). Uso: python3 ferramentas/gera_sons.py"""
import os, wave
import numpy as np
R = 22050
rng = np.random.default_rng(7)
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sons")
os.makedirs(OUT, exist_ok=True)
def salva(nome, x, pico=0.85):
    x = np.asarray(x); x = x / max(1e-6, np.abs(x).max()) * pico
    with wave.open(f"{OUT}/{nome}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
def T(d): return np.arange(int(d * R)) / R
def ruido(d): return rng.uniform(-1, 1, int(d * R))
def passa_baixa(x, n): return np.convolve(x, np.hanning(n + 2)[1:-1] / np.hanning(n + 2).sum(), "same")
def fase(f): return 2 * np.pi * np.cumsum(f) / R
def env(d, a=.005, k=5): t = T(d); return np.minimum(t / a, 1) * np.exp(-k * t / d) * np.minimum((d - t) / .01, 1)
# ---- efeitos
def corte(d, f): t = T(d); n = ruido(d); return (n - passa_baixa(n, f)) * np.sin(np.pi * t / d) ** 2
salva("corte", corte(.22, 9), .5); salva("corte_forte", passa_baixa(corte(.32, 25), 3), .6)
t = T(.3); salva("acerto", np.sin(fase(170 - 330 * t.clip(0, .35))) * env(.3, .002, 7) + ruido(.3) * env(.3, .001, 16) * .7)
t = T(.5); salva("escudo", sum(np.sin(2 * np.pi * f * t) * a for f, a in [(620, .5), (1470, .35), (2310, .25), (3170, .15)]) * env(.5, .001, 8) + ruido(.5) * env(.5, .001, 40) * .5, .6)
t = T(.22); salva("pulo", np.sin(fase(240 + 900 * t)) * env(.22, .01, 4), .35)
t = T(.16); salva("pouso", passa_baixa(ruido(.16), 25) * env(.16, .002, 6) + np.sin(fase(110 - 200 * t)) * env(.16, .002, 6) * .1, .5)
salva("rola", passa_baixa(ruido(.42), 18) * np.sin(np.pi * T(.42) / .42) ** 1.5, .5)
for i in range(2): salva(f"passo{i+1}", passa_baixa(ruido(.09), 14 + i * 8) * env(.09, .002, 6), .32)
t = T(1.6); salva("fenda", np.sin(fase(70 - 22 * t)) * env(1.6, .003, 4) + passa_baixa(ruido(1.6), 30) * env(1.6, .003, 4) * 3 + np.sin(fase(300 + 500 * t) + 3 * np.sin(2 * np.pi * 31 * t)) * env(1.6, .05, 5) * .25, .95)
t = T(.55); salva("lanca", (ruido(.55) - passa_baixa(ruido(.55), 9)) * (0.5 + .5 * np.sin(2 * np.pi * 15 * t)) * env(.55, .02, 3), .45)
t = T(.3); salva("pega_espada", np.sin(2 * np.pi * 1250 * t) * env(.3, .001, 9) + np.sin(2 * np.pi * 1890 * t) * env(.3, .001, 11) * .6, .45)
t = T(.4); salva("dano", np.sin(fase(330 - 500 * t)) * env(.4, .003, 5) + ruido(.4) * env(.4, .002, 14) * .6, .7)
t = T(.9); salva("sombra_morre", (np.sin(fase(190 - 150 * t) + 4 * np.sin(2 * np.pi * 23 * t)) + passa_baixa(ruido(.9), 6) * .8) * env(.9, .01, 4), .7)
t = T(.5); salva("sombra_avisa", np.sin(fase(90 + 120 * t) + 5 * np.sin(2 * np.pi * 37 * t)) * np.sin(np.pi * t / .5), .6)
def nota(f, d, k=5): t = T(d); return (np.sin(2 * np.pi * f * t) + .35 * np.sin(4 * np.pi * f * t) * np.exp(-6 * t) + .15 * np.sin(6 * np.pi * f * t) * np.exp(-12 * t)) * env(d, .004, k)
def seq(ns, passo, d): x = np.zeros(int((passo * len(ns) + d) * R)); [np.add.at(x, np.arange(int(i * passo * R), int(i * passo * R) + int(d * R)), nota(f, d)) for i, f in enumerate(ns)]; return x
salva("caco", seq([988, 1319, 1760], .06, .4), .4); salva("coracao", seq([523, 659, 784], .09, .4), .45)
salva("missao", seq([392, 523, 587, 784], .13, .9), .5); salva("vitoria", seq([392, 466, 587, 784, 932, 1175], .16, 1.6), .55)
salva("clique", nota(740, .1, 7), .35); salva("fala", nota(420, .05, 5), .22); salva("derrota", seq([392, 349, 294, 220], .28, 1.1), .5)
# ---- músicas (24 s, emendam sem falha)
def midi(m): return 440 * 2 ** ((m - 69) / 12)
def mistura(L, eventos):
    N = int(L * R); x = np.zeros(N)
    for ini, s, g in eventos: np.add.at(x, (np.arange(len(s)) + int(ini * R)) % N, s * g)
    return x
def pad(m, d):
    t = T(d); e = np.minimum(np.minimum(t / 1.1, 1), np.minimum((d - t) / 1.3, 1))
    return sum(np.sin(2 * np.pi * midi(m) * (1 + q) * t + p) + .3 * np.sin(4 * np.pi * midi(m) * (1 + q) * t) for q, p in [(-.0022, 0), (.0025, 1.3)]) * e
def harpa(m, d=1.8): return nota(midi(m), d, 5)
def flauta(m, d): t = T(d); return (np.sin(fase(midi(m) * (1 + .006 * np.sin(2 * np.pi * 5 * t) * np.minimum(t / .4, 1)))) + .18 * np.sin(4 * np.pi * midi(m) * t)) * np.minimum(np.minimum(t / .07, 1), np.minimum((d - t) / .12, 1))
L = 24.0; ev = []
acordes = [(50, [62, 65, 69]), (46, [62, 65, 70]), (53, [60, 65, 69]), (48, [60, 64, 67]), (50, [62, 65, 69]), (55, [62, 67, 70]), (45, [61, 64, 69]), (50, [62, 65, 69])]
for i, (b, ns) in enumerate(acordes):
    ev += [(i * 3, pad(b, 4.1), .16)] + [(i * 3, pad(n - 12, 4.1), .07) for n in ns]
    for k, n in enumerate([ns[0], ns[1], ns[2], ns[0] + 12, ns[2], ns[1]]): ev.append((i * 3 + k * .5, harpa(n), .2))
for ini, m, d in [(0, 74, 1.4), (1.5, 77, .9), (2.5, 76, .5), (3, 74, 2.4), (6, 72, 1.4), (7.5, 77, 1.4), (9, 76, 2.6), (12, 81, 1.4), (13.5, 79, .9), (14.5, 77, .5), (15, 79, 2.4), (18, 76, 1.4), (19.5, 73, 1.4), (21, 74, 2.6)]: ev.append((ini, flauta(m, d), .17))
salva("musica_vila", mistura(L, ev), .7)
def tambor(f=62, d=.45): t = T(d); return np.sin(fase(f + 90 * np.exp(-t * 28))) * env(d, .002, 6) + passa_baixa(ruido(d), 20) * env(d, .001, 14) * 1.2
ev = []
for i, (b, ns) in enumerate(acordes):
    ev += [(i * 3, pad(b - 12, 4), .2)]
    for k in range(12):
        ev.append((i * 3 + k * .25, nota(midi(b - 12 + (12 if k % 3 == 2 else 0)), .3, 4), .3))
        if k in (0, 3, 6, 8, 10): ev.append((i * 3 + k * .25, tambor(62 if k in (0, 6) else 88), .75 if k in (0, 6) else .4))
    ev += [(i * 3 + q, harpa(ns[j] + 12, .8), .14) for q, j in [(0, 0), (.75, 1), (1.5, 2), (2.25, 1)]]
salva("musica_luta", mistura(L, ev), .75)

# ---- parte 2: Norte
t = T(.8); salva("asas", (ruido(.8) - passa_baixa(ruido(.8), 7)) * np.sin(np.pi * t / .8) ** 2 * .5 + sum(np.sin(2 * np.pi * f * t) * a for f, a in [(784, .3), (1175, .25), (1568, .2)]) * env(.8, .1, 3), .5)
t = T(1.8); salva("rugido", (np.sin(fase(95 - 22 * t) + 6 * np.sin(2 * np.pi * 27 * t)) + passa_baixa(ruido(1.8), 14) * 2) * np.sin(np.pi * t / 1.8) ** .6, .95)
t = T(1.2); salva("portal", np.sin(fase(200 + 520 * t) + 2 * np.sin(2 * np.pi * 9 * t)) * np.sin(np.pi * t / 1.2), .5)
ev = [] # Norte: harpa gelada e melodia longa em si menor
ac = [(47, [59, 62, 66]), (43, [59, 62, 67]), (50, [57, 62, 66]), (45, [57, 61, 64]), (47, [59, 62, 66]), (52, [59, 64, 67]), (42, [58, 61, 66]), (47, [59, 62, 66])]
for i, (b, ns) in enumerate(ac):
    ev += [(i * 3, pad(b, 4.2), .2), (i * 3, pad(b + 7, 4.2), .08)] + [(i * 3, pad(n, 4.1), .05) for n in ns]
    for k, n in enumerate([ns[0] + 12, ns[2] + 12, ns[1] + 24, ns[2] + 12]): ev.append((i * 3 + k * .75, harpa(n, 2.4), .15))
    ev.append((i * 3, tambor(50, .7), .35))
for ini, m, d in [(0, 78, 2.6), (3, 79, 1.4), (4.5, 74, 1.4), (6, 78, 1.4), (7.5, 81, 1.4), (9, 76, 2.7), (12, 74, 1.4), (13.5, 78, 1.4), (15, 79, 1.4), (16.5, 83, 1.4), (18, 82, 1.4), (19.5, 78, 1.4), (21, 71, 2.7)]: ev.append((ini, flauta(m, d), .15))
salva("musica_neve", mistura(L, ev), .7)
ev = [] # Gigante: tambores pesados
for i, (b, ns) in enumerate(ac):
    ev += [(i * 3, pad(b - 12, 4), .24), (i * 3, pad(ns[1] - 12, 3.4), .1)]
    for k in range(12):
        ev.append((i * 3 + k * .25, nota(midi(b - 12 + (7 if k % 4 == 3 else 0)), .28, 4), .32))
        if k in (0, 2, 3, 6, 8, 9, 11): ev.append((i * 3 + k * .25, tambor(48 if k in (0, 6) else 76), .9 if k in (0, 6) else .45))
    ev += [(i * 3 + q, flauta(ns[j_] + 12, .32), .13) for q, j_ in [(0, 0), (.75, 1), (1.5, 2), (2.25, 1), (2.5, 2)]]
salva("musica_chefe", mistura(L, ev), .78)

# ---- parte 3: Vale dos Dentes
t = T(.55); salva("raptor", np.sin(fase(900 + 500 * np.sin(np.pi * t / .55) + 60 * np.sin(2 * np.pi * 45 * t)) + 2 * np.sin(2 * np.pi * 70 * t)) * np.sin(np.pi * t / .55) ** .7 + ruido(.55) * .15 * np.sin(np.pi * t / .55), .5)
t = T(2.0); salva("rex", (np.sin(fase(70 + 95 * np.sin(np.pi * np.minimum(t / 1.3, 1)) ** 2) + 5 * np.sin(2 * np.pi * 31 * t)) + .5 * np.sin(fase(210 - 50 * t) + 4 * np.sin(2 * np.pi * 43 * t)) + passa_baixa(ruido(2.0), 10) * 2) * np.minimum(t / .12, 1) * np.minimum((2 - t) / .8, 1), .95)
t = T(.9); salva("quebra", passa_baixa(ruido(.9), 9) * env(.9, .002, 7) * 2.5 + np.sin(fase(58 + 60 * np.exp(-t * 20))) * env(.9, .002, 6) + ruido(.9) * (rng.uniform(0, 1, len(t)) > .985) * env(.9, .01, 4) * .8, .85)
t = T(.9); salva("triceratops", (np.sin(fase(150 + 60 * np.sin(np.pi * t / .9)) + 2.5 * np.sin(2 * np.pi * 24 * t)) + .4 * np.sin(fase(300 + 120 * np.sin(np.pi * t / .9)))) * np.sin(np.pi * t / .9) ** .6, .7)
def marimba(m, d=.7): t = T(d); f = midi(m); return (np.sin(2 * np.pi * f * t) + .35 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 18)) * env(d, .002, 7)
ev = [] # Vale: marimba e tambores de mão em sol maior com cor de selva
ac = [(43, [59, 62, 67]), (41, [57, 60, 65]), (48, [60, 64, 67]), (43, [59, 62, 67]), (43, [59, 62, 67]), (46, [58, 62, 65]), (41, [57, 60, 65]), (43, [59, 62, 67])]
for i, (b, ns) in enumerate(ac):
    ev += [(i * 3, pad(b, 4.1), .13)] + [(i * 3, pad(n, 4), .035) for n in ns]
    for k, q in enumerate([0, 2, 1, 2, 0, 1, 2, 1, 0, 2, 1, 2]):
        ev.append((i * 3 + k * .25, marimba(ns[q] + (12 if k % 4 == 1 else 0)), .24 if k % 3 == 0 else .15))
        if k in (0, 3, 6, 7, 10): ev.append((i * 3 + k * .25, tambor(80 if k in (0, 6) else 130, .3), .34 if k in (0, 6) else .2))
for ini, m, d in [(0, 74, .7), (.75, 79, 1.4), (2.25, 77, .7), (3, 76, 1.4), (4.5, 72, 1.4), (6, 79, .7), (6.75, 81, .7), (7.5, 83, 1.4), (9, 79, 2.6), (12, 74, .7), (12.75, 79, 1.4), (14.25, 81, .7), (15, 82, 1.4), (16.5, 77, 1.4), (18, 76, 1.4), (19.5, 72, 1.4), (21, 74, 2.6)]: ev.append((ini, flauta(m, d), .14))
salva("musica_vale", mistura(L, ev), .7)
ev = [] # Rei Dentada: tambores de tronco e metais graves
for i, (b, ns) in enumerate([(38, [62, 65, 69]), (38, [62, 65, 69]), (41, [60, 65, 68]), (37, [61, 64, 69]), (38, [62, 65, 69]), (34, [62, 65, 70]), (31, [62, 67, 70]), (33, [61, 64, 69])]):
    ev += [(i * 3, pad(b, 3.6), .3), (i * 3, pad(b + 7, 3.4), .12)]
    for k in range(12):
        ev.append((i * 3 + k * .25, nota(midi(b + (12 if k in (3, 7, 10) else 0)), .24, 4), .34))
        ev.append((i * 3 + k * .25, tambor(44 if k in (0, 5, 6) else 92, .35), .95 if k in (0, 5, 6) else .34))
        if k % 2 == 0: ev.append((i * 3 + k * .25, marimba(ns[(k // 2) % 3] + 12, .4), .2))
salva("musica_rex", mistura(L, ev), .8)

# ---- parte 4: Império do Sol Parado
t = T(1.1); salva("naja", (ruido(1.1) - passa_baixa(ruido(1.1), 3)) * np.sin(np.pi * t / 1.1) ** .5 * (.7 + .3 * np.sin(2 * np.pi * 28 * t)) + .5 * np.sin(fase(110 - 30 * t) + 3 * np.sin(2 * np.pi * 33 * t)) * np.sin(np.pi * t / 1.1), .75)
t = T(.8); salva("mumia", np.sin(fase(120 + 25 * np.sin(2 * np.pi * 4 * t)) + 2.4 * np.sin(2 * np.pi * 19 * t)) * np.sin(np.pi * t / .8) ** .7 + passa_baixa(ruido(.8), 12) * np.sin(np.pi * t / .8), .6)
t = T(1.2); salva("sol", sum(np.sin(2 * np.pi * f * t) * a * np.exp(-t * 3.2) for f, a in [(1047, .5), (1319, .4), (1568, .35), (2093, .3)]) * np.minimum(t / .01, 1), .6)
t = T(.6); salva("gira", (passa_baixa(ruido(.6), 7) * 1.6 + .3 * np.sin(fase(170 + 40 * np.sin(2 * np.pi * 11 * t)))) * np.sin(np.pi * t / .6), .55)
def oud(m, d=.9): return nota(midi(m), d, 6) + .3 * nota(midi(m) * 1.003, d, 7)
ev = [] # Deserto: alaúde e flauta em escala oriental (ré, mi bemol, fá sustenido, sol, lá, si bemol, dó)
base = [(38, [62, 66, 69]), (38, [62, 66, 69]), (43, [62, 67, 70]), (39, [63, 67, 70]), (38, [62, 66, 69]), (36, [60, 63, 67]), (39, [63, 67, 70]), (38, [62, 66, 69])]
for i, (b, ns) in enumerate(base):
    ev += [(i * 3, pad(b, 4.1), .2), (i * 3, pad(b + 7, 4.1), .08)]
    for k, q in enumerate([0, 1, 2, 1, 0, 2, 1, 2, 0, 1, 2, 1]):
        if k not in (1, 7): ev.append((i * 3 + k * .25, oud(ns[q], .7), .22 if k in (0, 3, 6, 9) else .13))
        if k in (0, 2, 3, 6, 8, 9, 11): ev.append((i * 3 + k * .25, tambor(74 if k in (0, 6) else 150, .28), .36 if k in (0, 6) else .17))
for ini, m, d in [(0, 81, 1.2), (1.25, 82, .4), (1.75, 81, .4), (2.25, 79, .7), (3, 78, 2.4), (6, 79, .7), (6.75, 81, .7), (7.5, 82, 1.4), (9, 79, .7), (9.75, 75, 1.8), (12, 74, .7), (12.75, 75, .4), (13.25, 78, 1.6), (15, 79, .7), (15.75, 75, 1.8), (18, 79, .7), (18.75, 78, .4), (19.25, 75, 1.4), (21, 74, 2.6)]: ev.append((ini, flauta(m, d), .15))
salva("musica_deserto", mistura(L, ev), .7)
ev = [] # Naja: a mesma escala, rápida e pesada
for i, (b, ns) in enumerate(base):
    ev += [(i * 3, pad(b, 3.6), .26), (i * 3, pad(b + 12, 3.4), .1)]
    for k in range(12):
        ev.append((i * 3 + k * .25, nota(midi(b + (1 if k in (4, 10) else 12 if k in (3, 7) else 0)), .24, 4), .36))
        ev.append((i * 3 + k * .25, tambor(46 if k in (0, 3, 6, 9) else 140, .3), .85 if k in (0, 3, 6, 9) else .25))
        ev.append((i * 3 + k * .25, oud(ns[k % 3] + 12, .4), .16))
    for q, j_ in [(0, 0), (.5, 1), (1, 2), (1.5, 1), (2, 2), (2.5, 0)]: ev.append((i * 3 + q, flauta(ns[j_] + 12, .4), .1))
salva("musica_naja", mistura(L, ev), .8)

# ---- parte 5: Ilhas do Amanhã
t = T(.45); salva("impulso", (ruido(.45) - passa_baixa(ruido(.45), 7)) * np.exp(-t * 7) * np.minimum(t / .02, 1) + .8 * np.sin(fase(300 + 1500 * np.exp(-t * 6))) * np.exp(-t * 7), .55)
t = T(.5); salva("drone", np.sign(np.sin(fase(520 + 260 * np.sign(np.sin(2 * np.pi * 9 * t))))) * .35 * np.sin(np.pi * t / .5) + .5 * np.sin(fase(260 + 200 * t)) * np.sin(np.pi * t / .5), .38)
t = T(1.4); salva("guardiao", (np.sin(fase(82 + 26 * t) + 3.2 * np.sin(2 * np.pi * 41 * t)) + .5 * np.sin(fase(164 + 60 * t) + 2 * np.sin(2 * np.pi * 7 * t))) * np.sin(np.pi * t / 1.4) ** .6, .7)
t = T(1.0); salva("raio", np.sin(fase(140 + 500 * t ** 2) + 2.5 * np.sin(2 * np.pi * 60 * t)) * np.minimum(t / .6, 1) * np.minimum((1.0 - t) / .15, 1), .5)
t = T(1.3); salva("nucleo", seq([523, 784, 1047, 1568], .11, .9)[:len(t)] * 1.0 + .4 * np.sin(fase(90 + 160 * t))[:len(seq([523, 784, 1047, 1568], .11, .9)[:len(t)])] * np.exp(-t[:len(seq([523, 784, 1047, 1568], .11, .9)[:len(t)])] * 2), .55)
def synth(m, d=.4): t = T(d); return sum(np.sin(2 * np.pi * midi(m) * k * t) / k for k in (1, 2, 3, 4, 5)) * env(d, .004, 5) * .6
futuro = [(45, [69, 72, 76]), (41, [69, 72, 77]), (48, [67, 72, 76]), (43, [67, 71, 74]), (45, [69, 72, 76]), (41, [69, 72, 77]), (50, [69, 74, 77]), (52, [68, 71, 76])]
ev = [] # Ilhas: sintetizador leve, sinos e um baixo que anda
for i, (b, ns) in enumerate(futuro):
    ev += [(i * 3, pad(b, 4.1), .2)] + [(i * 3, pad(n - 12, 4.1), .06) for n in ns]
    for k in range(12):
        ev.append((i * 3 + k * .25, synth(ns[[0, 1, 2, 1, 2, 0, 1, 2, 0, 2, 1, 0][k]], .35), .1 if k % 3 else .16))
        if k % 3 == 0: ev.append((i * 3 + k * .25, synth(b - (0 if k % 6 else 0), .5), .16))
        if k % 6 == 0: ev.append((i * 3 + k * .25, tambor(58, .3), .3))
        if k % 6 == 3: ev.append((i * 3 + k * .25, tambor(190, .16), .16))
for ini, m, d in [(0, 88, 1.3), (1.5, 86, .6), (2.25, 84, .6), (3, 81, 2.6), (6, 79, 1.3), (7.5, 84, 1.3), (9, 83, 2.6), (12, 88, 1.3), (13.5, 91, 1.3), (15, 89, 2.6), (18, 86, 1.3), (19.5, 89, 1.3), (21, 88, 2.7)]: ev.append((ini, harpa(m, d + .8), .2)); ev.append((ini, flauta(m - 12, d), .1))
salva("musica_futuro", mistura(L, ev), .68)
ev = [] # Guardião: o mesmo tema com pressa e tique-taque
for i, (b, ns) in enumerate(futuro):
    ev += [(i * 3, pad(b - 12, 3.6), .22), (i * 3, pad(ns[0] - 12, 3.6), .08)]
    for k in range(12):
        ev.append((i * 3 + k * .25, synth(b - 12 + (12 if k % 3 == 2 else 0), .22), .34))
        ev.append((i * 3 + k * .25, nota(1900 if k % 2 else 1500, .06, 8), .12))
        ev.append((i * 3 + k * .25, tambor(48 if k % 3 == 0 else 160, .26), .8 if k % 3 == 0 else .2))
        ev.append((i * 3 + k * .25, synth(ns[k % 3] + (12 if k > 5 else 0), .3), .13))
    ev.append((i * 3, flauta(ns[2], 1.4), .13)); ev.append((i * 3 + 1.5, flauta(ns[1], 1.4), .13))
salva("musica_guardiao", mistura(L, ev), .78)

# acabamento: passos por tipo de chão, corrente, grito de soltar e penas
t = T(.17); salva("passo_neve", passa_baixa(ruido(.17), 5) * (rng.uniform(0, 1, len(t)) > .35) * np.sin(np.pi * t / .17) ** .8 * np.exp(-t * 9), .34)
t = T(.15); salva("passo_areia", (passa_baixa(ruido(.15), 4) - passa_baixa(ruido(.15), 30)) * np.sin(np.pi * t / .15) ** 1.2, .3)
t = T(.18); salva("passo_grama", (ruido(.18) - passa_baixa(ruido(.18), 6)) * np.sin(np.pi * t / .18) ** 2 * (.6 + .4 * np.sin(2 * np.pi * 34 * t)) * .5 + passa_baixa(ruido(.18), 20) * env(.18, .002, 6), .26)
t = T(.8); x = np.zeros(len(t))
for k in range(9):
    i = int(rng.uniform(0, .4) * R); d = .3; u = T(d); f = rng.uniform(1500, 3600)
    x[i:i + len(u)] += (np.sin(2 * np.pi * f * u) + .6 * np.sin(2 * np.pi * f * 1.51 * u)) * env(d, .001, 11) * rng.uniform(.3, .8)
salva("corrente", x + ruido(.8) * env(.8, .001, 30), .6)
t = T(2.8); salva("grito_rex", (np.sin(fase(62 + 130 * np.sin(np.pi * np.minimum(t / 1.7, 1)) ** 2) + 6 * np.sin(2 * np.pi * 29 * t)) + .7 * np.sin(fase(190 + 90 * np.sin(np.pi * t / 2.8)) + 5 * np.sin(2 * np.pi * 47 * t)) + .35 * np.sin(fase(620 - 90 * t) + 6 * np.sin(2 * np.pi * 61 * t)) + passa_baixa(ruido(2.8), 8) * 2) * np.minimum(t / .1, 1) * np.minimum((2.8 - t) / 1.1, 1), .97)
t = T(.26); salva("passo_agua", passa_baixa(ruido(.26), 5) * np.sin(np.pi * t / .26) ** .7 * np.exp(-t * 8) + .3 * np.sin(fase(420 + 900 * t)) * env(.26, .01, 8), .34)

# classes: corda do arco, magia, estouro, relâmpago
t = T(.3); salva("flecha", np.sin(fase(150 + 260 * np.exp(-t * 30))) * env(.3, .001, 16) + (ruido(.3) - passa_baixa(ruido(.3), 9)) * np.exp(-((t - .05) / .045) ** 2) * .7, .5)
t = T(.42); salva("magia", (np.sin(fase(520 + 900 * t / .42)) + .5 * np.sin(fase(1040 + 1900 * t / .42)) + .3 * np.sin(fase(785 + 1300 * t / .42) + 3 * np.sin(2 * np.pi * 23 * t))) * env(.42, .012, 8), .42)
t = T(.5); salva("estouro", passa_baixa(ruido(.5), 14) * env(.5, .002, 9) + .7 * np.sin(fase(95 * np.exp(-t * 5) + 45)) * env(.5, .002, 8) + .2 * np.sin(fase(1500 - 1400 * t)) * env(.5, .002, 14), .6)
t = T(.9); salva("relampago", ruido(.9) * (rng.uniform(0, 1, len(t)) > .55) * env(.9, .001, 11) + .8 * passa_baixa(ruido(.9), 40) * env(.9, .02, 4) + .35 * np.sign(np.sin(fase(110 + 60 * np.sin(2 * np.pi * 31 * t)))) * env(.9, .001, 9), .75)

# ---- parte 6: Torre da Rainha
t = T(1.1); salva("rainha", sum(np.sin(fase(f * (1 + .012 * np.sin(2 * np.pi * 5.5 * t)) + 26 * np.sin(np.pi * t / 1.1))) / (i + 1) for i, f in enumerate([330, 392, 660, 988])) * np.sin(np.pi * t / 1.1) ** .7 * (.65 + .35 * np.sin(2 * np.pi * 9 * t)) + .12 * passa_baixa(ruido(1.1), 5) * np.sin(np.pi * t / 1.1), .5)
t = T(1.5); salva("para_tempo", np.sin(fase(700 * np.exp(-t * 2.4) + 60)) * env(1.5, .01, 3) + sum((np.sin(fase(np.full(len(t), 1700.))) * np.exp(-((t - k) / .012) ** 2)) for k in (.1, .28, .5, .78, 1.15)) * .6, .6)
t = T(1.5); x = np.zeros(len(t))
for k, m in enumerate([76, 83, 88, 95]):
    s = harpa(m, 1.1); i = int(k * .09 * R); x[i:i + len(s)] += s[:len(x) - i]
salva("selo", x + .25 * np.sin(fase(200 + 500 * t)) * env(1.5, .02, 6), .55)
t = T(1.8); x = ruido(1.8) * env(1.8, .001, 26) * .8
for k in range(16):
    i = int((rng.uniform(0, 1) ** 1.6) * .9 * R); d = .6; u = T(d); f = rng.uniform(1300, 4200)
    x[i:i + len(u)] += np.sin(2 * np.pi * f * u) * env(d, .001, 8) * rng.uniform(.2, .6)
salva("coroa", x + .7 * np.sin(fase(80 * np.exp(-t * 3) + 40)) * env(1.8, .002, 5), .75)
torre = [(38, [62, 65, 69]), (46, [62, 65, 70]), (43, [62, 67, 70]), (45, [61, 64, 69]), (38, [62, 65, 69]), (41, [60, 65, 69]), (43, [62, 67, 70]), (45, [61, 64, 67])]
ev = [] # Torre: o tema da vila em sombra, com um tique-taque que falha
for i, (b, ns) in enumerate(torre):
    ev += [(i * 3, pad(b, 4.1), .24), (i * 3, pad(b + 12, 4.1), .08)] + [(i * 3, pad(n, 4.1), .05) for n in ns]
    for k in range(6):
        ev.append((i * 3 + k * .5, harpa([ns[0], ns[1], ns[2], ns[1] + 12, ns[2], ns[1]][k] - (12 if i % 2 else 0), 2.2), .15))
        if not (i % 4 == 3 and k > 2): ev.append((i * 3 + k * .5, nota(1500 if k % 2 else 1900, .05, 9), .07))
    ev.append((i * 3, tambor(44, .9), .3))
for ini, m, d in [(0, 74, 1.4), (1.5, 77, .9), (2.5, 76, .5), (3, 74, 2.6), (6, 70, 1.4), (7.5, 74, 1.4), (9, 73, 2.6), (12, 81, 1.4), (13.5, 79, .9), (14.5, 77, .5), (15, 76, 2.6), (18, 74, 1.4), (19.5, 70, 1.4), (21, 73, 2.6)]: ev.append((ini, flauta(m, d), .13))
salva("musica_torre", mistura(L, ev), .68)
ev = [] # Rainha: o mesmo tema correndo, com coro e sinos
for i, (b, ns) in enumerate(torre):
    ev += [(i * 3, pad(b, 3.6), .3)] + [(i * 3, pad(n + 12, 3.6), .05) for n in ns]
    for k in range(12):
        ev.append((i * 3 + k * .25, synth(b + (12 if k % 4 == 3 else 0), .24), .36))
        ev.append((i * 3 + k * .25, tambor(46 if k % 4 == 0 else 60 if k % 4 == 3 else 170, .3), [.9, .15, .22, .5][k % 4]))
        ev.append((i * 3 + k * .25, harpa(ns[[0, 1, 2, 0, 2, 1, 0, 1, 2, 2, 1, 0][k]] + (12 if k % 3 == 0 else 0), .7), .15))
        ev.append((i * 3 + k * .25, nota(1900 if k % 2 else 1500, .05, 9), .08))
    ev.append((i * 3, nota(midi(ns[0] - 12), 2.6, 3), .22))
for ini, m, d in [(0, 74, 1.4), (1.5, 77, .9), (2.5, 76, .5), (3, 74, 2.6), (6, 82, 1.4), (7.5, 81, 1.4), (9, 73, 2.6), (12, 86, 1.4), (13.5, 84, .9), (14.5, 82, .5), (15, 81, 2.6), (18, 79, 1.4), (19.5, 77, 1.4), (21, 76, 2.6)]: ev.append((ini, flauta(m, d), .2)); ev.append((ini, synth(m - 12, d), .1))
salva("musica_rainha", mistura(L, ev), .8)
festa = [(50, [66, 69, 74]), (47, [66, 71, 74]), (43, [67, 71, 74]), (45, [64, 69, 73]), (50, [66, 69, 74]), (54, [66, 69, 73]), (43, [67, 71, 74]), (45, [64, 69, 73])]
ev = [] # Fim: o tema da vila em tom alegre, com o relógio andando certinho
for i, (b, ns) in enumerate(festa):
    ev += [(i * 3, pad(b, 4.1), .16)] + [(i * 3, pad(n - 12, 4.1), .06) for n in ns]
    for k in range(6):
        ev.append((i * 3 + k * .5, harpa([ns[0], ns[1], ns[2], ns[0] + 12, ns[2], ns[1]][k], 1.8), .2))
        ev.append((i * 3 + k * .5, nota(1500 if k % 2 else 1900, .05, 9), .05))
        if k % 3 == 0: ev.append((i * 3 + k * .5, tambor(70, .35), .22))
for ini, m, d in [(0, 74, 1.4), (1.5, 78, .9), (2.5, 76, .5), (3, 74, 2.4), (6, 71, 1.4), (7.5, 78, 1.4), (9, 76, 2.6), (12, 81, 1.4), (13.5, 79, .9), (14.5, 78, .5), (15, 81, 2.4), (18, 79, 1.4), (19.5, 76, 1.4), (21, 74, 2.6)]: ev.append((ini, flauta(m, d), .17)); ev.append((ini, harpa(m + 12, d + .6), .1))
salva("musica_fim", mistura(L, ev), .7)
# Pets: guincho do morcego, chamado da fênix, pio da coruja e grito da águia
t = T(.5); x = np.zeros(len(t))
for ini, d, m in [(0, .07, 1.0), (.1, .06, 1.12), (.19, .13, .94)]: u = T(d); i = int(ini * R); f = (5200 - 2300 * u / d) * m; x[i:i + len(u)] += (np.sin(fase(f)) + .3 * np.sin(fase(f * 1.5))) * np.sin(np.pi * np.minimum(u / d, 1)) ** .8
salva("morcego", x, .32)
t = T(1.2); f = 880 + 620 * np.sin(np.pi * np.minimum(t / 1.0, 1)) ** .8 + 26 * np.sin(2 * np.pi * 9 * t); x = (np.sin(fase(f)) + .4 * np.sin(fase(f * 2)) + .18 * np.sin(fase(f * 3))) * np.minimum(t / .06, 1) * np.exp(-1.6 * t) + passa_baixa(ruido(1.2), 7) * .7 * np.exp(-2.2 * t)
salva("fenix", x * np.minimum((1.2 - t) / .2, 1), .45)
t = T(.95); x = np.zeros(len(t))
for ini, d, m in [(0, .2, 1.0), (.3, .55, .93)]: u = T(d); i = int(ini * R); h = np.sin(np.pi * np.minimum(u / d, 1)) ** .7; f = 395 * m * (1 + .05 * h); x[i:i + len(u)] += (np.sin(fase(f)) + .16 * np.sin(fase(f * 2)) + .05 * passa_baixa(ruido(d), 6)) * h
salva("coruja", x, .6)
t = T(.85); f = 2500 - 900 * (t / .85) ** .7 + 90 * np.sin(2 * np.pi * 24 * t); x = (np.sin(fase(f)) + .45 * np.sin(fase(f * 2)) + .2 * np.sin(fase(f * 3)) + .22 * (ruido(.85) - passa_baixa(ruido(.85), 5))) * np.minimum(t / .025, 1) * np.exp(-2.4 * t) * np.minimum((.85 - t) / .08, 1)
salva("aguia", x, .5)
# a onda do Valete: pancada grave, metal cantando e cinco batidas que se afastam
t = T(1.5); bate = sum(np.where(t > .115 * i, np.exp(-9 * (t - .115 * i).clip(0)) * .75 ** i, 0) for i in range(5))
salva("onda", np.sin(fase(92 - 34 * t.clip(0, 1))) * bate * 1.6 + sum(np.sin(2 * np.pi * f * t + 2 * np.sin(2 * np.pi * 8.7 * t)) * a for f, a in [(311, .3), (466, .22), (747, .14), (1180, .08)]) * np.exp(-3.2 * t) * (.4 + .6 * bate) + passa_baixa(ruido(1.5), 22) * bate * 2.2, .95)

# ---- parte 7: Fossa Afogada
def glub(d, f): t = T(d); return np.sin(fase(f * (1 + 1.6 * (t / d) ** 2))) * np.sin(np.pi * t / d) ** .6 * np.exp(-2 * t / d)
x = np.zeros(int(1.1 * R))
for k in range(15):
    s = glub(rng.uniform(.05, .13), rng.uniform(260, 780)); i = int(rng.uniform(0, .9) * R); x[i:i + len(s)] += s[:len(x) - i] * rng.uniform(.4, 1)
salva("bolhas", passa_baixa(x, 5), .5)
t = T(.8); salva("lanterneiro", passa_baixa(np.sin(fase(210 - 120 * t / .8) + 3.5 * np.sin(2 * np.pi * 34 * t)) * np.sin(np.pi * t / .8) ** .6 + ruido(.8) * .6 * np.sin(np.pi * t / .8) ** 3, 9), .65)
t = T(.6); salva("couracado", passa_baixa(ruido(.6) * (np.sin(2 * np.pi * 27 * t) > .3), 5) * np.sin(np.pi * t / .6) * 1.6 + np.sin(fase(88 + 30 * t)) * env(.6, .01, 4), .65)
t = T(1.3); salva("afogado", passa_baixa((np.sin(fase(78 + 14 * np.sin(2 * np.pi * 1.4 * t)) + 3 * np.sin(2 * np.pi * 17 * t)) + .5 * np.sin(fase(163 - 25 * t) + 2 * np.sin(2 * np.pi * 23 * t))) * np.sin(np.pi * t / 1.3) ** .7 + passa_baixa(ruido(1.3), 18) * np.sin(np.pi * t / 1.3) * 1.5, 7), .7)
t = T(.55); salva("choque", np.sign(np.sin(fase(120 + 70 * np.sin(2 * np.pi * 41 * t)))) * env(.55, .001, 7) * .5 + ruido(.55) * (rng.uniform(0, 1, len(t)) > .8) * env(.55, .001, 6), .5)
t = T(1.1); salva("tentaculo", passa_baixa(ruido(1.1), 24) * np.sin(np.pi * t / 1.1) ** 1.4 * 3 + .6 * np.sin(fase(70 + 40 * np.sin(np.pi * t / 1.1))) * np.sin(np.pi * t / 1.1), .75)
t = T(2.6); e = np.minimum(t / .25, 1) * np.minimum((2.6 - t) / 1.2, 1); g = sum(np.sin(fase((46 + 20 * np.sin(np.pi * np.minimum(t / 1.9, 1)) ** 2) * k * (1 + .01 * np.sin(2 * np.pi * 19 * t)))) / k ** .75 for k in range(1, 10))
salva("kraken", np.tanh((g * (.6 + .4 * np.sin(2 * np.pi * 21 * t)) + passa_baixa(ruido(2.6), 22) * 3.5) * e * .8), .95)
t = T(3.0); salva("suga", passa_baixa(ruido(3.0), 14) * np.sin(np.pi * t / 3) ** .8 * (.75 + .25 * np.sin(2 * np.pi * (3 + 3 * t) * t)) * 2 + .5 * np.sin(fase(50 + 60 * t)) * np.sin(np.pi * t / 3), .7)
t = T(3.6); salva("sino_fundo", sum(np.sin(2 * np.pi * f * t + p) * a * np.exp(-t * q) for f, a, q, p in [(98, .7, .9, 0), (196.8, .6, 1.2, 1), (235, .5, 1.5, 2), (294, .35, 1.9, 0), (393, .3, 2.4, 1), (588, .15, 3.6, 0)]) * np.minimum(t / .004, 1) * np.minimum((3.6 - t) / .3, 1), .85)
t = T(2.4); salva("portao", passa_baixa(ruido(2.4), 26) * np.sin(np.pi * t / 2.4) ** .5 * (.6 + .4 * np.sin(2 * np.pi * 7 * t)) * 3 + sum(np.sin(2 * np.pi * f * t + 4 * np.sin(2 * np.pi * 6.3 * t)) * .16 for f in (171, 263, 402)) * np.sin(np.pi * t / 2.4) + np.sin(fase(52 + 60 * np.exp(-((t - 2.1) / .05) ** 2))) * np.exp(-((t - 2.15) / .16) ** 2) * 1.5, .8)
mar = [(33, [57, 60, 64]), (33, [57, 60, 65]), (29, [53, 57, 60]), (28, [52, 56, 59]), (33, [57, 60, 64]), (34, [58, 62, 65]), (31, [55, 58, 62]), (28, [52, 56, 59])]
ev = [] # Mar: fundo grave, canto distante de baleia e gotas soltas
for i, (b, ns) in enumerate(mar):
    ev += [(i * 3, pad(b, 4.3), .34), (i * 3, pad(b + 12, 4.3), .12)] + [(i * 3, pad(n, 4.2), .055) for n in ns]
    for k, j in [(.4, 0), (1.15, 2), (2.2, 1)]: ev.append((i * 3 + k, harpa(ns[j] + 12, 2.6), .11))
    if i % 2 == 0: ev += [(i * 3, tambor(38, 1.2), .4), (i * 3 + .45, tambor(38, 1.0), .22)]
for ini, d, m0, m1 in [(1, 3.2, 57, 64), (7.5, 3.6, 65, 60), (13, 3.0, 60, 69), (18.5, 4.0, 68, 57)]:
    t = T(d); f = midi(m0) * 2 ** ((m1 - m0) / 12 * (.5 - .5 * np.cos(np.pi * t / d))) * (1 + .012 * np.sin(2 * np.pi * 4.3 * t)); ev.append((ini, passa_baixa((np.sin(fase(f)) + .3 * np.sin(fase(f * 2))) * np.sin(np.pi * t / d) ** 1.3, 7), .13)); ev.append((ini + .55, passa_baixa(np.sin(fase(f)) * np.sin(np.pi * t / d) ** 1.3, 15), .06))
salva("musica_mar", mistura(L, ev), .68)
ev = [] # Kraken: tambor de guerra, baixo raspando e coro em semitom
for i, (b, ns) in enumerate(mar):
    ev += [(i * 3, pad(b, 3.6), .34), (i * 3, pad(b + 13, 3.0), .08)] + [(i * 3, pad(n + 12, 3.5), .05) for n in ns]
    for k in range(12):
        ev.append((i * 3 + k * .25, synth(b + (12 if k in (3, 9) else 1 if k in (5, 11) else 0), .24), .38))
        ev.append((i * 3 + k * .25, tambor(40 if k in (0, 3, 6) else 62 if k in (8, 9) else 150, .4), .95 if k in (0, 3, 6) else .5 if k in (8, 9) else .16))
    for q, j in [(0, 0), (.75, 1), (1.5, 2), (2.25, 1)]: ev.append((i * 3 + q, nota(midi(ns[j]), .7, 4), .15))
for ini, m, d in [(0, 69, 2.6), (3, 72, 2.6), (6, 77, 1.4), (7.5, 76, 1.4), (9, 68, 2.7), (12, 76, 2.6), (15, 77, 2.6), (18, 74, 2.6), (21, 71, 2.7)]: ev += [(ini, flauta(m, d), .14), (ini, flauta(m - 12, d), .12)]
salva("musica_kraken", mistura(L, ev), .8)
t = T(1.6); salva("carrega", (passa_baixa(ruido(1.6), 16) * 2 + .6 * np.sin(fase(48 + 210 * (t / 1.6) ** 3)) + .25 * np.sin(fase(96 + 640 * (t / 1.6) ** 3) + 2 * np.sin(2 * np.pi * 13 * t))) * (t / 1.6) ** 1.5 * np.minimum((1.6 - t) / .05, 1), .7)
t = T(3.2); x = np.sin(fase(120 * np.exp(-t * 7) + 31)) * np.exp(-t * 1.5) * 1.6 + passa_baixa(ruido(3.2), 60) * np.exp(-t * 1.9) * 5 + ruido(3.2) * np.exp(-t * 26) * .8 + .3 * np.sin(fase(233 - 20 * t)) * np.exp(-t * 2.2)
salva("golpe_final", np.tanh(x * 1.3) * np.minimum((3.2 - t) / .4, 1), .97)
