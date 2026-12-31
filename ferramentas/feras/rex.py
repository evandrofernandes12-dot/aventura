import sys; sys.path.insert(0,'trabalho/esculpe')
from lib import *
H=float(sys.argv[1]) if len(sys.argv)>1 else .045
CORTE=[((.34,4.62,-3.3),(.45,4.2,-2.35)),((.3,4.7,-3.2),(.44,4.32,-2.3)),((.7,3.3,-1.2),(.8,2.5,-.35)),((.7,3.45,-1.0),(.8,2.7,-.15)),((.72,3.55,-.75),(.8,2.9,.0))]
def corpo(P):
    P=P.copy(); P[...,0]=np.abs(P[...,0]); x,y,z=P[...,0],P[...,1],P[...,2]
    d=elip(P,(0,3.05,.35),(.68,.86,1.05)); d=une(d,elip(P,(0,2.86,-.7),(.74,.98,1.15)),.35); d=une(d,elip(P,(0,3.15,-1.35),(.56,.78,.62)),.3)
    for a,b,ra,rb in [((0,3.3,-1.35),(0,3.95,-1.72),.6,.47),((0,3.95,-1.72),(0,4.42,-2.05),.47,.42),((0,3.0,.9),(0,2.98,2.4),.66,.42),((0,2.98,2.4),(0,3.05,4.0),.42,.21),((0,3.05,4.0),(0,3.2,6.0),.21,.035)]: d=une(d,cone(P,a,b,ra,rb),.25)
    d=une(d,cone(P,(.2,3.5,.9),(.12,3.2,2.6),.3,.12),.2) # músculo da cauda
    # perna
    p=elip(P,(.66,2.52,.22),(.36,.86,.68)); p=une(p,cone(P,(.74,2.1,.0),(.82,1.62,-.22),.4,.3),.2)
    p=une(p,cone(P,(.82,1.62,-.22),(.86,.95,.48),.27,.14),.12); p=une(p,elip(P,(.84,1.42,.08),(.21,.42,.27)),.12)
    p=une(p,cone(P,(.86,.95,.48),(.88,.3,.14),.15,.15),.1); p=une(p,cone(P,(.86,1.02,.5),(.86,.9,.52),.13,.1),.06)
    for dx,l in ((-.3,.72),(0,.9),(.3,.72)):
        a=(.88+dx*.25,.2,.0); m=(.88+dx*.75,.2,-.42*l); b=(.88+dx*1.15,.12,-.98*l); p=une(p,cone(P,a,m,.16,.14),.07); p=une(p,cone(P,m,b,.14,.1),.05); p=une(p,elip(P,b,(.12,.1,.16)),.03)
    p=une(p,cone(P,(.8,.3,.25),(.7,.12,.5),.09,.06),.05)
    d=une(d,p,.16)
    b=cone(P,(.5,2.72,-1.45),(.68,2.36,-1.55),.18,.12); b=une(b,cone(P,(.68,2.36,-1.55),(.6,2.2,-1.92),.11,.07),.05)
    for q in (-.05,.06): b=une(b,cone(P,(.6,2.2,-1.92),(.6+q,2.06,-2.08),.05,.035),.03)
    d=une(d,b,.1)
    # crânio
    c=cone(P,(0,4.5,-2.12),(0,4.52,-2.75),.44,.34); c=une(c,cone(P,(0,4.48,-2.75),(0,4.36,-3.62),.31,.23),.16)
    c=une(c,elip(P,(.27,4.36,-2.28),(.23,.4,.42)),.12); c=une(c,cone(P,(.15,4.3,-2.7),(.12,4.24,-3.62),.21,.15),.1)
    c=une(c,cone(P,(.31,4.83,-2.3),(.27,4.76,-2.85),.1,.075),.05); c=une(c,cone(P,(.28,4.9,-2.5),(.29,5.02,-2.55),.075,.02),.05); c=une(c,cone(P,(.1,4.78,-2.9),(.05,4.62,-3.6),.06,.05),.06)
    for zz,r in ((-3.1,.05),(-3.3,.055),(-3.48,.05)): c=une(c,elip(P,(.03,4.7-.3*(-zz-3.0),zz),(.05,r,.06)),.03)
    c=tira(c,elip(P,(.36,4.5,-3.08),(.1,.13,.2)),.07); c=tira(c,elip(P,(.425,4.66,-2.6),(.1,.09,.125)),.04); c=tira(c,elip(P,(.17,4.47,-3.72),(.05,.045,.07)),.03)
    corte=(y-(4.11+.05*np.sin((z+2.2)*3.6)))*1.0 # céu da boca
    boca=np.maximum(corte,z+2.2); c=tira(c,np.maximum(boca,-(z+4.2)),.04)
    d=une(d,c,.14)
    # boca oca por dentro
    d=tira(d,elip(P,(0,4.1,-2.95),(.2,.14,.8)),.05)
    # placas nas costas
    for zz in np.arange(-1.9,4.6,.24):
        yy=np.interp(zz,[-1.9,-1.3,-.6,.4,1.2,2.4,4.6],[4.42,3.94,3.84,3.88,3.55,3.38,3.18]); s=np.interp(zz,[-1.9,-.6,1,4.6],[.09,.16,.13,.05])
        d=une(d,cone(P,(0,yy-.05,zz),(0,yy+s*1.5,zz+s*.9),s*.8,s*.12),.05)
        d=une(d,cone(P,(.2,yy-.12,zz+.12),(.23,yy+s*.6-.08,zz+.12+s*.5),s*.5,s*.1),.04)
    # dobras e pele irregular
    dob=np.sin((z*1.0+y*.9)*19+fb(P*3)*5)*np.exp(-((y-3.75)**2+(z+1.6)**2)*3)*.018+np.sin((y+z*.35)*24+fb(P*4)*4)*np.exp(-((y-3.0)**2*1.6+(z-.75)**2*5+(x-.62)**2*4))*.014
    d=d+dob+(fb(P*4.2)-.5)*.045+(fb(P*11)-.5)*.018*np.where(y>.4,1,.4)
    for a,b in CORTE: # cicatrizes fundas
        e=cone(P,a,b,.012,.03); d=une(d+.02*np.exp(-(e/.035)**2)*1.4,d+1,.001)
    return d
def queixo(P):
    P=P.copy(); P[...,0]=np.abs(P[...,0]); x,y,z=P[...,0],P[...,1],P[...,2]
    d=cone(P,(.27,4.12,-2.12),(.24,3.98,-2.75),.17,.17); d=une(d,cone(P,(.24,3.98,-2.75),(.1,3.95,-3.5),.17,.13),.1); d=une(d,cone(P,(0,3.93,-2.3),(0,3.92,-3.3),.2,.12),.12)
    d=tira(d,np.maximum(-(y-(4.05+.03*np.sin((z+2.2)*3.6))),z+2.3)*1.0,.03); d=tira(d,elip(P,(0,4.1,-2.85),(.15,.13,.62)),.04)
    return d+(fb(P*5)-.5)*.035+(fb(P*12)-.5)*.015
OS=[('corpo',-1,(0,2.8,0)),('cab',0,(0,4.35,-1.95)),('boca',1,(0,4.11,-2.05)),('rabo0',0,(0,2.95,1.3)),('rabo1',3,(0,2.93,2.45)),('rabo2',4,(0,2.91,3.6)),('perna_e',0,(-.78,2.7,.3)),('perna_d',0,(.78,2.7,.3)),('braco_e',0,(-.62,2.6,-1.45)),('braco_d',0,(.62,2.6,-1.45))]
SEG=[(0,(0,3,.8),(0,3,-1.3),.65),(0,(0,3.2,-1.3),(0,3.7,-1.6),.45),(1,(0,4.35,-2.0),(0,4.45,-3.7),.4),(3,(0,2.95,1.5),(0,2.95,2.3),.5),(4,(0,2.95,2.6),(0,3,3.5),.35),(5,(0,3,3.8),(0,3.2,6),.15)]
for s,i,j in ((-1,6,8),(1,7,9)): SEG+=[(i,(s*.8,2.2,.1),(s*.84,1.6,-.2),.42),(i,(s*.84,1.6,-.2),(s*.86,.95,.5),.2),(i,(s*.86,.95,.5),(s*.88,.1,-.9),.2),(j,(s*.6,2.5,-1.5),(s*.68,2.36,-1.55),.1),(j,(s*.68,2.36,-1.55),(s*.6,2.0,-2.1),.1)]
def pinta(v,n,ao,queixo=False):
    q=v.copy(); q[:,0]=abs(q[:,0]); m=fb(v*1.3); lis=np.clip(np.sin(v[:,2]*4.2+fb(v*1.7)*5+v[:,1]*.8)*2.2-.6,0,1)
    cima=np.array([.105,.1,.085]); meio=np.array([.20,.165,.125]); bar=np.array([.36,.30,.235]); k=np.clip(n[:,1]*.55+.5+(m-.5)*.7,0,1)[:,None]
    c=bar*(1-np.clip(k*2,0,1))+meio*np.clip(k*2,0,1); c=c*(1-np.clip(k*2-1,0,1))+cima*np.clip(k*2-1,0,1); c=c*(1-.55*(lis*np.clip(k[:,0]*1.6,0,1))[:,None])
    ver=np.clip((fb(v*2.3+7)-.52)*4,0,1)[:,None]*.35; c=c*(1-ver)+np.array([.24,.10,.075])*ver # sangue antigo na pele: tom avermelhado
    for a,b in CORTE:
        e=np.exp(-(segd(q,a,b)/.045)**2)[:,None]; c=c*(1-e)+np.array([.42,.24,.21])*e
    dentro=((q[:,1]<4.2)&(q[:,2]<-2.25)&(n[:,1]<-.35)&(q[:,1]>4.0)&(q[:,0]<.3)) if not queixo else ((q[:,2]<-2.25)&(n[:,1]>.35)&(q[:,0]<.24))
    c[dentro]=np.array([.20,.045,.05]); lab=np.zeros(len(v)); return np.concatenate([c,ao[:,None]],1)
S='../assets/feras/'
v,f,n,ao=malha(corpo,(-1.5,-.05,-4.1),(1.5,5.3,6.15),H); print('corpo',len(v),len(f)); j,w=pesos(v,SEG,len(OS)); sup=[('pele',v,f,n,pinta(v,n,ao),j,w)]
v,f,n,ao=malha(queixo,(-.6,3.6,-3.8),(.6,4.4,-1.85),H*.75); print('queixo',len(v)); j=np.zeros((len(v),4),int); j[:,0]=2; j[:,1]=1; w=np.zeros((len(v),4)); k=np.clip((v[:,2]+2.15)/.3,0,1)*.5; w[:,0]=1-k; w[:,1]=k
A=sup[0]; c=pinta(v,n,ao,True); sup[0]=('pele',np.concatenate([A[1],v]),np.concatenate([A[2],f+len(A[1])]),np.concatenate([A[3],n]),np.concatenate([A[4],c]),np.concatenate([A[5],j]),np.concatenate([A[6],w]))
r=np.random.default_rng(4); D=[]
def linha(z,cima): return np.interp(z,[-3.75,-3.6,-3.3,-2.9,-2.4],[.05,.17,.235,.265,.31] if cima else [.04,.13,.18,.22,.26])
for s in (-1,1):
    for i,z in enumerate(np.linspace(-3.66,-2.42,13)):
        l=[.13,.17,.24,.30,.27,.33,.24,.29,.2,.22,.15,.13,.09][i]*r.uniform(.85,1.1); x=s*linha(z,True); y=4.15+.05*np.sin((z+2.2)*3.6)
        D.append((1,dente((x,y+.03,z),(x+s*.02,y-l,z-.01),.043,(0,0,.05))))
    for i,z in enumerate(np.linspace(-3.5,-2.5,11)):
        l=[.13,.18,.22,.2,.24,.19,.2,.15,.14,.1,.08][i]*r.uniform(.85,1.1); x=s*linha(z,False); D.append((2,dente((x,4.0,z),(x+s*.03,4.02+l,z),.037,(0,0,.05))))
    for dx,l in ((-.3,.72),(0,.9),(.3,.72)): D.append((7 if s>0 else 6,dente((s*(.88+dx*1.2),.15,-.98*l-.06),(s*(.88+dx*1.3),.02,-.98*l-.38),.085,(0,-.02,0),cor=(.12,.1,.09),raiz=(.2,.17,.14))))
    for q in (-.05,.06): D.append((9 if s>0 else 8,dente((s*(.6+q),2.08,-2.07),(s*(.6+q),1.9,-2.12),.035,(0,0,.05),cor=(.12,.1,.09))))
V_=[];F_=[];N_=[];C_=[];J_=[];o=0
for b,(v,f,n,c) in D: V_.append(v);F_.append(f+o);N_.append(n);C_.append(np.concatenate([c,np.ones((len(c),1))],1)); jj=np.zeros((len(v),4),int); jj[:,0]=b; J_.append(jj); o+=len(v)
J_=np.concatenate(J_); w=np.zeros((len(J_),4)); w[:,0]=1; sup.append(('dente',np.concatenate(V_),np.concatenate(F_),np.concatenate(N_),np.concatenate(C_),J_,w))
# olhos: globo + pálpebras esculpidas em alta definição
g=np.linspace(-1,1,26); from skimage import measure as _m
vv,ff,_,_=_m.marching_cubes(np.sqrt(sum(a*a for a in np.meshgrid(g,g,g,indexing='ij'))),.8); vv=(vv/12.5-1)/.8
C=V(.335,4.665,-2.6); E1=V(1,.06,-.22); E1/=np.linalg.norm(E1); E2=np.cross(V(0,1,0),E1); E2/=np.linalg.norm(E2); E3=np.cross(E1,E2)
def palpebra(P):
    q=P-C; w,u,v=q@E1,q@E2,q@E3; r=np.linalg.norm(q,axis=-1)
    rug=.006*np.sin(np.sqrt(u*u*.6+v*v*1.6)*165)*np.clip((r-.1)/.03,0,1)
    d=elip(P,C-E1*.02,(.15,.15,.185))+rug
    d=une(d,cone(P,C+E1*.055+E3*.105+E2*-.15,C+E1*.075+E3*.082+E2*.13,.05,.036),.05) # sobrancelha pesada
    d=une(d,cone(P,C+E1*.05-E3*.095+E2*-.11,C+E1*.055-E3*.085+E2*.1,.03,.026),.04)
    fenda=np.maximum(np.abs(v+.006+.12*u*u/.1)-(.062-3.6*u*u),-w) # abertura em amêndoa
    d=tira(d,fenda,.014); d=np.maximum(d,-(r-.112)); return d+(fb(P*26)-.5)*.007
v,f,n,ao=malha(palpebra,C-.27,C+.27,.0095); v2=v*V(-1,1,1); n2=n*V(-1,1,1); f2=f[:,::-1]
v,f,n,ao=np.concatenate([v,v2]),np.concatenate([f,f2+len(v)]),np.concatenate([n,n2]),np.concatenate([ao,ao]); print('palpebras',len(v)//2)
c=pinta(v,n,ao); q=v*V(np.sign(v[0,0]),1,1); r=np.linalg.norm(np.abs(v)*V(1,1,1)-C*V(1,1,1),axis=1)[:,None]; k=np.clip((.15-r)/.05,0,1); c[:,:3]=c[:,:3]*(1-.72*k)
A=sup[0]; j=np.zeros((len(v),4),int); j[:,0]=1; w=np.zeros((len(v),4)); w[:,0]=1
sup[0]=('pele',*[np.concatenate(z) for z in ((A[1],v),(A[2],f+len(A[1])),(A[3],n),(A[4],c),(A[5],j),(A[6],w))])
V_=[];N_=[];F_=[]
for k,s in enumerate((-1,1)): V_.append(vv*.108+C*V(s,1,1)); N_.append(vv); F_.append(ff+k*len(vv))
v=np.concatenate(V_).astype(np.float32); n=np.concatenate(N_).astype(np.float32); f=np.concatenate(F_)
if (np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])*n[f[:,0]]).sum()<0: f=f[:,::-1]
c=np.ones((len(v),4)); jj=np.zeros((len(v),4),int); jj[:,0]=1; w=np.zeros((len(v),4)); w[:,0]=1; sup.append(('olho',v,f,n,c,jj,w))
# coleira da Rainha: aro de ferro forjado que acompanha o pescoço, correntes e o cristal do feitiço
O=V(0,3.9,-1.7); Y=V(0,.83,-.56); Y/=np.linalg.norm(Y); X=V(1,0,0); Z=np.cross(X,Y); Bz=np.stack([X,Y,Z])
AN=np.linspace(-np.pi,np.pi,73); RR=[]
for a in AN:
    t=np.linspace(.2,1.1,240); RR.append(max(t[np.argmax(corpo(O+np.outer(t,X*np.cos(a)+Z*np.sin(a))+Y*h)>0)] for h in (-.09,0,.09)))
RR=np.array(RR); RR=np.convolve(np.concatenate([RR[-5:-1],RR,RR[1:5]]),np.ones(9)/9,'valid')
def torus(P,c,ax,R,r,est=0,lon=None):
    q=P-V(*c); h=q@ax; 
    if lon is not None: l=q@lon; q=q-np.clip(l,-est,est)[...,None]*lon
    h=q@ax; p=np.sqrt(np.maximum((q*q).sum(-1)-h*h,0)); return np.sqrt((p-R)**2+h*h)-r
def ferro(L): # L em coordenadas da coleira
    x,y,z=L[...,0],L[...,1],L[...,2]; a=np.arctan2(z,x); ro=np.sqrt(x*x+z*z)-np.interp(a,AN,RR)
    def cx(r0,r1,h,k): q=np.stack([np.abs(ro-(r0+r1)/2)-(r1-r0)/2+k,np.abs(y)-h+k],-1); return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-k
    d=cx(-.05,.05,.1,.015); s=(a/(2*np.pi)*8+.5)%1-.5; m=np.abs(s)*2*np.pi/8*.6 # 8 placas
    d=np.maximum(d,-(.012-m)*1.0) if False else d
    pl=np.maximum(cx(-.02,.085,.085,.02),(m-.19)); d=une(d,pl,.012)
    sulco=np.maximum(np.abs(np.abs(y)-.05)-.006,m-.15); d=np.maximum(d,-np.maximum(sulco,-(ro-.074)))
    gl=np.maximum(np.abs(np.sin(a*62)*.5+np.sin(a*23+2)*.5)*.03-.006,np.maximum(np.abs(y)-.034,m-.15)); d=np.maximum(d,-np.maximum(gl,-(ro-.076))) # gravação
    for sy in (-1,1):
        rb=np.interp(a,AN,RR)+.085; q=np.sqrt(((np.abs(m)-.165)*1)**2+(y-sy*.055)**2+(ro-.083)**2)-.02; d=np.minimum(d,q)
    return d+(fb(L*17)-.5)*.014
hi=np.array([RR.max()+.16,.14,RR.max()+.16]); v,f,n,ao=malha(ferro,-hi,hi,.0145); v=v@Bz+O; n=n@Bz; print('aro',len(v))
PV=[[v,f,n,ao]]
frente=-Z if Z[2]>0 else Z; af=np.arctan2(frente@Z,0.); Rf=np.interp(af,AN,RR); topo=O+frente*(Rf+.1)-Y*.08
for i in range(8): # espinhos curvos
    a=(i+.0)*np.pi/4; d=X*np.cos(a)+Z*np.sin(a)
    if d@frente>.9: continue
    p=O+d*(np.interp((a+np.pi)%(2*np.pi)-np.pi,AN,RR)+.06); vv_,ff_,nn_,cc_=dente(p,p+d*.3+Y*.05,.055,Y*.1,9,cor=(.3,.29,.28),raiz=(.1,.09,.085)); PV.append([vv_,ff_,nn_,np.ones(len(vv_))])
baixo=V(0,-1,0); peito=lambda y: None
def pele_z(y):
    t=np.linspace(-3.4,-1.2,500); d=corpo(np.stack([np.zeros(500),np.full(500,y),t],1).astype(np.float32)); return t[np.argmax(d<0)]
cy=topo[1]-.34; cz=pele_z(cy)-.1; CR=V(0,cy,cz); print('cristal em',CR,'topo',topo)
def pend(P):
    d=np.full(P.shape[:-1],9.,np.float32); 
    q=P-CR; t=(topo[2]-CR[2])/(topo[1]-CR[1]); up=V(0,1,t); up/=np.linalg.norm(up); fr=V(0,-up[2],up[1]); fr=fr if fr[2]<0 else -fr
    for k in range(3): # elos
        c=topo+(CR+up*.2-topo)*(k+.3)/2.6; d=np.minimum(d,torus(P,c,V(1,0,0) if k%2 else fr,.03,.014,.02,up))
    u,h,w=q[...,0],q@up,q@fr
    d=np.minimum(d,une(torus(P,CR,fr,.155,.026),torus(P,CR+fr*.02,fr,.118,.013),.01)) # aro do relógio quebrado
    a=np.arctan2(h,u); r=np.sqrt(u*u+h*h); m=np.abs((a/(2*np.pi)*12+.5)%1-.5); d=np.minimum(d,np.maximum(np.maximum(m*.52*r-.009,np.abs(r-.137)-.022),np.abs(w-.012)-.026)) # doze marcas
    d=np.minimum(d,np.maximum(np.maximum(r-.13,np.abs(w+.03)-.014),-(r-.05)))
    for i in range(5): # garras que seguram o cristal
        b=i*2*np.pi/5+.3; e=X*np.cos(b)+up*np.sin(b); d=une(d,cone(P,CR+e*.13,CR+e*.1+fr*.075,.017,.013),.012); d=une(d,cone(P,CR+e*.1+fr*.075,CR+e*.055+fr*.1,.013,.004),.008)
    for s in (-1,1): # correntes que abraçam o pescoço
        a0=CR+X*s*.15+up*.02; a1=O+(X*s*.72+frente*.7)/1.004*(Rf*.93+.09)-Y*.05
        for k in range(7):
            t_=(k+.5)/7; c=a0*(1-t_)+a1*t_+V(0,-.06*np.sin(t_*np.pi),0); zz=0
            e=(a1-a0)/np.linalg.norm(a1-a0); o=np.cross(e,fr); o/=np.linalg.norm(o); d=np.minimum(d,torus(P,c,o if k%2 else np.cross(o,e),.026,.0115,.02,e))
    return d+(fb(P*24)-.5)*.007
v,f,n,ao=malha(pend,CR-V(.62,.22,.14),CR+V(.62,.62,.5),.0085); print('pingente',len(v)); PV.append([v,f,n,ao])
import fast_simplification as fs
def enxuga(v,f,n,ao,alvo):
    if len(f)<=alvo: return v,f,n,ao
    from scipy.spatial import cKDTree
    a,b=fs.simplify(v.astype(np.float32),f.astype(np.int32),1-alvo/len(f)); i=cKDTree(v).query(a)[1]; return a,b,n[i],ao[i]
PV=[enxuga(*p,14000) if len(p[1])>14000 else p for p in PV]
v=np.concatenate([p[0] for p in PV]); n=np.concatenate([p[2] for p in PV]); ao=np.concatenate([p[3] for p in PV]); o=0; F_=[]
for p in PV: F_.append(p[1]+o); o+=len(p[0])
f=np.concatenate(F_); m=fb(v*9)[:,None]; fer=np.clip((fb(v*5+3)[:,None]-.45)*5,0,1)*.75
c=(np.array([.105,.1,.1])*(.6+.8*m))*(1-fer)+np.array([.16,.062,.026])*(.6+.8*m)*fer; c=c*(.25+.75*ao[:,None]); c=np.concatenate([c,ao[:,None]],1)
jj,ww=pesos(np.stack([O+frente*Rf,O-frente*Rf,O+X*.5,CR]),SEG,len(OS)); W=np.zeros(len(OS)); [np.add.at(W,jj[i],ww[i]) for i in range(4)]; b=np.argsort(-W)[:4]; wb=W[b]/W[b].sum(); print('ossos da coleira',b,wb)
J=np.tile(b,(len(v),1)); W=np.tile(wb,(len(v),1)); sup.append(('ferro',v,f,n,c,J,W))
# cristal lapidado: pontas irregulares, faces planas
def gema(c,ax,r,h1,h2,lad,giro):
    ax=ax/np.linalg.norm(ax); x=np.cross(ax,V(.2,1,.1)); x/=np.linalg.norm(x); y=np.cross(ax,x); an=np.arange(lad)*2*np.pi/lad+giro; rr=r*(1+.14*np.sin(an*2.3+giro)); a=[c+ax*h1*.45+(x*np.cos(t)+y*np.sin(t))*q for t,q in zip(an,rr)]; b=[c-ax*h2*.3+(x*np.cos(t)+y*np.sin(t))*q*.92 for t,q in zip(an,rr)]; T=c+ax*h1+x*r*.15; U=c-ax*h2; vs=[];
    for i in range(lad): k=(i+1)%lad; vs+=[[T,a[i],a[k]],[a[i],b[i],a[k]],[a[k],b[i],b[k]],[U,b[k],b[i]]]
    vs=np.array(vs); no=np.cross(vs[:,1]-vs[:,0],vs[:,2]-vs[:,0]); no/=np.linalg.norm(no,axis=1,keepdims=True); s=((vs.mean(1)-c)*no).sum(1)<0; vs[s]=vs[s][:,::-1]; no[s]*=-1; return vs.reshape(-1,3),np.repeat(no,3,0)
t=(topo[2]-CR[2])/(topo[1]-CR[1]); up=V(0,1,t); up/=np.linalg.norm(up); fr=V(0,-up[2],up[1]); fr=fr if fr[2]<0 else -fr
G=[gema(CR+fr*.045,up*1.+X*.12+fr*.1,.062,.135,.12,7,.3),gema(CR+fr*.04-X*.05-up*.02,up*.8-X*.75+fr*.25,.032,.085,.05,6,1.),gema(CR+fr*.04+X*.05-up*.03,up*.5+X*.9+fr*.3,.03,.075,.05,6,2.)]
v=np.concatenate([g[0] for g in G]).astype(np.float32); n=np.concatenate([g[1] for g in G]).astype(np.float32); f=np.arange(len(v)).reshape(-1,3); c=np.ones((len(v),4)); sup.append(('cristal',v,f,n,c,np.tile(b,(len(v),1)),np.tile(wb,(len(v),1))))
glb(S+'rex.glb',sup,OS)
