#!/usr/bin/env python3
"""第十三稿合成.py 段目录 宽 高 → 段目录/前段.txt（filmcut2 用）和 段目录/全片.txt（fx11 用）。
段目录里是 第十三稿渲染.sh 渲出来的文件夹：前段每个场景一个，后段每镜一个 s镜号_起帧。先查缺不缺帧，缺了就报。"""
import sys,os,re
D,W,H=os.path.abspath(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3])
FR=[('moon',0,972),('ink',972,303),('hit',1266,118),('soil',1372,166),('dig',1532,524),('rise',2040,1208),('mat',3150,98),('lake',3180,322),('wf',3494,1657),('mend',13048,1598)]
BK=[(201,5135,654,'nest 2 20 .46 .56 .05 .1',5151),(202,5756,660,'nest 13 17 .5 .655 .07 -.05',5771),(203,6372,652,'ripple 16 24 .5 .62',6390),(204,6996,290,'diss 2 2',7009),(205,7274,206,'diss 6 6',7280),(206,7468,331,'diss 4 4',7474),(207,7774,490,'diss 2 2',7784),(208,8236,808,'diss 9 9',8248),(210,9008,339,'diss 3 3',9022),(211,9319,492,'nest 12 13 .5 .349 .086 .056',9332),(212,9783,347,'diss 10 10',9796),(213,10088,655,'nest 16 22 .498 .5 .303 .07',10106),(214,10711,636,'diss 2 2',10725),(31,11343,169,'',11345),(80,11492,103,'diss 2 2',11500),(32,11569,177,'iris 6 16 .5 .5 .02',11577),(216,11721,414,'diss 2 2',11732),(217,12106,190,'diss 2 2',12119),(218,12258,154,'nest 14 20 .5 .5 .26 .62',12274),(219,12374,154,'nest 14 20 .5 .5 .36 .45',12390),(220,12490,154,'nest 14 20 .5 .5 .44 .28',12506),(221,12606,158,'nest 14 20 .5 .5 .41 .45',12622),(35,12720,330,'nest 16 24 .5 .51 .47 .53',12738)]
if '--segs' in sys.argv: # 给渲染脚本用：cw、ca 两组要渲哪些镜
    ca={213,214,31,80,32,216,217}
    for g in ('cw','ca'): print(g,','.join(f'{i}:{a}:{a+n}' for i,a,n,_,_ in BK if (i in ca)==(g=='ca')))
    sys.exit()
bad=[]
def chk(name,a,n):
    d=f'{D}/{name}'; at=a
    if not os.path.isdir(d): bad.append(f'{name} 没有'); return []
    F={int(m[1]):(int(m[2]),f) for f in os.listdir(d) if (m:=re.fullmatch(r'f(\d+)_(\d+)\.mp4',f))}; o=[]
    while at<a+n:
        if at not in F: bad.append(f'{name} 缺 {at}'); return o
        o.append((at,F[at][0],F[at][1])); at+=F[at][0]
    return o
if '--miss' in sys.argv: # 某一组还有几镜没渲齐
    ca={213,214,31,80,32,216,217}; g=sys.argv[sys.argv.index('--miss')+1]; [chk(f's{i}_{a:05d}',a,n) for i,a,n,_,_ in BK if (i in ca)==(g=='ca')]; print(len(bad)); sys.exit()
C={n:chk(n,a,k) for n,a,k in FR}; C['rise旧竹']=chk('rise旧竹',2760,48); [chk(f's{i}_{a:05d}',a,n) for i,a,n,_,_ in BK]
if bad: print('\n'.join(bad)); sys.exit(1)
# 前段：段 用哪几帧 溶几帧。抠像那一小段要跟着 rise 一起给，rise 从 3150 起单列
CUT=[('moon',0,972,0),('ink',972,1275,0),('hit',1266,1384,8),('soil',1374,1538,9),('dig',1532,2056,6),('rise',2042,3248,14),('lake',3180,3502,24),('wf',3502,5151,0)]
L=[]; import subprocess
def one(n): # rise 和它的抠像要各是一个整文件，合成的时候才对得上
    t=f'{D}/{n}.mp4'; fs=[f'{D}/{n}/{f}' for _,_,f in C[n]]
    if not os.path.exists(t) or os.path.getmtime(t)<max(map(os.path.getmtime,fs)): subprocess.run([os.path.dirname(os.path.abspath(__file__))+'/../build/reel',t,*fs],check=True)
for n,a,b,x in CUT:
    if n=='rise': # 竹身 46.2 秒从实心换成透光的薄壁：前半接一小段还没换的（rise旧竹，WLT=99 渲的 2760–2808），36 帧溶过去，竹子是慢慢透亮的
        one('rise'); one('mat'); t=f'{D}/rise前.mp4'; fs=[f'{D}/rise/{f}' for s,k,f in C['rise'] if s+k<=2760]+[f'{D}/rise旧竹/{f}' for _,_,f in C['rise旧竹']]
        if sum(k for s,k,_ in C['rise'] if s+k<=2760)!=720: sys.exit('rise 在 2760 没有断开的小段')
        if not os.path.exists(t) or os.path.getmtime(t)<max(map(os.path.getmtime,fs)): subprocess.run([os.path.dirname(os.path.abspath(__file__))+'/../build/reel',t,*fs],check=True)
        L.append(f'rise前.mp4 2040 {a} 2808 {x}'); L.append(f'rise.mp4 2040 2771 {b} 36 mat.mp4 3150'); continue
    at=a
    for s,k,f in C[n]:
        if s+k<=a or s>=b: continue
        e=min(b,s+k); L.append(f'{n}/{f} {s} {at} {e} {x if at==a else 0}'); at=e
    if at!=b: sys.exit(f'{n} 只到 {at}，要 {b}')
open(f'{D}/前段.txt','w',encoding='utf8').write('\n'.join(L)+'\n')
o=[f'size 60 {W} {H}',f'seg front {D}/前段_无声.mp4 0']+[f'seg s{i} {D}/s{i}_{a:05d} {a}' for i,a,_,_,_ in BK]+[f'seg s36 {D}/mend 13048','cut front 0 5151']
ed=[c for *_,c in BK]+[13049]
for k,(i,_,_,fx,c) in enumerate(BK): o.append(f'cut s{i} {c} {ed[k+1]} {fx}'.strip())
o.append('cut s36 13049 14646 diss 1 22'); open(f'{D}/全片.txt','w',encoding='utf8').write('\n'.join(o)+'\n'); print('齐了',len(L),len(o))
