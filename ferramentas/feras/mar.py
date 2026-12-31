"""Fundo do mar: Demônio do Mar (peixe-lanterna), Patas de Tesoura (caranguejo), Mergulhador Zumbi, capitão, kraken e tentáculo."""
from oficina import *
R=np.random.default_rng(7)
def cobre(v,n,ao):
    m=fb(v*8)[:,None]; g=np.clip((fb(v*4+7)[:,None]-.4)*4,0,1); return (np.array([.2,.095,.04])*(.6+.9*m)*(1-g)+np.array([.045,.13,.105])*(.6+.9*m)*g)*(.25+.75*ao[:,None])
def lanterneiro():
    B=Bicho([('corpo',-1,(0,1.2,0)),('boca',0,(0,1.02,.05)),('rabo',0,(0,1.2,.7)),('isca',0,(0,1.68,-.2)),('nad_e',0,(-.42,1.05,.25)),('nad_d',0,(.42,1.05,.25))],
     [('corpo',(0,1.2,-.3),(0,1.2,.5),.45),('rabo',(0,1.2,.85),(0,1.2,1.7),.12),('isca',(0,1.8,-.32),(0,2.05,-1.0),.05)]+[x for s,i in ((-1,'e'),(1,'d')) for x in [('nad_'+i,(s*.52,1.0,.3),(s*.95,.85,.55),.04)]])
    def corpo(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,1.25,.08),(.44,.52,.66)); d=une(d,cone(P,(0,1.25,.4),(0,1.2,1.15),.34,.1),.2); d=une(d,elip(P,(.24,1.5,-.25),(.17,.15,.24)),.1)
        d=une(d,elip(P,(0,1.42,-.45),(.36,.16,.2)),.12) # beiço de cima
        d=tira(d,elip(P,(0,1.06,-.5),(.34,.3,.52)),.05); d=tira(d,np.maximum(y-1.02,z-.02),.05)
        f=elip(P,(0,1.2,1.42),(.03,.44,.3)); f=tira(f,elip(P,(0,1.2,1.78),(.2,.2,.24)),.03); d=une(d,f,.06) # cauda
        d=une(d,elip(P,(0,1.72,.55),(.022,.26,.3)),.05)
        for k in range(6): d=une(d,cone(P,(0,1.72-k*.02,.1+k*.11),(0,2.02-k*.04,.3+k*.14),.025,.004),.03)
        q=elip(P,(.72,.95,.42),(.26,.03,.2)); q=np.minimum(q,9); d=une(d,q,.05); d=une(d,cone(P,(.36,1.05,.25),(.62,.98,.36),.09,.05),.06)
        ray=.012*np.sin(np.arctan2(y-1.2,z-1.0)*34)*np.clip((z-1.15)*5,0,1); d=d+ray
        for a,b,ra,rb in [((0,1.66,-.15),(0,2.0,-.4),.05,.028),((0,2.0,-.4),(0,2.12,-.75),.028,.02),((0,2.12,-.75),(0,1.98,-1.03),.02,.016)]: d=une(d,cone(P,a,b,ra,rb),.03)
        d=une(d,elip(P,(0,1.92,-1.07),(.07,.085,.07)),.02)
        return d+(fb(P*7)-.5)*.055+(fb(P*18)-.5)*.022
    def queixo(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,1.0,-.28),(.42,.34,.56)); d=tira(d,elip(P,(0,1.12,-.34),(.34,.32,.5)),.04); d=np.maximum(d,y-1.02+.02*np.sin(x*30)); d=tira(d,elip(P,(0,1.1,.3),(.5,.4,.25)),.04)
        return d+(fb(P*9)-.5)*.04
    def cor(v,n,ao):
        k=fb(v*5); c=mist(np.tile([.07,.06,.062],(len(v),1)),(.17,.135,.11),(k-.4)*3); c=mist(c,(.03,.035,.05),np.clip(n[:,1]*1.2,0,1)*.7); fun=((v[:,2]<-.05)&(np.abs(v[:,0])<.33)&(n[:,2]<.2)&(v[:,1]>.8)&(v[:,1]<1.36))*np.clip((.75-ao)*2.4,0,1); c=mist(c,(.22,.035,.045),fun)
        return mist(c,(1.,.9,.45),np.clip((.13-np.linalg.norm(v-V(0,1.92,-1.07),axis=1))*20,0,1))
    B.esculpe('pele',corpo,(-1.05,.6,-1.2),(1.05,2.25,1.78),.0165,11000,cor)
    B.esculpe('pele',queixo,(-.5,.6,-.9),(.5,1.12,.35),.013,3200,cor,'boca')
    for s in (-1,1):
        for k in range(9):
            t=k/8; a=np.pi*.5*(1-t)*.96; x=np.sin(np.pi/2-a)*.0; 
            an=.08+t*1.35; X=s*np.sin(an)*.37; Z=-.4-np.cos(an)*.42; l=R.uniform(.1,.27)*(1-.45*t)
            B.garra('boca',(X,.98,Z+.06),(X*1.04,.98+l,Z+.04),.018,(0,0,.05),(.78,.74,.6),(.3,.2,.16),5)
            X=s*np.sin(an)*.3; Z=-.3-np.cos(an)*.33; l=R.uniform(.09,.24)*(1-.45*t); B.garra('corpo',(X,1.33,Z),(X*1.02,1.33-l,Z-.02),.016,(0,0,.05),(.78,.74,.6),(.3,.2,.16),5)
    ex=acha(corpo,1.56,-.3); B.olho('corpo',(ex-.02,1.56,-.3),.075)
    B.grava('lanterneiro.glb'); print('olho',ex-.02)
def caranguejo():
    gs=[]
    for s,i in ((-1,'e'),(1,'d')):
        for k,z in enumerate((-.22,.05,.3,.5)):
            b='pata_'+i+'ab'[k%2]; dz=(k-1.2)*.22; gs+=[(b,(s*.75,.62,z),(s*1.22,1.0,z+dz*.6),.07),(b,(s*1.22,1.0,z+dz*.6),(s*1.55,.05,z+dz),.05)]
        gs+=[('garra_'+i,(s*.8,.58,-.5),(s*1.12,.72,-.82),.1),('garra_'+i,(s*1.12,.72,-.82),(s*.72,.68,-1.45),.16)]
    B=Bicho([('corpo',-1,(0,.7,0)),('cab',0,(0,.85,-.5)),('garra_e',0,(-.68,.6,-.4)),('garra_d',0,(.68,.6,-.4))]+[('pata_'+i+g,0,(s*.6,.6,.1)) for s,i in ((-1,'e'),(1,'d')) for g in 'ab'],[('corpo',(-.4,.75,0),(.4,.75,0),.42),('cab',(-.18,.95,-.56),(.18,.95,-.56),.05)]+gs)
    def corpo(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,.82,.05),(.86,.36,.6)); d=une(d,elip(P,(.4,.98,.05),(.34,.24,.4)),.12); d=np.maximum(d,-(y-.5)); d=une(d,elip(P,(0,.58,.05),(.66,.2,.48)),.06)
        for k in range(7): a=-.35+k*.38; d=une(d,cone(P,(np.cos(a)*.74,.8,.05+np.sin(a)*.5),(np.cos(a)*1.0,.9,.05+np.sin(a)*.7),.085,.008),.04)
        for px,pz,r in ((.2,-.1,.09),(.48,.15,.12),(.12,.3,.1),(.55,-.15,.08),(0,.1,.1)): d=une(d,cone(P,(px,1.1,pz),(px*1.05,1.32,pz+.05),r,.02),.05) # cracas
        d=une(d,cone(P,(.13,.88,-.48),(.17,1.03,-.6),.04,.045),.02) # talos dos olhos
        for a,b,ra,rb in [((.62,.6,-.34),(.86,.58,-.56),.13,.12),((.86,.58,-.56),(1.14,.72,-.8),.12,.15)]: d=une(d,cone(P,a,b,ra,rb),.05)
        g=elip(P,(1.02,.72,-1.02),(.22,.25,.34)); g=une(g,cone(P,(1.05,.78,-1.2),(.74,.8,-1.62),.17,.03),.07); g=une(g,cone(P,(.98,.56,-1.14),(.72,.6,-1.55),.1,.025),.05)
        for k in range(4): g=une(g,cone(P,(1.12-.06*k,.92-.03*k,-.9-.14*k),(1.2-.06*k,1.06-.03*k,-.92-.15*k),.05,.006),.03)
        d=une(d,g,.05)
        for k,zz in enumerate((-.22,.05,.3,.5)):
            dz=(k-1.2)*.22; q=cone(P,(.62,.6,zz),(1.22,1.02,zz+dz*.6),.1,.07); q=une(q,cone(P,(1.22,1.02,zz+dz*.6),(1.42,.5,zz+dz*.85),.075,.055),.03); q=une(q,cone(P,(1.42,.5,zz+dz*.85),(1.55,.0,zz+dz),.05,.012),.02); d=une(d,q,.04)
        return d+(fb(P*6)-.5)*.06+(fb(P*16)-.5)*.03
    def cor(v,n,ao):
        k=fb(v*4); c=mist(np.tile([.075,.05,.05],(len(v),1)),(.2,.085,.05),(k-.38)*3); c=mist(c,(.09,.12,.08),np.clip(n[:,1]*1.3-.2,0,1)*np.clip((fb(v*3+4)-.4)*4,0,1)*.8); return mist(c,(.24,.21,.17),np.clip((v[:,1]-1.13)*9,0,1)*(np.abs(v[:,0])<.62)*.8)
    B.esculpe('pele',corpo,(-1.7,-.05,-1.75),(1.7,1.4,1.05),.0215,14500,cor); B.olho('cab',(.17,1.06,-.61),.06); B.grava('caranguejo.glb')
def afogado(cap):
    B=Bicho([('corpo',-1,(0,0,0)),('cab',0,(0,1.55,0)),('braco_e',0,(-.36,1.4,0)),('braco_d',0,(.36,1.4,0)),('perna_e',0,(-.16,.86,0)),('perna_d',0,(.16,.86,0))],
     [('corpo',(0,.95,0),(0,1.35,0),.22),('corpo',(-.22,1.38,0),(.22,1.38,0),.12)]+[x for s,i in ((-1,'e'),(1,'d')) for x in [('braco_'+i,(s*.42,1.3,0),(s*.52,1.05,.03),.08),('braco_'+i,(s*.52,1.05,.03),(s*.48,.82,-.28),.07),('perna_'+i,(s*.18,.74,0),(s*.21,.45,-.03),.1),('perna_'+i,(s*.21,.45,-.03),(s*.22,.08,0),.08)]])
    G=1.25 if cap else 1.
    def corpo(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,1.2,.01),(.3*G,.32,.21)); d=une(d,elip(P,(0,.94,.0),(.25,.16,.18)),.09); d=une(d,cone(P,(0,1.36,0),(.34*G,1.4,0),.14,.12),.08)
        for a,b,ra,rb in [((.36*G,1.4,0),(.5*G,1.08,.03),.115,.085),((.5*G,1.08,.03),(.47*G,.86,-.25),.09,.07)]: d=une(d,cone(P,a,b,ra,rb),.05)
        d=une(d,elip(P,(.46*G,.82,-.31),(.065,.07,.075)),.03)
        for k in range(4): e=(k-1.5)*.034; d=une(d,cone(P,(.46*G+e,.79,-.35),(.45*G+e*1.2,.7,-.42),.022,.018),.012)
        for a,b,ra,rb in [((.16,.86,0),(.2,.47,-.04),.14,.1),((.2,.47,-.04),(.21,.14,.02),.105,.085)]: d=une(d,cone(P,a,b,ra,rb),.05)
        dob=.014*np.sin((y*1.+x*.35)*52+fb(P*5)*6); d=d+dob*np.clip(1-np.abs(y-1.2)*1.2,.4,1) # pano encharcado, cheio de dobras
        rasg=fb(P*4.2+3); d=d+np.clip(rasg-.6,0,1)*.12
        for k in range(5): a=k*1.3; d=une(d,cone(P,(.1+.05*k,1.3-.1*k,-.18+.02*k),(.13+.06*k,.95-.13*k,-.24),.018,.006),.02) # algas
        return d+(fb(P*13)-.5)*.02
    def cor(v,n,ao): k=fb(v*5); c=mist(np.tile([.095,.085,.062],(len(v),1)),(.05,.07,.05),(k-.4)*3.2); c=mist(c,(.03,.028,.026),np.clip((.62-ao)*2,0,1)); return mist(c,(.16,.15,.13),((v[:,1]<.88)&(v[:,2]<-.24))*.7)
    B.esculpe('pele',corpo,(-.75,0,-.55),(.75,1.62,.35),.0125,8500,cor)
    def metal(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        c=np.abs(elip(P,(0,1.76,-.01),(.225,.235,.235)))-.014; j=np.sqrt(x*x+(y-1.77)**2)-.115; c=np.maximum(c,-np.maximum(j,z+.05)); jl=np.sqrt((y-1.78)**2+(z+.0)**2)-.07; c=np.maximum(c,-np.maximum(jl,.1-x))
        o=c; o=np.minimum(o,torus(P,(0,1.77,-.2),unit(0,0,1),.122,.02)); o=np.minimum(o,torus(P,(.215,1.78,0),unit(1,0,0),.078,.014))
        for a in (-.05,.0,.05): o=np.minimum(o,np.maximum(np.maximum(np.abs(x-a*0-.0)-.007,np.abs(y-1.77)-.11),np.abs(z+.215)-.009)) if a==0 else o
        o=np.minimum(o,np.maximum(np.maximum(np.abs(y-1.77)-.007,x-.11),np.abs(z+.215)-.009))
        q=P-V(0,1.5,0); e=np.linalg.norm(q/V(.36*G,.16,.27),axis=-1); o=np.minimum(o,np.maximum(np.abs(e-1)*.17-.014,-q[...,1]-.0)) # colarinho
        o=np.minimum(o,torus(P,(0,1.555,0),unit(0,1,0),.2,.026))
        for k in range(8): a=k*np.pi/4+.39; o=np.minimum(o,np.linalg.norm(P-V(abs(np.cos(a))*.31*G,1.56,np.sin(a)*.23),axis=-1)-.022)
        o=np.minimum(o,caixa(P,(.215,.09,-.04),(.1,.09,.175),.05)) # botas de chumbo
        o=np.minimum(o,caixa(P,(0,1.2,.27),(.16,.2,.07),.05)); o=np.minimum(o,np.maximum(np.abs(np.sqrt((x/1.2)**2+z**2)-.215)-.016,np.abs(y-.95)-.04)); o=np.minimum(o,caixa(P,(.14,.93,-.2),(.05,.07,.035),.02))
        if cap:
            for k in range(3): e=elip(P,(.44+k*.05,1.46-k*.085,0),(.17-.01*k,.11,.19)); o=np.minimum(o,np.maximum(np.abs(e)-.013,1.42-k*.085-y))
            o=np.minimum(o,np.maximum(np.abs(elip(P,(0,1.2,0),(.4,.36,.27)))-.015,np.maximum(z+.1,np.abs(y-1.2)-.2)))
        return o+(fb(P*16)-.5)*.012
    B.esculpe('ferro',metal,(-.85,0,-.36),(.85,2.02,.42),.0115,9500 if cap else 8000,cobre)
    def dentro(P): return elip(P,(0,1.76,.02),(.2,.2,.19))
    B.esculpe('pele',dentro,(-.25,1.5,-.25),(.25,2.,.25),.03,500,lambda v,n,ao: np.tile([.004,.005,.006],(len(v),1)),'cab')
    B.olho('cab',(.062,1.785,-.15),.034)
    if cap:
        def anc(P): # âncora na mão direita
            q=P-V(.59,.0,0); x,y,z=q[...,0],q[...,1],q[...,2]
            d=cone(q,(0,.78,.55),(0,.78,-1.15),.042,.05); d=np.minimum(d,cone(q,(-.26,.78,.42),(.26,.78,.42),.03,.03)); d=np.minimum(d,torus(q,(0,.78,.66),unit(0,1,0),.085,.024))
            a=np.arctan2(x,-(z+.62)); r=np.sqrt(x*x+(z+.62)**2); arco=np.sqrt((r-.55)**2+(y-.78)**2)-.05; d=une(d,np.maximum(arco,np.abs(a)-1.25),.03)
            for s in (-1,1): d=une(d,cone(q,(s*.5,.78,-.72),(s*.66,.78,-.42),.09,.008),.03)
            return d+(fb(P*14)-.5)*.02
        B.esculpe('ferro',anc,(-.1,.6,-1.32),(1.32,.98,.8),.014,3600,ferro_cor(1.),'braco_d')
        for s in (-1,1):
            for k in range(4): B.garra('corpo',(s*(.38+k*.07),1.55-k*.05,.03),(s*(.44+k*.12),1.85-k*.1+R.uniform(-.05,.05),.1),.045,(s*.04,0,.03),(.32,.13,.1),(.12,.05,.05),6)
        for k in range(9): a=np.pi*2*k/9; B.garra('cab',(np.cos(a)*.14,1.95,np.sin(a)*.14),(np.cos(a)*.22,2.12+R.uniform(0,.12),np.sin(a)*.22),.03,(0,0,0),(.32,.13,.1),(.12,.05,.05),5)
    else:
        def arpao(P):
            q=P-V(.46,.8,-.3); d=caixa(P,(.46,.8,-.3),(.028,.04,.34),.02); d=np.minimum(d,cone(P,(.46,.83,-.5),(.46,.83,-1.05),.014,.012)); d=np.minimum(d,cone(P,(.46,.83,-1.0),(.46,.83,-1.2),.04,.004)); d=np.minimum(d,cone(P,(.32,.81,-.56),(.6,.81,-.56),.014,.014)); return d+(fb(P*20)-.5)*.006
        B.esculpe('ferro',arpao,(.26,.68,-1.24),(.66,.94,.1),.0085,2200,ferro_cor(.9),'braco_d')
    B.grava('capitao_mar.glb' if cap else 'afogado.glb')
def kraken():
    B=Bicho([('corpo',-1,(0,0,0)),('cab',0,(0,1.6,0)),('boca',0,(0,1.1,-1.9))],[('corpo',(0,.3,-.8),(0,.3,1.),1.6),('cab',(0,3.,0),(0,6.5,2.2),1.4)])
    def corpo(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]
        d=elip(P,(0,2.3,-.2),(1.9,1.7,1.7)); d=une(d,cone(P,(0,3.2,.4),(0,6.0,2.0),1.75,1.45),.9); d=une(d,cone(P,(0,6.0,2.0),(0,7.7,3.6),1.4,.35),.7)
        d=une(d,elip(P,(1.15,3.45,-1.25),(.85,.45,.75)),.3) # testa pesada
        d=une(d,elip(P,(1.35,2.45,-1.45),(.62,.5,.5)),.25); d=tira(d,elip(P,(1.42,2.86,-1.75),(.52,.36,.5)),.1)
        for k in range(5): a=-1.35+k*.62; c=np.cos(a);s_=np.sin(a); d=une(d,cone(P,(c*1.1,1.1,s_*1.1),(c*3.1,.1,s_*3.1),1.,.7),.45) # raiz dos braços
        d=une(d,torus(P,(0,1.2,-1.95),V(0,.18,-1)/1.016,.98,.27),.22); d=tira(d,elip(P,(0,1.2,-2.2),(.9,.84,1.0)),.12)
        d=une(d,cone(P,(1.55,3.2,.6),(2.3,2.6,.5),.42,.3),.2); d=tira(d,elip(P,(2.45,2.5,.5),(.2,.2,.22)),.08)
        f=fb(P*1.3); d=d+(f-.5)*.32+(fb(P*3.4)-.5)*.17
        for k in range(9): yy=3.9+k*.42; zz=-.62+.52*k; d=une(d,cone(P,(.25+.12*(k%2),yy,zz),(.3+.15*(k%2),yy+.42,zz-.3),.16,.02),.12)
        d=d-.05*np.clip(np.sin(y*3.1+z*1.2+fb(P)*5),0,1)
        return d
    def cor(v,n,ao):
        k=fb(v*1.1); c=mist(np.tile([.085,.03,.034],(len(v),1)),(.2,.09,.07),(k-.38)*3); c=mist(c,(.03,.022,.035),np.clip(n[:,1]*1.1-.1,0,1)*.75); c=mist(c,(.26,.2,.16),np.clip((fb(v*3.6+9)-.62)*6,0,1)*.7); return mist(c,(.2,.02,.03),np.clip((.75-np.linalg.norm(v-V(0,1.15,-1.9),axis=1))*3,0,1))
    B.esculpe('pele',corpo,(-4.1,0,-4.1),(4.1,8.2,4.3),.068,22000,cor)
    ex=1.42; B.olho('cab',(ex,2.83,-1.62),.46)
    for s,b in ((1,'corpo'),(-1,'boca')):
        for l in (-1,1): B.garra(b,(l*.3,1.15+s*.32,-2.0),(l*.02,1.15-s*.05,-2.75),.34,(0,s*.12,0),(.05,.045,.045),(.12,.1,.09),9)
    for k in range(22): # roda de dentes
        a=2*np.pi*(k+.5)/22; ca,sa=np.cos(a),np.sin(a); q=.95 if k%2 else .7; B.garra('corpo',(ca*.93,1.2+sa*.9,-2.12),(ca*(.93-.5*q),1.2+sa*(.9-.5*q),-2.42),.085*q+.02,(0,0,-.06),(.62,.56,.42),(.26,.16,.12),6)
    B.grava('kraken.glb')
def tentaculo():
    K=12; L=15.; os=[('t%d'%k,k-1,(0,0,L*k/K)) for k in range(K)]
    n1,n2=84,20; v=[];n=[];c=[]
    for i in range(n1+1):
        t=i/n1; r=.62*(1-t)**.8+.05; z=L*t
        for k in range(n2):
            a=2*np.pi*k/n2; ch=1. if np.sin(a)>-.45 else .84; p=V(np.cos(a)*r*1.02,np.sin(a)*r*.86*ch,z); v.append(p); n.append((np.cos(a),np.sin(a),.05))
    v=np.array(v,np.float32); n=np.array(n,np.float32); d=(fb(v*V(2.2,2.2,1.1))-.5)*.2*np.linalg.norm(v[:,:2],axis=1); v=v+n*d[:,None]; f=[]
    for i in range(n1):
        for k in range(n2): a=i*n2+k;b=i*n2+(k+1)%n2; f+=[[a,b,a+n2],[b,b+n2,a+n2]]
    f=np.array(f); g=np.cross(v[f[0][1]]-v[f[0][0]],v[f[0][2]]-v[f[0][0]]); f=f if g@n[f[0][0]]>0 else f[:,::-1]
    k=fb(v*1.4); c=mist(np.tile([.085,.03,.034],(len(v),1)),(.2,.09,.07),(k-.38)*3); c=mist(c,(.03,.022,.035),np.clip(n[:,1],0,1)*.75); c=mist(c,(.3,.17,.14),np.clip(-n[:,1]-.35,0,1)*1.3)
    W=[v];N=[n];C=[c];F=[f];o=len(v)
    for i in range(27):
        for l in (-1,1):
            t=.05+.9*(i+.25*(l>0))/27; r=(.62*(1-t)**.8+.05); q=r*.24; cx=l*r*.38; cy=-r*.72; m1,m2=10,5; sv=[];sn=[]
            for a in range(m1):
                for b in range(m2): A=2*np.pi*a/m1; Bq=np.pi*2*b/m2; e=q*(1+.38*np.cos(Bq)); sv.append((cx+np.cos(A)*e,cy-q*.35*np.sin(Bq)-.02,L*t+np.sin(A)*e)); sn.append((np.cos(A)*np.cos(Bq),-np.sin(Bq),np.sin(A)*np.cos(Bq)))
            sf=[]
            for a in range(m1):
                for b in range(m2): p,qk,r_,s_=a*m2+b,((a+1)%m1)*m2+b,a*m2+(b+1)%m2,((a+1)%m1)*m2+(b+1)%m2; sf+=[[p,qk,r_],[qk,s_,r_]]
            sv=np.array(sv,np.float32);sn=np.array(sn,np.float32);sf=np.array(sf); g=np.cross(sv[sf[0][1]]-sv[sf[0][0]],sv[sf[0][2]]-sv[sf[0][0]]); sf=sf if g@sn[sf[0][0]]>0 else sf[:,::-1]
            W.append(sv);N.append(sn);C.append(np.tile([.33,.2,.17],(len(sv),1)));F.append(sf+o); o+=len(sv)
    v=np.concatenate(W);n=np.concatenate(N);c=np.concatenate(C);f=np.concatenate(F); c=np.concatenate([c,np.ones((len(c),1))],1)
    x=np.clip(v[:,2]/L*K-.5,0,K-1); a=np.floor(x).astype(int); b=np.minimum(a+1,K-1); w=x-a; j=np.zeros((len(v),4),int); j[:,0]=a;j[:,1]=b; p=np.zeros((len(v),4)); p[:,0]=1-w;p[:,1]=w
    glb(S+'tentaculo.glb',[('pele',v,f,n,c,j,p)],os); print('tentaculo',len(f))
if __name__=='__main__':
    for a in sys.argv[1:]: {'lanterneiro':lanterneiro,'caranguejo':caranguejo,'afogado':lambda:afogado(False),'capitao':lambda:afogado(True),'kraken':kraken,'tentaculo':tentaculo}[a]()
