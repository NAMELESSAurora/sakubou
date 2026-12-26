from key import *
import os; O=os.path.dirname(os.path.abspath(__file__))+'/出图/'; os.makedirs(O,exist_ok=True)
def out(c,a,n):
    al=np.clip(a,0,1); Image.fromarray((np.clip(np.dstack([c,al]),0,1)*255+.5).astype('uint8'),'RGBA').save(O+n+'.png')
def sq(c,a,box,n,S=768,pad=.05):   # 裁出来放进方图，长边占满（四周留一点空）
    x0,y0,x1,y1=box; p=Image.fromarray((np.dstack([c*1,a])[y0:y1,x0:x1]*255).astype('uint8'),'RGBA'); w,h=p.size; k=S*(1-2*pad)/max(w,h); P=np.asarray(p).astype(float)/255; P[...,:3]*=P[...,3:]; ch=[np.asarray(Image.fromarray(P[...,i].astype('float32')).resize((int(w*k),int(h*k)),Image.LANCZOS)) for i in range(4)]
    q=np.zeros((S,S,4)); H,Wd=ch[0].shape; X=(S-Wd)//2; Y=S-int(S*pad)-H; q[Y:Y+H,X:X+Wd]=np.dstack(ch); A=np.clip(q[...,3],0,1); C=np.where(A[...,None]>.02,q[...,:3]/np.maximum(A[...,None],.02),0); out(C,A,n); return X/S,Y/S,Wd/S,H/S
if __name__=='__main__':
    res=[]
    c,a=key(Image.open(W+'crown1.png')); a=np.clip((a-.2)/.65,0,1); g=grade(c,.09,.80,.80); h,w=a.shape; print('水冠',w,h)
    Y,X=np.mgrid[0:h,0:w]; y=Y/h; x=X/w
    # 两头修成尖的、碎的，别露出图边的直切口
    e=np.minimum(x,1-x); n=.5+.5*np.sin(y*60+np.sin(y*17)*3); a=a*np.clip((e-.012-.05*n)/.02,0,1)
    # 前后分开：洞的中线以下、外圈是前半，其余是后半
    cy=.655; m=np.clip((y-(cy+.012*np.sin(x*40)))/.02,0,1); hole=((x-.475)/.135)**2+((y-.665)/.115)**2
    fr=a*m; bk=a*np.clip(1.0-0*m,0,1)
    print(sq(g,fr,(0,0,w,h),'i_nkf')); print(sq(g,bk,(0,0,w,h),'i_nkb'))
    c,a=key(Image.open(W+'col1.png')); a=np.clip((a-.2)/.65,0,1); g=grade(c,.09,.82,.80); print('水柱',a.shape); print(sq(g,a,(0,0,a.shape[1],a.shape[0]),'i_nkc'))
    im=Image.new('RGB',(1800,600),(46,38,58))
    for i,n in enumerate(('i_nkb','i_nkf','i_nkc')):
        p=Image.open(O+n+'.png').resize((600,600),Image.LANCZOS); im.paste(p,(i*600,0),p)
    im.save(W+'crown.png')
