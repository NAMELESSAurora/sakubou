// 三渲二总着色器：KIND 0 地面 1 屋身 2 屋顶 3 灯笼 4 招牌 5 发光体 6 伞 7 平涂 8 金云 9 天空
export const common = /* glsl */`
#define H3(r,g,b) pow(vec3(r,g,b)/255., vec3(2.2))
uniform float uT; uniform vec3 uMoon;
float h1(float n){ return fract(sin(n*127.1)*43758.5453); }
float h2(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n2(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
  return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
vec3 skyBase(vec3 d){ float h=d.y;
  vec3 c=mix(H3(246.,146.,150.),H3(150.,96.,178.),smoothstep(-.04,.13,h));
  c=mix(c,H3(62.,70.,176.),smoothstep(.09,.36,h)); c=mix(c,H3(26.,38.,122.),smoothstep(.34,.85,h));
  float m=max(dot(d,uMoon),0.); return c*.62+H3(255.,214.,220.)*(pow(m,10.)*.07+pow(m,70.)*.20); }
`;
export const vert = /* glsl */`
#ifdef USE_INSTANCING
in vec4 iA; in vec3 iC;
#endif
uniform vec4 uA; uniform vec3 uC;
out vec3 vP,vW,vN,vN0,vO,vC; out vec4 vA; out vec2 vUv;
void main(){ vO=position; vUv=uv; vN0=normal; mat4 M=mat4(1.);
#ifdef USE_INSTANCING
  M=instanceMatrix; vA=iA; vC=iC;
#else
  vA=uA; vC=uC;
#endif
  vec4 p=M*vec4(position,1.); vP=p.xyz; vec4 w=modelMatrix*p; vW=w.xyz;
  vN=normalize(transpose(inverse(mat3(modelMatrix*M)))*normal);
  gl_Position=projectionMatrix*viewMatrix*w; }`;
export const frag = common + /* glsl */`
in vec3 vP,vW,vN,vN0,vO,vC; in vec4 vA; in vec2 vUv;
layout(location=0) out vec4 o0; layout(location=1) out vec4 o1; layout(location=2) out vec4 o2;
uniform sampler2D tRefl,tAtlas; uniform vec2 uRes; uniform float uFront,uPanel,uL,uFog,uPitch,uGlow,uDraw; uniform vec3 uCam;
float band(float a,float b,float x){ float w=fwidth(x)*.75+1e-4; return smoothstep(a-w,a+w,x)*(1.-smoothstep(b-w,b+w,x)); }
float comb(float x,float period,float duty){ float f=fwidth(x)/period; float s=abs(fract(x/period)-.5)*2.; float w=f*1.6+1e-3;
  return mix(smoothstep(1.-duty-w,1.-duty+w,s),duty,smoothstep(.35,.9,f)); }
float lit(float z,float j){ return smoothstep(0.,1.2,uFront-(-z)-j); }
vec3 lampCol(float s){ return s<.5?H3(255.,152.,66.):s<.8?H3(255.,98.,112.):H3(255.,226.,222.); }
vec3 tone(vec3 b,vec3 n){ float d=dot(n,normalize(vec3(-.45,.75,.5)));
  float a=smoothstep(.02,.06,d),c=smoothstep(.55,.59,d); return b*mix(mix(vec3(.36,.33,.70),vec3(.68,.62,.92),a),vec3(1.04,.98,1.02),c); }
void main(){
  vec3 n=normalize(vN); vec3 V=normalize(uCam-vW); float dist=length(uCam-vW); vec3 col=vec3(0.),em=vec3(0.); float id=fract(vA.x*7.31)*.9+.05; float fogK=1.;
#if KIND==0
  float sx=mod(vP.x+uPitch*.5,uPitch)-uPitch*.5; float centre=step(abs(vP.x),uPitch*.5); float hw=mix(2.1,2.6,centre);
  float ez=min(-vP.z,uL+vP.z); float canal=1.-step(4.,ez); float deck=step(abs(sx),hw); float lane=step(abs(vP.z+uL*.5),2.); float quay=step(4.,ez)*(1.-step(9.4,ez));
  float road=max(max(deck,lane),quay); float water=canal*(1.-deck); id=water>.5?.93:road>.5?.31:.12;
  vec2 q=vec2(vP.x,vP.z); float row=floor(q.y/.62); vec2 st=vec2(q.x+mod(row,2.)*.55,q.y);
  float joint=max(comb(st.x+.55,1.1,.035),comb(q.y,.62,.06)); float sv=h2(vec2(floor(st.x/1.1),row));
  vec3 stone=mix(H3(58.,60.,122.),H3(74.,72.,140.),sv*smoothstep(90.,20.,dist)); stone*=1.-.45*joint*smoothstep(70.,14.,dist);
  col=mix(H3(26.,28.,78.),stone,road);
  float on=lit(vP.z,0.); float edge=exp(-(hw-abs(sx))*1.5)*deck; float pool=.5+.5*cos(vP.z*6.2831/5.5);
  col+=on*road*(H3(255.,132.,104.)*.20*edge+H3(255.,170.,120.)*.12*pool*deck+vec3(.05,.02,.03));
  float wet=smoothstep(.34,.62,n2(q*vec2(.55,.32)))*road; wet=mix(.45,1.,wet);
  float rip=(n2(vec2(q.x*2.,q.y*7.+uT*1.3))-.5); vec2 sc=gl_FragCoord.xy/uRes; sc.y+=rip*mix(.004,.018,water)*smoothstep(140.,10.,dist); sc.x+=(n2(q*5.)-.5)*.003;
  vec3 r=texture(tRefl,sc).rgb; float fr=pow(1.-max(dot(n,V),0.),2.2); float k=mix(wet*(.25+.65*fr),.85,water)*max(road,water);
  col=mix(col,vec3(.012,.02,.09),water*.85); col+=r*k*.95; 
  float gl=band(.0,.12,fract((vP.z+uL*.5)*.55+sin(vP.x*.18+uT*.8)*.35+n2(vec2(vP.x*.2,uT*.3))))*water; em+=gl*on*mix(H3(255.,140.,130.),H3(255.,220.,190.),h1(floor(vP.x*.4)))*.35;
  float rim=1.-step(.55,uPitch*2.5-abs(vP.x)); col=mix(col,H3(240.,186.,92.),rim); em+=rim*H3(255.,190.,96.)*.25; em+=r*k*.10;
#elif KIND==1
  float side=step(.5,abs(vN0.x)); float u=side>.5?vP.z:vP.x; float y=vP.y; float fh=2.9; float fl=floor(y/fh),fy=y-fl*fh; float cw=2.4; float ce=floor(u/cw+vA.x*3.),fu=fract(u/cw+vA.x*3.)*cw;
  float h=h2(vec2(ce+vA.x*91.,fl*3.7+side)); vec3 base=vC; base=mix(base,base*.78,step(.5,fl)); 
  float w=fl<.5?band(.2,2.2,fu)*band(.45,2.25,fy):band(.3,2.1,fu)*band(.95,2.1,fy);
  float on=max(lit(vP.z,vA.y*2.)*step(.40,h),step(.90,h)*.85); vec3 lc=lampCol(h1(h*77.+vA.x)); float bars=comb(u,.19,.34); float rail=max(comb(fy-.45,.9,.07),step(.5,fl)*comb(fu,.6,.07));
  float bok=mix(.65,1.12,smoothstep(.3,2.2,fy)); col=tone(base,n); col*=mix(.7,1.,smoothstep(0.,7.,y));
  col+=base*H3(255.,140.,96.)*lit(vP.z,0.)*exp(-y/1.9)*2.4;
  vec3 paper=lc*bok; vec3 off=base*vec3(.20,.20,.36); vec3 wc=mix(off,paper*.95,on)*(1.-.72*max(bars*step(fl,.5),rail)); col=mix(col,wc,w); em+=w*on*paper*(1.-bars*.6*step(fl,.5))*.34;
  float nor=step(fl,.5)*step(.66,h1(h*31.+ce)); if(nor>.5){ float sway=.05*sin(uT*1.6+u*2.2); float nb=band(.12,2.28,fu)*band(1.32+sway,2.42,fy); float slit=1.-smoothstep(.012,.03,abs(fract(fu/.54+.22)-.5)*.54)*1.; slit*=step(fy,2.1);
    vec3 nc=h1(h*13.)<.5?H3(196.,62.,98.):H3(44.,86.,158.); float mon=band(.20,.27,length(vec2(fu-1.2,fy-1.88)))+step(length(vec2(fu-1.2,fy-1.88)),.10); vec3 nn=mix(nc*(.55+.65*on+.35*lit(vP.z,0.)),H3(255.,232.,222.),mon*.9)*(1.-.6*slit); col=mix(col,nn,nb); em*=1.-nb*.85; em+=nb*nc*.12*on; }
  float beam=band(fh-.16,fh,fy); col=mix(col,tone(base*.5,n),beam);
#elif KIND==2
  float slope=step(.2,vN0.y); float d=(.5-abs(vO.x))*vA.z; vec3 base=vC; float til=comb(vP.z,.34,.30); float crs=comb(d,.42,.12);
  col=tone(base,n)*(1.-.30*til*slope*smoothstep(150.,25.,dist))*(1.-.16*crs*slope*smoothstep(110.,20.,dist)); col=mix(col,col*1.35+vec3(.01,.01,.04),slope*band(vA.z*.5-.24,vA.z,d));
  float ew=max(.075,fwidth(d)*.85); float ln=slope*(1.-smoothstep(ew*.7,ew*1.2,d)); float on=lit(vP.z,vA.y*2.); vec3 lc=lampCol(h1(vA.x*9.+.2));
  col=mix(col,lc*1.1,ln*on); em+=ln*on*lc*.75; if(slope<.5&&vN0.y<-.5){ float raf=comb(vP.z,.62,.16); col=mix(vC*.34,H3(150.,74.,126.),on*.42*smoothstep(1.6,.2,d))*(1.-.4*raf*smoothstep(60.,8.,dist)); float l2=1.-smoothstep(.10,.13,d); col=mix(col,lc*1.1,l2*on); em+=l2*on*lc*.8; }
#elif KIND==3
  float on=lit(vP.z,vA.y); vec3 lc=lampCol(vA.x); float rib=comb(vO.y,.17,.13); float cap=step(.86,abs(vO.y)); float f=max(dot(n,V),0.);
  float core=smoothstep(.35,.42,f)*.35+.65; col=mix(vC*.2,lc*1.25*core,on)*(1.-.35*rib*smoothstep(40.,8.,dist)); col=mix(col,H3(48.,32.,60.),cap); em=lc*on*(1.-cap)*1.0;
#elif KIND==4
  float on=lit(vP.z,vA.y); float g=floor(vA.x*7.999); float face=step(.5,abs(vN0.z)); vec2 uv=vUv; uv.x=(uv.x+g)/8.; float ink=texture(tAtlas,uv).r*face; vec3 lc=lampCol(vA.z);
  vec3 pap=mix(vC*.25,lc*mix(.75,1.12,vUv.y),on); col=mix(pap,H3(58.,26.,70.),ink); float br=face*(1.-band(.07,.93,vUv.x)*band(.02,.98,vUv.y)); col=mix(col,H3(48.,32.,70.),max(br,1.-face)); em=lc*on*face*(1.-ink)*(1.-br)*.42;
#elif KIND==5
  if(uDraw<.999&&vUv.x>uDraw) discard; float tip=uDraw<.999?exp(-(uDraw-vUv.x)*26.):0.; col=vC*(1.05+tip*.6)*uGlow+vec3(.02,.02,.06); em=vC*uGlow*(.62+tip*1.6);
#elif KIND==6
  float a=atan(vO.x,vO.z); float rib=comb(a+.196,.3927,.05); float rr=length(vO.xz); vec3 pc=mix(H3(255.,236.,232.),H3(255.,158.,164.),smoothstep(.25,1.,rr));
  col=pc*mix(.80,1.,smoothstep(.0,.6,dot(n,normalize(vec3(-.4,.8,.3))))); col=mix(col,H3(150.,70.,120.),rib*.8); float ring=band(.93,1.,rr); col=mix(col,H3(255.,244.,236.),ring); em=pc*.10+ring*H3(255.,190.,180.)*.9;
#elif KIND==7
  col=tone(vC,n)+vC*H3(255.,150.,110.)*.7*max(-n.y*.3+.3,0.);
#elif KIND==8
  vec2 p=vUv*vA.zw; float s=vA.x*40.; float d=1e3; for(int i=0;i<6;i++){ float f=float(i); float y=(f+.7)*vA.w/6.4; float cx=vA.z*(.5+.20*(h1(s+f)-.5)); float hw=vA.z*(.18+.24*h1(s+f*3.1+1.)); float r=vA.w/8.0; vec2 e=vec2(max(abs(p.x-cx)-hw,0.),p.y-y); d=min(d,length(e)-r); }
  if(d>0.||uGlow<.01) discard; float cut=n2(p*.35+s); if(cut>uGlow*1.4) discard; vec2 leaf=floor(p/3.2); float lv=h2(leaf+s); vec2 lf=fract(p/3.2); float seam=1.-band(.02,.98,lf.x)*band(.02,.98,lf.y);
  col=mix(H3(206.,124.,58.),H3(250.,184.,92.),.45+.24*lv+.38*smoothstep(.1,.9,vUv.y)); col*=1.+.045*seam; float eg=smoothstep(-.34,-.26,d); col=mix(col,H3(255.,226.,164.),eg); em=col*(.03+.22*eg); fogK=.45; id=.77;
#elif KIND==9
  vec3 d=normalize(vW-uCam); d.y=abs(d.y); col=skyBase(d); float m=dot(d,uMoon); float r=acos(clamp(m,-1.,1.)); float R=.150;
  vec3 tx=normalize(cross(uMoon,vec3(0,1,0))); vec3 ty=cross(tx,uMoon); vec2 mp=vec2(dot(d,tx),dot(d,ty))/R; float disc=1.-smoothstep(R-.0008,R+.0008,r);
  float mare=smoothstep(.985,1.0,length(mp-vec2(.20,.26)))*.75+smoothstep(.985,1.0,length(mp-vec2(.09,.12)))*.35; vec3 mc=mix(H3(255.,246.,236.),H3(250.,176.,186.),mare*.8); mc*=mix(.92,1.05,smoothstep(-1.,1.,mp.y)); col=mix(col,mc*.86,disc); em+=disc*mc*.07;
  vec2 g=vec2(atan(d.x,-d.z)*46.,asin(d.y)*46.); vec2 gi=floor(g); float sr=h2(gi); vec2 sp=vec2(h2(gi+3.),h2(gi+8.))*.7+.15; float ss=step(.80,sr)*(1.-smoothstep(.03,.055,length(fract(g)-sp)))*(1.-disc)*smoothstep(.12,.4,d.y); col+=ss*H3(255.,226.,232.)*(.6+.4*sin(uT*2.+sr*90.)); 
  o0=vec4(col,1.); o1=vec4(0.,0.,0.,900.); o2=vec4(em,1.); return;
#endif
  float fg=(1.-exp(-max(dist-12.,0.)*uFog))*fogK; col=mix(col,skyBase(-V),fg); em*=1.-fg*.55;
  vec3 vn=normalize(mat3(viewMatrix)*n); o0=vec4(col,1.); o1=vec4(vn.xy,id,dist); o2=vec4(em,1.); }`;
