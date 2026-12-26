import sys,zipfile,os,re
z=zipfile.ZipFile(sys.argv[1]); d=sys.argv[2]
for i,n in enumerate(z.infolist()):
    b=os.path.basename(n.filename); e=os.path.splitext(b)[1].lower()
    if n.is_dir() or e not in('.png','.jpg','.jpeg','.webp') or n.file_size>4e7: print('跳过',b); continue
    s=re.sub(r'_[0-9a-f]{6,}$','',os.path.splitext(b)[0]); s=re.sub(r'[^A-Za-z0-9]+','_',s).strip('_').lower()
    o=s+e; c=1
    while os.path.exists(os.path.join(d,o)): c+=1; o='%s_v%d%s'%(s,c,e)
    open(os.path.join(d,o),'wb').write(z.read(n)); print(o,end='  ')
print()
