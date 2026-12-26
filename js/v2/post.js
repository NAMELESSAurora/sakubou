// 后期：彩铅线 → 三种画法（0 三渲二 · 1 写实像素 · 2 金箔墨线）→ 逐扇切换与马赛克渐变 → 泛光与眼睑
import * as THREE from 'three';
const V=`out vec2 vUv; void main(){ vUv=uv; gl_Position=vec4(position.xy,0.,1.); }`;
const mk=(f,u)=>new THREE.ShaderMaterial({glslVersion:THREE.GLSL3,vertexShader:V,fragmentShader:`in vec2 vUv; out vec4 o; ${f}`,uniforms:u,depthTest:false,depthWrite:false});
export class Post{
  constructor(r,w,h,ss){ this.r=r; const HF={type:THREE.HalfFloatType,minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter};
    this.main=new THREE.WebGLRenderTarget(w*ss,h*ss,{...HF,count:3,depthBuffer:true}); this.refl=new THREE.WebGLRenderTarget(w*ss/2,h*ss/2,{...HF,count:3,depthBuffer:true}); this.main.textures[1].minFilter=this.main.textures[1].magFilter=THREE.NearestFilter;
    this.fx=new THREE.WebGLRenderTarget(w,h,{...HF,depthBuffer:false}); this.line=new THREE.WebGLRenderTarget(w*ss,h*ss,{...HF,depthBuffer:false}); this.d=[];this.u=[];
    for(let i=0;i<6;i++){ const s=2<<i; for(const k of ['d','u']) this[k].push(new THREE.WebGLRenderTarget(w/s|0,h/s|0,{...HF,depthBuffer:false})); }
    this.scene=new THREE.Scene(); this.cam=new THREE.Camera(); this.q=new THREE.Mesh(new THREE.PlaneGeometry(2,2)); this.q.frustumCulled=false; this.scene.add(this.q);
    this.mLine=mk(`uniform sampler2D tC,tN; uniform vec2 px; void main(){ vec4 c=texture(tC,vUv); vec4 a=texture(tN,vUv); float e=0.;
      for(int i=0;i<4;i++){ vec2 d=i==0?vec2(1,0):i==1?vec2(-1,0):i==2?vec2(0,1):vec2(0,-1); vec4 b=texture(tN,vUv+d*px); e=max(e,smoothstep(.02,.06,(b.w-a.w)/a.w)); e=max(e,smoothstep(.25,.5,length(b.xy-a.xy))*.8); e=max(e,step(.004,abs(b.z-a.z))*step(abs(b.w-a.w),a.w*.05)*.7); }
      float k=e*(1.-smoothstep(35.,130.,a.w)); vec3 ink=c.rgb*vec3(.26,.20,.40)+vec3(.006,.004,.02); o=vec4(mix(c.rgb,ink,k*.85),e*(1.-smoothstep(120.,330.,a.w)*.6)*step(a.w,800.)); }`,{tC:{value:null},tN:{value:null},px:{value:new THREE.Vector2(1/(w*ss),1/(h*ss))}});
    this.mD=mk(`uniform sampler2D t,f; uniform vec2 px; uniform float kf; void main(){ vec3 s=texture(t,vUv).rgb*4.; s+=texture(t,vUv+px*vec2(1,1)).rgb+texture(t,vUv+px*vec2(-1,1)).rgb+texture(t,vUv+px*vec2(1,-1)).rgb+texture(t,vUv+px*vec2(-1,-1)).rgb; o=vec4(min(s/8.+texture(f,vUv).rgb*kf,vec3(8.)),1.); }`,{t:{value:null},f:{value:null},kf:{value:0},px:{value:new THREE.Vector2()}});
    this.mU=mk(`uniform sampler2D t,b; uniform vec2 px; uniform float k; void main(){ vec3 s=vec3(0.); for(int x=-1;x<2;x++)for(int y=-1;y<2;y++){ float w=(x==0?2.:1.)*(y==0?2.:1.); s+=w*texture(t,vUv+px*vec2(x,y)).rgb; } o=vec4(s/16.*k+texture(b,vUv).rgb,1.); }`,{t:{value:null},b:{value:null},px:{value:new THREE.Vector2()},k:{value:.85}});
    this.mF=mk(`uniform sampler2D tC,tB,tE,tN,tF; uniform float bloom,fade,uLid,uT,uCA,uCold; uniform int uForce; uniform int uSA[5],uSB[5]; uniform vec2 res;
      float h(vec2 p){return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5);} float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
      const vec3 G=vec3(1./2.2); vec3 base(vec2 u){ return texture(tC,u).rgb+texture(tF,u).rgb; }
      float bay(ivec2 p){ int x=p.x&3,y=p.y&3; int b[16]=int[16](0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5); return (float(b[y*4+x])+.5)/16.; }
      vec3 soft(vec3 c){ return mix(c,1.-exp(-c*1.15),smoothstep(.35,1.1,max(c.r,max(c.g,c.b)))); }
      vec3 toon(vec2 u){ return vec3(base(u+vec2(uCA,0.)).r,base(u).g,base(u-vec2(uCA,0.)).b); }
      vec3 pixel(vec2 u,float P){ vec2 cp=floor(u*res/P); vec2 c=(cp+.5)*P/res; vec2 e=P*.25/res; vec3 k=(base(c+e)+base(c-e)+base(c+vec2(e.x,-e.y))+base(c+vec2(-e.x,e.y)))*.25; vec3 ks=pow(soft(k),G);
        float d0=texture(tN,c).w,d1=texture(tN,c+vec2(P,0.)/res).w,d2=texture(tN,c+vec2(0.,P)/res).w,d3=texture(tN,c-vec2(0.,P)/res).w; float eg=max(step(.10,(d1-d0)/d0),step(.10,(d2-d0)/d0))*(1.-smoothstep(60.,160.,d0)); float hi=step(.10,(d3-d0)/d0)*0.;
        ks=mix(ks,ks*vec3(.42,.36,.60),eg*.75)+hi; float L=dot(ks,vec3(.3,.55,.15)); ks=mix(ks,mix(vec3(L)*vec3(.62,.86,1.18),ks,.34+.5*smoothstep(.45,.85,L))*.86,uCold); L=dot(ks,vec3(.3,.55,.15)); float N=15.; float q=floor(L*N+.5+(bay(ivec2(cp))-.5)*.42)/N; ks*=q/max(L,.02); ks=mix(vec3(q),ks,1.18); ks=floor(ks*18.+.5)/18.; return pow(max(ks,0.),vec3(2.2)); }
      vec3 inkp(vec2 u){ vec4 l=texture(tC,u); vec3 c=pow(soft(l.rgb),G); vec2 p=u*res; vec2 lf=p/118.; float lv=h(floor(lf)); vec2 fr=abs(fract(lf)-.5); float seam=smoothstep(.485,.5,max(fr.x,fr.y)); vec3 gold=mix(vec3(.92,.76,.45),vec3(.99,.87,.62),lv*.6+.4*n(p*.02))*(1.+.05*seam); gold*=.95+.09*n(p*vec2(.4,.12));
        float L=dot(c,vec3(.3,.55,.15)); float blue=smoothstep(.06,.26,c.b-c.r); float warm=smoothstep(.12,.40,c.r-c.b); float dep=texture(tN,u).w; vec3 az=mix(vec3(.08,.17,.46),vec3(.26,.44,.72),smoothstep(.2,.6,L)); vec3 r=gold; float grain=.80+.35*n(p*.35); r=mix(r,az,blue*.88*min(grain,1.)*(dep>800.?.72:1.)); r=mix(r,vec3(.80,.25,.18),smoothstep(.10,.28,c.r-c.g)*smoothstep(-.02,.12,c.r-c.b)*.75); r=mix(r,vec3(1.,.93,.74),warm*smoothstep(.55,.85,L)*.85); r=mix(r,r*vec3(.42,.36,.42),smoothstep(.34,.12,L)*(1.-blue)*.85); r=mix(r,vec3(.13,.09,.15),smoothstep(.1,.6,l.a)*.92); return pow(r,vec3(2.2)); }
      vec3 pick(int s,vec2 u,float P){ return s==1?pixel(u,P):s==2?inkp(u):toon(u); }
      float sty(vec2 u){ return texelFetch(tE,ivec2(clamp(u,0.,.9999)*vec2(textureSize(tE,0))),0).a; }
      void main(){ vec2 u=vUv; float P=5.; vec2 c0=(floor(u*res/P)+.5)*P/res; float m=sty(c0); int k=int(floor(m)); float s=fract(m)/.99; int A=uSA[k],B=uSB[k]; float mid=1.-abs(2.*s-1.); vec3 c; float bl=bloom;
        if(uForce>=0){ c=pick(uForce,u,uForce==1?10.:P); if(uForce==2) bl*=.12; }
        else if(s<.01||s>.99){ int S=s<.5?A:B; if(S!=1){ m=sty(u); int k2=int(floor(m)); float s2=fract(m)/.99; if(s2<.01) S=uSA[k2]; else if(s2>.99) S=uSB[k2]; } c=pick(S,u,P); if(S==2) bl*=.12; }
        else { float Q=P; for(int i=0;i<3;i++){ float q=P*float(2<<(2-i)); vec2 cc=(floor(u*res/q)+.5)*q/res; float mm=sty(cc); float ss=fract(mm)/.99; float md=1.-abs(2.*ss-1.); if(int(floor(mm))==k&&md>.80-float(i)*.27){ Q=q; s=ss; break; } } vec2 cell=floor(u*res/Q); float hh=h(cell+3.); int S=s>hh?B:A; vec2 cc=(cell+.5)*Q/res; c=Q>P?pixel(u,Q):pick(S,u,P); if(Q>P&&S==2) c=inkp(cc); float fl=smoothstep(.12,0.,abs(s-hh)); c+=fl*vec3(1.,.55,.42)*.55*mid; if(S==2) bl*=.3; }
        c+=texture(tB,u).rgb*bl; c=soft(c); c*=1.-.40*pow(length((u-.5)*vec2(1.1,1.)),2.); c=pow(max(c,0.),G); vec2 p=u*res; c+=((n(p*vec2(.35,.9))-.5)*.6+(h(p)-.5)*.4)*.018;
        float x=(u.x-.5)*2.; float op=uLid*1.25*(1.-.55*x*x)-.02; float y=abs(u.y-.5)*2.; float lid=1.-smoothstep(op-.16*(1.-uLid)-.03,op+.02,y); if(uLid>.995) lid=1.; c*=lid; o=vec4(c*fade,1.); }`,
      {tC:{value:null},tB:{value:null},tE:{value:null},tN:{value:null},tF:{value:null},bloom:{value:.4},fade:{value:1},uLid:{value:1},uT:{value:0},uCA:{value:0},uCold:{value:0},uForce:{value:-1},uSA:{value:[1,1,1,1,1]},uSB:{value:[0,0,0,0,0]},res:{value:new THREE.Vector2(w,h)}});
  }
  pass(m,rt){ this.q.material=m; this.r.setRenderTarget(rt); this.r.render(this.scene,this.cam); }
  run(o){ const {main,line,d,u}=this; let m=this.mLine.uniforms; m.tC.value=main.textures[0]; m.tN.value=main.textures[1]; this.pass(this.mLine,line);
    let src=main.textures[2],W=main.width,H=main.height; m=this.mD.uniforms; m.f.value=this.fx.texture; d.forEach((t,i)=>{ m.t.value=src; m.kf.value=i===0?.35:0; m.px.value.set(1/W,1/H); this.pass(this.mD,t); src=t.texture; W=t.width; H=t.height; });
    m=this.mU.uniforms; let up=d[5]; for(let i=4;i>=0;i--){ m.t.value=up.texture; m.b.value=d[i].texture; m.px.value.set(1/up.width,1/up.height); this.pass(this.mU,u[i]); up=u[i]; }
    m=this.mF.uniforms; m.tC.value=line.texture; m.tB.value=u[0].texture; m.tE.value=main.textures[2]; m.tN.value=main.textures[1]; m.tF.value=this.fx.texture; for(const k in o) m[k].value=o[k]; this.pass(this.mF,null); }
}
