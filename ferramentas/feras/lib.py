"""Escultura por campo de distância: junta formas com emenda macia, vira malha, pinta, pesa nos ossos e grava em .glb."""
import numpy as np, json, struct
from skimage import measure
from scipy.ndimage import map_coordinates
V=lambda *a: np.array(a,np.float32)
def cone(P,a,b,ra,rb):
    a,b=V(*a),V(*b); d=b-a; t=np.clip(((P-a)@d)/max(d@d,1e-9),0,1); return np.linalg.norm(P-a-t[...,None]*d,axis=-1)-(ra+(rb-ra)*t)
def elip(P,c,r):
    r=V(*r); q=(P-V(*c)); k0=np.linalg.norm(q/r,axis=-1); k1=np.linalg.norm(q/r**2,axis=-1); return k0*(k0-1)/np.maximum(k1,1e-6)
def une(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def tira(a,b,k): return -une(-a,b,k)
def _h(i): 
    s=np.sin(i@np.array([127.1,311.7,74.7],np.float32))*43758.5453; return s-np.floor(s)
def ruido(P):
    i=np.floor(P); f=P-i; f=f*f*(3-2*f); r=0
    for x in (0,1):
        for y in (0,1):
            for z in (0,1): r=r+_h(i+V(x,y,z))*(f[...,0] if x else 1-f[...,0])*(f[...,1] if y else 1-f[...,1])*(f[...,2] if z else 1-f[...,2])
    return r
def fb(P): return ruido(P)*.55+ruido(P*2.1)*.28+ruido(P*4.3)*.17
def malha(sdf,lo,hi,h):
    """espelhado em x: calcula só o lado direito"""
    ax=[np.arange(l,u+h,h,dtype=np.float32) for l,u in zip(lo,hi)]
    P=np.stack(np.meshgrid(*ax,indexing='ij'),-1); D=np.stack([sdf(p) for p in np.array_split(P,8,0)] if False else [],0) if False else np.concatenate([sdf(p) for p in np.array_split(P,10,0)],0)
    v,f,_,_=measure.marching_cubes(D,0); v=v.astype(np.float32)*h+V(*lo)
    e=.02; n=np.stack([sdf(v+V(*d))-sdf(v-V(*d)) for d in ((e,0,0),(0,e,0),(0,0,e))],-1); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
    c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); 
    if (c*n[f[:,0]]).sum()<0: f=f[:,::-1]
    ao=np.ones(len(v),np.float32)
    for d,p in ((.08,.35),(.2,.35),(.45,.3)): ao-=p*np.clip(1-sdf(v+n*d)/d,0,1)
    return v,f,n.astype(np.float32),np.clip(ao,0.05,1)
def dente(a,b,r,curva,lados=7,cor=(.86,.8,.66),raiz=(.45,.33,.22)):
    a,b,curva=V(*a),V(*b),V(*curva); d=(b-a)/np.linalg.norm(b-a); x=np.cross(d,V(.3,.2,.9)); x/=np.linalg.norm(x); y=np.cross(d,x)
    v=[];n=[];c=[];f=[]; K=5
    for k in range(K+1):
        t=k/K; o=a+(b-a)*t+curva*t*t; R=r*(1-t)**.75
        for i in range(lados):
            an=2*np.pi*i/lados; q=x*np.cos(an)+y*np.sin(an); v.append(o+q*R); n.append(q*.95+d*.3); m=min(1,t*2.2); c.append(np.array(raiz)*(1-m)+np.array(cor)*m)
    for k in range(K):
        for i in range(lados):
            p,q=k*lados+i,k*lados+(i+1)%lados; f+=[[p,q,p+lados],[q,q+lados,p+lados]]
    v,n,c,f=map(np.array,(v,n,c,f)); g=np.cross(v[f[0][1]]-v[f[0][0]],v[f[0][2]]-v[f[0][0]])
    if g@n[f[0][0]]<0: f=f[:,::-1]
    return v.astype(np.float32),f,n.astype(np.float32),c
def segd(P,a,b):
    a,b=V(*a),V(*b); d=b-a; t=np.clip(((P-a)@d)/max(d@d,1e-9),0,1); return np.linalg.norm(P-a-t[:,None]*d,axis=1)
def glb(arq,sup,ossos):
    """sup: [(nome,v,f,n,cor(rgba),juntas,pesos)]; ossos: [(nome,pai,pos)]. A posição de repouso vai em UV/UV2 para a textura de escamas."""
    B=bytearray(); bv=[]; ac=[]
    def poe(a,tipo,ct,alvo=None,mm=False):
        while len(B)%4: B.append(0)
        o=len(B); B.extend(a.tobytes()); d=dict(buffer=0,byteOffset=o,byteLength=a.nbytes)
        if alvo: d['target']=alvo
        bv.append(d); x=dict(bufferView=len(bv)-1,componentType=ct,count=len(a) if tipo!='SCALAR' else a.size,type=tipo)
        if mm: x['min']=a.min(0).tolist(); x['max']=a.max(0).tolist()
        ac.append(x); return len(ac)-1
    prim=[];mats=[]
    for nome,v,f,n,c,j,w in sup:
        n=n/np.linalg.norm(n,axis=1,keepdims=True); at=dict(POSITION=poe(v.astype('<f4'),'VEC3',5126,34962,True),NORMAL=poe(n.astype('<f4'),'VEC3',5126,34962),
          TEXCOORD_0=poe(v[:,:2].astype('<f4').copy(),'VEC2',5126,34962),TEXCOORD_1=poe(np.stack([v[:,2],c[:,3]],1).astype('<f4'),'VEC2',5126,34962),
          COLOR_0=poe(np.concatenate([np.clip(c[:,:3],0,1),np.ones((len(c),1))],1).astype('<f4'),'VEC4',5126,34962),JOINTS_0=poe(j.astype('<u2'),'VEC4',5123,34962),WEIGHTS_0=poe(w.astype('<f4'),'VEC4',5126,34962))
        prim.append(dict(attributes=at,indices=poe(f.astype('<u4').ravel(),'SCALAR',5125,34963),material=len(mats))); mats.append(dict(name=nome))
    ib=np.tile(np.eye(4,dtype='<f4'),(len(ossos),1,1))
    for i,(_,_,p) in enumerate(ossos): ib[i,3,:3]=-np.array(p)
    nos=[]
    for i,(nome,pai,p) in enumerate(ossos):
        q=np.array(p,float)-(np.array(ossos[pai][2],float) if pai>=0 else 0); d=dict(name=nome,translation=q.tolist()); ch=[k for k,o in enumerate(ossos) if o[1]==i]
        if ch: d['children']=ch
        nos.append(d)
    nos.append(dict(name='Malha',mesh=0,skin=0)); r=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0,len(ossos)])],nodes=nos,meshes=[dict(name='Malha',primitives=prim)],materials=mats,
      skins=[dict(joints=list(range(len(ossos))),inverseBindMatrices=poe(ib.reshape(-1,16),'MAT4',5126))],accessors=ac,bufferViews=bv); 
    while len(B)%4: B.append(0)
    r['buffers']=[dict(byteLength=len(B))]; J=json.dumps(r).encode(); J+=b' '*(-len(J)%4)
    open(arq,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(B))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(B),0x004E4942)+bytes(B))
def pesos(v,segs,n,p=7,eps=.12):
    W=np.zeros((len(v),n),np.float32)
    for b,a,c,r in segs: W[:,b]=np.maximum(W[:,b],1/(np.maximum(segd(v,a,c)-r,0)+eps)**p)
    N=W.shape[1]; W=np.pad(W,((0,0),(0,max(0,4-N))))
    o=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,o,1); o=np.where(o<N,o,0); return o,w/w.sum(1,keepdims=True)
