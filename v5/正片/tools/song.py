#!/usr/bin/python3
# song.py 结束秒 渐弱起点 输出.wav：从整首歌里取开头到这一秒，末尾渐弱（给分段预览配歌用）
import sys,wave,array,glob,os
end,fa,out=float(sys.argv[1]),float(sys.argv[2]),sys.argv[3]
src=os.path.expanduser('~/Downloads/水曜日のカンパネラ - かぐや姫.wav')
if not os.path.exists(src): src=[p for p in glob.glob(os.path.expanduser('~/Downloads/*.wav')) if 'か' in p][0]
w=wave.open(src); r,c=w.getframerate(),w.getnchannels(); assert w.getsampwidth()==2
n=int(end*r); a=array.array('h',w.readframes(n)); i0=int(fa*r)
for i in range(i0,len(a)//c):
    k=max(0.0,1-(i-i0)/(n-i0)); k*=k
    for j in range(c): a[i*c+j]=int(a[i*c+j]*k)
o=wave.open(out,'w'); o.setnchannels(c); o.setsampwidth(2); o.setframerate(r); o.writeframes(a.tobytes()); print(out,len(a)//c/r,'秒')
