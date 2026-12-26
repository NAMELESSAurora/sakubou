"""《朔望》第二版音效（16 秒，120 BPM）：雨与伞面、月门弧光、过门、街道折起、画风快闪、升空和声。纯合成，无采样。"""
import math, random, struct, sys, wave
SR=48000; N=SR*16; L=[0.0]*N; R=[0.0]*N; random.seed(9)
def add(t,dur,f,amp,pan=0.,att=.005,dec=3.,harm=((1,1.),),glide=0.):
    a=int(t*SR); n=min(int(dur*SR),N-a); gl=amp*(1-max(pan,0)); gr=amp*(1+min(pan,0))
    for h,k in harm:
        ph=0.; w=2*math.pi*f*h/SR
        for i in range(n):
            x=i/SR; ph+=w*(1+glide*x); s=math.sin(ph)*min(x/att,1.)*math.exp(-dec*x)*min((n-i)/2400,1.)*k; L[a+i]+=s*gl; R[a+i]+=s*gr
def noise(t,dur,amp,pan=0.,dec=30.,c=.5):
    a=int(t*SR); y=0.
    for i in range(min(int(dur*SR),N-a)): y+=c*(random.uniform(-1,1)-y); s=y*amp*math.exp(-dec*i/SR); L[a+i]+=s*(1-max(pan,0)); R[a+i]+=s*(1+min(pan,0))
BELL=((1,1.),(2.76,.32),(5.4,.12)); P=[587.33,659.25,783.99,880.,1046.5]
for i in range(2,11): add(.5*i,1.4,P[(i*3)%5],.05,(-1)**i*.45,.003,3.4,BELL)
for f in (293.66,440.,587.33,880.): add(1.5,4.0,f,.026,0,1.4,.35,((1,1.),(2,.3)),.010)
add(5.3,2.2,73.42,.24,0,.01,1.6,((1,1.),(2,.4))); noise(5.05,1.2,.32,0,3.2,.10)
for i,f in enumerate((587.33,880.,1174.66,1760.)): add(5.3+i*.06,1.8,f,.06,(-1)**i*.5,.003,2.4,BELL)
for t,f in ((5.7,55.),(6.1,49.),(6.5,43.65)): add(t,2.4,f,.24,0,.02,1.5,((1,1.),(2,.35)),.05); add(t,.25,150.,.14,0,.002,18.)
for i,t in enumerate((8.,8.5,8.75,9.,9.125,9.25)): add(t,.16,1400.+260*i,.10,(-1)**i*.6,.001,26.,((1,1.),(1.5,.5))); add(t,.35,110.,.16,0,.002,11.); noise(t,.09,.30,(-1)**i*.4,45.,.7)
for f,p in ((73.42,0),(146.83,0),(220.,-.3),(293.66,.3),(369.99,-.5),(440.,.5),(554.37,-.2),(659.25,.2)): add(9.3,6.7,f,.044,p,2.6,.05,((1,1.),(2,.22),(3,.08)))
for i in range(12): add(9.5+.5*i,1.8,P[(i*2)%5]*(2 if i%3 else 1),.045,(-1)**i*.6,.003,2.6,BELL)
for i in range(420):   # 伞面雨点
    t=random.uniform(.3,5.9); add(t,.03,random.uniform(900,2600),.018*random.random()*min(1,(6.2-t)*1.5),random.uniform(-.8,.8),.0008,150.)
a=b=c=0.
for i in range(N):
    t=i/SR; e=.055*min(t/.8,1)*(1 if t<5.1 else max(0,1-(t-5.1)/.8)); u=random.uniform(-1,1); v=random.uniform(-1,1); a+=.42*(u-a); b+=.42*(v-b); w=.09*math.exp(-((t-7.0)/1.2)**2)+.06*math.exp(-((t-12.2)/1.9)**2); c+=.05*(u-c); L[i]+=(u-a)*e+c*w*4; R[i]+=(v-b)*e+c*w*4
d=int(.25*SR)
for i in range(d,N): x,y=L[i-d],R[i-d]; L[i]+=y*.28; R[i]+=x*.28
g=.86/max(max(map(abs,L)),max(map(abs,R)))
with wave.open(sys.argv[1],'wb') as f:
    f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); o=bytearray()
    for i in range(N): k=min(1.,(N-i)/(SR*.5)); o+=struct.pack('<hh',int(math.tanh(L[i]*g*1.2)*32000*k),int(math.tanh(R[i]*g*1.2)*32000*k))
    f.writeframes(bytes(o))
