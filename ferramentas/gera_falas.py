"""Falas de luta dos quatro heróis (Kokoro, voz sintética livre). Uso: herois.py <pasta de saída>"""
import os, sys, subprocess, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
import pyworld as pw
from scipy.signal import resample_poly, butter, sosfilt, fftconvolve
SAI = sys.argv[1]
k = Kokoro('kokoro-v1.0.onnx', 'voices-v1.0.bin'); e = k.get_voice_style
# voz (am/bm = homem, af/bf = mulher), rapidez, altura (1 = natural), sala. As falas de luta são em inglês.
V = {"valete": (e('am_puck') * .6 + e('am_michael') * .4, 1.06, 1.03, .10),
     "mago": (e('bm_george') * .5 + e('am_onyx') * .5, .92, .94, .30),
     "trovao": (e('af_bella') * .6 + e('af_kore') * .4, 1.04, 1.04, .16),
     "flamejante": (e('bf_emma') * .6 + e('af_heart') * .4, .98, .97, .18)}
LINGUA = {"valete": "en-us", "mago": "en-gb", "trovao": "en-us", "flamejante": "en-gb"}
F = {
"valete": dict(ata1="Take this!", ata2="Slash!", ata3="Your turn!", ata4="Too easy!", poder1="Wild card!", poder2="Pick a card!", golpe1="Sound wave!", golpe2="Turn it up!",
    intro="Game over.", especial="Card storm!", dano1="Damn!", dano2="That hurt!", vence1="The house always wins.", vence2="Next player!", caiu="I lost my hand..."),
"mago": dict(ata1="Break!", ata2="Begone!", ata3="Rune strike!", ata4="By the light!", poder1="Stones, to me!", poder2="Shield me!", golpe1="Into the abyss!", golpe2="Darkness awaits!",
    intro="I have seen your end.", especial="Giant rune!", dano1="Curses!", dano2="Impossible!", vence1="It is sealed.", vence2="Fate has been fulfilled.", caiu="Not yet..."),
"trovao": dict(ata1="Lightning!", ata2="Feel this!", ata3="Shocking!", ata4="Stronger!", poder1="Tornado!", poder2="Blow them away!", golpe1="Thunder spear!", golpe2="From sky to ground!",
    intro="The sky obeys me!", especial="Thunder storm!", dano1="How dare you!", dano2="Is that all?", vence1="The storm has passed.", vence2="Nobody stops the thunder!", caiu="I will return..."),
"flamejante": dict(ata1="Burn!", ata2="Ignite!", ata3="Turn to ash!", ata4="Fire!", poder1="Rise!", poder2="Off the ground!", golpe1="Obey me!", golpe2="Your mind is mine!",
    intro="From the ashes...", especial="Phoenix fire!", dano1="You will pay!", dano2="Don't touch me!", vence1="Only ashes remain.", vence2="That burned quickly.", caiu="The flame... fades..."),
}
# Atuação: (tom, quanto o tom sobe na vogal forte, duração da vogal em s, rouquidão, força, eco)
ATO = {"especial": (1.22, 1.38, .80, .30, 1.0, 1.0), "golpe": (1.16, 1.28, .34, .24, .9, .35), "poder": (1.16, 1.26, .32, .20, .85, .35),
       "ata": (1.20, 1.26, .20, .26, 1.0, .10), "dano": (1.18, 1.22, .20, .34, .9, .05), "intro": (.90, 1.04, .26, .16, .35, .5),
       "vence": (1.04, 1.14, .26, .08, .5, .3), "caiu": (.98, 1.05, .30, .22, .1, .4)}
DOMA = {}
CENA = {'valete': 1.25, 'mago': 1.6, 'trovao': 1.4, 'flamejante': 1.25} # a frase de abertura tem que caber na cena (Poder.INTRO)
def corta(a, folga=.012):
    i = np.where(abs(a) > folga * abs(a).max() / .5)[0]; return a[max(0, i[0] - 240):i[-1] + 900]
def atua(a, sr, tipo, doma=1.0):
    """Estica a vogal forte, desenha o tom do grito e põe garganta, sem mudar o timbre da pessoa (WORLD)."""
    tom, sobe, vogal, rouco, forca, _ = ATO[tipo]; P = .005
    tom = 1 + (tom - 1) * doma; sobe = 1 + (sobe - 1) * doma; rouco *= doma; forca *= .5 + .5 * doma # doma < 1: mais clareza, menos exagero
    a = a.astype(np.float64); f0, t = pw.harvest(a, sr, f0_floor=65, f0_ceil=420, frame_period=P * 1000)
    sp = pw.cheaptrick(a, f0, t, sr); ap = pw.d4c(a, f0, t, sr); n = len(f0)
    e = np.sqrt(np.array([(a[int(k * P * sr):int(k * P * sr) + int(.02 * sr)] ** 2).mean() if int(k * P * sr) < len(a) else 0 for k in range(n)]))
    e = np.convolve(e, np.ones(9) / 9, 'same') * (f0 > 0)
    m = int((e * (np.arange(n) > n * .22)).argmax()) # a vogal mais forte
    i = j = m
    while i > 0 and e[i - 1] > .72 * e[m]: i -= 1
    while j < n - 1 and e[j + 1] > .72 * e[m]: j += 1
    j = max(j, i + 6); alvo = max(vogal / P, j - i); r = (j - i) / alvo
    q = np.concatenate([np.arange(0, i), np.linspace(i, j, int(alvo), endpoint=False), np.arange(j, n)]); q = np.clip(q, 0, n - 1)
    b = np.floor(q).astype(int); c = np.minimum(b + 1, n - 1); w = (q - b)[:, None]
    S = np.exp(np.log(sp[b]) * (1 - w) + np.log(sp[c]) * w); A = ap[b] * (1 - w) + ap[c] * w; F = f0[np.round(q).astype(int)].copy()
    v = F > 0; med = np.median(F[v]); k = np.arange(len(q)); fim = i + alvo
    F[v] = med * (F[v] / med) ** 1.25 * tom # mais variação
    if tipo == "caiu": F[v] *= np.interp(k, [0, len(k)], [1.08, .74])[v]
    else: F[v] *= np.interp(k, [0, i, i + alvo * .28, i + alvo * .72, fim + 1, len(k) + 2], [1, 1.04, sobe, sobe * .98, sobe * .84, sobe * .70])[v]
    g = np.random.default_rng(len(q)); tr = np.convolve(g.normal(size=len(q)), np.ones(5) / 5, 'same') * .022 * forca # tremor da garganta
    vib = np.sin(2 * np.pi * 5.6 * k * P) * np.interp(k, [i + alvo * .45, fim], [0, .018 if tipo == "especial" else 0]); F[v] *= (1 + tr + vib)[v]
    hz = np.linspace(0, sr / 2, S.shape[1]); dB = forca * (7 * np.exp(-((hz - 2600) / 1500) ** 2) + 3 * np.exp(-((hz - 1100) / 500) ** 2) - 4 * (hz < 260)) # grito: mais brilho, menos grave
    S = S * 10 ** (dB / 10)[None]
    A = np.clip(A + rouco * np.clip((hz - 700) / 3500, 0, 1)[None] * (1 - A), 1e-6, 1)
    y = pw.synthesize(np.ascontiguousarray(F), np.ascontiguousarray(S), np.ascontiguousarray(A), sr, P * 1000)
    fase = np.cumsum(np.interp(np.arange(len(y)) / (P * sr), k, np.where(v, F, 0))) / sr # rosnado: metade da nota
    y = y * (1 + rouco * .55 * np.sin(np.pi * fase)); d = np.interp(np.arange(len(y)) / (P * sr), k, np.interp(k, [0, i, i + alvo * .15, fim, len(k)], [.85, 1, 1.25, 1.05, .8]))
    y = y * d; return y / abs(y).max() * .8
def trata(a, sr, alt, sala, calma, eco=0.0):
    a = np.pad(corta(a), (0, 1200))
    a = resample_poly(a, 1000, int(1000 * alt)) # altura
    hp = butter(2, 110, 'hp', fs=sr, output='sos'); a = sosfilt(hp, a)
    f = 0 if calma else 1 # grito: mais agudo por cima, compressão e um pouco de garganta
    bp = sosfilt(butter(2, [1400, 4800], 'bp', fs=sr, output='sos'), a); a = a + bp * (1.1 * f + .3)
    w = int(.012 * sr); env = np.sqrt(np.convolve(a ** 2, np.ones(w) / w, 'same')) + 1e-4
    a = a / env ** (.45 * f + .2); a /= abs(a).max()
    a = np.tanh(a * (2.2 if f else 1.2)); a /= abs(a).max()
    n = int(.35 * sr); r = np.random.default_rng(3).normal(size=n) * np.exp(-np.arange(n) / (sr * .075)); r[:int(.012 * sr)] = 0; r /= np.sqrt((r ** 2).sum())
    m = fftconvolve(a, r)[:len(a) + int(.22 * sr)]; a = np.pad(a, (0, len(m) - len(a))) + m * sala
    if eco > 0: # eco do grito abrindo no ar
        x = np.pad(a, (0, int(.55 * eco * sr))); y = x.copy()
        for q, g in ((.17, .30), (.34, .17), (.51, .09)):
            z = int(q * sr); y[z:] += sosfilt(butter(1, 2600, 'lp', fs=sr, output='sos'), x)[:-z] * g * eco
        a = y
    a[-int(.06 * sr):] *= np.linspace(1, 0, int(.06 * sr)); return a / abs(a).max() * .92
for h, (voz, rap, alt, sala) in V.items():
    if len(sys.argv) > 2 and h not in sys.argv[2:]: continue
    for n, t in F[h].items():
        if os.environ.get('SO') and f'{h}_{n}' not in os.environ['SO'].split(): continue
        calma = n.startswith(('vence', 'caiu', 'intro')) and not t.endswith('!')
        tipo = n.rstrip('1234'); vel = (rap * .9 if calma else rap) * alt ** -1
        falas = t.rstrip('!').split(' ') if tipo == "especial" and h != "trovao" else [t] # especial: palavra por palavra, a última gritada bem longa
        while True:
          ped = []
          for p, f in enumerate(falas):
            a, sr = k.create(f if tipo != "especial" else f + '!', voice=voz.astype(np.float32), speed=vel, lang=LINGUA[h]); a = corta(a)
            ped += [atua(a, sr, tipo if p == len(falas) - 1 else "golpe", DOMA.get(f"{h}_{n}", 1.0) * float(os.environ.get("DOMA", 1))), np.zeros(int(.05 * sr))]
          seco = np.concatenate(ped[:-1])
          if tipo != 'intro' or len(corta(seco)) / sr < CENA[h] - .04: break
          vel *= 1.06
        a = trata(seco, sr, alt, sala, calma, ATO[tipo][5])
        w = f'{SAI}/{h}_{n}.wav'; sf.write(w, a, sr)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-ar', '24000', '-ac', '1', '-c:a', 'libvorbis', '-q:a', '3', w[:-3] + 'ogg'], check=True)
        print(h, n, t, k.tokenizer.phonemize(t, LINGUA[h]), round(len(a) / sr, 2))
