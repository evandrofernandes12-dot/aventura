"""Falas de luta dos quatro heróis (Kokoro, voz sintética livre). Uso: herois.py <pasta de saída>"""
import sys, subprocess, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
from scipy.signal import resample_poly, butter, sosfilt, fftconvolve
SAI = sys.argv[1]
k = Kokoro('kokoro-v1.0.onnx', 'voices-v1.0.bin'); e = k.get_voice_style
# voz, rapidez, altura (1 = natural), sala
V = {"valete": (e('pm_alex') * .72 + e('am_puck') * .28, 1.12, 1.06, .10),
     "mago": (e('pm_santa') * .6 + e('am_onyx') * .4, .98, .93, .30),
     "trovao": (e('pf_dora') * .7 + e('if_sara') * .3, 1.12, 1.03, .16),
     "flamejante": (e('pf_dora') * .55 + e('bf_emma') * .45, 1.04, .93, .16)}
F = {
"valete": dict(ata1="Toma essa!", ata2="Corta!", ata3="Sua vez!", ata4="Fácil demais!", poder1="Cartada!", poder2="Pega a carta!", golpe1="Onda sonora!", golpe2="Aumenta o som!",
    intro="Fim de jogo.", especial="Chuva de baralhos!", dano1="Droga!", dano2="Essa doeu!", vence1="A casa sempre vence.", vence2="Próximo jogador!", caiu="Perdi a mão..."),
"mago": dict(ata1="Rompa!", ata2="Desapareça!", ata3="Runa!", ata4="Pela luz!", poder1="Pedras, a mim!", poder2="Protejam-me!", golpe1="Abismo!", golpe2="A escuridão espera!",
    intro="Eu vi o seu fim.", especial="Runa gigante!", dano1="Maldição!", dano2="Impossível!", vence1="Está selado.", vence2="O destino foi cumprido.", caiu="Ainda não..."),
"trovao": dict(ata1="Raio!", ata2="Sinta isso!", ata3="Queima!", ata4="Mais forte!", poder1="Tornado!", poder2="Vento, leva!", golpe1="Lança do trovão!", golpe2="Do céu ao chão!",
    intro="O céu me obedece!", especial="Tempestade!", dano1="Que raiva!", dano2="Só isso?", vence1="A tempestade passou.", vence2="Ninguém para o trovão!", caiu="Eu volto..."),
"flamejante": dict(ata1="Arde!", ata2="Queime!", ata3="Vire cinza!", ata4="Fogo!", poder1="Suba!", poder2="Saia do chão!", golpe1="Obedeça!", golpe2="Sua mente é minha!",
    intro="Das cinzas...", especial="Fênix de fogo!", dano1="Você vai pagar!", dano2="Não me toque!", vence1="Só restaram cinzas.", vence2="Queimou rápido.", caiu="A chama... apagou..."),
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
        a, sr = k.create(t, voice=voz.astype(np.float32), speed=(rap * .9 if calma else rap) * alt ** -1, lang='pt-br')
        a = trata(a, sr, alt, sala, calma)
        w = f'{SAI}/{h}_{n}.wav'; sf.write(w, a, sr)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-ar', '24000', '-ac', '1', '-c:a', 'libvorbis', '-q:a', '3', w[:-3] + 'ogg'], check=True)
        print(h, n, t, k.tokenizer.phonemize(t, 'pt-br'), round(len(a) / sr, 2))
