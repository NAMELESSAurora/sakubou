#include <metal_stdlib>
using namespace metal;
struct V { packed_float3 p; packed_float3 n; float2 uv; };
struct I { float4x4 m; float4 col; float4 par; float4 ext; };
struct U { float4x4 vp, lvp, ivp; float4 cam, key, keyc, top, hor, fog, moon, t, wave, dim, crack, misc; float4 lp[12], lc[12]; };
struct VO { float4 pos [[position]]; float3 w, n, lp; float2 uv; float4 col [[flat]]; float4 par [[flat]]; float4 ls; float4 ext [[flat]]; float3 pw; };
static float h21(float2 p) { p = fract(p*float2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
static float vn(float2 p) { float2 i = floor(p), f = fract(p); f = f*f*(3-2*f); return mix(mix(h21(i),h21(i+float2(1,0)),f.x),mix(h21(i+float2(0,1)),h21(i+1),f.x),f.y); }
static float h31(float3 p) { p = fract(p*float3(.1031,.1030,.0973)+.11); p += dot(p,p.yxz+33.33); return fract((p.x+p.y)*p.z); }
static float vn3(float3 p) { float3 i = floor(p), f = fract(p); f = f*f*(3-2*f); float2 e = float2(0,1); return mix(mix(mix(h31(i+e.xxx),h31(i+e.yxx),f.x),mix(h31(i+e.xyx),h31(i+e.yyx),f.x),f.y),mix(mix(h31(i+e.xxy),h31(i+e.yxy),f.x),mix(h31(i+e.xyy),h31(i+e.yyy),f.x),f.y),f.z); }
static float fb3(float3 p, int n) { float a = 0, w = .5; for (int i = 0; i < n; i++) { a += w*vn3(p); p = p*2.03+float3(7.1,3.7,5.3); w *= .5; } return a; }
static float crat(float3 d) { float h = 0; for (int k = 0; k < 2; k++) { float sc = 3.2*pow(2.0,k); float3 q = d*sc, c = floor(q); float3 o = float3(h31(c+k*7.),h31(c+k*13.+3),h31(c+k*5.+9))*.4+.3; float r = length(q-c-o)/(.16+.20*h31(c+k*3.)); h += step(h31(c+k*17.+1),k < 1 ? .85 : .34)*(r < 1 ? r*r-.72 : .28*exp(-(r-1)*4))/sc*smoothstep(.5,.38,max(max(abs(q.x-c.x-.5),abs(q.y-c.y-.5)),abs(q.z-c.z-.5))); } return h; }
static float fbm(float2 p) { float a = 0, w = .5; for (int i = 0; i < 5; i++) { a += w*vn(p); p = p*2.03+7.1; w *= .5; } return a; }
// 湖面：真的位移
static float lakeH(float2 p, float t, float4 w) { float h = 0; h += .16*sin(dot(p,float2(.23,.11))+t*1.1); h += .11*sin(dot(p,float2(-.17,.31))+t*1.5); h += .07*sin(dot(p,float2(.52,-.41))+t*2.1); h += .045*sin(dot(p,float2(.9,.75))-t*2.7); h *= w.z; float r2 = dot(p,p); return h+w.x*exp(-r2/(w.y*w.y)); }
static float3 lakeN(float2 p, float t, float4 w) { float e = .25; float a = lakeH(p-float2(e,0),t,w)-lakeH(p+float2(e,0),t,w), b = lakeH(p-float2(0,e),t,w)-lakeH(p+float2(0,e),t,w); float2 q = p*1.7; float c = (vn(q+t*.7)-vn(q+float2(.3,0)+t*.7))*.35*w.z, d = (vn(q+t*.7)-vn(q+float2(0,.3)+t*.7))*.35*w.z; return normalize(float3(a+c,2*e,b+d)); }
static float fujiY(float2 p) { float a = atan2(p.y,p.x), r = length(p); r *= 1+.07*sin(a*3+.6)+.045*sin(a*7+1)+.03*sin(a*13); float g = .02*sin(a*46+3*sin(a*9))*smoothstep(0.,260.,r)*exp(-r/420); float y = 470*exp(-r/300)*(1+g*3); return min(y,418+6*sin(a*5))-14; }
static float3 bendP(float3 p, thread float3& n, constant U& u, const device float4* tb) {
  float k = u.t.z; if (k > 1e-6) { float R = 1/k, a = p.z*k, c = cos(a), s = sin(a); float y = R-(R-p.y)*c, z = (R-p.y)*s; float3 m = n; n = float3(m.x,m.y*c+m.z*s,-m.y*s+m.z*c); p = float3(p.x,y,z); }
  float f = clamp((p.x+3000)/4.0,0.0,1499.0); int i = int(f); float4 e = mix(tb[i],tb[i+1],f-i); float c = cos(e.z), s = sin(e.z);
  if (tb[1501].x > .5) { float a = clamp((p.x+3000)/40.,0.,149.999), b = clamp((p.z+800)/80.,0.,19.999); int x = int(a), y = int(b); const device float4* g = tb+1502+x*21+y; float3 h = mix(mix(g[0].xyz,g[1].xyz,b-y),mix(g[21].xyz,g[22].xyz,b-y),a-x); p.y += h.x; n = normalize(n+float3(-h.y*n.y,h.y*n.x+h.z*n.z,-h.z*n.y)); }
  n = float3(n.x*c-n.y*s,n.x*s+n.y*c,n.z); return float3(e.x-s*p.y,e.y+c*p.y,p.z); }
static float moonHz(float2 g) { float hh = 0; for (int k = 0; k < 4; k++) { float sc = 26.0/pow(2.1,k); float2 c = floor(g/sc), f = g/sc-c-.5-(float2(h21(c+k*7.),h21(c+k*13.+3))-.5)*.4; float r = length(f)/(.16+.2*h21(c+k*3.)); float2 bq = abs(g/sc-c-.5); hh += sc*.10*(r < 1 ? r*r-1+.25 : .25*exp(-(r-1)*4))*smoothstep(.5,.36,max(bq.x,bq.y))*(k == 0 ? 1. : step(k == 1 ? .66 : .80,h21(c+k*23.+5))); } float hz = hh+fbm(g*.6)*.8; float cr = length(g-float2(-.9,-8.8))/6.4; hz = mix(hz,(cr < 1 ? 1.-6.2*(1-cr*cr) : exp(-(cr-1)*3.2))+fbm(g*.6)*.5,smoothstep(2.2,1.05,cr)); float2 pd = (g-float2(2.35,6.1))/float2(2.4,3.4); hz = mix(hz,.52+.03*vn(g*3),smoothstep(1.35,.55,length(pd))); return hz; }

struct DP { uint n,off,src,flat; float4 a; };   // 顶点数、写到哪、从哪读
struct VX { packed_float3 p; packed_float3 n; float2 uv; };
kernel void deform(uint i [[thread_position_in_grid]],const device VX*S [[buffer(0)]],device VX*O [[buffer(1)]],constant I&q [[buffer(2)]],constant U&u [[buffer(3)]],const device float4*tb [[buffer(4)]],constant DP&d [[buffer(5)]]){ VX v=S[d.src+i]; int kd=int(q.par.x+.5); float3 lp=v.p,n=v.n; float3 s=float3(length(q.m[0].xyz),length(q.m[1].xyz),length(q.m[2].xyz)); float2 uv=v.uv;
  if(kd==71){ if(q.m[3].w>1.5){ float h=lp.x+.5; float3 wd=mix(q.m[1].xyz,q.m[2].xyz,h); VX o;
      // 浪（画法 6）：截面鼓起来。两头的朝向各用一个角度给，相邻两节共用，弯过去也没有缝。par.w 鼓多少（宽的几成），负的是背面那层
      if(q.ext.z>5.5&&q.ext.z<6.5){ auto nr=[&](float3 w,float a){ float3 e=normalize(w),r=normalize(cross(e,float3(.577,.211,.789))),s=cross(e,r); return r*cos(a)+s*sin(a); }; float3 N=normalize(mix(nr(q.m[1].xyz,q.ext.y),nr(q.m[2].xyz,q.ext.w),h)); float B=q.par.w,W=length(wd),yy=clamp(lp.y/.44,-1.,1.),z=1-yy*yy,dz=-2*yy/.44; o.p=q.m[3].xyz+q.m[0].xyz*h+wd*lp.y+N*(W*B*z); o.n=normalize(N-wd/W*(B*dz))*sign(B); o.uv=float2(mix(q.m[0].w,q.m[1].w,h),uv.y); O[d.off+i]=o; return; } o.p=q.m[3].xyz+q.m[0].xyz*h+wd*lp.y; o.n=normalize(cross(q.m[0].xyz,wd)); o.uv=float2(mix(q.m[0].w,q.m[1].w,h),q.par.w>0?mix(floor(q.par.w)*.01,fract(q.par.w)*2,uv.y):uv.y); O[d.off+i]=o; return; }
    auto f=[&](float3 p){ if(q.ext.z>1.5&&q.ext.z<2.5&&q.ext.y>.001){ float2 e2=normalize(float2(.80,.60)); float x=dot(p.xy,e2),e=.74-q.ext.y*1.52,R=.085; if(x>e){ float w=x-e,th=w/R,x2,z2; if(th<3.14159){ x2=e+R*sin(th); z2=R*(1-cos(th)); } else { x2=e-(w-3.14159*R); z2=2*R; } p.xy+=e2*(x2-x); p.z+=z2; } } if(q.par.w>1.5) p.z+=(q.par.w-2)*.5*(sin(p.x*6.1+p.y*1.9-u.t.x*2.7+q.ext.x*1.3)+.45*sin(p.x*11.3-p.y*3.-u.t.x*4.1+q.ext.x)); return p; };
    float3 p0=f(lp),px=f(lp+float3(.004,0,0)),py=f(lp+float3(0,.004,0)); float3 w0=(q.m*float4(p0,1)).xyz; VX o; o.p=w0; o.n=normalize(cross((q.m*float4(px-p0,0)).xyz,(q.m*float4(py-p0,0)).xyz)); o.uv=uv; O[d.off+i]=o; return; }
  if(kd==6||kd==22){ float a=q.par.y,ph=q.par.z+u.t.x; float y0=lp.y; auto f=[&](float2 p){ return a*(sin(p.x*7+ph*1.6)*.5+sin(p.x*13-ph*2.3+p.y*5)*.25+.18*sin(p.x*23+p.y*3+ph*3.1))*(kd==6?smoothstep(.5,-.5,y0):1); }; float e=.004; float z0=f(lp.xy),zx=f(lp.xy+float2(e,0)),zy=f(lp.xy+float2(0,e)); lp.z+=z0; n=normalize(float3(-(zx-z0)/e,-(zy-z0)/e,1)); }
  if(kd==61){ float x=max(0.,.5-lp.x),ph=6.2832*x*.86-u.t.x*4.4-q.par.z; float A=.010+.082*x*x,B=.164*x; float f=A*sin(ph)-.008*sin(-u.t.x*4.4-q.par.z),df=B*sin(ph)+A*cos(ph)*6.2832*.86; lp.z+=f; n=float3(n.x+df*n.z,n.y,n.z); }
  float3 w=(q.m*float4(lp,1)).xyz; n=normalize((q.m*float4(n/max(s*s,1e-9),0)).xyz);
  if(kd==13){ float A=105./57.2958,L=A*500.,a1=(1-v.p.x)*L; float2 pp=float2(2560,134)+500*float2(cos(A),sin(A)*q.par.z); float da=a1/28; float op=q.par.y; float ph=A; for(int k=0;k<28;k++){ float s0=(k+.5)*da; float g=smoothstep(L*.12,L,s0); ph-=da/500*(1-op*g); pp+=da*float2(sin(ph),-cos(ph)*q.par.z); } w=float3(pp.x,pp.y,v.p.z*3000); n=float3(cos(ph),sin(ph)*q.par.z,0); uv.y=v.p.x*L; }
  if(kd==11){ float2 g=w.xz; float hz=moonHz(g); float e=max(.05,.5*s.x/620.); float hx=moonHz(g+float2(e,0)),hzz=moonHz(g+float2(0,e)); w.y+=hz; n=normalize(float3(hz-hx,e,hz-hzz)); }
  if(q.par.w>.9&&q.par.w<1.5) w.y*=1-tb[int(clamp((w.x+3000)/4.0,0.0,1500.0))].w;
  if(q.par.w>.5) w=bendP(w,n,u,tb); VX o; o.p=w; o.n=n; o.uv=uv; O[d.off+i]=o; }
