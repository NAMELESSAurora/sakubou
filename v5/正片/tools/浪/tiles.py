import sys; import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from key import *
from unw import samp
import os; O=os.path.dirname(os.path.abspath(__file__))+'/出图/'; os.makedirs(O,exist_ok=True); import os; os.makedirs(O,exist_ok=True)
def save(o,p):   # o 预乘
    a=np.clip(o[...,3:],0,1); c=np.where(a>.02,o[...,:3]/np.maximum(a,.02),0); Image.fromarray((np.clip(np.dstack([c,a]),0,1)*255+.5).astype('uint8'),'RGBA').save(p)
def load(n):
    c,a=key(Image.open(W+n)); g=grade(c,.09,.87,.82); return np.dstack([g*a[...,None],a])
def edges(al,cx,cy,R,n=720):   # 每个角度上水带里外两条边在哪（半径），磨平，拉直用
    r=np.linspace(.25,1.02,400)*R; th=np.linspace(0,2*np.pi,n,endpoint=False); T,Q=np.meshgrid(th,r); v=samp(al[...,None],cx+Q*np.cos(T),cy+Q*np.sin(T))[...,0]>.5
    i0=np.array([np.nonzero(v[:,k])[0].min() for k in range(n)]); i1=np.array([np.nonzero(v[:,k])[0].max() for k in range(n)])
    def sm(x,s): k=np.exp(-.5*(np.arange(-3*s,3*s+1)/s)**2); k/=k.sum(); return np.convolve(np.concatenate([x[-3*s:],x,x[:3*s]]),k,'valid')
    return sm(r[i0],26),sm(r[i1],26)
def strip(n,NT,N=512,shift=0.):   # 展开成 NT 张方图，首尾相接。上下各留 14% 给爪子和水点
    p=load(n); al=p[...,3]; ys,xs=np.nonzero(al>.5); R=max(xs.max()-xs.min(),ys.max()-ys.min())/2; cx,cy=(xs.min()+xs.max())/2,(ys.min()+ys.max())/2
    e0,e1=edges(al,cx,cy,R); W0=NT*N; th=(np.arange(W0)/W0+shift)%1; k=np.arange(721)/720; e0=np.interp(th,k,np.append(e0,e0[0])); e1=np.interp(th,k,np.append(e1,e1[0]))
    # 一半拉直：宽窄还留着一点起伏
    m0,m1=e0.mean(),e1.mean(); e0=e0*.6+m0*.4; e1=e1*.6+m1*.4
    y=np.linspace(1.17,-.17,N)[:,None]; q=e0+(e1-e0)*y; T=th*2*np.pi; o=samp(p,cx+q*np.cos(T),cy+q*np.sin(T)); inb=(q<1.03*R)[...,None]; o=o*inb
    f=np.clip(np.minimum(np.arange(N),np.arange(N)[::-1])/10,0,1)[:,None,None]; o=o*f; print(n,'周长/宽 %.2f'%(np.pi*(m0+m1)/((m1-m0)*1.34)),'宽',(m1-m0)); return o
if __name__=='__main__':
    s1=strip('m_ring2_raw.png',4); s2=strip('m_ring4_raw.png',5)
    for t,s,n in (('a',s1,4),('b',s2,5)):
        for k in range(n): save(s[:,k*512:(k+1)*512],O+'i_nm%s%d.png'%(t,k))
    im=[]
    for s in (s1,s2):
        bg=np.array([46,38,58])/255; v=s[...,:3]+bg*(1-s[...,3:]); v=np.concatenate([v,v[:,:512]],1); im.append(np.asarray(Image.fromarray((np.clip(v,0,1)*255).astype('uint8')).resize((2400,int(512*2400/v.shape[1])),Image.LANCZOS)))
    Image.fromarray(np.concatenate(im,0)).save(W+'tiles.png')
