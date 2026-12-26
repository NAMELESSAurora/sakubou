# 鲤的路线检查：每个时刻 头/中/尾 的屏幕位置、与视线夹角（90=全侧面）、弯折量
import math
def clamp(x,a=0,b=1): return max(a,min(b,x))
def io(x): t=clamp(x); return t**3*(t*(6*t-15)+10)
def ss(a,b,x): t=clamp((x-a)/(b-a)); return t*t*(3-2*t)
def mix(a,b,t): return a+(b-a)*t
C=-53.6
def eye(az,el,d): a=math.radians(az);e=math.radians(el); return (math.sin(a)*math.cos(e)*d,30+math.sin(e)*d,20-math.cos(a)*math.cos(e)*d)
def cam(t):
    up=io((t-14.4)/7.2); s=clamp((t-6.5)/4.7); z0=-41-((s**3-2*s*s+s)*8.2+(-2*s**3+3*s*s)*12.4)
    pos=(0,mix(1.9,30,up),mix(z0,20,up)); gl=ss(7.9,9.2,t)*(1-ss(10.15,11.9,t)); yaw=-1.12*gl+.125*io((t-20.2)/3.6)
    pit=mix(.055,.40,ss(10.9,13.2,t)); pit=mix(pit,.455,up); pit=mix(pit,-.045,gl); fov=mix(mix(56,66,ss(10.8,13.4,t)),64,up)-4*io((t-20.8)/6.2)
    return pos,yaw,pit,fov
def scr(p,t):
    c,y,pi,f=cam(t); F=(math.sin(y)*math.cos(pi),math.sin(pi),-math.cos(y)*math.cos(pi)); R=(math.cos(y),0,math.sin(y)); U=(R[1]*F[2]-R[2]*F[1],R[2]*F[0]-R[0]*F[2],R[0]*F[1]-R[1]*F[0]); d=[p[i]-c[i] for i in range(3)]; z=sum(d[i]*F[i] for i in range(3)); th=math.tan(math.radians(f/2)); x=sum(d[i]*R[i] for i in range(3))/z/th/1.7778; yy=sum(d[i]*U[i] for i in range(3))/z/th
    return (round(960+960*x),round(540-540*yy),z)
def at_eye(t,az,el,d):
    c,_,_,_=cam(t); a=math.radians(az);e=math.radians(el); return (c[0]+math.sin(a)*math.cos(e)*d,c[1]+math.sin(e)*d,c[2]-math.cos(a)*math.cos(e)*d)
K=[(7.0,(-26,-1.95,C-.3)),(8.2,(-17.5,-1.95,C+.5)),(9.0,(-11.2,-1.95,C-.3)),(9.45,(-7.9,-1.85,C-.1)),(9.85,(-5.6,-.75,C-.4)),(10.3,(-3.5,1.55,C-1.3)),(10.75,(-1.7,2.75,C-2.9)),(11.2,(2.9,4.6,C-6.6)),(11.7,(3.9,7.4,C-8.8)),(12.3,(0.6,9.0,C-10.4)),(13.0,(-4.2,9.2,C-12.0))]
S=[(13.75,-35,34,17.5),(14.55,-34,47,21.5)]
K+= [(t,at_eye(t,a,e,d)) for t,a,e,d in S]
K+= [(15.35,(-3.0,19.8,-69)),(16.1,(8,21.8,-71.5)),(16.8,(16.5,26.5,-72)),(17.4,(18.2,34.0,-70)),(18.0,(12,41,-66)),(18.7,(-1.5,44.5,-60)),(19.4,(-16.5,47,-54))]
S=[(20.2,-34,26,78),(21.0,-32,37,92),(21.9,-19,42.5,104)]
K+= [(t,at_eye(t,a,e,d)) for t,a,e,d in S]
K+= [(t,eye(a,e,110)) for t,a,e in [(22.7,-13.2,44.2),(23.5,-12.4,47.6),(24.2,-10.8,50.4),(24.9,-8.0,52.6),(25.6,-4.2,53.8),(26.4,0.6,54.2),(27.4,6.6,53.2)]]
def P(t):
    i=0
    while i<len(K)-2 and t>K[i+1][0]: i+=1
    def tan(j):
        a=max(0,j-1);b=min(len(K)-1,j+1); return [(K[b][1][k]-K[a][1][k])/(K[b][0]-K[a][0]) for k in range(3)]
    h=K[i+1][0]-K[i][0];u=(t-K[i][0])/h;m0=tan(i);m1=tan(i+1);u2=u*u;u3=u2*u
    return [(2*u3-3*u2+1)*K[i][1][k]+(u3-2*u2+u)*h*m0[k]+(-2*u3+3*u2)*K[i+1][1][k]+(u3-u2)*h*m1[k] for k in range(3)]
def Len(t): return mix(2.3,15,io((t-12.0)/6.2))
if __name__=='__main__':
    D=.01;T=[7+i*D for i in range(2041)];A=[0];q=P(T[0])
    for t in T[1:]:
        p=P(t);A.append(A[-1]+math.dist(p,q));q=p
    import bisect
    def atd(d): i=min(len(A)-2,max(0,bisect.bisect(A,d)-1)); return T[i]+D*clamp((d-A[i])/max(1e-6,A[i+1]-A[i]))
    print(' t    L   头         尾         视角 弯折  距离  速度m/s')
    for k in range(96,260,5):
        t=k/10; L=Len(t); a=A[int(round((t-7)/D))]; h=P(atd(a+.5*L)); m=P(atd(a)); e=P(atd(a-.5*L)); c=cam(t)[0]; v=[m[i]-c[i] for i in range(3)]; b=[h[i]-e[i] for i in range(3)]; nb=math.hypot(*b); ang=math.degrees(math.acos(clamp(abs(sum(v[i]*b[i] for i in range(3)))/nb/math.hypot(*v)))); bend=0
        d1=[h[i]-m[i] for i in range(3)];d2=[m[i]-e[i] for i in range(3)]; bend=math.degrees(math.acos(clamp(sum(d1[i]*d2[i] for i in range(3))/math.hypot(*d1)/math.hypot(*d2),-1,1))); H=scr(h,t);E=scr(e,t)
        print(f'{t:5.1f} {L:4.1f} ({H[0]:5},{H[1]:5}) ({E[0]:5},{E[1]:5}) {ang:4.0f} {bend:4.0f} {H[2]:6.1f} {(A[min(2040,int((t-7)/D)+10)]-A[max(0,int((t-7)/D)-10)])/.2:5.1f}')
    print('swift:',','.join('(%.2f,V3(%.2f,%.2f,%.2f))'%(t,*p) for t,p in K))
