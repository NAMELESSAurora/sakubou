import zipfile,sys,re,os
z=zipfile.ZipFile(sys.argv[1]); out=sys.argv[2]; n=0; seen=set()
for i in z.infolist():
    m=re.search(r'_([0-9a-f]{8})\.(png|jpg)$',i.filename)
    if not m or i.is_dir() or i.file_size>40_000_000: print('跳过',repr(i.filename)); continue
    k=m.group(1)+'.'+m.group(2); assert k not in seen; seen.add(k)
    d=z.read(i); assert d[:8]==b'\x89PNG\r\n\x1a\n' or d[:2]==b'\xff\xd8'
    open(os.path.join(out,k),'wb').write(d); n+=1
print(n,'个')
