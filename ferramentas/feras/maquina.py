from oficina import *
def aco(v,n,ao): m=fb(v*6)[:,None]; r=np.clip((fb(v*3+7)[:,None]-.52)*5,0,1)*.8; return ((np.array([.075,.078,.088])*(.5+1.*m))*(1-r)+np.array([.14,.058,.028])*(.6+.8*m)*r)*(.2+.8*ao[:,None])
def gomos(P,c,n): # linhas entre as chapas
    q=P-V(*c); a=np.arctan2(q[...,0],q[...,1]); return np.abs(((a*n/np.pi/2)%1)-.5)
def drone():
    B=Bicho([('corpo',-1,(0,0,0)),('aro',0,(0,0,0))],[('corpo',(0,0,0),(0,0,.1),.4)])
    def casco(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]; e=np.linalg.norm(P/V(1.02,.88,1.05),axis=-1); d=(e-.5)*.9
        R=np.sqrt(x*x+(y-.02)**2); li=np.maximum(.46-np.abs(gomos(P,(0,.02,0),7)),0); d=d+np.where(z<.1,.09,0)*np.clip((li-.0)*-1+.04,0,.04)*8*.1
        for zz in (-.18,.12): d=np.maximum(d,-(np.abs(z-zz)-.011+np.clip(-(e-.47),0,1)*3))
        d=np.maximum(d,-(np.maximum(np.abs(x)-.01,z-.5)+np.clip(.46-e,0,1)*3)); d=np.maximum(d,-(elip(P,(0,.02,-.55),(.24,.22,.25)))) # órbita
        d=np.minimum(d,torus(P,(0,.02,-.45),V(0,0,1),.25,.035)); 
        for k in range(8): a=k*np.pi/4+.39; d=np.minimum(d,elip(P,(np.abs(np.cos(a))*.3,.02+np.sin(a)*.3,-.4),(.025,.025,.03)))
        d=une(d,cone(P,(.12,.3,-.36),(.36,.24,-.26),.05,.045),.03) # testa franzida
        for a,b,ra,rb in [((.38,.18,.05),(.62,.36,.12),.08,.05),((.62,.36,.12),(.7,.72,.02),.045,.004),((.36,-.16,0),(.56,-.34,-.06),.075,.05),((.56,-.34,-.06),(.5,-.7,-.2),.05,.03),((.5,-.7,-.2),(.38,-.95,-.34),.032,.003),((.12,-.36,.2),(.2,-.62,.3),.06,.04),((.2,-.62,.3),(.12,-.92,.22),.04,.003)]: d=np.minimum(d,cone(P,a,b,ra,rb))
        d=np.minimum(d,np.minimum(elip(P,(.57,-.35,-.06),(.07,.07,.07)),elip(P,(.62,.36,.12),(.065,.065,.065)))); d=np.minimum(d,cone(P,(0,0,.45),(0,0,.66),.2,.13)); return d+(fb(P*9)-.5)*.014
    B.esculpe('ferro',casco,(-.82,-1.02,-.62),(.82,.8,.72),.0155,11000,aco,'corpo')
    def aro(P):
        r=np.sqrt(P[...,0]**2+P[...,2]**2); a=np.arctan2(P[...,2],P[...,0]); return np.maximum(np.abs(r-.9)-.035-.02*(np.abs(((a*6/np.pi)%1)-.5)<.3),np.abs(P[...,1])-.028)+(fb(P*8)-.5)*.01
    B.esculpe('ferro',aro,(-1.02,-.09,-1.02),(1.02,.09,1.02),.017,3500,aco,'aro')
    for k in range(9): a=k*2*np.pi/9; e=V(np.cos(a),0,np.sin(a)); g=V(-np.sin(a),0,np.cos(a)); B.garra('aro',e*.92,e*1.2+g*.1,.045,g*.1,(.4,.39,.39),(.12,.1,.09),4,'ferro')
    for k in range(3): a=k*2*np.pi/3+.3; B.gema('aro',(np.cos(a)*.9,.03,np.sin(a)*.9),(0,1,0),.045,.09,.07)
    v0=len(B.p.get('olho',[])); B.olho('corpo',(0,.02,-.4),.2,(1,)); B.grava('drone.glb')
def guarda():
    B=Bicho([('corpo',-1,(0,0,0)),('anel0',0,(0,0,0)),('anel1',0,(0,0,0))],[('corpo',(0,0,0),(0,0,.1),1)])
    def casco(P):
        P=espelha(P); x,y,z=P[...,0],P[...,1],P[...,2]; e=np.linalg.norm(P,axis=-1); d=e-1.36
        for zz in (-.55,.05,.65): d=np.maximum(d,-(np.abs(z-zz)-.025+np.clip(1.27-e,0,1)*3))
        g=gomos(P,(0,0,0),10); d=np.maximum(d,-(np.maximum(g*np.sqrt(x*x+y*y)*.63-.018,z-.95)+np.clip(1.29-e,0,1)*3)); d=np.maximum(d,-(np.maximum(np.sqrt(x*x+y*y)-1.0,z+.98))) # mostrador fundo
        R=np.sqrt(x*x+y*y); d=np.minimum(d,np.maximum(np.abs(R-1.06)-.1,np.abs(z+1.02)-.14)); d=np.minimum(d,np.maximum(np.abs(R-.62)-.022,np.abs(z+1.0)-.05)); d=np.minimum(d,torus(P,(0,0,-1.02),V(0,0,1),.42,.07))
        for k in range(12): a=k*np.pi/6+.26; d=np.minimum(d,elip(P,(np.abs(np.cos(a))*1.06,np.sin(a)*1.06,-1.16),(.045,.045,.045)))
        for k in range(4): a=k*np.pi/2+.78; d=np.minimum(d,cone(P,(np.abs(np.cos(a))*.42,np.sin(a)*.42,-1.0),(np.abs(np.cos(a))*.98,np.sin(a)*.98,-1.0),.05,.07))
        for a,b,ra,rb in [((1.15,-.1,0),(1.95,-.35,-.1),.24,.2),((1.95,-.35,-.1),(1.75,-1.25,-.5),.22,.26)]: d=np.minimum(d,cone(P,a,b,ra,rb))
        d=np.minimum(d,elip(P,(1.95,-.35,-.1),(.34,.34,.34))); q=elip(P,(1.3,.5,.05),(.5,.42,.62)); d=np.minimum(d,np.maximum(np.abs(q)-.05,-(P[...,1]-.45)))
        d=np.minimum(d,np.maximum(np.abs(cone(P,(1.95,-.45,-.12),(1.76,-1.2,-.48),.3,.36))-.035,np.maximum(z+.12,-y-1.2)))
        for k in range(4): d=np.minimum(d,cone(P,(1.55+k*.14,-1.35,-.62),(1.52+k*.16,-1.62,-.78),.075,.06))
        for k in range(3): d=np.minimum(d,cone(P,(.35*k*.8,.0+1.0-.12*k,.75+.0*k),(.4*k,1.75-.2*k,1.35),.11,.03))
        d=np.minimum(d,cone(P,(0,-1.2,.1),(0,-1.75,.1),.45,.2)); return d+(fb(P*4)-.5)*.045
    B.esculpe('ferro',casco,(-2.4,-2.05,-1.4),(2.4,1.95,1.6),.04,22000,aco,'corpo')
    for s in (-1,1):
        for k in range(4): B.garra('corpo',(s*(1.52+k*.16),-1.6,-.77),(s*(1.46+k*.18),-2.15,-1.0),.07,(0,0,-.12),(.38,.37,.37),(.12,.1,.09),5,'ferro')
    for i in range(7): a=-1.05+i*.35; B.garra('corpo',(np.sin(a)*1.25,np.cos(a)*1.25,-.35),(np.sin(a)*1.75,np.cos(a)*1.75+.5-.12*abs(i-3),-.2),.16,(0,0,.1),(.34,.33,.33),(.1,.08,.07),6,'ferro')
    for i in range(12): a=i*np.pi/6; d_=V(np.sin(a),np.cos(a),0); L=.13 if i%3==0 else .075; B.gema('corpo',d_*.82+V(0,0,-1.0),tuple(d_),.05,L,L,4,.78)
    for i in range(2):
        R=2.07+i*.32
        def aro(P,R=R): r=np.sqrt(P[...,0]**2+P[...,2]**2); a=np.arctan2(P[...,2],P[...,0]); return np.maximum(np.abs(r-R)-.055-.03*(np.abs(((a*8/np.pi)%1)-.5)<.3),np.abs(P[...,1])-.05)+(fb(P*4)-.5)*.02
        B.esculpe('ferro',aro,(-R-.2,-.12,-R-.2),(R+.2,.12,R+.2),.034,5000,aco,'anel%d'%i)
        for k in range(12): a=k*np.pi/6; e=V(np.cos(a),0,np.sin(a)); g=V(-np.sin(a),0,np.cos(a)); B.garra('anel%d'%i,e*(R+.03),e*(R+.42)+g*.16,.075,g*.14,(.4,.39,.39),(.12,.1,.09),4,'ferro') if (k+i)%2==0 else B.gema('anel%d'%i,e*R+V(0,.05,0),(0,1,0),.06,.13,.12) if k%4==1 else None
    B.olho('corpo',(0,0,-.86),.4,(1,)); B.grava('guardiao.glb')
import sys
drone() if sys.argv[1]=='d' else guarda()
