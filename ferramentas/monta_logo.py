#!/usr/bin/env python3
"""Monta a logo "Aventura Multiversal" com os recortes de testes/Logo.gd e fotos dos mundos.
Uso: monta_logo.py <pasta dos recortes> <fonte Lilita One .ttf> <saida.png>"""
import sys, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops
L, FONTE, SAIDA = sys.argv[1:4]
W, H = 2640, 1880
CX, CY, R = 1320, 800, 660
TINTA = (27, 14, 58)
logo = Image.new("RGBA", (W, H))

def borra(a, r): return a.filter(ImageFilter.GaussianBlur(r))
def engorda(a, r): # contorno arredondado: borrar e cortar baixo
    return borra(a, r * 0.62).point(lambda v: max(0, min(255, int((v - 14) * 9))))
def pinta(alfa, cor):
    im = Image.new("RGBA", alfa.size, cor + (0,)); im.putalpha(alfa); return im

# ---- mundos em fatias dentro do relógio
S = 2; d = R * 2 * S
fundo = Image.new("RGB", (R * 2, R * 2))
mundos = [("torre", 90, (.24, 0, .76, .62)), ("futuro", 30, (.0, 0, .44, .8)), ("deserto", -30, (.0, 0, .45, .8)),
          ("vila", -90, (.5, .1, 1, .8)), ("vale", -150, (.55, 0, 1, .8)), ("neve", 150, (.55, 0, 1, .8))]
for nome, ang, (x0, y0, x1, y1) in mundos:
    im = Image.open(f"{L}/m_{nome}.png").convert("RGB"); w, h = im.size
    im = im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))
    k = 860 / min(im.size); im = im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS)
    m = Image.new("L", (d, d)); ImageDraw.Draw(m).pieslice((0, 0, d, d), -ang - 30, -ang + 30, fill=255)
    m = m.resize((R * 2, R * 2), Image.LANCZOS)
    a = math.radians(ang); c = (R + math.cos(a) * R * .62, R - math.sin(a) * R * .62)
    cam = Image.new("RGB", (R * 2, R * 2)); cam.paste(im, (int(c[0] - im.width / 2), int(c[1] - im.height / 2)))
    fundo.paste(cam, (0, 0), m)
yy, xx = np.mgrid[0:R * 2, 0:R * 2]; dist = np.hypot(xx - R, yy - R) / R
f = np.asarray(fundo).astype(float)
luz = np.clip(1 - dist / .75, 0, 1)[..., None] ** 1.3 # portal aceso no meio
f = f * (1 - .85 * luz) + np.array([255, 244, 214]) * .85 * luz
f *= (1 - .35 * np.clip((dist - .75) / .25, 0, 1))[..., None]
disco = Image.fromarray(np.clip(f, 0, 255).astype("uint8")).convert("RGBA")
m = Image.new("L", (d, d)); ImageDraw.Draw(m).ellipse((4, 4, d - 4, d - 4), fill=255); disco.putalpha(m.resize((R * 2, R * 2), Image.LANCZOS))
# raios que separam os mundos
r = Image.new("L", (d, d)); dr = ImageDraw.Draw(r)
for k in range(6):
    a = math.radians(60 * k); pts = []
    rng = np.random.default_rng(k)
    for i in range(9):
        t = .12 + .88 * i / 8; o = 0 if i in (0, 8) else (28 if i % 2 else -28) + rng.uniform(-8, 8)
        pts.append((d / 2 + (math.cos(a) * R * t - math.sin(a) * o) * S, d / 2 - (math.sin(a) * R * t + math.cos(a) * o) * S))
    dr.line(pts, fill=255, width=22 * S // 2, joint="curve")
r = ImageChops.multiply(r.resize((R * 2, R * 2), Image.LANCZOS), disco.getchannel("A"))
disco.alpha_composite(pinta(ImageChops.multiply(borra(engorda(r, 16), 9), disco.getchannel("A")), (190, 90, 255))); disco.alpha_composite(pinta(r, (255, 255, 255)))

# ---- aro de ouro com marcas de relógio
def aro():
    g = R + 100; n = g * 2; yy, xx = np.mgrid[0:n, 0:n]; q = np.hypot(xx - g + .5, yy - g + .5)
    rgb = np.zeros((n, n, 3)); alfa = np.zeros((n, n))
    def faixa(r0, r1, cor):
        nonlocal rgb, alfa
        k = np.clip(np.minimum(q - r0, r1 - q) + .5, 0, 1); rgb = rgb * (1 - k[..., None]) + cor * k[..., None]; alfa = np.maximum(alfa, k)
    faixa(R - 26, R + 74, np.array(TINTA, float))
    u = np.clip((q - (R - 12)) / 72, 0, 1); brilho = np.sin(u * math.pi) ** .7 * (.72 + .28 * np.clip((g - yy) / R * .5 + .5, 0, 1))
    ouro = np.array([160, 74, 18.]) + brilho[..., None] * np.array([95, 150, 80.])
    faixa(R - 12, R + 60, ouro)
    im = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), alfa * 255]).astype("uint8"), "RGBA"); dw = ImageDraw.Draw(im)
    for k in range(60):
        a = TAU * k / 60; c, s = math.cos(a), math.sin(a); g5 = k % 5 == 0
        p = [(g + c * v, g + s * v) for v in ((R + 4, R + 46) if g5 else (R + 16, R + 34))]
        dw.line(p, fill=TINTA + (255,), width=16 if g5 else 6)
    return im
TAU = math.tau
halo = Image.new("L", (W, H)); ImageDraw.Draw(halo).ellipse((CX - R - 78, CY - R - 78, CX + R + 78, CY + R + 78), fill=255)
logo.alpha_composite(pinta(borra(halo, 30).point(lambda v: int(v * .8)), (150, 70, 255)))
logo.alpha_composite(disco, (CX - R, CY - R)); logo.alpha_composite(aro(), (CX - R - 100, CY - R - 100))

# ---- personagens, com contorno de figurinha
def poe(nome, x, y, alto, vira=False, gira=0, borda=9, corta=None, brilho=None):
    im = Image.open(f"{L}/{nome}.png").convert("RGBA"); im = im.crop(im.getbbox())
    if corta: im = im.crop((0, 0, im.width, int(im.height * corta)))
    if vira: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    k = alto / im.height; im = im.resize((int(im.width * k), alto), Image.LANCZOS)
    if gira: im = im.rotate(gira, Image.BICUBIC, expand=True)
    cam = Image.new("RGBA", (W, H)); cam.paste(im, (int(x - im.width / 2), int(y - im.height)))
    a = cam.getchannel("A")
    if brilho: logo.alpha_composite(pinta(borra(engorda(a, 22), 13).point(lambda v: int(v * .85)), brilho))
    logo.alpha_composite(pinta(engorda(a, borda), TINTA)); logo.alpha_composite(cam)
poe("rainha", CX - 40, 740, 900, corta=.64, brilho=(235, 120, 255))
poe("gigante", CX - 640, 720, 700, brilho=(110, 210, 255))
poe("guardiao", CX + 655, 640, 580, brilho=(255, 120, 220))
poe("rex", CX - 880, 1230, 640, brilho=(255, 150, 60))
poe("naja", CX + 890, 1330, 820, brilho=(255, 220, 70))
K = 1.55 # os quatro heróis na mesma escala
def heroi(nome, x, brilho, corta=.76):
    im = Image.open(f"{L}/{nome}.png"); x0, y0, x1, y1 = im.getbbox(); k = K * 1200 / im.height
    poe(nome, x, 1450, int((y1 - y0) * corta * k), corta=corta, borda=11, brilho=brilho)
heroi("trovao", CX - 215, (255, 230, 90))
heroi("mago", CX + 590, (90, 255, 170))
heroi("valete", CX - 640, (90, 235, 255))
heroi("flamejante", CX + 190, (255, 140, 50))
poe("tico", CX - 235, 560, 130, borda=8)

# ---- nome em letras grossas com volume
def nome(texto, tam, y, curva, cores, espaco, fundo_px, borda):
    ft = ImageFont.truetype(FONTE, tam); larg = [ft.getlength(c) + espaco for c in texto]; tot = sum(larg) - espaco
    masc = Image.new("L", (W, H)); cor = Image.new("RGB", (W, H)); x = CX - tot / 2
    for i, c in enumerate(texto):
        n = tam * 2; m = Image.new("L", (n, n)); ImageDraw.Draw(m).text((tam, tam), c, font=ft, fill=255, anchor="mm")
        cx = x + (larg[i] - espaco) / 2; u = (cx - CX) / 1200; gira = -curva * u * .06; cy = y + curva * u * u
        c0, c1 = cores[i % len(cores)]; v = np.clip((np.arange(n) - tam * .62) / (tam * .72), 0, 1)[:, None, None]
        g = np.array(c0) * (1 - v) + np.array(c1) * v
        lb = np.where((np.arange(n) < tam * .98)[:, None, None], 1.0, .0) * .22; g = g * (1 - lb) + 255 * lb # reflexo na metade de cima
        g = Image.fromarray(np.broadcast_to(g, (n, n, 3)).astype("uint8"))
        m = m.rotate(gira, Image.BICUBIC); g = g.rotate(gira, Image.BICUBIC)
        p = (int(cx - tam), int(cy - tam)); cor.paste(g, p, m.point(lambda v: 255 if v else 0)); masc.paste(ImageChops.lighter(m, masc.crop((*p, p[0] + n, p[1] + n))), p)
        x += larg[i]
    def desce(a, n):
        o = a.copy(); k = 1
        while k < n: o = ImageChops.lighter(o, ImageChops.offset(o, 0, min(k, n - k))); k *= 2
        return o
    grosso = engorda(masc, borda)
    logo.alpha_composite(pinta(borra(desce(grosso, fundo_px + 20), 14).point(lambda v: int(v * .7)), (10, 4, 30)))
    logo.alpha_composite(pinta(engorda(desce(grosso, fundo_px), 14), (255, 255, 255)))
    logo.alpha_composite(pinta(desce(grosso, fundo_px), TINTA))
    lado = desce(masc, int(fundo_px * .62)); esc = Image.eval(borra(cor, 1), lambda v: int(v * .5))
    base = Image.new("RGB", (W, H)); base.paste(cor)
    for k in range(int(fundo_px * .62), 0, -2): base.paste(ImageChops.offset(esc, 0, k), (0, 0), ImageChops.offset(masc, 0, k))
    base.putalpha(lado); logo.alpha_composite(base)
    face = cor.convert("RGBA"); face.putalpha(masc); logo.alpha_composite(face)
    dentro = ImageChops.subtract(masc, ImageChops.offset(masc, 0, 7)) # fio de luz em cima
    logo.alpha_composite(pinta(dentro.point(lambda v: int(v * .75)), (255, 255, 255)))
nome("AVENTURA", 400, 1395, -70, [((255, 236, 92), (255, 128, 20))], 14, 46, 20)
cor = {"r": ((255, 120, 90), (222, 24, 64)), "l": ((255, 190, 70), (244, 100, 10)), "a": ((255, 240, 90), (240, 170, 10)), "v": ((150, 240, 90), (20, 160, 70)),
       "c": ((110, 240, 255), (10, 140, 230)), "x": ((190, 140, 255), (110, 40, 220)), "p": ((255, 150, 220), (225, 40, 150))}
nome("MULTIVERSAL", 286, 1662, -46, [cor[k] for k in "rlavcxprlav"], 12, 38, 16)

logo = logo.crop(logo.getbbox()); logo.save(SAIDA); print(logo.size)
