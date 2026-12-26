"""《朔望》试拍的原创音效：灯亮的铃音、月门的弧光、街道折起的低鸣、升起后的和声。纯合成，无采样。"""
import math, random, struct, sys, wave
SR=48000; N=SR*10; L=[0.0]*N; R=[0.0]*N; random.seed(3)
def add(t,dur,f,amp,pan=0.,att=.005,dec=3.,harm=((1,1.),),glide=0.):
    a=int(t*SR); n=min(int(dur*SR),N-a); gl=amp*(1-max(pan,0)); gr=amp*(1+min(pan,0))
    for h,k in harm:
        ph=0.; w=2*math.pi*f*h/SR
        for i in range(n):
            x=i/SR; ph+=w*(1+glide*x); e=min(x/att,1.)*math.exp(-dec*x)*min((n-i)/2400,1.); s=math.sin(ph)*e*k; L[a+i]+=s*gl; R[a+i]+=s*gr
BELL=((1,1.),(2.76,.32),(5.4,.12)); PENT=[587.33,659.25,783.99,880.,1046.5]
for i in range(11): add(.5*i,1.5,PENT[(i*3)%5]*(2 if i%4==3 else 1),.085,(-1)**i*.45,.003,3.4,BELL)
for f in (293.66,440.,587.33): add(1.4,3.2,f,.035,0,.9,.5,((1,1.),(2,.3)),.012)
for t,f in ((4.0,55.),(4.38,49.),(4.76,43.65)): add(t,2.6,f,.26,0,.02,1.5,((1,1.),(2,.35)),.05); add(t,.25,150.,.16,0,.002,18.)
for f,p in ((146.83,0),(220.,-.3),(293.66,.3),(369.99,-.5),(440.,.5),(659.25,0)): add(6.2,3.8,f,.05,p,1.6,.10,((1,1.),(2,.22),(3,.08)))
for i,t in enumerate((7.0,7.25,7.5,7.75,8.0,8.5,9.0)): add(t,1.8,PENT[i%5]*2,.05,(-1)**i*.6,.003,2.6,BELL)
lp=0.; bp=0.
for i in range(N):   # 雨后水声与街道升起的风
    t=i/SR; e=.012+.075*math.exp(-((t-6.6)/1.5)**2); c=.02+.10*math.exp(-((t-7.0)/1.3)**2); lp+=c*(random.uniform(-1,1)-lp); L[i]+=lp*e*3; R[i]+=lp*e*3
d=int(.23*SR)
for i in range(d,N): a,b=L[i-d],R[i-d]; L[i]+=b*.30; R[i]+=a*.30
pk=max(max(map(abs,L)),max(map(abs,R))); g=.82/pk
with wave.open(sys.argv[1],'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); o=bytearray()
    for i in range(N): f=min(1.,(N-i)/(SR*.35)); o+=struct.pack('<hh',int(math.tanh(L[i]*g)*32000*f),int(math.tanh(R[i]*g)*32000*f))
    w.writeframes(bytes(o))
