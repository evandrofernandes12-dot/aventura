"""Desenha os círculos de runas do mago em assets/. Uso: runas.py"""
import math
from PIL import Image, ImageDraw, ImageFilter
import ast, re, os
AQUI = os.path.dirname(os.path.abspath(__file__))
src=open(AQUI + '/trajes.py').read(); R=ast.literal_eval(re.search(r"RUNAS = (\[.*?\]\]\])\n",src,re.S).group(1))
S=2048; C=S/2
def pol(d,r,n,k,rot,w):
    p=[(C+r*math.sin(rot+2*math.pi*k*i/n),C-r*math.cos(rot+2*math.pi*k*i/n)) for i in range(n+1)]
    for a,b in zip(p,p[1:]): d.line([a,b],fill=255,width=w)
def arg(d,r,w): d.ellipse((C-r,C-r,C+r,C+r),outline=255,width=w)
def glifos(d,r,n,t,w,rot=0):
    for i in range(n):
        a=rot+2*math.pi*i/n; rx,ry=math.cos(a),math.sin(a); ux,uy=math.sin(a),-math.cos(a)
        for tr in R[(i*5)%len(R)]:
            q=[(C+ux*(r+y*t)+rx*x*t*.8,C+uy*(r+y*t)+ry*x*t*.8) for x,y in tr]; d.line(q,fill=255,width=w,joint='curve')
def sai(n,f):
    im=Image.new('L',(S,S)); f(ImageDraw.Draw(im)); g=im.filter(ImageFilter.GaussianBlur(22)).point(lambda v:min(255,int(v*1.1))); g2=im.filter(ImageFilter.GaussianBlur(6))
    from PIL import ImageChops
    ImageChops.lighter(ImageChops.lighter(im,g),g2).resize((1024,1024),Image.LANCZOS).convert('RGB').save(f'{AQUI}/../../assets/{n}.webp',quality=85)
def a(d):
    arg(d,980,12); arg(d,945,5); glifos(d,850,24,56,10); arg(d,755,9)
    pol(d,750,7,3,0,9); pol(d,750,7,2,0,4)
    for i in range(7):
        t=2*math.pi*i/7; x,y=C+750*math.sin(t),C-750*math.cos(t); d.ellipse((x-52,y-52,x+52,y+52),fill=0,outline=255,width=8); d.ellipse((x-16,y-16,x+16,y+16),fill=255)
    arg(d,330,8); arg(d,300,4); glifos(d,240,8,36,9); arg(d,175,7); pol(d,172,3,1,0,7); pol(d,172,3,1,math.pi,7)
def b(d):
    arg(d,960,14); glifos(d,840,16,72,13,.2); arg(d,720,10); pol(d,715,4,1,0,10); pol(d,715,4,1,math.pi/4,10); arg(d,500,8); pol(d,495,5,2,0,9); arg(d,185,10); d.ellipse((C-60,C-60,C+60,C+60),fill=255)
sai('circulo_a',a); sai('circulo_b',b)

def g(d):
    def los(k,w): 
        p=[(C,C-990*k),(C+620*k,C),(C,C+990*k),(C-620*k,C),(C,C-990*k)]; d.line(p,fill=255,width=w,joint='curve')
        for x,y in p: d.ellipse((x-w/2,y-w/2,x+w/2,y+w/2),fill=255)
    los(.97,26); los(.9,7); los(.68,10); los(.62,30)
    p=[(C,C-990*.79),(C+620*.79,C),(C,C+990*.79),(C-620*.79,C),(C,C-990*.79)]; n=0
    for a,b in zip(p,p[1:]):
        for k in range(1,8):
            x=a[0]+(b[0]-a[0])*k/8; y=a[1]+(b[1]-a[1])*k/8; n+=1
            for tr in R[(n*5)%len(R)]: d.line([(x+u*30,y-v*36) for u,v in tr],fill=255,width=9,joint='curve')
    d.line([(C,C-380),(C,C+380)],fill=255,width=34)
    for q in (-380,0,380):
        t=64 if q else 104; d.ellipse((C-t,C+q-t,C+t,C+q+t),fill=0,outline=255,width=18); d.ellipse((C-t*.4,C+q-t*.4,C+t*.4,C+q+t*.4),fill=255)
sai('circulo_g',g)
