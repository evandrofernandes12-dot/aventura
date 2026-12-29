#!/usr/bin/env python3
"""Ícone do jogo: o rosto dos quatro heróis, um em cada universo.
Uso: monta_icone.py <pasta dos recortes de testes/Logo.gd> <saida.png>"""
import sys
from PIL import Image, ImageDraw, ImageFilter
L, SAIDA = sys.argv[1:3]
N = 1024; M = N // 2; TINTA = (27, 14, 58, 255)
# herói: (canto, cor de fundo de dentro e de fora, centro do rosto e largura do corte, em fração do recorte)
H = {"valete": ((0, 0), (60, 215, 255), (20, 50, 140)), "trovao": ((1, 0), (255, 225, 90), (190, 90, 20)),
     "flamejante": ((0, 1), (255, 140, 60), (140, 14, 40)), "mago": ((1, 1), (90, 245, 170), (10, 80, 70))}
ROSTO = {"valete": (.482, .447), "trovao": (.527, .447), "flamejante": (.495, .45), "mago": (.505, .447)}
im = Image.new("RGBA", (N, N), TINTA)
for nome, ((cx, cy), a, b) in H.items():
    q = Image.new("RGBA", (M, M), b + (255,))
    luz = Image.new("L", (M, M)); ImageDraw.Draw(luz).ellipse((40, 20, M - 40, M - 60), fill=255)
    q.paste(Image.new("RGBA", (M, M), a + (255,)), (0, 0), luz.filter(ImageFilter.GaussianBlur(70)))
    r = Image.open(f"{L}/{nome}.png").convert("RGBA"); w = r.width; x, y = ROSTO[nome]; d = .082
    r = r.crop([int(v * w) for v in (x - d, y - d * .95, x + d, y + d * 1.05)]).resize((M, M), Image.LANCZOS)
    s = r.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: min(255, v * 6))
    q.paste(Image.new("RGBA", (M, M), TINTA), (0, 0), s); q.alpha_composite(r)
    im.paste(q, (cx * M, cy * M))
d = ImageDraw.Draw(im) # rachaduras da Fenda entre os universos
for deitado in (False, True):
    p = [(M + (0 if i in (0, 8) else 26 if i % 2 else -26), i * N / 8) for i in range(9)]
    if deitado: p = [(y, x) for x, y in p]
    for cor, g in ((TINTA, 52), ((190, 90, 255, 255), 36), ((255, 255, 255, 255), 18)): d.line(p, fill=cor, width=g, joint="curve")
im.convert("RGB").resize((256, 256), Image.LANCZOS).save(SAIDA)
