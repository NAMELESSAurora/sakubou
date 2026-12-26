# 转场表.py 各镜目录 起点帧表 帧率 宽 高 出单子 [片尾段路径 片尾第一帧] [前段路径 前段第一帧]
# 起点帧表是 film cuts 的输出（60 帧下的数）。一行一个切点：进来的那一镜、花样、切点前几帧、切点后几帧（都按 60 帧写）、参数
import sys,os,re,glob
T='''
1  ripple 14 24 .5 .6
2  iris 10 20 .5 .5 .16
3  whip 8 10 0 .55
4  spin 9 12 .5 .5 1.1
5  zoom 8 12 .5 .45 .8
6  whip 9 11 0 -.6
7  whip 9 12 0 .6
8  zoom 8 12 .5 .55 1
9  whip 9 11 -.6 0
10 curl 16 28 .5 .5 .12
14 whip 8 10 .6 0
11 block 14 22 1 0 16
12 zoom 8 11 .62 .5 .8
13 whip 8 10 .55 0
19 zoom 7 11 .5 .5 1.1
20 whip 6 9 .6 0
21 whip 6 9 -.6 0
22 zoom 7 13 .5 .5 -1
15 ripple 14 22 .5 .55
16 whip 8 10 -.55 0
61 slash 10 18 .5 .5 -.35
62 zoom 9 11 .5 .4 1.1
63 spin 9 12 .5 .5 1.4
64 whip 10 12 0 -.75
52 ripple 14 24 .5 .6
53 zoom 7 11 .45 .5 1
54 slash 9 18 .5 .5 .42
55 whip 9 11 0 .6
56 luma 12 16
57 whip 8 11 .6 0
100 zoom 12 14 .5 .35 1.3
101 whip 9 11 0 .6
102 zoom 9 12 .5 .4 .9
103 whip 4 6 0 .5
104 zoom 9 12 .5 .5 -.9
105 diss 16 18
80 zoom 6 10 .5 .5 .8
32 iris 6 16 .5 .5 .02
81 zoom 9 12 .6 .5 1.1
33 whip 9 13 -.6 0
140 iris 6 12 .5 .5 .02
141 push 7 9 0 1
142 push 7 9 0 1
143 push 7 9 0 1
82 block 12 22 0 1 16
34 spin 10 14 .5 .5 1.6
35 luma 12 18
'''
D,CF,fps,W,H,OUT=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5]),sys.argv[6]; D=os.path.abspath(D)
k=60//fps; cuts=[(int(a),int(b)) for a,b in (l.split() for l in open(CF) if re.match(r'^\d+ \d+$',l))]; tr={}
for l in T.strip().split('\n'):
    q=l.split(); tr[int(q[0])]=(q[1],int(q[2]),int(q[3]),q[4:])
def fr(n): return -(-n//k)
# 顺手写出每镜前后要多渲几帧（多留 2 帧余量）
if '--hds' in sys.argv:
    p=sys.argv[sys.argv.index('--hds')+1]
    with open(p,'w') as h:
        for j,(i,a) in enumerate(cuts):
            t=tr.get(i); n=tr.get(cuts[j+1][0]) if j+1<len(cuts) else None
            h.write(f"{i} {(t[1] if t else 0)//k+2} {(n[2] if n else 0)//k+2}\n")
    sys.exit()
o=[f'size {fps} {W} {H}']; seg={}
for f in glob.glob(D+'/s*_*_*.mp4'):
    i,a,n=os.path.basename(f)[1:-4].split('_'); seg[int(i)]=(f,int(a),int(n))
ex=sys.argv[7:]; first=5151
body=[]
if len(ex)>3: o.append(f'seg front {ex[2]} {ex[3]}'); body.append(f'cut front {fr(first-24)} {fr(first)}')
if len(ex)>1: seg[36]=(ex[0],int(ex[1]),99999)
for j,(i,a) in enumerate(cuts):
    if i not in seg: print('缺镜',i); continue
    p,f0,n=seg[i]; o.append(f'seg s{i} {p} {f0}'); b=fr(cuts[j+1][1]) if j+1<len(cuts) else (14646//k if len(ex)>1 else fr(a))
    t=tr.get(i); s=f'cut s{i} {fr(a)} {b}'
    if t and (body): s+=f' {t[0]} {max(1,round(t[1]/k))} {max(1,round(t[2]/k))} '+' '.join(t[3])
    if b>fr(a): body.append(s)
open(OUT,'w').write('\n'.join(o+body)+'\n'); print(len(body),'段')
