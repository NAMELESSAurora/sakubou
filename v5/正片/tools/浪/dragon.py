import sys; import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tiles import *
from parts import vn
def sm1(x,s): k=np.exp(-.5*(np.arange(-3*s,3*s+1)/s)**2); k/=k.sum(); return np.convolve(np.r_[np.full(3*s,x[0]),x,np.full(3*s,x[-1])],k,'valid')
def body(al):   # 每一列水身的上下边
    h,w=al.shape; t=np.zeros(w); b=np.zeros(w)
    for x in range(w):
        v=al[:,x]>.5; r=np.flatnonzero(np.diff(np.r_[0,v.astype(int),0])); 
        if len(r)==0: t[x]=t[x-1]; b[x]=b[x-1]; continue
        L=r[1::2]-r[::2]; k=np.flatnonzero(L>h*.05); k=k[-1] if len(k) else np.argmax(L); t[x]=r[2*k]; b[x]=r[2*k+1]
    return t,b
INFO=[]
def bake(i,x0,x1,lo=.09,hi=.80):
    c,a=key(Image.open(W+'d%d.png'%i)); a=np.clip((a-.25)/.6,0,1); g=grade(c,lo,hi,.80); p=np.dstack([g*a[...,None],a]); h,w=a.shape; t,b=body(a); yc=sm1((t+b)/2,int(w*.018)); wd=sm1(b-t,int(w*.018)); X0,X1=int(x0*w),int(x1*w)
    N=512; u=(np.arange(2*N)+.5)/(2*N); xs=X0+u*(w-1-X0); q=np.interp(np.minimum(xs,X1),np.arange(w),yc); v=(np.arange(N)+.5)/N; y=q[None,:]+(v[:,None]-.78)*h; x=np.repeat(xs[None,:],N,0); ins=(y>=0)&(y<h-1)&(x<w-1); o=samp(p,x,np.clip(y,0,h-1.01))*ins[...,None]
    # 左边：一缕一缕的飞白
    U,V=np.meshgrid(u,v); st=vn(V*46+3*i,U*2.2)*.55+vn(V*19,U*1.3+5*i)*.45; j=.015+.30*st; m=np.clip((U-j)/.006,0,1); o=o*m[...,None]
    f=np.clip(np.minimum(np.arange(N),np.arange(N)[::-1])/6,0,1)[:,None,None]; o=o*f*np.clip((1-U)/.006,0,1)[...,None]
    for k in range(2): save(o[:,k*N:(k+1)*N],O+'i_nd%d%d.png'%(i,k))
    INFO.append((i,w,h,'颈宽/图高 %.3f'%(wd[int((x0+.14)*w)]/h),'图宽高比 %.3f'%((w-X0)/h))); return o
if __name__=='__main__':
    im=[]
    for i,(x0,x1) in enumerate(((.40,.63),(.36,.62),(.36,.66),(.36,.62))):
        o=bake(i,x0,x1); bg=np.array([46,38,58])/255; v=o[...,:3]+bg*(1-o[...,3:]); im.append((np.clip(v,0,1)*255).astype('uint8'))
    print(*INFO,sep='\n'); a=np.concatenate([np.concatenate(im[:2],1),np.concatenate(im[2:],1)],0); Image.fromarray(a).resize((1600,800),Image.LANCZOS).save(W+'dragon.png')
