"""Capa do link, fundo de carregamento, ícone e logo do jogo a partir das artes do logo3d.py.
Uso: monta_capa.py <logo.png> <fundo do logo3d.png> <foto do porto 1200x630> <pasta do projeto>"""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
logo, aro, foto, proj = sys.argv[1:5]
L = Image.open(logo).convert('RGBA')
def cabe(im, w): return im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
cabe(L, 1100).save(proj + '/ferramentas/logo.webp', quality=88); cabe(L, 1300).save(proj + '/assets/icone/logo.webp', quality=90)
f = Image.open(foto).convert('RGB'); f.save(proj + '/ferramentas/fundo.jpg', quality=86)
x = np.asarray(f.filter(ImageFilter.GaussianBlur(2.2))).astype(float); h, w = x.shape[:2]; yy, xx = np.mgrid[0:h, 0:w]
v = 1 - .72 * np.clip(np.hypot((xx - w / 2) / w, (yy - h / 2) / h) * 1.5, 0, 1)
c = Image.fromarray((x * v[..., None] * .8).astype('uint8')).convert('RGBA'); l = L.resize((round(L.width * 590 / L.height), 590), Image.LANCZOS)
c.alpha_composite(l, ((w - l.width) // 2, 20)); c.convert('RGB').save(proj + '/ferramentas/capa.jpg', quality=88)
# ícone: o relógio partido pela Fenda
N = 1024; yy, xx = np.mgrid[0:N, 0:N]; d = np.hypot(xx - N / 2, yy - N / 2) / (N / 2)
b = np.array([46, 20, 92.]) * (np.clip(1 - d, 0, 1) ** 1.2)[..., None] + np.array([9, 10, 17.])
ic = Image.fromarray(np.clip(b, 0, 255).astype('uint8')).convert('RGBA')
a = Image.open(aro).convert('RGBA'); k = a.width / 1600; cx, cy, r = 800 * k, 578 * k, 505 * k
a = a.crop([round(q) for q in (cx - r, cy - r, cx + r, cy + r)]).resize((N, N), Image.LANCZOS)
q = np.asarray(a).astype(float); v = np.clip((q[..., :3].max(-1) / 255 - .72) / .28, 0, 1) * q[..., 3] / 255
for raio, forca, cor in ((60, 1.6, (110, 40, 240)), (18, 1.1, (170, 100, 255))):
    m = np.asarray(Image.fromarray((v * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(raio))).astype(float) * forca
    g = Image.new('RGBA', (N, N), cor + (0,)); g.putalpha(Image.fromarray(np.clip(m, 0, 255).astype('uint8'))); ic.alpha_composite(g)
ic.alpha_composite(a); ic.convert('RGB').resize((256, 256), Image.LANCZOS).save(proj + '/assets/icone/icone.png')
