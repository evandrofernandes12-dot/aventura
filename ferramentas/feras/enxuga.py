"""Diminui os triângulos de um .glb feito pela lib.py, mantendo cores, ossos e repouso (tudo é lido do vértice mais perto).
uso: enxuga.py entrada.glb saida.glb material=triangulos ..."""
import sys,json,struct,numpy as np,fast_simplification as fs
from scipy.spatial import cKDTree
import lib
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; J=json.loads(b[20:20+n]); B=b[28+n:]
T={5126:'<f4',5123:'<u2',5125:'<u4'}; Q={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def le(i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; r=np.frombuffer(B,T[a['componentType']],a['count']*Q[a['type']],v.get('byteOffset',0)); return r.reshape(-1,Q[a['type']]) if Q[a['type']]>1 else r
alvo={k:int(v) for k,v in (x.split('=') for x in sys.argv[3:])}
sk=J['skins'][0]; ib=le(sk['inverseBindMatrices']).reshape(-1,4,4); pai={c:i for i,o in enumerate(J['nodes']) for c in o.get('children',[])}
ossos=[(J['nodes'][j]['name'],pai.get(j,-1),(-ib[j,3,:3]).tolist()) for j in range(len(ib))]
sup=[]
for p in J['meshes'][0]['primitives']:
    a=p['attributes']; v=le(a['POSITION']); f=le(p['indices']).reshape(-1,3).astype(np.int64); nome=J['materials'][p['material']]['name']
    c=np.concatenate([le(a['COLOR_0'])[:,:3],le(a['TEXCOORD_1'])[:,1:2]],1); no=le(a['NORMAL']); j=le(a['JOINTS_0']); w=le(a['WEIGHTS_0']); t0=len(f)
    if nome in alvo and len(f)>alvo[nome]:
        v2,f2=fs.simplify(v.astype(np.float32),f.astype(np.int32),1-alvo[nome]/len(f)); i=cKDTree(v).query(v2)[1]; v,f,no,c,j,w=v2,f2,no[i],c[i],j[i],w[i]
    print(nome,t0,'->',len(f)); sup.append((nome,v,f,no,c,j,w))
lib.glb(sys.argv[2],sup,ossos)
