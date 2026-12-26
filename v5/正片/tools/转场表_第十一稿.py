# 转场表.py 各镜目录 起点帧表 帧率 宽 高 出单子 [片尾段路径 片尾第一帧] [前段路径 前段第一帧]
# 起点帧表是 film cuts 的输出（60 帧下的数）。一行一个切点：进来的那一镜、花样、切点前几帧、切点后几帧（都按 60 帧写）、参数
import sys,os,re,glob
T='''
201 nest 2 20 .46 .56 .05 .1
202 nest 13 17 .5 .655 .07 -.05
203 ripple 16 24 .5 .62
204 nest 12 18 .527 .205 .115 .12
205 diss 4 4
206 diss 4 4
207 zoom 8 13 .5 .5 1.1
208 spin 10 14 .5 .5 1.1
210 luma 12 20
211 nest 12 13 .5 .349 .086 .056
212 nest 12 13 .487 .475 .192 .045
213 nest 16 22 .498 .5 .303 .07
214 zoom 12 16 .5 .5 -1
80 zoom 6 10 .5 .5 .8
32 iris 6 16 .5 .5 .02
216 zoom 9 12 .6 .5 1.1
217 whip 11 14 0 .6
218 nest 14 20 .5 .5 .26 .62
219 nest 14 20 .5 .5 .36 .45
220 nest 14 20 .5 .5 .44 .28
221 nest 14 20 .5 .5 .41 .45
35 nest 16 24 .5 .51 .47 .53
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
