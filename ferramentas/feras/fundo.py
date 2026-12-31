"""Cenário do fundo do mar: corais, chaminé de bolhas, navio naufragado, coluna, estátua e ossada. Tudo parado, sem ossos."""
from oficina import *
import json,struct
R=np.random.default_rng(11)
def grava(arq,pecas):
    v=np.concatenate([p[0] for p in pecas]).astype('<f4'); n=np.concatenate([p[2] for p in pecas]).astype('<f4'); c=np.concatenate([p[3] for p in pecas]); o=0; F=[]
    for p in pecas: F.append(p[1]+o); o+=len(p[0])
    f=np.concatenate(F).astype('<u4').ravel(); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9; c=np.concatenate([np.clip(c,0,1),np.ones((len(c),1))],1).astype('<f4')
    B=b''; bv=[]; ac=[]
    for a,t,ct,al in ((v,'VEC3',5126,34962),(n,'VEC3',5126,34962),(c,'VEC4',5126,34962),(f,'SCALAR',5125,34963)):
        bv.append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes,target=al)); x=dict(bufferView=len(bv)-1,componentType=ct,count=len(a),type=t)
        if len(ac)==0: x['min']=a.min(0).tolist(); x['max']=a.max(0).tolist()
        ac.append(x); B+=a.tobytes()
    J=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(name='Malha',mesh=0)],meshes=[dict(name='Malha',primitives=[dict(attributes=dict(POSITION=0,NORMAL=1,COLOR_0=2),indices=3,material=0)])],materials=[dict(name='pele')],accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(B))])).encode(); J+=b' '*(-len(J)%4)
    open(S+arq,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(B))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(B),0x004E4942)+B); print(arq,len(f)//3)
def sdf(fn,lo,hi,h,tri,cor):
    v,f,n,ao=enxuga(*malha(fn,lo,hi,h),tri); return v,f,n,cor(v,n,ao)*(.3+.7*ao[:,None])
def tubo(pts,rs,cor,lados=8,rug=.0):
    P=np.array(pts,float); K=len(P); T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); u=np.cross(T[0],[.13,.2,.97]); u/=np.linalg.norm(u); v=[];n=[]
    for k in range(K):
        u=u-(u@T[k])*T[k]; u/=np.linalg.norm(u); w=np.cross(T[k],u)
        for i in range(lados): a=2*np.pi*i/lados; q=u*np.cos(a)+w*np.sin(a); v.append(P[k]+q*rs[k]*(1+rug*R.uniform(-1,1))); n.append(q)
    f=[]
    for k in range(K-1):
        for i in range(lados): a,b=k*lados+i,k*lados+(i+1)%lados; f+=[[a,b,a+lados],[b,b+lados,a+lados]]
    v,n,f=np.array(v),np.array(n),np.array(f); g=np.cross(v[f[0][1]]-v[f[0][0]],v[f[0][2]]-v[f[0][0]])
    if g@n[f[0][0]]<0: f=f[:,::-1]
    m=fb(v.astype(np.float32)*1.3)[:,None]; return v,f,n,np.array(cor)*(.55+.9*m)
def tabua(c,ex,ey,ez,cor): # caixa com eixos próprios
    c,ex,ey,ez=[np.array(q,float) for q in (c,ex,ey,ez)]; v=[];n=[];f=[]
    for a,b,d in ((ex,ey,ez),(ey,ez,ex),(ez,ex,ey)):
        for s in (1,-1):
            o=len(v); q=[c+s*d+x*a+y*b for x,y in ((-1,-1),(1,-1),(1,1),(-1,1))]; v+=q; n+=[s*d]*4
            t=[[o,o+1,o+2],[o,o+2,o+3]]; g=np.cross(q[1]-q[0],q[2]-q[0]); f+=t if g@(s*d)>0 else [x[::-1] for x in t]
    return np.array(v),np.array(f),np.array(n),np.tile(np.array(cor),(24,1))
def junta(l):
    o=0;F=[]
    for p in l: F.append(p[1]+o); o+=len(p[0])
    return np.concatenate([p[0] for p in l]),np.concatenate(F),np.concatenate([p[2] for p in l]),np.concatenate([p[3] for p in l])
def coral_a():
    r=np.random.default_rng(3); G=[]
    def galho(a,d,l,ra,nv):
        b=a+d*l; G.append((a,b,ra,ra*.72))
        if nv==0: return
        for _ in range(2 if nv<3 else 3):
            e=d+r.normal(0,.55,3); e[1]=abs(e[1])+.25; e/=np.linalg.norm(e); galho(b,e,l*r.uniform(.68,.88),ra*.72,nv-1)
    for k in range(3): a=k*2.1; d=np.array([np.cos(a)*.5,1,np.sin(a)*.5]); galho(np.array([np.cos(a)*.12,-.15,np.sin(a)*.12]),d/np.linalg.norm(d),.42,.085,3)
    def fn(P):
        d=elip(P,(0,-.05,0),(.42,.2,.42))
        for a,b,ra,rb in G: d=une(d,cone(P,a,b,ra,rb),.035)
        return d+(fb(P*14)-.5)*.03
    grava('coral_a.glb',[sdf(fn,(-1.5,-.2,-1.5),(1.5,2.0,1.5),.026,5200,lambda v,n,ao:mist(np.tile([.26,.23,.2],(len(v),1)),(.62,.56,.47),np.clip(v[:,1]*.9-.2,0,1)))])
def coral_b(): # tubos e cérebro
    r=np.random.default_rng(5); T=[(r.uniform(-.55,.55),r.uniform(-.5,.5),r.uniform(.5,1.35),r.uniform(.09,.17)) for _ in range(9)]
    def fn(P):
        d=elip(P,(.62,.1,.35),(.52,.44,.5))+.03*np.sin(ruido(P*5)*26); d=np.minimum(d,elip(P,(0,-.1,0),(.95,.25,.8)))
        for x,z,h,q in T:
            t=cone(P,(x*.7,-.1,z*.7),(x*1.25,h,z*1.25),q*.8,q*1.15); t=tira(t,cone(P,(x*1.05,h*.6,z*1.05),(x*1.3,h+.25,z*1.3),q*.6,q*.95),.02); d=une(d,t,.06)
        return d+(fb(P*9)-.5)*.07
    grava('coral_b.glb',[sdf(fn,(-1.3,-.2,-1.2),(1.3,1.6,1.2),.03,4600,lambda v,n,ao:mist(np.tile([.2,.13,.11],(len(v),1)),(.42,.2,.13),np.clip(v[:,1]*.9,0,1)))])
def respiro():
    def fn(P):
        d=cone(P,(0,-.2,0),(.05,1.25,0),.75,.34); d=une(d,cone(P,(.7,-.2,.3),(.75,.55,.35),.4,.2),.15); d=une(d,cone(P,(-.55,-.2,.5),(-.6,.35,.55),.36,.17),.15)
        d=tira(d,cone(P,(.04,.7,0),(.06,1.6,0),.17,.25),.06); d=tira(d,cone(P,(.74,.3,.33),(.76,.9,.36),.09,.13),.04); return d+(fb(P*4)-.5)*.28+(fb(P*13)-.5)*.07
    grava('respiro.glb',[sdf(fn,(-1.4,-.2,-1.2),(1.5,1.6,1.3),.035,3600,lambda v,n,ao:mist(np.tile([.13,.12,.12],(len(v),1)),(.5,.4,.16),np.clip(v[:,1]*1.1-.55,0,1)*.8))])
def coluna():
    def fn(P):
        x,y,z=P[...,0],P[...,1],P[...,2]; a=np.arctan2(z,x); r=np.sqrt(x*x+z*z); d=r-(.62-.018*y)+.035*np.abs(np.sin(a*8)); d=np.maximum(d,y-5.6-.5*np.sin(a*1.0+1)-.6*fb(P*1.4)); d=np.maximum(d,-y)
        b=caixa(P,(0,.18,0),(.95,.2,.95),.05); d=np.minimum(d,b); d=np.minimum(d,torus(P,(0,.48,0),V(0,1,0),.66,.13)); return d+(fb(P*5)-.5)*.07-.14*np.clip(fb(P*2.2+3)-.66,0,1)*-3
    grava('coluna.glb',[sdf(fn,(-1.05,-.1,-1.05),(1.05,6.6,1.05),.05,5200,lambda v,n,ao:mist(np.tile([.36,.35,.32],(len(v),1)),(.12,.18,.13),np.clip((fb(v*1.5)-.4)*3+n[:,1]*.4,0,1)))])
def estatua(): # rosto de guardião meio enterrado
    def fn(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,3.0,0),(1.55,2.3,1.6)); d=une(d,elip(P,(0,1.35,-.5),(1.0,.9,1.0)),.4) # queixo
        d=une(d,cone(P,(0,3.55,-1.5),(0,2.5,-1.95),.2,.34),.18) # nariz
        d=une(d,cone(P,(0,3.75,-1.5),(1.05,3.85,-1.1),.23,.16),.14) # testa
        d=tira(d,elip(P,(.62,3.3,-1.55),(.42,.26,.4)),.1); d=une(d,elip(P,(.62,3.28,-1.2),(.3,.2,.24)),.05)
        d=une(d,elip(P,(.72,2.45,-1.2),(.4,.42,.35)),.25); d=une(d,elip(P,(0,1.95,-1.5),(.52,.13,.2)),.08); d=une(d,elip(P,(0,1.7,-1.45),(.42,.12,.2)),.07); d=tira(d,elip(P,(0,1.83,-1.68),(.5,.03,.2)),.03)
        h=elip(P,(0,3.2,.15),(1.82,2.55,1.85)); h=tira(h,caixa(P,(0,2.2,-1.6),(1.15,2.05,1.2),.3),.08); h=np.maximum(h,-(y-.6)); d=np.minimum(d,h) # elmo
        d=np.minimum(d,caixa(P,(0,5.6,.1),(.14,.75,1.7),.1)); d=np.minimum(d,caixa(P,(0,4.35,-1.72),(1.3,.13,.2),.05)); d=np.minimum(d,torus(P,(1.72,3.1,0),V(1,0,0),.42,.11))
        q=elip(P,(1.5,5.1,-1.0),(.0001,.0001,.0001)); return d+(fb(P*2.4)-.5)*.16+(fb(P*8)-.5)*.05
    v,f,n,c=sdf(fn,(-2.3,.0,-2.4),(2.3,6.6,2.3),.065,11000,lambda v,n,ao:mist(np.tile([.34,.33,.3],(len(v),1)),(.09,.16,.11),np.clip((fb(v*.9)-.38)*3+n[:,1]*.5,0,1)))
    grava('estatua.glb',[(v,f,n,c)])
def ossada(): # baleia de 17 m deitada
    l=[]; osso=(.46,.43,.35); C=[(0,1.5+.5*np.sin(k*.18),-7+k*.68) for k in range(24)]; l.append(tubo(C,[.2-.004*k for k in range(24)],osso,7,.2))
    for k,c in enumerate(C):
        l.append(tubo([np.array(c)-[0,0,.16],np.array(c),np.array(c)+[0,0,.16]],[.2,.34-.009*k,.2],osso,7,.12)); l.append(tubo([c,(c[0],c[1]+.75-.02*k,c[2]+.2)],[.09,.03],osso,5))
    for k in range(2,14):
        c=np.array(C[k]); g=1-abs(k-6)/13
        for s in (-1,1):
            if R.uniform()<.12: continue
            q=1. if R.uniform()>.2 else .6; t=np.linspace(0,q,9); l.append(tubo([c+[s*np.sin(a*2.5)*2.5*g,(1.0*np.sin(a*3.1)-3.0*a*a)*g*.9+.1,a*.5] for a in t],[.13*(1-.55*a) for a in t],osso,6,.08))
    def cr(P):
        P=espelha(P); d=elip(P,(0,1.5,-7.9),(1.15,.75,1.1)); d=une(d,cone(P,(.35,1.35,-8.6),(.1,1.0,-12.0),.4,.12),.3); d=tira(d,elip(P,(.95,1.45,-8.4),(.4,.3,.4)),.08); d=une(d,cone(P,(.95,1.0,-7.6),(.35,.35,-11.6),.18,.1),.08); return d+(fb(P*4)-.5)*.1
    l.append(sdf(cr,(-1.5,.1,-12.3),(1.5,2.5,-6.7),.06,3500,lambda v,n,ao:np.tile(osso,(len(v),1)))); grava('ossada.glb',l)
def navio(): # casco de madeira partido, tombado; proa em -Z
    l=[]; L=12.; r=np.random.default_rng(9)
    def lar(z): t=z/L; return 3.3*(1-max(0,-t)**2.6)*(1-.28*max(0,t)**2)
    def casco(z,a): # a: 0 quilha, 1 borda
        w=lar(z); sobe=1.1*max(0,-z/L)**2+.8*max(0,z/L)**2; return np.array([w*np.sin(a*np.pi/2)**.75,4.3*(1-np.cos(a*np.pi/2))+a*.6+sobe*a,z-(1.5*a if z<-L*.8 else 0)*(-z/L-.8)*5])
    esc=(.11,.085,.06)
    zs=np.linspace(-L,L,33); AA=np.linspace(.06,1,13)
    for s in (-1,1):
        for i in range(32):
            for j in range(12):
                z=(zs[i]+zs[i+1])/2; buraco=(abs(z-2.2)<1.9+.8*np.sin(j)) or (s>0 and ((z+6)**2/5+(j-6)**2/5)<1) or r.uniform()<.055+.13*(j>9)
                if buraco: continue
                a,b,c,d=casco(zs[i],AA[j]),casco(zs[i+1],AA[j]),casco(zs[i],AA[j+1]),casco(zs[i+1],AA[j+1]); q=(a+b+c+d)/4; u=(b-a)/2*1.02; w=(c-a)/2*.93; nn=np.cross(u,w); nn/=np.linalg.norm(nn)+1e-9; m=np.array([s,1,1]); j2=r.uniform(-.03,.03)
                l.append(tabua((q+nn*j2)*m,u*m,w*m,nn*.05*m,np.array(esc)*r.uniform(.6,1.5)))
        for z in np.linspace(-L+1.2,L-.5,19): # cavernas
            t=np.linspace(0,1.0+.12*r.uniform(),9); l.append(tubo([casco(z,min(a,1.12))*np.array([s*.95,1,1])+[0,.05,0] for a in t],[.13]*9,(.085,.065,.045),5))
    l.append(tubo([casco(z,0)+[0,-.12,0] for z in np.linspace(-L,L,12)],[.2]*12,esc,6))
    for i in range(26): # convés quebrado
        z=-L+2+i*.86
        if abs(z-2.2)<2.2 or r.uniform()<.22: continue
        w=lar(z)*.93; l.append(tabua((r.uniform(-.3,.3),3.3+.03*r.normal(),z),(w*r.uniform(.6,1),0,0),(0,.05,0),(0,0,.38),np.array(esc)*r.uniform(.7,1.4)))
    l.append(tubo([(0,.4,-4),(.3,5,-4.2),(.9,9.6,-4.8),(1.1,11,-5)],[.3,.27,.2,.16],esc,8)); l.append(tubo([(-3.2,7.6,-4.1),(.6,8.0,-4.6),(4.1,7.2,-5.2)],[.09,.14,.08],esc,6))
    l.append(tubo([(0,.4,6),(-.3,3.4,6.1),(-.5,4.9,6.3)],[.3,.28,.2],esc,8)); l.append(tubo([(0,4.7,-L+.4),(0,6.0,-L-3.6)],[.2,.08],esc,6)) # gurupés
    for z in (8.4,11.2): l.append(tabua((0,4.6,z),(lar(z)*.85,0,0),(0,1.2 if z>10 else .1,0),(0,0,.08),np.array(esc)*1.1))
    for k in range(5): l.append(tubo([(1.1,10.6-.4*k,-5),(3.0-.1*k,6.5,-5.3+k*1.0),(3.3,4.2,-6.5+k*1.2)],[.025]*3,(.07,.08,.05),4)) # cabos
    v,f,n,c=junta(l); m=np.clip(fb(v.astype(np.float32)*.8)*2.4-.9,0,1)[:,None]*np.clip(n[:,1:2]*.5+.55,0,1); c=c*(1-m)+np.array([.07,.12,.07])*m; grava('navio.glb',[(v,f,n,c)])
if __name__=='__main__':
    for x in sys.argv[1:]: globals()[x]()
