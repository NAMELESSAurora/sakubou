import numpy as np
from PIL import Image, ImageDraw, ImageFont
import os; W=os.path.dirname(os.path.abspath(__file__))+'/原图/'
def key(im):
    a=np.asarray(im.convert('RGB')).astype(float)/255; h,w,_=a.shape
    b=np.concatenate([a[:6].reshape(-1,3),a[:,:6].reshape(-1,3),a[:,-6:].reshape(-1,3)]); m=(b[:,0]-b[:,1])>.25; bg=np.median(b[m],0)
    k=(bg[0]-bg[1]); q=(a[...,0]-a[...,1])/k; al=1-np.clip((q-.10)/.72,0,1); c=(a-(1-al)[...,None]*bg)/np.maximum(al,.06)[...,None]; return np.clip(c,0,1),al
STOP=np.array([0,.16,.34,.55,.74,1.]); COL=np.array([(3,8,28),(4,24,80),(2,44,128),(12,98,200),(176,224,253),(255,255,255)])/255
def grade(c,lo,hi,mixk):
    y=(c*[.30,.52,.18]).sum(-1); y=np.clip((y-lo)/(hi-lo),0,1); g=np.stack([np.interp(y,STOP,COL[:,i]) for i in range(3)],-1); return np.clip(g*mixk+np.clip(c,0,1)*(1-mixk),0,1)
def put(c,al,p): Image.fromarray((np.dstack([c,al])*255).astype('uint8'),'RGBA').save(p)
if __name__=='__main__':
    c,a=key(Image.open(W+'m_ring4_raw.png')); print(a.shape); put(grade(c,.09,.88,.8),a,W+'m_ring.png')
    for n,o,b in (('s_long.jpg','m_long.png',(171,242,962,568)),('s_h4.jpg','m_h4.png',(210,48,924,762)),('s_h2.jpg','m_h2.png',(210,48,924,762))):
        c,a=key(Image.open(W+n).crop(b)); put(grade(c,.09,.86,.8),a,W+o)
    for n in ('n_head1','n_head2','n_long1','n_long2','n_ring'):
        i=np.asarray(Image.open(W+n+'.png').convert('RGBA')).astype(float)/255; put(grade(i[...,:3],.0,.95,.45),i[...,3],W+n+'_g.png')
    f=ImageFont.truetype('/System/Library/Fonts/Hiragino Sans GB.ttc',34); H=1330; S=Image.new('RGB',(2000,H),(46,38,58)); d=ImageDraw.Draw(S)
    def pl(n,x,y,w,h):
        i=Image.open(W+n); r=min(w/i.width,h/i.height); i=i.resize((int(i.width*r),int(i.height*r)),Image.LANCZOS); S.paste(i,(int(x+(w-i.width)/2),int(y+(h-i.height)/2)),i)
    d.text((30,20),'A  NovelAI',font=f,fill=(255,255,255)); pl('n_head2_g.png',20,75,560,560); pl('n_ring_g.png',600,75,560,560); pl('n_long2_g.png',1180,50,800,300); pl('n_long1_g.png',1180,345,800,300)
    d.line((0,658,2000,658),fill=(120,110,140),width=2)
    d.text((30,675),'B  Midjourney',font=f,fill=(255,255,255)); pl('m_h4.png',20,735,570,570); pl('m_ring.png',610,735,570,570); pl('m_long.png',1200,850,785,330)
    S.save(W+'../出图/浪_NAI和MJ对比.png')
