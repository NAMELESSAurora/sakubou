import * as THREE from 'three';
const V=`out vec2 vUv; void main(){ vUv=uv; gl_Position=vec4(position.xy,0.,1.); }`;
const mk=(f,u)=>new THREE.ShaderMaterial({glslVersion:THREE.GLSL3,vertexShader:V,fragmentShader:`in vec2 vUv; out vec4 o; ${f}`,uniforms:u,depthTest:false,depthWrite:false});
export class Post{
  constructor(r,w,h,ss){ this.r=r; const HF={type:THREE.HalfFloatType,minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter};
    this.main=new THREE.WebGLRenderTarget(w*ss,h*ss,{...HF,count:3,depthBuffer:true}); this.refl=new THREE.WebGLRenderTarget(w*ss/2,h*ss/2,{...HF,count:3,depthBuffer:true});
    this.main.textures[1].minFilter=this.main.textures[1].magFilter=THREE.NearestFilter;
    this.line=new THREE.WebGLRenderTarget(w*ss,h*ss,{...HF,depthBuffer:false}); this.d=[];this.u=[];
    for(let i=0;i<6;i++){ const s=2<<i; for(const k of ['d','u']) this[k].push(new THREE.WebGLRenderTarget(w/s|0,h/s|0,{...HF,depthBuffer:false})); }
    this.scene=new THREE.Scene(); this.cam=new THREE.Camera(); this.q=new THREE.Mesh(new THREE.PlaneGeometry(2,2)); this.q.frustumCulled=false; this.scene.add(this.q);
    // 彩铅式细线：颜色跟着所在色块走，远处自动收掉
    this.mLine=mk(`uniform sampler2D tC,tN; uniform vec2 px; void main(){ vec4 c=texture(tC,vUv); vec4 a=texture(tN,vUv); float e=0.;
      for(int i=0;i<4;i++){ vec2 d=i==0?vec2(1,0):i==1?vec2(-1,0):i==2?vec2(0,1):vec2(0,-1); vec4 b=texture(tN,vUv+d*px);
        e=max(e,smoothstep(.02,.06,(b.w-a.w)/a.w)); e=max(e,smoothstep(.25,.5,length(b.xy-a.xy))*.8); e=max(e,step(.004,abs(b.z-a.z))*step(abs(b.w-a.w),a.w*.05)*.7); }
      e*=1.-smoothstep(35.,130.,a.w); vec3 ink=c.rgb*vec3(.26,.20,.40)+vec3(.006,.004,.02); o=vec4(mix(c.rgb,ink,e*.85),1.); }`,{tC:{value:null},tN:{value:null},px:{value:new THREE.Vector2(1/(w*ss),1/(h*ss))}});
    this.mD=mk(`uniform sampler2D t; uniform vec2 px; void main(){ vec3 s=texture(t,vUv).rgb*4.; s+=texture(t,vUv+px*vec2(1,1)).rgb+texture(t,vUv+px*vec2(-1,1)).rgb+texture(t,vUv+px*vec2(1,-1)).rgb+texture(t,vUv+px*vec2(-1,-1)).rgb; o=vec4(min(s/8.,vec3(8.)),1.); }`,{t:{value:null},px:{value:new THREE.Vector2()}});
    this.mU=mk(`uniform sampler2D t,b; uniform vec2 px; uniform float k; void main(){ vec3 s=vec3(0.); for(int x=-1;x<2;x++)for(int y=-1;y<2;y++){ float w=(x==0?2.:1.)*(y==0?2.:1.); s+=w*texture(t,vUv+px*vec2(x,y)).rgb; } o=vec4(s/16.*k+texture(b,vUv).rgb,1.); }`,{t:{value:null},b:{value:null},px:{value:new THREE.Vector2()},k:{value:.85}});
    this.mF=mk(`uniform sampler2D tC,tB; uniform float bloom,fade; uniform vec2 res; float h(vec2 p){return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5);} float n(vec2 p){vec2 i=floor(p),f=fract(p);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
      void main(){ vec3 c=texture(tC,vUv).rgb+texture(tB,vUv).rgb*bloom; vec2 p=vUv*res; c=mix(c,1.-exp(-c*1.15),smoothstep(.35,1.1,max(c.r,max(c.g,c.b))));
      c*=1.-.22*pow(length((vUv-.5)*vec2(1.1,1.)),2.)*2.; c=pow(max(c,0.),vec3(1./2.2)); float g=(n(p*vec2(.35,.9))-.5)*.6+(h(p)-.5)*.4; c+=g*.022; o=vec4(c*fade,1.); }`,{tC:{value:null},tB:{value:null},bloom:{value:.5},fade:{value:1},res:{value:new THREE.Vector2(w,h)}});
  }
  pass(m,rt){ this.q.material=m; this.r.setRenderTarget(rt); this.r.render(this.scene,this.cam); }
  run(bloom,fade){ const {main,line,d,u}=this; let m=this.mLine.uniforms; m.tC.value=main.textures[0]; m.tN.value=main.textures[1]; this.pass(this.mLine,line);
    let src=main.textures[2],W=main.width,H=main.height; m=this.mD.uniforms; for(const t of d){ m.t.value=src; m.px.value.set(1/W,1/H); this.pass(this.mD,t); src=t.texture; W=t.width; H=t.height; }
    m=this.mU.uniforms; let up=d[5]; for(let i=4;i>=0;i--){ m.t.value=up.texture; m.b.value=d[i].texture; m.px.value.set(1/up.width,1/up.height); this.pass(this.mU,u[i]); up=u[i]; }
    m=this.mF.uniforms; m.tC.value=line.texture; m.tB.value=u[0].texture; m.bloom.value=bloom; m.fade.value=fade; this.pass(this.mF,null); }
}
