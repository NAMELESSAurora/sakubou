#!/usr/bin/env python3
"""剪辑表_展开.py 剪辑表.txt 输出.txt：表里写文件夹名（如 cw_5151）的行，展开成里面一小块一小块的成片，省一次重压。"""
import sys,os,re
src,out=sys.argv[1:3]; base=os.path.dirname(os.path.abspath(src)); L=[]
for l in open(src,encoding='utf8'):
    q=l.split()
    if len(q)<4 or l.startswith('#'): continue
    d=os.path.join(base,q[0])
    if not os.path.isdir(d): L.append(l.strip()); continue
    a,b=int(q[2]),int(q[3]); x=q[4] if len(q)>4 else '0'; at=a
    for f in sorted(os.listdir(d)):
        m=re.fullmatch(r'f(\d+)_(\d+)\.mp4',f)
        if not m: continue
        s,n=int(m[1]),int(m[2])
        if s+n<=a or s>=b: continue
        if max(s,a)!=at: sys.exit(f'{q[0]} 缺帧：要 {at}，下一块从 {s} 开始')
        e=min(b,s+n); L.append(f'{q[0]}/{f} {s} {at} {e} {x if at==a else 0}'); at=e
    if at!=b: sys.exit(f'{q[0]} 只到 {at}，要 {b}')
open(out,'w',encoding='utf8').write('\n'.join(L)+'\n'); print(len(L),'段')
