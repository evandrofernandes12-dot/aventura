from oficina import *
N=18; H=.36; Y0=-12.
O=[('cab',-1,(0,0,0)),('boca',0,(0,.05,-.3))]+[('n%d'%i,-1,(0,Y0,-i*H)) for i in range(N)]
B=Bicho([(a,b if b<0 else b,c) for a,b,c in O],[('cab',(0,.3,0),(0,.3,-1),.3)])
cap=lambda t: np.exp(-((np.clip(t,0,1)-.6)/.31)**4)
def med(z): t=-z/((N-1)*H); r=np.interp(t,[-.05,0,.5,1,1.05],[.6,.6,.46,.4,.36]); return t,r,cap(t)
def corpo(P):
    x,y,z=np.abs(P[...,0]),P[...,1]-Y0,P[...,2]; t,r,c=med(z)
    wx=r+c*1.2; wy=r*(1-.3*c)*(1-.45*c*np.clip(x/wx,0,1)); y=y-c*.5*(x/wx)**2+.06*c; q=((x/wx)**2.6+np.abs(y/wy)**2.6)**(1/2.6); d=(q-1)*np.minimum(wx,wy)*.85; F=1-.97*c*np.clip(x/wx*1.5-.35,0,1)
    b=np.clip(y/wy*1.6-.35,0,1)*np.clip(1.25-x/(r*1.05),0,1); s=(-z*3.6)%1; d=d-F*b*(.055*s-.02) # placas da barriga
    co=np.abs(((-z*1.5+x*.5)%1)-.5); d=d-F*c*np.clip(x/wx-.3,0,1)*np.clip(1-x/wx,0,.4)*np.clip(.25-co,0,1)*.7 # costelas do capuz
    d=np.maximum(d,np.maximum(z-.25,-z-(N-1)*H-.3)); return d+F*(fb(P*3)-.5)*.05
def cor(v,n,ao):
    x,y,z=np.abs(v[:,0]),v[:,1]-Y0,v[:,2]; t,r,c=med(z); wx=r+c*1.2
    b=np.clip((y/(r*(1-.42*c)))*2.2-.35,0,1)*np.clip((1.2-x/(r*1.15))*4,0,1); a=np.tile([.1,.08,.05],(len(v),1)); a=mist(a,(.03,.026,.022),(np.sin(z*5.2+fb(v*2)*3)*1.4)); a=mist(a,(.17,.12,.06),(fb(v*5)-.55)*3)
    f=mist(np.tile([.33,.26,.15],(len(v),1)),(.05,.035,.03),np.clip(np.sin(z*1.7+.6)*3-1.6,0,1)); f=mist(f,(.12,.08,.05),(fb(v*3)-.45)*2.4); a=mist(a,f,b)
    return mist(a,(.2,.035,.03),c*np.clip(1-np.abs(x/wx-.62)*5,0,1)*np.clip(y*4+.6,0,1)*.7)
def peso(v):
    t=np.clip(-v[:,2]/H,0,N-1-1e-4); i=np.floor(t).astype(int); f=t-i; j=np.zeros((len(v),4),int); w=np.zeros((len(v),4)); j[:,0]=2+i; j[:,1]=3+i; w[:,0]=1-f; w[:,1]=f; return j,w
B.esculpe('pele',corpo,(-2.05,Y0-1.05,-6.55),(2.05,Y0+1.3,.35),.036,20000,cor,jw=peso)
def cranio(P):
    P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
    d=elip(P,(0,.24,.02),(.58,.34,.72)); d=une(d,elip(P,(0,.21,-.74),(.42,.25,.62)),.25); d=une(d,elip(P,(.4,.14,.02),(.27,.26,.46)),.14); d=une(d,cone(P,(0,.15,.2),(0,-.42,.62),.46,.42),.25)
    d=une(d,cone(P,(.44,.48,-.3),(.29,.42,-.98),.08,.05),.07); d=une(d,cone(P,(.3,.1,-.6),(.18,.08,-1.25),.08,.07),.06)
    d=tira(d,elip(P,(0,-.02,-.82),(.3,.17,.62)),.05); d=tira(d,elip(P,(.15,.29,-1.36),(.035,.028,.05)),.02); d=tira(d,elip(P,(.36,.2,-.98),(.05,.03,.07)),.03)
    for a,b,r in (((.43,.5,-.42),(.55,.66,-.2),.06),): d=une(d,cone(P,a,b,r,.008),.05)
    return d+(fb(P*5)-.5)*.035
def corc(v,n,ao): a=mist(np.tile([.1,.08,.05],(len(v),1)),(.03,.026,.022),(fb(v*3)-.4)*3); a=mist(a,(.3,.23,.14),np.clip(-n[:,1]*2-.4,0,1)*(v[:,1]<.2)); return mist(a,(.23,.04,.05),np.clip((.16-v[:,1])*20,0,1)*(np.abs(v[:,0])<.31)*(v[:,2]<-.35)*(n[:,1]<-.2))
B.esculpe('pele',cranio,(-1.,-.95,-1.55),(1.,1.1,1.2),.03,9000,corc,'cab')
def queixo(P):
    P=espelha(P); d=elip(P,(0,-.02,-.8),(.38,.15,.62)); d=une(d,cone(P,(.34,.02,-.25),(.1,-.02,-1.3),.09,.07),.07); d=tira(d,elip(P,(0,.12,-.8),(.27,.13,.56)),.04); return d+(fb(P*5)-.5)*.03
B.esculpe('pele',queixo,(-.6,-.3,-1.55),(.6,.25,0),.028,3000,lambda v,n,ao:mist(corc(v,n,ao),(.23,.04,.05),(n[:,1]>.35)*1.*(np.abs(v[:,0])<.28)),'boca')
for s in (-1,1):
    B.garra('cab',(s*.22,.1,-1.16),(s*.2,-.5,-1.12),.06,(0,0,.12),(.85,.78,.6),(.4,.25,.2),8)
    for k in range(5): B.garra('cab',(s*.3,.06,-.95+k*.13),(s*.28,-.1,-.9+k*.13),.028,(0,0,.03),(.8,.72,.56),(.4,.25,.2),5); B.garra('boca',(s*(.2+k*.03),.06,-1.2+k*.15),(s*(.2+k*.03),.22,-1.17+k*.15),.026,(0,0,.03),(.8,.72,.56),(.4,.25,.2),5)
    B.garra('boca',(s*.015,.06,-.8),(s*.13,.03,-1.75),.028,(0,-.06,0),(.14,.01,.015),(.3,.03,.04),5)
EX=acha(cranio,.38,-.66); B.olho('cab',(EX-.06,.38,-.66),.12); print('olho',EX-.06)
def cinta(P):
    P=P.copy(); y=P[...,1]-Y0; z=P[...,2]; t,r,c=med(z); R=np.sqrt(P[...,0]**2+y**2)-r; o=1e3
    for i in (1.6,3.4): o=np.minimum(o,np.maximum(np.abs(R-.03)-.05,np.abs(z+i*H)-.11))
    a=np.arctan2(y,P[...,0]); el=np.abs(((a*8/np.pi)%2)-1); o=np.minimum(o,np.maximum(np.abs(R-.04)-.03,np.maximum(np.abs(z+2.5*H)-.4,el-.18))); return o+(fb(P*9)-.5)*.02
B.esculpe('ferro',cinta,(-1,Y0-1,-1.6),(1,Y0+1,-.35),.028,5000,ferro_cor(),jw=peso)
for i in (1.6,3.4):
    for k in range(9): a=k*2*np.pi/9; r=med(np.array(-i*H))[1]; v,f,n,c=dente((np.cos(a)*r,Y0+np.sin(a)*r,-i*H),(np.cos(a)*(r+.36),Y0+np.sin(a)*(r+.36),-i*H-.05),.07,(0,0,0),6,(.3,.29,.28),(.1,.09,.08)); B.poe('ferro',v,f,n,c,jw=peso)
for sx in (-1,1): B.esculpe('ferro',lambda P: np.minimum(torus(P,(0,.55,-.1),unit(0,.97,-.25),.38,.05,.6),torus(P,(0,.68,-.44),unit(0,.35,-1),.2,.035))+(fb(P*10)-.5)*.02,(-.5,.35,-.75),(.5,1.,.42),.022,3000,ferro_cor(),'cab') if sx>0 else None
for k in range(7): a=np.pi*k/6; B.garra('cab',(np.cos(a)*.39,.57,-.06+np.sin(a)*.34),(np.cos(a)*.52,.92+.12*(k==3),.02+np.sin(a)*.5),.055,(0,0,0),(.3,.29,.28),(.1,.09,.08),6,'ferro')
B.gema('cab',(0,.68,-.46),(.05,1,-.35),.11,.24,.17,7)
v=Y0+.72; pass
B.grava('naja.glb')
