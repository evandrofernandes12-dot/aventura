import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g
O='/home/user/aventura/assets/pessoas/'; D='../assets/pessoas/'
i=np.asarray(Image.open(O+'rainha_corpo.webp').convert('RGB')).astype(float)/255; r=np.random.default_rng(1)
l=i.mean(2,keepdims=True); roxo=np.clip((i[...,2:]-i[...,:1]*1.02-.03)*12,0,1); roxo[770:,:260]=0
f=np.clip((l-.17)/.18,0,1); n=g(r.standard_normal((1024,1024)),2,mode='wrap')[...,None]; n/=n.std()
pano=np.array([.05,.042,.058])+f*np.array([.075,.05,.075])+n*.006
pele=(l*.62+i*.38)*np.array([.93,.93,1.0])
lab=np.clip((i[...,:1]-i[...,1:2]*1.45-.1)*6,0,1); pele=pele*(1-lab)+np.array([.2,.03,.06])*lab
c=pele*(1-roxo)+pano*roxo; c[770:,:260]=i[770:,:260]
Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(D+'rainha_corpo.webp',quality=92)
h=np.asarray(Image.open(O+'rainha_cabelo.webp').convert('RGBA')).astype(float)/255; L=h[...,:3].mean(2,keepdims=True)
k=np.array([.035,.03,.04])+L**1.3*np.array([.75,.75,.8]); Image.fromarray((np.clip(np.concatenate([k,h[...,3:]],2),0,1)*255).astype('uint8')).save(D+'rainha_cabelo.webp',quality=92)
