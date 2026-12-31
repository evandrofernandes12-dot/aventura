import sys,re; sys.path.insert(0,'trabalho/esculpe')
from lib import *
import fast_simplification as fs
from scipy.spatial import cKDTree
S='../assets/feras/'
def espelha(P): P=P.copy(); P[...,0]=np.abs(P[...,0]); return P
def enxuga(v,f,n,ao,alvo):
    if len(f)<=alvo: return v,f,n,ao
    a,b=fs.simplify(v.astype(np.float32),f.astype(np.int32),1-alvo/len(f)); i=cKDTree(v).query(a)[1]; return a,b,n[i],ao[i]
def torus(P,c,ax,R,r,achata=1.):
    q=P-V(*c); h=q@ax; p=np.sqrt(np.maximum((q*q).sum(-1)-h*h,0)); return np.sqrt((p-R)**2+(h*achata)**2)-r
def unit(*a): a=V(*a); return a/np.linalg.norm(a)
def caixa(P,c,r,k=.02,B=None):
    q=P-V(*c); q=q@B.T if B is not None else q; q=np.abs(q)-V(*r)+k; return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-k
def mist(a,b,k): k=np.clip(k,0,1)[:,None]; return a*(1-k)+np.array(b)*k
class Bicho:
    def __init__(s,ossos,segs): s.O=ossos; s.nome=[o[0] for o in ossos]; s.S=[(s.nome.index(b),a,c,r) for b,a,c,r in segs]; s.p={}
    def poe(s,mat,v,f,n,c,osso=None,jw=None):
        if c.shape[1]==3: c=np.concatenate([c,np.ones((len(c),1))],1)
        if jw is not None: j,w=jw(v)
        elif osso is None: j,w=pesos(v,s.S,len(s.O))
        else: j=np.zeros((len(v),4),int); j[:,0]=s.nome.index(osso); w=np.zeros((len(v),4)); w[:,0]=1
        s.p.setdefault(mat,[]).append((v,f,n,c,j,w))
    def esculpe(s,mat,sdf,lo,hi,h,tri,cor,osso=None,jw=None):
        v,f,n,ao=enxuga(*malha(sdf,lo,hi,h),tri); c=cor(v,n,ao); c=np.concatenate([c,ao[:,None]],1); s.poe(mat,v,f,n,c,osso,jw)
    def garra(s,osso,a,b,r,curva=(0,0,0),cor=(.12,.1,.09),raiz=(.2,.17,.14),lados=6,mat='dente'): v,f,n,c=dente(a,b,r,curva,lados,cor,raiz); s.poe(mat,v,f,n,c,osso)
    def olho(s,osso,c,r,lado=(-1,1)):
        g=np.linspace(-1,1,16 if r>.05 else 9); vv,ff,_,_=measure.marching_cubes(np.sqrt(sum(a*a for a in np.meshgrid(g,g,g,indexing='ij'))),.8); vv=(vv/((len(g)-1)/2)-1)/.8
        for k in lado:
            v=(vv*r+V(*c)*V(k,1,1)).astype(np.float32); f=ff
            if (np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])*vv[f[:,0]]).sum()<0: f=f[:,::-1]
            s.poe('olho',v,f,vv.astype(np.float32),np.ones((len(v),4)),osso)
    def gema(s,osso,c,ax,r,h1,h2,lad=6,giro=.3,mat='cristal'):
        c=V(*c); ax=unit(*ax); x=np.cross(ax,V(.2,1,.13)); x/=np.linalg.norm(x); y=np.cross(ax,x); an=np.arange(lad)*2*np.pi/lad+giro; rr=r*(1+.16*np.sin(an*2.3+giro))
        a=[c+ax*h1*.5+(x*np.cos(t)+y*np.sin(t))*q*.85 for t,q in zip(an,rr)]; b=[c-ax*h2*.3+(x*np.cos(t)+y*np.sin(t))*q for t,q in zip(an,rr)]; T=c+ax*h1+x*r*.15; U=c-ax*h2; vs=[]
        for i in range(lad): k=(i+1)%lad; vs+=[[T,a[i],a[k]],[a[i],b[i],a[k]],[a[k],b[i],b[k]],[U,b[k],b[i]]]
        vs=np.array(vs); no=np.cross(vs[:,1]-vs[:,0],vs[:,2]-vs[:,0]); no/=np.linalg.norm(no,axis=1,keepdims=True); q=((vs.mean(1)-c)*no).sum(1)<0; vs[q]=vs[q][:,::-1]; no[q]*=-1; v=vs.reshape(-1,3).astype(np.float32)
        s.poe(mat,v,np.arange(len(v)).reshape(-1,3),np.repeat(no,3,0).astype(np.float32),np.ones((len(v),4)),osso)
    def fita(s,osso,pts,larg,lado,cor,rasga=0.,seed=0):
        # tira de pano solta, com as duas faces
        P=np.array(pts,float); t=np.linspace(0,1,14); i=np.linspace(0,1,len(P)); C=np.stack([np.interp(t,i,P[:,k]) for k in range(3)],1); lado=unit(*lado); r=np.random.default_rng(seed); L=larg*(1-rasga*t**2*r.uniform(.5,1,len(t)))
        A=C-lado*L[:,None]/2; D=C+lado*L[:,None]/2; T=np.gradient(C,axis=0); N=np.cross(T,lado); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9; K=len(t); f=[]
        for k in range(K-1): f+=[[k,k+K,k+1],[k+1,k+K,k+K+1]]
        v=np.concatenate([A,D]); n=np.concatenate([N,N]); f=np.array(f); g=np.cross(v[f[0][1]]-v[f[0][0]],v[f[0][2]]-v[f[0][0]])
        if g@N[0]<0: f=f[:,::-1]
        v2=np.concatenate([v+n*.003,v-n*.003]).astype(np.float32); n2=np.concatenate([n,-n]).astype(np.float32); f2=np.concatenate([f,f[:,::-1]+len(v)]); c=np.tile(np.array(cor),(len(v2),1))*(1-.55*np.tile(np.concatenate([t,t]),2))[:,None]
        s.poe('pele',v2,f2,n2,c,osso)
    def grava(s,arq):
        sup=[]
        for m in ('pele','dente','olho','ferro','cristal','gelo'):
            if m not in s.p: continue
            o=0;F=[]
            for x in s.p[m]: F.append(x[1]+o); o+=len(x[0])
            sup.append((m,*[np.concatenate([x[0] for x in s.p[m]])],np.concatenate(F),*[np.concatenate([x[i] for x in s.p[m]]) for i in (2,3,4,5)]))
        glb(S+arq,sup,s.O); print(arq,{x[0]:len(x[2]) for x in sup})
def ferro_cor(rust=.75):
    def c(v,n,ao):
        m=fb(v*9)[:,None]; f=np.clip((fb(v*5+3)[:,None]-.45)*5,0,1)*rust; return ((np.array([.105,.1,.1])*(.6+.8*m))*(1-f)+np.array([.16,.062,.026])*(.6+.8*m)*f)*(.25+.75*ao[:,None])
    return c

def acha(sdf,y,z,x0=0.,x1=1.5):
    # onde a pele termina de lado nessa altura
    X=np.linspace(x0,x1,400); d=sdf(np.stack([X,np.full(400,y),np.full(400,z)],1).astype(np.float32)); i=np.where(d<0)[0]; return X[i[-1]] if len(i) else x0
