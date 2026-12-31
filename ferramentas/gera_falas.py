"""Falas de luta dos quatro heróis (Qwen3-TTS, voz sintética, Apache 2.0).
1. Os quatro gritos dos especiais nasceram do modelo VoiceDesign com as descrições V + G e estão em ferramentas/vozes.
2. As outras falas usam a mesma voz (modelo Base, a partir desses gritos): gera_falas.py grava <modelo Base> <pasta> <tentativas>
3. Ouvir, escolher uma tentativa de cada e dar o acabamento: gera_falas.py acaba <escolhas.json: {"valete_ata1": "arquivo.wav"}> <assets/sons/falas>"""
import sys, os, json, subprocess, numpy as np, soundfile as sf
AQUI = os.path.dirname(os.path.abspath(__file__))
V=dict(
valete="Male, late twenties, gritty tenor action hero with a raspy edge, American. Fighting game voice actor.",
mago="Male, fifties, deep booming resonant bass-baritone sorcerer, British. Fighting game voice actor.",
trovao="Female, late twenties, strong powerful chest voice, fierce warrior, American. Fighting game voice actress.",
flamejante="Female, thirties, dark smoky powerful contralto, dangerous, British. Fighting game voice actress.")
G=" Screaming the name of the ultimate attack at the top of the lungs in the middle of battle, like an anime or arcade fighting game super move. Full-force battle cry, huge effort, raw and aggressive, voice straining; the first word builds up and the last word explodes in a long sustained roar."
F=dict(
valete=dict(ata1="SLASH!",ata2="TAKE THIS!",ata3="HYAAAH!",ata4="STRIKE!",poder1="WILD CARD!",poder2="ACE OF SPADES!",golpe1="SOUND WAVE!",golpe2="NEON WAVE!",intro="Game over.",dano1="Aargh!",dano2="Ugh! Damn!",vence1="The house always wins.",vence2="Next player!",caiu="No... not like this..."),
mago=dict(ata1="RUNE STRIKE!",ata2="BEGONE!",ata3="HAAAH!",ata4="BREAK!",poder1="STONE GUARD!",poder2="RISE, STONES!",golpe1="DARK ABYSS!",golpe2="FALL INTO THE ABYSS!",intro="I have seen your end.",dano1="Aargh!",dano2="Ugh! Curse you!",vence1="It is sealed.",vence2="Fate has been fulfilled.",caiu="No... not yet..."),
trovao=dict(ata1="LIGHTNING!",ata2="THUNDER STRIKE!",ata3="HYAAAH!",ata4="SHOCK!",poder1="TORNADO!",poder2="RAGING TORNADO!",golpe1="THUNDER SPEAR!",golpe2="LIGHTNING SPEAR!",intro="The sky obeys me.",dano1="Aaagh!",dano2="Ugh! How dare you!",vence1="The storm has passed.",vence2="Nobody stops the thunder!",caiu="No... I will return..."),
flamejante=dict(ata1="BURN!",ata2="FIREBALL!",ata3="HYAAAH!",ata4="BLAZE!",poder1="RISE!",poder2="RISE AND FALL!",golpe1="MIND CRUSH!",golpe2="MIND STORM!",intro="From the ashes...",dano1="Aaagh!",dano2="Ugh! You will pay!",vence1="Only ashes remain.",vence2="Burned to nothing.",caiu="The flame... fades..."))
REF=dict(valete='Card storm!',mago='Giant rune!',trovao='Thunder! Storm!',flamejante='Phoenix! Fire!')
def grava(modelo, sai, vezes):
    import torch; from qwen_tts import Qwen3TTSModel
    os.makedirs(sai, exist_ok=True); m = Qwen3TTSModel.from_pretrained(modelo, device_map='cpu', dtype=torch.bfloat16)
    P = {(h, c): m.create_voice_clone_prompt(ref_audio=f'{AQUI}/vozes/{h}.ogg', ref_text=t, x_vector_only_mode=c)[0] for h, t in REF.items() for c in (False, True)}
    J = [(h, n, k, t) for k in range(vezes) for h in F for n, t in F[h].items()]
    for i in range(0, len(J), 12):
        b = J[i:i + 12]; torch.manual_seed(1000 + i)
        w, sr = m.generate_voice_clone(text=[x[3] for x in b], language=['English'] * len(b), voice_clone_prompt=[P[x[0], x[1][:5] in ('intro', 'vence') or x[1] == 'caiu'] for x in b], max_new_tokens=60, temperature=.95)
        for x, a in zip(b, w): sf.write(f'{sai}/{x[0]}_{x[1]}.{x[2]}.wav', a, sr)
from scipy.signal import butter, sosfilt, fftconvolve
SALA={'especial':.30,'golpe':.20,'poder':.20,'intro':.22,'vence':.16,'caiu':.20,'ata':.09,'dano':.07}
def acaba(k, p, sai):
    a,sr=sf.read(p); tipo=k.split('_')[1].rstrip('1234'); i=np.where(abs(a)>.035*abs(a).max())[0]; a=a[max(0,i[0]-240):i[-1]+1400]; a[-900:]*=np.linspace(1,0,900)[:len(a)]
    a=sosfilt(butter(2,95,'hp',fs=sr,output='sos'),a); w=int(.02*sr); e=np.sqrt(np.convolve(a**2,np.ones(w)/w,'same'))+1e-4; a=a/e**.35; a/=abs(a).max(); a=a+.35*sosfilt(butter(2,[1800,5200],'bp',fs=sr,output='sos'),a)
    s=SALA[tipo]; n=int((.75 if tipo=='especial' else .4)*sr); ir=np.random.default_rng(2).normal(size=n)*np.exp(-np.arange(n)/(sr*(.15 if tipo=='especial' else .08))); ir[:int(.016*sr)]=0; ir/=np.sqrt((ir**2).sum()); y=fftconvolve(a,ir); y[:len(a)]=y[:len(a)]*s+a; y[len(a):]*=s; y[-1200:]*=np.linspace(1,0,1200)
    v=np.sqrt((y[abs(y)>.08*abs(y).max()]**2).mean()); y=np.tanh(y*(.26/v)*1.0); y=y/max(1,abs(y).max()/.96)
    sf.write('_t.wav',y,sr); subprocess.run(['ffmpeg','-y','-v','error','-i','_t.wav','-ac','1','-c:a','libvorbis','-q:a','4',f'{sai}/{k}.ogg'],check=True)
if __name__ == '__main__':
    if sys.argv[1] == 'grava': grava(sys.argv[2], sys.argv[3], int(sys.argv[4]))
    else:
        A = json.load(open(sys.argv[2])); A.update({h + '_especial': f'{AQUI}/vozes/{h}.ogg' for h in REF})
        for k, p in A.items(): acaba(k, p, sys.argv[3])
