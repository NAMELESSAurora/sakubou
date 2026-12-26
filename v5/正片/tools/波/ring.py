# 月相波的纹样图：MJ 出的五张圆环（lyr/波/ring_*.png）→ 居中、转成极坐标、放大收边，叠成一张 lyr/波/rings.png
# 横是绕一圈的角度，竖是离圆心的远近（0 = 图里半径 0，1 = 图的内切圆边）。R 亮度（线条），G 浮雕高低（糊过的亮度，用来算反光）
import numpy as np, sys
from PIL import Image, ImageFilter
D='lyr/波/'; L=['hoshi0','nami0','hana3','usagi0','mochi1']; A,Rr=4096,1024
def bil(g,x,y):
    x=np.clip(x,0,g.shape[1]-1.001); y=np.clip(y,0,g.shape[0]-1.001); i=x.astype(int); j=y.astype(int); a=x-i; b=y-j
    return (g[j,i]*(1-a)+g[j,i+1]*a)*(1-b)+(g[j+1,i]*(1-a)+g[j+1,i+1]*a)*b
out=[]; info=[]
for n in L:
    im=Image.open(D+'ring_%s.png'%n).convert('RGB'); g=np.asarray(im).astype(np.float32)/255; g=g.max(2)*.6+(g@np.array([.3,.59,.11],np.float32))*.4
    # 圆心：外缘拟合。每个方向最外的亮点取高分位，最小二乘定圆
    h,w=g.shape; yy,xx=np.mgrid[0:h,0:w]; c=np.array([w/2,h/2]);
    for it in range(4):
        r=np.hypot(xx-c[0],yy-c[1]); an=((np.arctan2(yy-c[1],xx-c[0])+np.pi)/(2*np.pi)*48).astype(int)%48; m=g>.32; P=[]
        for k in range(48):
            q=(an==k)&m
            if q.sum()<20: continue
            P.append((k,np.percentile(r[q],97)))
        k=np.array([p[0] for p in P]); R=np.array([p[1] for p in P]); t=(k+.5)/48*2*np.pi-np.pi; M=np.stack([np.ones_like(t),np.cos(t),np.sin(t)],1); s=np.linalg.lstsq(M,R,rcond=None)[0]; c=c+s[1:]
    big=im.convert('RGB').resize((4096,4096),Image.LANCZOS); G=np.asarray(big).astype(np.float32)/255; G=G.max(2)*.6+(G@np.array([.3,.59,.11],np.float32))*.4
    bg=np.percentile(G,30); G=np.clip((G-bg-.035)/(.86-bg),0,1)
    k=4096/w; R1=min(c[0],c[1],w-c[0],h-c[1])*k-2
    rr=(np.arange(Rr)+.5)/Rr*R1; aa=(np.arange(A)+.5)/A*2*np.pi; X=c[0]*k+rr[:,None]*np.cos(aa)[None]; Y=c[1]*k+rr[:,None]*np.sin(aa)[None]
    # 角方向在外圈采样密度比图低，先轻糊防锯齿
    g2=np.asarray(Image.fromarray((G*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1))).astype(np.float32)/255
    p=bil(g2,X,Y); b=np.asarray(Image.fromarray((np.clip(p,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))).astype(np.float32)/255
    p=np.clip(p+(p-b)*.9,0,1); hgt=np.asarray(Image.fromarray((np.clip(p,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))).astype(np.float32)/255
    if n=='usagi0': # 六只兔子方向不一：取朝同一边跑的两只那一段（三分之一圈）重复三遍，接缝处羽化
        s0=-int(28/1725*A); T=A//3; F=48; p=np.roll(p,-s0,1); q=p[:,:T].copy(); w0=np.linspace(0,1,F,dtype=np.float32)[None]; q[:,:F]=q[:,:F]*w0+p[:,T:T+F]*(1-w0)*np.linspace(1,0,F,dtype=np.float32)[None]; e=np.linspace(1,.0,F,dtype=np.float32)[None]; q[:,-F:]*=np.maximum(e,0); p=np.concatenate([q,q,q,q[:,:A-3*T]],1); hgt=np.asarray(Image.fromarray((np.clip(p,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))).astype(np.float32)/255
    prof=p.mean(1); on=np.where(prof>.03)[0]; info.append((n,c.round(1).tolist(),round(on[0]/Rr,3),round(on[-1]/Rr,3),round(float(p.mean()),3))); out.append(np.stack([p,hgt,np.zeros_like(p)],2))
S=np.concatenate(out,0); Image.fromarray((S*255).astype(np.uint8)).save(D+'rings.png'); [print(i) for i in info]
if len(sys.argv)>1: Image.fromarray((S[:,:,0]*255).astype(np.uint8)).resize((2048,2560),Image.LANCZOS).save(sys.argv[1],quality=90)
