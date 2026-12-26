# 从 Midjourney 的浪花画里提高低（R）和水流方向（GB，图上右、下为正），写成 名字@h.png。高低＝整块水身鼓起来＋笔触顺着水势起伏＋白沫自己一团团鼓在最外面
import numpy as np
from PIL import Image
import os; L=os.path.dirname(os.path.abspath(__file__))+'/出图/'; N=512
def ld(n):
    im=Image.open(L+n+'.png').convert('RGBA'); a=np.asarray(im).astype(float)/255; p=np.dstack([a[...,:3]*a[...,3:],a[...,3]])
    if im.size[0]!=N: p=np.dstack([np.asarray(Image.fromarray(p[...,k].astype('float32'),'F').resize((N,N),Image.BOX)) for k in range(4)])
    return p
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
class B:   # 高斯模糊，横向可首尾相接
    def __init__(s,sh,cyc): s.h,s.w=sh; s.p=0 if cyc else 128; s.q=128; s.fy=np.fft.fftfreq(s.h+2*s.q)[:,None]; s.fx=np.fft.rfftfreq(s.w+2*s.p)[None]
    def __call__(s,x,g,gy=None):
        y=np.pad(x,((s.q,s.q),(s.p,s.p))); k=np.exp(-2*np.pi**2*((s.fx*g)**2+(s.fy*(gy or g))**2)); o=np.fft.irfft2(np.fft.rfft2(y)*k,y.shape); return o[s.q:s.q+s.h,s.p:s.p+s.w]
def infl(b,m,sg):   # 把一块剪影吹鼓：离边越远越高，像充了气
    h=0
    for g in sg: v=np.clip(b(m,g),0,1); h=h+np.sqrt(np.clip(2*v-1,0,1)*.9+.1*v)*m
    return h/len(sg)
def run(ns,cyc,kind,c=None):
    P=np.concatenate([ld(n) for n in ns],1); A=P[...,3]; col=P[...,:3]/np.maximum(A,.03)[...,None]; lu=(col@np.array([.30,.59,.11]))*(A>.05); b=B(A.shape,cyc); M=(A>.5).astype(float)
    F=ss(.58,.80,lu)*M; F2=ss(.30,.58,lu)*M
    body=infl(b,M,(10,22,44)); foam=infl(b,F,(1.6,3.2,6.5)); mid=infl(b,F2,(2,5)); rid=b(lu*M,2.2)-b(lu*M,12); rid=np.clip(rid*2.2,-1,1)
    wb=.20 if kind=='tape' else .36
    H=.16+wb*body+.13*rid*(1-F)+.10*mid+(.62-wb)*foam*(.75+.25*b(F,9)); H=b(H*M,1.1)/np.maximum(b(M,1.1),.2); H=np.clip(H,.13,1)
    H=H*M; H=b(H,.55)
    # 流向：笔触的走向。结构张量磨平，正反按水势定
    Y=b(lu*M,1.4); gx=np.roll(Y,-1,1)-np.roll(Y,1,1); gy=np.roll(Y,-1,0)-np.roll(Y,1,0); s=9; xx,yy,xy=b(gx*gx,s),b(gy*gy,s),b(gx*gy,s); th=.5*np.arctan2(2*xy,xx-yy)+np.pi/2; fx,fy=np.cos(th),np.sin(th)
    h,w=A.shape; yy_,xx_=np.mgrid[0:h,0:w]/N
    if kind=='tape': rx,ry=np.ones_like(A),np.zeros_like(A)
    elif kind=='head':
        dx,dy=xx_-c[0],yy_-c[1]; r=np.hypot(dx,dy)+1e-3; rx,ry=dy/r,-dx/r; k=ss(.55,.30,xx_-(c[0]-.55)); rx=rx*(1-k)+k; ry=ry*(1-k)
    else: rx,ry=(xx_-.5)*1.2,-np.ones_like(A)
    d=fx*rx+fy*ry; sg=np.where(d<0,-1,1); fx,fy=fx*sg,fy*sg; co=np.sqrt((xx-yy)**2+4*xy**2)/(xx+yy+1e-6); k=ss(.15,.5,co); q=np.hypot(rx,ry)+1e-6; fx=fx*k+rx/q*(1-k); fy=fy*k+ry/q*(1-k); fx,fy=b(fx,6),b(fy,6); q=np.hypot(fx,fy)+1e-6; fx,fy=fx/q,fy/q
    o=(np.clip(np.dstack([H,fx*.5+.5,fy*.5+.5]),0,1)*255+.5).astype('uint8')
    for i,n in enumerate(ns): Image.fromarray(o[:,i*N:(i+1)*N]).save(L+n+'@h.png')
    # 看图：打一盏斜光
    gy,gx=np.gradient(H); K=26; n=np.dstack([-gx*K,-gy*K,np.ones_like(H)]); n/=np.linalg.norm(n,axis=2,keepdims=True); l=np.array([-.5,-.6,.62]); sh=np.clip(n@l,0,1)*M+.5*(1-M)
    v=np.dstack([H,H,H]); s2=np.dstack([sh]*3); st=np.zeros_like(v)
    for y in range(20,h,40):
        for x in range(20,w,40):
            if M[y,x]:
                for t in range(18): 
                    X,Yy=int(x+fx[y,x]*t),int(y+fy[y,x]*t)
                    if 0<=X<w and 0<=Yy<h: st[Yy,X]=(1,1-t/18,0)
    return np.concatenate([v,s2,np.where(st.any(2,keepdims=True),st,.4*col*M[...,None])],0)
if __name__=='__main__':
    o=[run(['i_nma%d'%i for i in range(4)],True,'tape'),run(['i_nmb%d'%i for i in range(5)],True,'tape')]
    for i,c in enumerate([(1.18,.50),(1.37,.52),(1.43,.49),(1.23,.47)]): o.append(run(['i_nd%d0'%i,'i_nd%d1'%i],False,'head',c))
    for n in ('i_nkc','i_nkb','i_nkf','i_nks0','i_nks1','i_nks2'): o.append(run([n],False,'up'))
    def im(x,w): return Image.fromarray((np.clip(x,0,1)*255).astype('uint8')).resize((w,int(x.shape[0]*w/x.shape[1])),Image.LANCZOS)
    im(o[0],1800).save(L+'../rel_tape.jpg',quality=88); a=[im(x,600) for x in o[2:5]]; S=Image.new('RGB',(1800,a[0].size[1])); [S.paste(x,(i*600,0)) for i,x in enumerate(a)]; S.save(L+'../rel_head.jpg',quality=88)
