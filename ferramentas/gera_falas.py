"""Falas de luta dos quatro heróis (Kokoro, voz sintética livre). Uso: herois.py <pasta de saída>"""
import sys, subprocess, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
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
"mago": dict(ata1="Break!", ata2="Begone!", ata3="Rune strike!", ata4="By the light!", poder1="Stones, to me!", poder2="Protect me!", golpe1="Into the abyss!", golpe2="Darkness awaits!",
    intro="I have seen your end.", especial="Giant rune!", dano1="Curses!", dano2="Impossible!", vence1="It is sealed.", vence2="Fate has been fulfilled.", caiu="Not yet..."),
"trovao": dict(ata1="Lightning!", ata2="Feel this!", ata3="Shock!", ata4="Stronger!", poder1="Tornado!", poder2="Blow them away!", golpe1="Thunder spear!", golpe2="From sky to ground!",
    intro="The sky obeys me!", especial="Thunder storm!", dano1="How dare you!", dano2="Is that all?", vence1="The storm has passed.", vence2="Nobody stops the thunder!", caiu="I will return..."),
"flamejante": dict(ata1="Burn!", ata2="Ignite!", ata3="Turn to ash!", ata4="Fire!", poder1="Rise!", poder2="Off the ground!", golpe1="Obey me!", golpe2="Your mind is mine!",
    intro="From the ashes...", especial="Phoenix fire!", dano1="You will pay!", dano2="Don't touch me!", vence1="Only ashes remain.", vence2="That burned quickly.", caiu="The flame... fades..."),
}
def trata(a, sr, alt, sala, calma):
    i = np.where(abs(a) > .012)[0]; a = a[max(0, i[0] - 300):i[-1] + 1800]
    a = resample_poly(a, 1000, int(1000 * alt)) # altura
    hp = butter(2, 110, 'hp', fs=sr, output='sos'); a = sosfilt(hp, a)
    f = 0 if calma else 1 # grito: mais agudo por cima, compressão e um pouco de garganta
    bp = sosfilt(butter(2, [1400, 4800], 'bp', fs=sr, output='sos'), a); a = a + bp * (1.1 * f + .3)
    w = int(.012 * sr); env = np.sqrt(np.convolve(a ** 2, np.ones(w) / w, 'same')) + 1e-4
    a = a / env ** (.45 * f + .2); a /= abs(a).max()
    a = np.tanh(a * (2.2 if f else 1.2)); a /= abs(a).max()
    n = int(.35 * sr); r = np.random.default_rng(3).normal(size=n) * np.exp(-np.arange(n) / (sr * .075)); r[:int(.012 * sr)] = 0; r /= np.sqrt((r ** 2).sum())
    m = fftconvolve(a, r)[:len(a) + int(.22 * sr)]; a = np.pad(a, (0, len(m) - len(a))) + m * sala
    a[-int(.06 * sr):] *= np.linspace(1, 0, int(.06 * sr)); return a / abs(a).max() * .92
for h, (voz, rap, alt, sala) in V.items():
    if len(sys.argv) > 2 and h not in sys.argv[2:]: continue
    for n, t in F[h].items():
        calma = n.startswith(('vence', 'caiu', 'intro')) and not t.endswith('!')
        a, sr = k.create(t, voice=voz.astype(np.float32), speed=(rap * .9 if calma else rap * .86 if n == 'especial' else rap) * alt ** -1, lang=LINGUA[h])
        a = trata(a, sr, alt, sala, calma)
        w = f'{SAI}/{h}_{n}.wav'; sf.write(w, a, sr)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-ar', '24000', '-ac', '1', '-c:a', 'libvorbis', '-q:a', '3', w[:-3] + 'ogg'], check=True)
        print(h, n, t, k.tokenizer.phonemize(t, LINGUA[h]), round(len(a) / sr, 2))
