"""Junta fundo (aro e Fenda) e letras do logo3d.py: brilho, sombra atrás do nome e corte.
Uso: logojunta.py <fundo.png> <letras.png> <saida.png>"""
import sys, numpy as np
from PIL import Image, ImageFilter
a, b, saida = sys.argv[1:4]
F = Image.open(a).convert('RGBA'); L = Image.open(b).convert('RGBA'); W, H = F.size; e = W / 1600
def brilho(im, corte, r, k):
    x = np.asarray(im).astype(float) / 255; v = x[..., :3].max(-1) * x[..., 3]; m = np.clip((v - corte) / (1 - corte), 0, 1)
    g = Image.fromarray((m * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r * e)); return np.clip(np.asarray(g).astype(float) / 255 * k, 0, 1)
out = Image.new('RGBA', (W, H))
def luz(alfa, cor):
    im = Image.new('RGBA', (W, H), cor + (0,)); im.putalpha(Image.fromarray((np.clip(alfa, 0, 1) * 255).astype('uint8'))); out.alpha_composite(im)
luz(brilho(F, .72, 70, 2.2) * .7, (74, 22, 190)); out.alpha_composite(F); luz(brilho(F, .75, 16, 1.6) * .75, (150, 80, 255)); luz(brilho(F, .85, 4, 1.2) * .6, (235, 215, 255))
s = L.getchannel('A'); g = np.asarray(s.filter(ImageFilter.MaxFilter(int(5 * e) * 2 + 1)).filter(ImageFilter.GaussianBlur(13 * e))).astype(float) / 255
luz(np.clip(g * 1.5, 0, .9), (5, 5, 11)); out.alpha_composite(L)
luz(brilho(L, .86, 7, .8) * .4, (200, 190, 255))
out = out.crop(out.getchannel('A').point(lambda v: 255 if v > 10 else 0).getbbox()); out.save(saida); print(out.size)
