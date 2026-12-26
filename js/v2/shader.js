// KIND 0 地面 1 屋身 2 瓦顶 3 灯笼 4 招牌 5 发光体 6 伞 7 平涂 8 金云 9 天空 10 树冠 11 栏杆/格栅 12 布帘 13 售货机
import { common } from '../shader.js';
export const vert = /* glsl */`
#ifdef USE_INSTANCING
in vec4 iA; in vec3 iC;
#endif
uniform vec4 uA; uniform vec3 uC,uCam; uniform float uT;
out vec3 vP,vW,vN,vN0,vO,vC,vL,vR,vTz,vTx; out vec4 vA; out vec2 vUv;
void main(){ vO=position; vUv=uv; vN0=normal; mat4 M=mat4(1.);
#ifdef USE_INSTANCING
  M=instanceMatrix; vA=iA; vC=iC;
#else
  vA=uA; vC=uC;
#endif
  vec3 q=position;
#if KIND==12
  q.x+=(sin(uT*1.7+position.z*4.+iA.x*30.)*.10+sin(uT*2.9+position.y*5.+iA.x*9.)*.05)*(1.-position.y);
#endif
#if KIND==10
  q+=normal*.07*sin(uT*1.3+iA.x*40.+position.y*3.);
#endif
  vec4 p=M*vec4(q,1.);
#ifdef WALK
  p.z+=iA.y*uT; p.y+=abs(sin(uT*4.+iA.x*20.))*.03;
#endif
  vP=p.xyz; vec4 w=modelMatrix*p; vW=w.xyz; vL=q*vec3(length(M[0].xyz),length(M[1].xyz),length(M[2].xyz));
  mat3 W=mat3(modelMatrix*M); vN=normalize(transpose(inverse(W))*normal); vTz=normalize(W[2]); vTx=normalize(W[0]);
  vR=transpose(mat3(modelMatrix*M))*(vW-uCam); vR/=vec3(length(M[0].xyz),length(M[1].xyz),length(M[2].xyz));
  gl_Position=projectionMatrix*viewMatrix*w; }`;
export const frag = common + /* glsl */`
in vec3 vP,vW,vN,vN0,vO,vC,vL,vR,vTz,vTx; in vec4 vA; in vec2 vUv;
layout(location=0) out vec4 o0; layout(location=1) out vec4 o1; layout(location=2) out vec4 o2;
uniform sampler2D tRefl,tAtlas; uniform vec2 uRes; uniform vec4 uGate; uniform float uFront,uPanel,uL,uFog,uPitch,uGlow,uDraw,uWv,uGateOn,uRain; uniform vec3 uCam;
float band(float a,float b,float x){ float w=fwidth(x)*.75+1e-4; return smoothstep(a-w,a+w,x)*(1.-smoothstep(b-w,b+w,x)); }
float comb(float x,float period,float duty){ float f=fwidth(x)/period; float s=abs(fract(x/period)-.5)*2.; float w=f*1.6+1e-3;
  return mix(smoothstep(1.-duty-w,1.-duty+w,s),duty,smoothstep(.35,.9,f)); }
float lit(float z,float j){ return smoothstep(0.,1.2,uFront-(-z)-j); }
vec3 lampCol(float s){ return s<.5?H3(255.,152.,66.):s<.78?H3(255.,98.,112.):s<.92?H3(255.,226.,222.):H3(120.,220.,226.); }
vec3 tone(vec3 b,vec3 n){ float d=dot(n,normalize(vec3(-.45,.75,.5))); float a=smoothstep(.02,.06,d),c=smoothstep(.55,.59,d);
  return b*mix(mix(vec3(.33,.31,.68),vec3(.66,.61,.92),a),vec3(1.04,.98,1.02),c); }
// 穿过月门看出去的部分属于门里的世界
float gateS(vec3 w){ if(uCam.z<uGate.z) return 1.; if(w.z>=uGate.z) return 0.; vec3 p=uCam+(w-uCam)*((uGate.z-uCam.z)/(w.z-uCam.z)); return length(p.xy-uGate.xy)<uGate.w?1.:0.; }
vec3 room(vec2 p,vec2 sz,vec3 rd,vec3 lc,float h){ float D=2.3; rd.z=max(rd.z,1e-3); float tz=D/rd.z; float tx=(rd.x>0.?(sz.x-p.x):-p.x)/(abs(rd.x)<1e-4?1e-4:rd.x); float ty=(rd.y>0.?(sz.y-p.y):-p.y)/(abs(rd.y)<1e-4?1e-4:rd.y);
  float t=min(tz,min(tx,ty)); vec3 q=vec3(p,0.)+rd*t; vec3 c=lc*mix(.95,.42,q.z/D); 
  if(t==tz){ float sh=step(.5,fract(q.y/.52))*.0+comb(q.y,.52,.10); float it=h2(vec2(floor(q.x/.19),floor(q.y/.52))+h*7.); float ih=step(fract(q.y/.52),.25+.5*it)*step(.25,it)*step(.12,fract(q.x/.19)); vec3 ic=it<.5?H3(196.,70.,96.):it<.75?H3(60.,110.,170.):H3(250.,214.,160.); c=mix(c,ic*.75,ih*step(.5,q.y)); c=mix(c,vec3(.05,.025,.06),sh); }
  else if(t==ty){ c*=rd.y>0.?.45:.62; c*=1.-.35*comb(q.z,.46,.10); } else c*=.62;
  float l=length((p+rd.xy*(1.1/rd.z)-vec2(sz.x*.5,sz.y*.80))); c+=lc*exp(-l*5.)*1.3+vec3(1.,.9,.75)*smoothstep(.13,.10,l); return c; }
void main(){
  vec3 n=normalize(vN); vec3 V=normalize(uCam-vW); float dist=length(uCam-vW); vec3 col=vec3(0.),em=vec3(0.); float id=fract(vA.x*7.31)*.9+.05; float fogK=1.; float S=uGateOn>.5?gateS(vW):clamp((uWv*1.4-(1.+vP.z/uL))/.4,0.,1.);
#if KIND==0
  float sx=mod(vP.x+uPitch*.5,uPitch)-uPitch*.5; float centre=step(abs(vP.x),uPitch*.5); float hw=mix(2.1,2.6,centre);
  float ez=min(-vP.z,uL+vP.z); float canal=1.-step(4.,ez); float deck=step(abs(sx),hw); float lane=step(abs(vP.z+uL*.5),2.); float quay=step(4.,ez)*(1.-step(9.4,ez));
  float road=max(max(deck,lane),quay); float water=canal*(1.-deck); id=water>.5?.93:road>.5?.31:.12; vec2 q=vP.xz; float near=smoothstep(60.,12.,dist);
  float slab=step(abs(sx),1.15)*deck; vec2 cs=mix(vec2(.46,.30),vec2(1.15,.72),slab); float row=floor(q.y/cs.y); vec2 st=vec2(q.x+mod(row,2.)*cs.x*.5,q.y); float joint=max(comb(st.x+cs.x*.5,cs.x,.05),comb(q.y,cs.y,.08)); float sv=h2(vec2(floor(st.x/cs.x),row));
  vec3 stone=mix(H3(52.,54.,116.),H3(88.,80.,150.),mix(.5,sv,near)); stone*=.92+.16*n2(q*9.)*near; stone*=1.-.5*joint*near; float gut=band(hw-.42,hw-.24,abs(sx))*deck; stone*=1.-.6*gut; col=mix(H3(26.,28.,78.),stone,road);
  float on=lit(vP.z,0.); float edge=exp(-(hw-abs(sx))*1.9)*deck; float bl=smoothstep(.35,.65,n2(vec2(q.y*.55,floor(sx)*3.))); col+=on*road*(mix(H3(255.,120.,90.),H3(255.,176.,96.),n2(vec2(q.y*.3,3.)))*.34*edge*(.35+bl)+vec3(.035,.014,.03));
  float pud=smoothstep(.42,.58,n2(q*vec2(.62,.42))*.7+n2(q*2.3)*.3); float wet=mix(.35,1.,pud)*road; vec2 sc=gl_FragCoord.xy/uRes; float rip=n2(vec2(q.x*2.,q.y*7.+uT*1.3))-.5;
  float rr=0.; if(uRain>.01&&dist<22.){ for(int i=0;i<2;i++){ vec2 g=q*(1.5+float(i)*.7)+float(i)*7.; vec2 gi=floor(g); float tt=fract(uT*1.4+h2(gi)); vec2 cc=vec2(h2(gi+2.),h2(gi+5.))*.5+.25; float r=length(fract(g)-cc); rr+=band(tt*.42-.02,tt*.42+.012,r)*(1.-tt); } rr*=uRain*(1.-S)*max(road,water); }
  sc.y+=rip*mix(.004,.018,water)*smoothstep(140.,10.,dist)+rr*.012; sc.x+=(n2(q*5.)-.5)*.003; vec3 r=texture(tRefl,sc).rgb; float fr=pow(1.-max(dot(n,V),0.),2.2); float k=mix(wet*(.22+.72*fr),.85,water)*max(road,water)*(1.-.55*joint*near*(1.-pud));
  col=mix(col,vec3(.010,.022,.085),water*.85); col+=r*k*.95+rr*vec3(.25,.22,.35);
  float gl=band(0.,.10,fract((vP.z+uL*.5)*.55+sin(vP.x*.18+uT*.8)*.35+n2(vec2(vP.x*.2,uT*.3))))*water; em+=gl*on*mix(H3(255.,140.,130.),H3(140.,220.,230.),h1(floor(vP.x*.4)))*.30;
  float rim=1.-step(.55,uPitch*3.5-abs(vP.x)); col=mix(col,H3(240.,186.,92.),rim); em+=rim*H3(255.,190.,96.)*.25+r*k*.10;
#elif KIND==1
  float side=step(.5,abs(vN0.x)); float wd=side>.5?length(vL.z)*0.+vA.z:vA.w; float u0=(side>.5?vL.z:vL.x)+wd*.5; float y=vL.y; float fh=2.9; float fl=floor(y/fh),fy=y-fl*fh; float nc=max(floor(wd/2.25+.5),1.); float cw=wd/nc; float ce=floor(u0/cw),fu=u0-ce*cw;
  float h=h2(vec2(ce+vA.x*91.,fl*3.7+side*5.)); float g0=step(fl,.5); vec3 wood=mix(H3(74.,48.,84.),H3(112.,66.,88.),h1(vA.x*5.)); vec3 plas=vC; float grain=n2(vec2(u0*7.,y*.7))*.5+n2(vec2(u0*23.,y*1.6))*.5; float board=comb(u0,.30,.10);
  vec3 wdc=wood*(.80+.42*grain)*(1.-.45*board*smoothstep(50.,10.,dist)); vec3 plc=plas*(.90+.16*n2(vec2(u0,y)*2.6)); vec3 base=mix(plc,wdc,max(g0,step(.80,h1(vA.x*17.+fl)))); col=tone(base,n);
  float on=max(lit(vP.z,vA.y*2.)*step(.32,h),step(.93,h)*.85); vec3 lc=lampCol(h1(h*77.+vA.x)); float ty=h1(h*53.+1.7);
  float x0=.17,x1=cw-.17,y0=mix(.92,.36,g0),y1=mix(2.12,2.36,g0); float w=band(x0,x1,fu)*band(y0,y1,fy); vec3 wc; float ew=.30;
  vec3 rd=side>.5?vec3(vR.z,vR.y,abs(vR.x)):vec3(vR.x,vR.y,abs(vR.z)); rd=normalize(rd); float openS=g0*step(.52,ty)*step(dist,75.);
  if(openS>.5){ vec3 rm=room(vec2(fu-x0,fy-y0),vec2(x1-x0,y1-y0),rd,lc,h); wc=mix(base*.10,rm,on); ew=.20; }
  else if(ty>.40&&g0<.5){ float rad=length(vec2(fu-cw*.5,fy-1.5)); w=1.-smoothstep(.60,.60+fwidth(rad),rad); float br=max(comb(fu-cw*.5+.15,.30,.12),comb(fy,.30,.12)); wc=mix(base*vec3(.18,.18,.34),lc*mix(.7,1.05,fy/2.2),on)*(1.-.75*br); }
  else { float ba=mix(max(comb(fu-x0,(x1-x0)/4.,.07),comb(fy-y0,.40,.09)),comb(u0,.125,.36),g0); wc=mix(base*vec3(.18,.18,.34),lc*mix(.62,1.06,smoothstep(y0,y1,fy)),on)*(1.-.74*ba); float sil=h1(h*19.); if(sil>.72&&dist<60.){ float sxx=fu-cw*.5-.25*sin(uT*.3+h*40.); float bd=min(length(vec2(sxx,(fy-1.72)*1.))-.13,max(abs(sxx)-.22-.1*(1.6-fy),fy-1.6)); wc*=mix(1.,.45,smoothstep(.02,-.02,bd)*on); } }
  float fr=band(x0-.09,x1+.09,fu)*band(y0-.09,y1+.09,fy)*(1.-w)*step(ty>.40&&g0<.5?1.:0.,.5); col=mix(col,tone(wood*.55,n),fr); col=mix(col,wc,w); em+=w*on*wc*ew;
  float beam=max(band(fh-.20,fh,fy),1.-band(.10,wd-.10,u0)); col=mix(col,tone(wood*.62,n),beam); float shd=1.-.55*smoothstep(1.1,0.,vA.y*0.+(fh-fy))*step(.5,1.-0.*fl); col*=mix(shd,1.,w*on); col*=mix(.55,1.,smoothstep(0.,.35,y));
  col+=base*H3(255.,140.,96.)*lit(vP.z,0.)*exp(-y/1.7)*1.7*(1.-w);
#elif KIND==2
  float ty=vUv.y; float d=(1.-vUv.x)*vA.z; float ax=step(abs(vN0.x),abs(vN0.z)*.999); if(ty>.9) ax=0.; float al=mix(vL.z,vL.x,ax); vec3 T=normalize(mix(vTz,vTx,ax)); float on=lit(vP.z,vA.y*2.); vec3 lc=lampCol(h1(vA.x*9.+.2)); float led=step(.42,h1(vA.x*23.));
  if(ty<.1){ float fade=smoothstep(95.,18.,dist); float ph=al/.31; float ro=d/.36; vec3 nn=normalize(n+T*sin(ph*6.2831)*.85*fade); float hv=h2(vec2(floor(ph),floor(ro))+vA.x*50.); vec3 b=vC*mix(1.,.78+.44*hv,fade); col=tone(b,nn); float cr=fract(ro); col*=1.-fade*(.55*smoothstep(.80,1.,cr)+.18*(1.-cr)); col+=fade*H3(150.,170.,255.)*.10*smoothstep(.86,.96,dot(nn,normalize(vec3(-.3,.85,.4))));
    float ew=max(.05,fwidth(d)*.7); float ln=(1.-smoothstep(ew,ew*1.5,d))*led; col=mix(col,lc,ln*on); em+=ln*on*lc*.7; }
  else if(ty<1.1){ float raf=comb(al,.46,.30); vec3 b=mix(H3(58.,38.,78.),H3(34.,24.,62.),raf); col=b*.8+on*H3(255.,130.,92.)*.20*smoothstep(1.5,.1,d)*(1.-.6*raf); }
  else if(ty<2.1){ col=mix(vC*.4,lc*1.05,led*on); em=lc*led*on*.75; float cap=comb(al,.31,.6); col=mix(col,vC*.75*cap+vC*.2,1.-led*on); }
  else { col=tone(H3(150.,120.,160.),n)*.8; float tim=max(comb(vL.x,.9,.16),comb(vL.y,.55,.2)); col=mix(col,H3(58.,38.,78.),tim); }
#elif KIND==3
  float on=lit(vP.z,vA.y); vec3 lc=lampCol(vA.x); float rib=comb(vO.y,.17,.13); float cap=step(.86,abs(vO.y)); float f=max(dot(n,V),0.); float core=smoothstep(.35,.42,f)*.35+.65; col=mix(vC*.2,lc*1.25*core,on)*(1.-.35*rib*smoothstep(40.,8.,dist)); col=mix(col,H3(48.,32.,60.),cap); em=lc*on*(1.-cap)*.85;
#elif KIND==4
  float on=lit(vP.z,vA.y); float g=floor(vA.x*7.999); float face=step(.5,abs(vN0.z)); vec2 uv=vUv; uv.x=(uv.x+g)/8.; float ink=texture(tAtlas,uv).r*face; vec3 lc=lampCol(vA.z); vec3 pap=mix(vC*.25,lc*mix(.75,1.12,vUv.y)*(.92+.12*n2(vUv*vec2(40.,8.))),on); col=mix(pap,H3(58.,26.,70.),ink); float br=face*(1.-band(.07,.93,vUv.x)*band(.02,.98,vUv.y)); col=mix(col,H3(48.,32.,70.),max(br,1.-face)); em=lc*on*face*(1.-ink)*(1.-br)*.36;
#elif KIND==5
  if(uDraw<.999&&vUv.x>uDraw) discard; float tip=uDraw<.999?exp(-(uDraw-vUv.x)*26.):0.; col=vC*(1.05+tip*.6)*uGlow+vec3(.02,.02,.06); em=vC*uGlow*(.62+tip*1.6);
#ifdef USE_INSTANCING
  float on=lit(vP.z,vA.y); col*=max(on,.12); em*=on;
#endif
#elif KIND==6
  float a=atan(vO.x,vO.z); float rib=comb(a+.196,.3927,.05); float rr=length(vO.xz); vec3 pc=mix(H3(255.,236.,232.),H3(255.,158.,164.),smoothstep(.25,1.,rr)); col=pc*mix(.80,1.,smoothstep(.0,.6,dot(n,normalize(vec3(-.4,.8,.3)))));
#ifdef POV
  col=mix(H3(98.,62.,128.),H3(214.,118.,150.),smoothstep(.45,1.,rr)); float drop=step(.93,h2(floor(vec2(a*26.,rr*40.))))*smoothstep(.4,.9,rr); col+=drop*.16;
#endif
  col=mix(col,H3(120.,56.,104.),rib*.8); float ring=band(.972,1.,rr); col=mix(col,H3(255.,204.,196.),ring); em=ring*H3(255.,170.,160.)*.35;
#elif KIND==7
  col=tone(vC,n)*(.92+.14*n2(vL.xy*6.+vL.z*5.)); 
#elif KIND==8
  vec2 p=vUv*vA.zw; float s=vA.x*40.; float d=1e3; for(int i=0;i<6;i++){ float f=float(i); float y=(f+.7)*vA.w/6.4; float cx=vA.z*(.5+.20*(h1(s+f)-.5)); float hw=vA.z*(.18+.24*h1(s+f*3.1+1.)); float r=vA.w/8.; vec2 e=vec2(max(abs(p.x-cx)-hw,0.),p.y-y); d=min(d,length(e)-r); }
  if(d>0.||uGlow<.01) discard; if(n2(p*.35+s)>uGlow*1.4) discard; vec2 leaf=floor(p/3.2); float lv=h2(leaf+s); vec2 lf=fract(p/3.2); float seam=1.-band(.02,.98,lf.x)*band(.02,.98,lf.y);
  col=mix(H3(206.,124.,58.),H3(250.,184.,92.),.45+.24*lv+.38*smoothstep(.1,.9,vUv.y))*(1.+.045*seam); float eg=smoothstep(-.34,-.26,d); col=mix(col,H3(255.,226.,164.),eg); em=col*(.03+.22*eg); fogK=.45; id=.77; S=0.;
#elif KIND==9
  vec3 d=normalize(vW-uCam); d.y=abs(d.y); col=skyBase(d); float m=dot(d,uMoon); float r=acos(clamp(m,-1.,1.)); float R=.150; vec3 tx=normalize(cross(uMoon,vec3(0,1,0))); vec3 ty=cross(tx,uMoon); vec2 mp=vec2(dot(d,tx),dot(d,ty))/R; float disc=1.-smoothstep(R-.0008,R+.0008,r);
  float mare=smoothstep(.985,1.,length(mp-vec2(.20,.26)))*.75+smoothstep(.985,1.,length(mp-vec2(.09,.12)))*.35; vec3 mc=mix(H3(255.,246.,236.),H3(250.,176.,186.),mare*.8); col=mix(col,mc*.86,disc); em+=disc*mc*.07;
  vec2 g=vec2(atan(d.x,-d.z)*46.,asin(d.y)*46.); vec2 gi=floor(g); float sr=h2(gi); vec2 sp=vec2(h2(gi+3.),h2(gi+8.))*.7+.15; col+=step(.80,sr)*(1.-smoothstep(.03,.055,length(fract(g)-sp)))*(1.-disc)*smoothstep(.12,.4,d.y)*H3(255.,226.,232.)*(.6+.4*sin(uT*2.+sr*90.));
  float cl=n2(vec2(d.x/(d.y+.25)*1.6+uT*.02,1./(d.y+.25)*1.3)); if(uGateOn>.5) S=gateS(uCam+d*900.*vec3(1.,sign(vW.y-uCam.y),1.)); else S=uWv; col=mix(col,H3(70.,66.,128.)*(.7+.5*cl),uRain*(1.-S)*smoothstep(.25,.6,cl)*.8*(1.-disc*.5));
  o0=vec4(col,1.); o1=vec4(0.,0.,0.,900.); o2=vec4(em,4.+min(S,.99)); return;
#elif KIND==10
  vec3 lp=vP*vec3(1.,1.25,1.); float nf=n2(lp.xy*7.+lp.z*4.)*.5+n2(lp.zy*9.+lp.x*5.)*.5; float ed=dot(n,V); if(dist<130.&&nf<.70-ed*.62) discard; vec3 nn=normalize(n+(vec3(nf,h1(nf),.5)-.5)*.9); col=tone(vC,nn)*(.70+.30*step(.46,nf)+.32*step(.58,nf)); col+=vC*H3(255.,140.,110.)*lit(vP.z,0.)*.55*max(-n.y*.5+.5,0.);
#elif KIND==11
  float al=vA.y<.5?vL.z:vL.x; float hh=vA.z; float y=vL.y; float b=band(.22,.78,fract(al/vA.w)); float keep=max(b,max(step(y,.07),step(hh-.09,y))); keep=max(keep,band(hh*.5-.03,hh*.5+.03,y)); if(dist<70.&&keep<.5) discard; col=tone(vC,n);
#elif KIND==12
  float sl=abs(fract(vUv.x*4.)-.5)*2.; if(vUv.y<.82&&vA.z<.5&&sl>.975) discard; float on=lit(vP.z,0.); vec2 c=(vUv-vec2(.5,.52))*vec2(vA.w,1.); float r=length(c); float mon=max(band(.20,.27,r),step(r,.11)); if(vA.z>.5){ c=(vUv-vec2(.5,.8))*vec2(1.,vA.w); mon=max(band(.24,.32,length(c)),comb(vUv.y+.03,.16,.10)*step(vUv.y,.66)*band(.3,.7,vUv.x)); }
  float fold=.86+.16*sin(vUv.x*25.+uT*1.7+vA.x*30.); col=mix(vC,H3(255.,232.,222.),mon*.92)*fold*mix(vec3(.42,.38,.72),vec3(1.04,.92,.90),on*.85); em=col*on*.06;
#elif KIND==13
  float f=step(.5,abs(vN0.x)); vec2 p=vec2(vUv.x,vUv.y); vec2 g=vec2(p.x*6.,p.y*5.); vec2 gi=floor(g),gf=fract(g); float h=h2(gi+vA.x*9.); float pn=step(.34,p.y)*band(.06,.94,p.x)*step(p.y,.95)*f; float can=step(abs(gf.x-.5),.26)*step(gf.y,.78)*step(.14,gf.y); vec3 cc=h<.3?H3(255.,110.,120.):h<.6?H3(110.,210.,220.):h<.8?H3(255.,190.,96.):H3(240.,230.,250.); col=mix(tone(vC,n),mix(H3(255.,240.,235.)*.9,cc*.8,can),pn); em=pn*mix(vec3(.45),cc*.3,can)*.7; 
#endif
  float fg=(1.-exp(-max(dist-12.,0.)*uFog*(1.+3.*uRain*(1.-S))))*fogK; col=mix(col,skyBase(-V),fg); em*=1.-fg*.55;
  vec3 vn=normalize(mat3(viewMatrix)*n); o0=vec4(col,1.); o1=vec4(vn.xy,id,dist); o2=vec4(em,uPanel+min(S,.99)); }`;
// —— 发光层：灯晕 20、雨 21、光幕 22、雾 23、灯河 24（加色，读主画面深度）
export const fxVert = /* glsl */`
in vec4 iA; in vec3 iC; uniform float uT,uFlow; uniform vec3 uCam; uniform vec4 uGate; out vec2 vUv; out vec3 vW,vC,vP; out vec4 vA; out float vK;
float h1(float n){ return fract(sin(n*127.1)*43758.5453); }
void main(){ vUv=uv; vA=iA; vC=iC; vK=1.; mat4 M=modelMatrix*instanceMatrix; vec3 c=(M*vec4(0,0,0,1)).xyz; vec3 r=vec3(viewMatrix[0][0],viewMatrix[1][0],viewMatrix[2][0]),u=vec3(viewMatrix[0][1],viewMatrix[1][1],viewMatrix[2][1]); float s=length(instanceMatrix[0].xyz); vP=(instanceMatrix*vec4(position,1.)).xyz;
#if KIND==20
  vP=(instanceMatrix*vec4(0,0,0,1)).xyz; vW=c+(r*position.x+u*position.y)*s;
#elif KIND==21
  vec3 b=vec3(22.,11.,24.); vec3 q=iA.xyz*b; q.y-=uT*(12.+iA.w*4.); c=uCam+mod(q-uCam,b)-b*.5; c.z-=6.; vW=c+r*position.x*.011+vec3(.05,1.,0.)*position.y*.62;
#elif KIND==24
  float a=fract(iA.x+uT*.018*(1.+iA.w)); float z=-72.-a*150.; float y=5.+pow(a,1.5)*190.; float x=sin(a*9.+uT*.10+.6)*40.*(1.-a*.62)+(iA.y-.5)*(iA.w+.25)*17.*(1.-a*.5); c=vec3(x,y+(iA.z-.5)*9.,z+20.); vK=smoothstep(iA.w*.6,iA.w*.6+.4,uFlow)*smoothstep(0.,.05,a)*smoothstep(1.,.85,a)*smoothstep(16.,44.,length(c-uCam)); vW=c+(r*position.x+u*position.y)*(.50+iA.z*.42);
#else
  vW=(M*vec4(position,1.)).xyz;
#endif
  gl_Position=projectionMatrix*viewMatrix*vec4(vW,1.); }`;
export const fxFrag = common + /* glsl */`
in vec2 vUv; in vec3 vW,vC,vP; in vec4 vA; in float vK; out vec4 o; uniform sampler2D tN; uniform vec2 uFx; uniform vec3 uCam; uniform vec4 uGate; uniform float uGateOn,uRain,uFront,uGlow;
float inG(vec3 w){ if(uGateOn<.5||uCam.z<uGate.z) return 1.; if(w.z>=uGate.z) return 0.; vec3 p=uCam+(w-uCam)*((uGate.z-uCam.z)/(w.z-uCam.z)); return length(p.xy-uGate.xy)<uGate.w?1.:0.; }
void main(){ float sd=texture(tN,gl_FragCoord.xy/uFx).w, d=length(vW-uCam); float soft=clamp((sd-d)/.8,0.,1.); if(sd<d) discard; vec2 p=vUv*2.-1.; float r=length(p); vec3 c=vec3(0.);
#if KIND==20
  float on=smoothstep(0.,1.2,uFront+vP.z-vA.y); c=vC*(pow(max(1.-r,0.),2.6)*.42)*on*mix(1.35,1.,inG(vW));
#elif KIND==21
  c=vec3(.52,.50,.78)*(1.-abs(p.x))*(1.-p.y*p.y)*.42*uRain*(1.-inG(vW)); soft=1.;
#elif KIND==22
  vec2 q=vUv*vA.zw; float pat; if(vA.x<.5){ vec2 g=q/vec2(1.5,.75); g.y-=uT*.25; float rw=floor(g.y); pat=0.; for(int i=0;i<3;i++){ float rr=rw+1.-float(i); vec2 cc=vec2(floor(g.x+mod(rr,2.)*.5)+.5-mod(rr,2.)*.5,rr); float dd=length((g-cc)*vec2(1.,.5)); if(dd<.5&&g.y>=cc.y){ pat=smoothstep(.62,.9,abs(fract(dd*6.)-.5)*2.); break; } } }
    else { vec2 g=q/1.6; g.y+=uT*.12; vec2 a=abs(fract(g)-.5); pat=max(smoothstep(.035,.0,abs(a.x-a.y)),max(smoothstep(.03,0.,abs(a.x+a.y-.5)),smoothstep(.025,0.,min(a.x,a.y)))); }
  float ed=smoothstep(0.,.03,vUv.x)*smoothstep(1.,.97,vUv.x); float fr=1.-ed; float fall=smoothstep(0.,.25,vUv.y)*smoothstep(1.,.92,vUv.y); float scan=.75+.25*sin(q.y*26.-uT*9.); c=mix(vC,vC.bgr,vUv.y*.45)*(.03+pat*.46+fr*.22)*fall*scan*smoothstep(0.,1.2,uFront+vP.z)*uGlow;
#elif KIND==23
  float f=n2(vUv*vec2(9.,2.5)+vec2(uT*.09+vA.x*20.,0.))*.6+n2(vUv*vec2(21.,5.)-vec2(uT*.05,vA.x))*.4; c=vC*smoothstep(.30,.85,f)*smoothstep(0.,.35,vUv.y)*smoothstep(1.,.3,vUv.y)*smoothstep(0.,.15,vUv.x)*smoothstep(1.,.85,vUv.x)*.20; soft=clamp((sd-d)/5.,0.,1.)*smoothstep(2.,9.,d);
#elif KIND==24
  c=vC*(smoothstep(.34,.26,max(abs(p.x)*1.25,abs(p.y)))*1.1+pow(max(1.-r,0.),2.5)*.5)*vK*(.8+.2*sin(uT*3.+vA.x*60.)); soft=1.;
#endif
  o=vec4(c*soft,1.); }`;
