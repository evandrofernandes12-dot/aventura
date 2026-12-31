# textura de escamas que se repete: altura -> normal (rg) + cavidade (b)
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree
N=512; r=np.random.default_rng(3); g=26; p=(np.stack(np.meshgrid(np.arange(g),np.arange(g)),-1).reshape(-1,2)+.5+r.uniform(-.38,.38,(g*g,2)))/g
tam=r.uniform(.75,1.15,len(p)); P=np.concatenate([p+[a,b] for a in(-1,0,1) for b in(-1,0,1)]); alt=np.tile(tam,9)
y,x=np.mgrid[0:N,0:N]/N; d,i=cKDTree(P).query(np.stack([x.ravel(),y.ravel()],1),k=2); e=(d[:,1]-d[:,0])*g; h=(np.clip(e*1.7,0,1)**.55*alt[i[:,0]]).reshape(N,N)
gx=(np.roll(h,-1,1)-np.roll(h,1,1))*3.2; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*3.2; l=np.sqrt(gx**2+gy**2+1)
Image.fromarray((np.stack([-gx/l*.5+.5,-gy/l*.5+.5,np.clip(h,0,1)],-1)*255).astype('uint8')).save('../assets/feras/escama.png')
