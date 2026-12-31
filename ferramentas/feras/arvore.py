"""Árvores velhas e retorcidas: tubo contínuo com raízes, galhos e (viva) folhagem caída. Altura 1 = 1 m."""
import numpy as np, json, struct, sys
def faz(arq,semente,folhas,alt=9.,tipo=''):
    r=np.random.default_rng(semente); T=dict(v=[],n=[],u=[],f=[]); L=dict(v=[],n=[],u=[],f=[])
    def tubo(pts,ra,lados):
        o=sum(map(len,T['v'])); pts=np.array(pts); V=[];N=[];U=[]; x=np.array([1.,0,0]); s=0
        for i,p in enumerate(pts):
            d=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; d/=np.linalg.norm(d); x=x-d*(x@d); x/=np.linalg.norm(x); y=np.cross(d,x); s+=np.linalg.norm(p-pts[i-1]) if i else 0
            for k in range(lados+1):
                a=2*np.pi*k/lados; q=x*np.cos(a)+y*np.sin(a); b=1+.13*np.sin(a*3+i*.8)+.07*np.sin(a*5-i); V.append(p+q*ra[i]*b); N.append(q); U.append((k/lados*max(1,round(ra[0]*4)),s*.45))
        F=[]
        for i in range(len(pts)-1):
            for k in range(lados): a=o+i*(lados+1)+k; b=a+lados+1; F+=[[a,a+1,b],[a+1,b+1,b]]
        T['v'].append(V);T['n'].append(N);T['u'].append(U);T['f']+=F
    def carta(c,cima,lado,w,h):
        o=sum(map(len,L['v'])); n=np.cross(lado,cima); n=n/np.linalg.norm(n)+np.array([0,.8,0]); n/=np.linalg.norm(n)
        L['v'].append([c-lado*w,c+lado*w,c+lado*w+cima*h,c-lado*w+cima*h]); L['n'].append([n]*4); L['u'].append([(0,0),(1,0),(1,1),(0,1)]); L['f']+=[[o,o+1,o+2],[o,o+2,o+3],[o+2,o+1,o],[o+3,o+2,o]]
    def galho(p,d,comp,ra,nv):
        K=6 if nv==0 else 4; pts=[p]; q=p.copy(); dd=d.copy()
        for i in range(K):
            dd=dd+r.normal(0,.2 if nv else .1,3)+np.array([0,.05 if nv<2 else -.12,0]); dd/=np.linalg.norm(dd); q=q+dd*comp/K; pts.append(q)
        R=[ra*(1-.62*i/K) if nv<2 else ra*(1-.9*i/K) for i in range(K+1)]
        if nv==0: R[0]*=1.55
        tubo(pts,R,[9,6,4,3][nv])
        if nv<3:
            m=[6,4,3][nv]
            for j in range(m):
                i=(K-1-j%3) if nv==0 else 1+int(r.integers(0,K)); i=min(i+ (1 if nv==0 else 0),K); a=j*2.4+r.uniform(-.4,.4); up=[.35,.15,-.1][nv]
                e=np.array([np.cos(a),up+r.uniform(-.15,.35),np.sin(a)]); e=e/np.linalg.norm(e); e=e*.8+dd*.35; e/=np.linalg.norm(e); galho(np.array(pts[i]),e,comp*r.uniform(.42,.62)*(1 if nv==0 else 1.05),R[i]*.62,nv+1)
        if folhas and nv>=2:
            for j in range(2 if nv==2 else 1):
                c=np.array(pts[-1-j]); a=r.uniform(0,6.3); lado=np.array([np.cos(a),r.uniform(-.2,.2),np.sin(a)]); cima=np.array([-np.sin(a)*.5,-.75+r.uniform(-.3,.5),np.cos(a)*.5]); carta(c-cima*.3,cima,lado,.75,1.7)
    if tipo=='pinheiro':
        K=9; tubo([[.12*np.sin(k*.9),-.3+alt*k/K,.1*np.cos(k*1.3)] for k in range(K+1)],[.3*(1-k/K)**.8+.02 for k in range(K+1)],8)
        for j in range(74):
            t=(j+1)/75; y=alt*(.16+.84*t); a=j*2.399+r.uniform(-.3,.3); R=(1-t)**.85*2.7*r.uniform(.7,1.1)+.25
            if r.random()<.12 and t<.6: continue
            d=np.array([np.cos(a),-.32-.25*(1-t),np.sin(a)]); d/=np.linalg.norm(d); lado=np.array([-np.sin(a),0,np.cos(a)]); p=np.array([0,y,0]); carta(p+d*R*1.02,-d,lado,R*.42+.12,R*1.02)
            if j%2==0: tubo([p,p+d*R*.8],[.045*(1.2-t),.01],3)
        for j in range(9): a=j*2.4; y=alt*(.05+.011*j); d=np.array([np.cos(a),-.1,np.sin(a)]); tubo([[0,y,0],np.array([0,y,0])+d*r.uniform(.4,1.)],[.05,.008],3)
    elif tipo=='palmeira':
        K=8; P=[np.array([.9*(k/K)**2,-.3+alt*k/K,.25*np.sin(k*.5)]) for k in range(K+1)]; tubo(P,[.27-.012*k+.03*(k%2) for k in range(K+1)],8); q=P[-1]
        for j in range(15):
            a=j*2.399; mole=j>8; e=np.array([np.cos(a),0,np.sin(a)]); L_=r.uniform(2.4,3.3); pts=[q+e*L_*u+np.array([0,(.7 if not mole else .1)*np.sin(u*2.2)-(1.3 if not mole else 3.0)*u*u,0]) for u in np.linspace(0,1,5)]; tubo(pts,[.05,.04,.03,.02,.008],3); lado=np.array([-np.sin(a),0,np.cos(a)])
            for k in range(1,5):
                d=pts[k]-pts[k-1]; h=np.linalg.norm(d); carta(pts[k]+d*.35,-d/h,lado,.42*(1-.1*k),h*1.45)
    else: galho(np.array([0,-.35,0.]),np.array([.08,1,0.]),alt*.62,alt*.05,0)
    for k in range(5):
        a=k*1.257+r.uniform(-.3,.3); d=np.array([np.cos(a),0,np.sin(a)]); tubo([d*.1+[0,.95,0],d*.45+[0,.38,0],d*.95+[0,.08,0],d*1.6+[0,-.3,0]],[.3,.24,.16,.07],5)
    B=bytearray();bv=[];ac=[];pr=[]
    def poe(a,t,ct,mm=False):
        while len(B)%4: B.append(0)
        bv.append(dict(buffer=0,byteOffset=len(B),byteLength=a.nbytes)); B.extend(a.tobytes()); x=dict(bufferView=len(bv)-1,componentType=ct,count=a.size if t=='SCALAR' else len(a),type=t)
        if mm: x['min']=a.min(0).tolist();x['max']=a.max(0).tolist()
        ac.append(x); return len(ac)-1
    ms=[]
    for nome,g in (('casca',T),('folha',L)):
        if not g['f']: continue
        v,n,u=[np.concatenate([np.array(x) for x in g[k]]).astype('<f4') for k in 'vnu']; f=np.array(g['f'])
        c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
        if nome=='casca' and (c*n[f[:,0]]).sum()<0: f=f[:,::-1]
        pr.append(dict(attributes=dict(POSITION=poe(v,'VEC3',5126,True),NORMAL=poe(n,'VEC3',5126),TEXCOORD_0=poe(u,'VEC2',5126)),indices=poe(f.astype('<u4').ravel(),'SCALAR',5125),material=len(ms))); ms.append(dict(name=nome)); print(arq,nome,len(f))
    J=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name='Arvore')],meshes=[dict(primitives=pr)],materials=ms,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(B))]); J=json.dumps(J).encode(); J+=b' '*(-len(J)%4); 
    while len(B)%4: B.append(0)
    open('../assets/feras/'+arq,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(B))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(B),0x4E4942)+bytes(B))
faz('arvore_seca.glb',3,False); faz('arvore_viva.glb',8,True,10.)
faz('arvore_pinheiro.glb',4,True,9.,'pinheiro'); faz('arvore_palmeira.glb',5,True,7.5,'palmeira')
