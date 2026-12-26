import sys; import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from key import *
def samp(a,x,y):
    h,w=a.shape[:2]; x=np.clip(x,0,w-1.001); y=np.clip(y,0,h-1.001); i=x.astype(int); j=y.astype(int); f=(x-i)[...,None]; g=(y-j)[...,None]
    return (a[j,i]*(1-f)+a[j,i+1]*f)*(1-g)+(a[j+1,i]*(1-f)+a[j+1,i+1]*f)*g
def unwrap(p,W0,H0,r0,r1,ccw):
    a=np.asarray(Image.open(p).convert('RGBA')).astype(float)/255; a[...,:3]*=a[...,3:]; al=a[...,3]; ys,xs=np.nonzero(al>.5); cx,cy=(xs.min()+xs.max())/2,(ys.min()+ys.max())/2; R=max(xs.max()-xs.min(),ys.max()-ys.min())/2
    th=np.linspace(0,2*np.pi,W0,endpoint=False)*(-1 if ccw else 1); r=np.linspace(r1,r0,H0)*R; T,Q=np.meshgrid(th,r); o=samp(a,cx+Q*np.cos(T),cy+Q*np.sin(T)); print(p[-14:],'中心',cx,cy,'半径',R); return o
if __name__=='__main__':
    c,a=key(Image.open(W+'m_ring2_raw.png')); put(grade(c,.09,.88,.8),a,W+'m_ring2.png')
    im=Image.new('RGB',(2400,1400),(46,38,58)); y=0
    for n,cc in (('m_ring.png',False),('m_ring2.png',False),('n_ring_g.png',False)):
        o=unwrap(W+n,2400,440,.30,1.06,cc); bg=np.array([46,38,58])/255; v=o[...,:3]+bg*(1-o[...,3:]); im.paste(Image.fromarray((np.clip(v,0,1)*255).astype('uint8')),(0,y)); y+=460
    im.save(W+'unw.png')
