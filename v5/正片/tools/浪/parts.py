import sys; import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tiles import *
def vn(x,y):
    h=lambda i,j:np.modf(np.abs(np.sin(i*127.1+j*311.7)*43758.5453))[0]; i=np.floor(x);j=np.floor(y);f=x-i;g=y-j;f=f*f*(3-2*f);g=g*g*(3-2*g); return (h(i,j)*(1-f)+h(i+1,j)*f)*(1-g)+(h(i,j+1)*(1-f)+h(i+1,j+1)*f)*g
def pad(o,k,ax=0.,ay=0.):   # 缩到 k，四周留空
    n=o.shape[0]; O=np.zeros_like(o); y,x=np.mgrid[0:n,0:n]; X=(x/n-.5-ax)/k+.5; Y=(y/n-.5-ay)/k+.5; m=(X>=0)&(X<.999)&(Y>=0)&(Y<.999); return samp(o,X*n,Y*n)*m[...,None]
if __name__=="__main__":
    # 浪头：左边、下边、右下角的裁口按笔触的方向磨成参差的边，下面有水带盖住
    h=load('m_h4_raw.png'); n=h.shape[0]; y,x=np.mgrid[0:n,0:n]/n; nz=vn(x*26+y*10,y*9-x*20)*.10+vn(x*7,y*7)*.06
    d=np.minimum.reduce([x-.012-nz*.8, .985-y-nz*1.2, np.where((x>.60)&(y>.55),(.80-y-(x-.60)*.62)-nz*.6,9.)]); m=np.clip(d/.012,0,1); h=h*m[...,None]; h=np.clip(h,0,1)
    save(pad(h,.94),O+'i_nmh.png')
    save(pad(load('m_ring4_raw.png'),.96),O+'i_nmr.png')
    v=Image.new('RGBA',(1024,512),(46,38,58,255))
    for i,q in enumerate(('i_nmh','i_nmr')): p=Image.open(O+q+'.png').resize((512,512)); v.alpha_composite(p,(i*512,0))
    v.save(W+'parts.png')
