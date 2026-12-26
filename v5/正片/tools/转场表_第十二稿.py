# 第十二稿：拿第十一稿的全片单子，把八处通用转场换成跟场景联动的。出 build/第十二稿段/全片.txt
# 每处只重渲切点两侧：n镜号o 是前一镜的尾巴，n镜号i 是后一镜的开头；跟旧段接的地方内容一样，溶四帧。
import glob,os
R=os.path.dirname(os.path.abspath(__file__))+'/../build/'; D=R+'第十二稿段/'
# 切点：(前一镜, 尾巴从哪帧起, 后一镜, 开头到哪帧止, 切点上溶几帧)
T={7009:(203,6964,204,7072,2),7784:(206,7738,207,8000,2),8248:(207,8199,208,8302,2),9022:(208,8972,210,9098,3),9796:(211,9747,212,9856,2),10725:(213,10629,214,10815,2),11500:(None,0,80,11577,2),11732:(32,11690,216,11768,2),12119:(216,12070,217,12164,2)}
o=[l for l in open(R+'第十一稿段/全片.txt').read().strip().split('\n')]
segs=[l for l in o if not l.startswith('cut')]; cuts=[l.split() for l in o if l.startswith('cut')]; miss=[]
def seg(name,i,f):
    g=[p for p in glob.glob(D+'s%d_*.mp4'%i) if int(p.split('_')[-2])<=f<int(p.split('_')[-2])+int(p.split('_')[-1][:-4])]
    if g: segs.append('seg %s %s %d'%(name,g[0],int(g[0].split('_')[-2])))
    else: miss.append((i,f))
out=[]
for c in cuts:
    a,b=int(c[2]),int(c[3]); tr=c[4:]; n=c[1]; body=[a,b]; head=tail=None
    if a in T: _,_,i,e,k=T[a]; seg('n%di'%i,i,a); head=(a,min(e,b)); tr=['diss',str(k),str(k)]
    if b in T and T[b][0]: i,s,_,_,_=T[b]; seg('n%do'%i,i,s); tail=(s,b)
    if head: out.append(['cut','n%di'%i if False else 'n%di'%T[a][2],*map(str,head),*tr]); body[0]=head[1]; tr=['diss','0','3' if a==7009 else '4']
    if tail: body[1]=tail[0]
    if body[0]<body[1]: out.append(['cut',n,str(body[0]),str(body[1]),*tr])
    if tail: out.append(['cut','n%do'%T[b][0],*map(str,tail),'diss','0','4'])
open(D+'全片.txt','w').write('\n'.join(segs+[' '.join(c) for c in out])+'\n')
bad=[(x[1],x[3],y[1],y[2]) for x,y in zip(out,out[1:]) if x[3]!=y[2]]; print(len(out),'刀',out[0][2],out[-1][3],'断口',bad,'缺段',miss)
