import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g
N=512; r=np.random.default_rng(3); S='../assets/feras/'
def ru(s): a=g(r.standard_normal((N,N)),s,mode='wrap'); return a/a.std()
def sai(n,h,k):
    h=(h-np.percentile(h,1))/(np.percentile(h,99)-np.percentile(h,1)); h=np.clip(h,0,1); gx=(np.roll(h,-1,1)-np.roll(h,1,1))*k; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*k; l=np.sqrt(gx**2+gy**2+1); Image.fromarray((np.stack([-gx/l*.5+.5,-gy/l*.5+.5,h],-1)*255).astype('uint8')).save(S+n+'.png')
sai('casca',-np.exp(-np.abs(ru(9))*9)*2.2-np.exp(-np.abs(ru(4))*8)*1.1+ru(1.6)*.22+ru(14)*.35,3.6)
y,x=np.mgrid[0:N,0:N]/N*2*np.pi; w=ru(20)*.25; sai('pano',np.sin(x*64+w)*np.sin(y*64+w)*.5+np.sin(y*64+w*2)*.35+ru(1.2)*.35+ru(10)*.5-np.exp(-np.abs(ru(7))*14)*1.2,2.2)
