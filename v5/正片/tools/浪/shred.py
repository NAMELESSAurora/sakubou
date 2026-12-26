from key import *
import os; O=os.path.dirname(os.path.abspath(__file__))+'/出图/'; os.makedirs(O,exist_ok=True)
c,a=key(Image.open(W+'col1.png')); a=np.clip((a-.2)/.65,0,1); g=grade(c,.09,.80,.8); im=Image.new('RGB',(780,260),(46,38,58))
for n,(x0,y0,x1,y1) in enumerate(((604,250,722,404),(326,180,414,304),(66,640,178,744))):
    A=a[y0:y1,x0:x1].copy(); h,w=A.shape; Y,X=np.mgrid[0:h,0:w]; X=X/w; Y=Y/h
    if n<2: A*=np.clip((1-Y-.04-.10*np.abs(np.sin(X*23)))/.10,0,1)*np.clip(np.minimum(X,1-X)/.05,0,1)     # 下端撕成尖的
    else: A*=np.clip((1-X-.03-.10*np.abs(np.sin(Y*19)))/.10,0,1)*np.clip((1-Y)/.06,0,1)
    p=np.dstack([g[y0:y1,x0:x1],A]); P=Image.fromarray((p*255).astype('uint8'),'RGBA'); k=330/max(P.size); P=P.resize((int(w*k),int(h*k)),Image.LANCZOS); q=Image.new('RGBA',(384,384)); q.paste(P,((384-P.width)//2,(384-P.height)//2)); q.save(O+'i_nks%d.png'%n); im.paste(q.resize((256,256)),(n*260,0),q.resize((256,256)))
im.save(W+'shred.png')
