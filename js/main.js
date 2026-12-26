// 《朔望》屏风城 · 10 秒试拍（原创城市与角色）
import * as THREE from 'three';
import { common, vert, frag } from './shader.js';
import { Post } from './post.js';
const q=new URLSearchParams(location.search), W=1920,H=1080,FPS=60,DUR=10, SS=+(q.get('ss')||2);
const cv=document.getElementById('c'); cv.width=W; cv.height=H;
const R=new THREE.WebGLRenderer({canvas:cv,antialias:false,preserveDrawingBuffer:true,powerPreference:'high-performance'});
R.setPixelRatio(1); R.setSize(W,H,false); R.outputColorSpace=THREE.LinearSRGBColorSpace; R.autoClear=true;
const post=new Post(R,W,H,SS), scene=new THREE.Scene(), cam=new THREE.PerspectiveCamera(40,W/H,.1,1500);
const C=(h)=>new THREE.Color(h), clamp=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)), ss=(a,b,x)=>{x=clamp((x-a)/(b-a));return x*x*(3-2*x);}, mix=(a,b,t)=>a+(b-a)*t;
const io=(x)=>{x=clamp(x);return x<.5?4*x*x*x:1-Math.pow(-2*x+2,3)/2;};
let sd=7, sgn=1; const rnd=()=>{sd=(sd*16807)%2147483647;return sd/2147483647;};
const el=.885, MOON=new THREE.Vector3(0,Math.sin(el),-Math.cos(el));
const G={uT:{value:0},uMoon:{value:MOON},uRes:{value:new THREE.Vector2()},uCam:{value:new THREE.Vector3()},tRefl:{value:null},tAtlas:{value:null},uL:{value:72},uPitch:{value:22},uFog:{value:.0013}};
function mat(kind,o={}){ return new THREE.ShaderMaterial({glslVersion:THREE.GLSL3,vertexShader:vert,fragmentShader:frag,defines:{KIND:kind},side:THREE.DoubleSide,
  uniforms:{...G,uFront:o.front||{value:999},uPanel:{value:o.panel||0},uGlow:o.glow||{value:1},uDraw:o.draw||{value:1},uA:{value:o.a||new THREE.Vector4(.3,0,1,1)},uC:{value:C(o.c||'#ffffff')}}}); }
// —— 招牌字图集：城名与店招，毛笔感宋体
{ const c=document.createElement('canvas'); c.width=2048; c.height=1024; const x=c.getContext('2d'); x.fillStyle='#000'; x.fillRect(0,0,2048,1024); x.fillStyle='#fff'; x.textAlign='center'; x.textBaseline='middle'; x.font='900 172px "Hiragino Mincho ProN","Songti SC",serif';
  ['朔望','灯屋','茶','湯','月見','夜市','宿','傘'].forEach((w,i)=>[...w].forEach((ch,j)=>x.fillText(ch,i*256+128,w.length>1?320+j*330:480)));
  const t=new THREE.CanvasTexture(c); t.minFilter=THREE.LinearMipmapLinearFilter; t.anisotropy=8; G.tAtlas.value=t; }
// —— 基础几何
const box=new THREE.BoxGeometry(1,1,1).translate(0,.5,0);
const roof=(()=>{ const s=new THREE.Shape(); s.moveTo(-.5,0); s.quadraticCurveTo(-.22,.34,0,1); s.quadraticCurveTo(.22,.34,.5,0); s.lineTo(-.5,0); return new THREE.ExtrudeGeometry(s,{depth:1,bevelEnabled:false,curveSegments:5}).translate(0,0,-.5); })();
const lan=new THREE.SphereGeometry(1,14,10), umb=(()=>{ const p=[]; for(let i=0;i<=10;i++){ const a=i/10; p.push(new THREE.Vector2(a,.42*(1-a*a)+.0)); } return new THREE.LatheGeometry(p,32); })();
const coat=new THREE.LatheGeometry([[0,1.02],[.10,1.02],[.17,.95],[.19,.75],[.18,.55],[.24,.25],[.31,0],[0,0]].map(a=>new THREE.Vector2(...a)),14);
function inst(geo,list,m){ const g=geo.clone(), n=list.length, I=new THREE.InstancedMesh(g,m,n), a=new Float32Array(n*4), c=new Float32Array(n*3), M=new THREE.Matrix4(), Q=new THREE.Quaternion(), E=new THREE.Euler();
  list.forEach((o,i)=>{ E.set(o.rx||0,o.ry||0,o.rz||0); M.compose(new THREE.Vector3(...o.p),Q.setFromEuler(E),new THREE.Vector3(...o.s)); I.setMatrixAt(i,M); a.set(o.a,i*4); const k=C(o.c); c.set([k.r,k.g,k.b],i*3); });
  g.setAttribute('iA',new THREE.InstancedBufferAttribute(a,4)); g.setAttribute('iC',new THREE.InstancedBufferAttribute(c,3)); I.frustumCulled=false; return I; }
const pick=(a)=>a[Math.floor(rnd()*a.length)];
// 每一扇一套配色和层高：越往上越靠近未来
const ERA=[ {w:['#6d5a86','#7a6390','#5d5684'],r:['#3f4a92','#4a549e','#37417f'],f:[2,2,2,3]}, {w:['#75608f','#8a6a94','#625a8c'],r:['#4650a0','#5159aa','#3b4690'],f:[2,2,3,3]},
  {w:['#8b6796','#9a7099','#6d6096'],r:['#5a57ae','#6a60b4','#4a4d9e'],f:[2,3,3,4]}, {w:['#9c719c','#ab7c9f','#776aa2'],r:['#7565b8','#8470bd','#5c5aac'],f:[3,3,4,5]},
  {w:['#b086a8','#bd90ab','#8b7bb0'],r:['#9279c0','#a184c4','#7468b6'],f:[3,4,5,6]}, {w:['#c79bb3','#d2a6b6','#a08fc0'],r:['#b192c8','#bf9ecb','#8d7dc2'],f:[4,5,6,7]} ];
const L=72, WID=154, NP=4, panels=[], city=new THREE.Group(); scene.add(city);
function build(k){ const e=ERA[[0,1,3,5][k]], front={value:0}, glow={value:0}, draw={value:1}, B=[],F=[],N=[],S=[],K=[],U=[],P=[];
  const T=(list,o)=>list.push(o);
  for(let s=-3;s<=3;s++) for(const sg of [-1,1]){ const hw=s===0?2.6:2.1, dep=22/2-hw-.6, cx=s*22+sg*(hw+dep/2); let z=-8.8;
    while(z>-L+10){ let w=4.4+rnd()*2.6; const left=z+L-8.8; if(left<3) break; if(left<w+3) w=left; if(z-w<-33.6&&z>-38.4){ z=-38.4; continue; }
      let fl=pick(e.f); if(k===0&&s===0) fl=rnd()<.25?3:2; const h=fl*2.9, zc=z-w/2, sv=rnd(), j=rnd(), rh=1.5+rnd()*.7;
      T(B,{p:[cx,0,zc],s:[dep,h,w-.12],a:[sv,j,0,0],c:pick(e.w)}); T(F,{p:[cx,h-.05,zc],s:[dep+1.5,rh,w+.16],a:[sv,j,dep+1.5,0],c:pick(e.r)});
      const x0=s*22+sg*hw, sign=rnd()<(s===0?.5:.3); if(!sign&&fl>2&&rnd()<.7) T(F,{p:[x0-sg*.1,2.85,zc],s:[1.7,.5,w+.05],a:[sv,j,1.7,0],c:pick(e.r)});
      T(N,{p:[x0-sg*.42,2.28,zc+w*.32],s:[.21,.29,.21],a:[rnd(),.2,0,0],c:'#c8a0b0'}); if(rnd()<.55) T(N,{p:[x0-sg*.42,2.28,zc-w*.3],s:[.21,.29,.21],a:[rnd(),.2,0,0],c:'#c8a0b0'});
      if(sign) T(S,{p:[x0-sg*.62,3.0,zc],s:[.72,2.1,.14],a:[((sgn=(sgn+3)%8)+.5)/8,.4,rnd(),0],c:'#b9a6c8'}); z-=w; } }
  for(let x=-WID/2+2;x<WID/2;x+=3.6) for(const z of [-4.6,-L+4.6]){ if(Math.abs(((x+11+220)%22)-11)<3) continue; T(K,{p:[x,0,z],s:[.09,1.1,.09],a:[.3,0,1,1],c:'#4a4684'}); T(N,{p:[x,1.3,z],s:[.17,.24,.17],a:[rnd()*.8,.1,0,0],c:'#c8a0b0'}); }
  for(let i=0;i<60;i++){ const s=pick([-3,-2,-1,1,2,3,0]); if(k===0&&s===0) continue; const x=s*22+(rnd()-.5)*2.6,z=-6-rnd()*(L-12),sc=.95+rnd()*.12; T(P,{p:[x,0,z],s:[sc,sc*1.35,sc],a:[rnd(),0,1,1],c:pick(['#3a3f86','#6a4a86','#b0647e','#49508f'])}); T(U,{p:[x,1.62*sc,z],s:[.62,.6,.62],a:[rnd(),0,0,0],c:'#fff'}); }
  const g=new THREE.Group(), o={front,panel:k}, up=new THREE.Group(), add=(m)=>{ up.add(m); return m; };
  add(inst(box,B,mat(1,o))); add(inst(roof,F,mat(2,o))); add(inst(lan,N,mat(3,o))); add(inst(new THREE.BoxGeometry(1,1,1),S,mat(4,o))); add(inst(box,K,mat(7,o))); add(inst(coat,P,mat(7,o))); add(inst(umb,U,mat(6,o)));
  for(const x of [-2.68,2.68]) for(const z of [-2.2,-L+2.2]){ const r=new THREE.Mesh(box,mat(7,{c:'#7a5590'})); r.scale.set(.16,.62,4.4); r.position.set(x,0,z); up.add(r); const l=new THREE.Mesh(box,mat(5,{c:'#ffb07e',glow:{value:.8}})); l.scale.set(.2,.05,4.4); l.position.set(x,.62,z); up.add(l); }
  // 月门：收笔处留缺口的光环
  const ring=new THREE.Mesh(new THREE.TorusGeometry(4.3,.085,12,160,Math.PI*1.72),mat(5,{glow,draw,c:k%2?'#ff9aa0':'#ffd2c8'})); ring.rotation.z=-.55+k*.5; ring.position.set(0,3.9,-L+6.6); up.add(ring);
  const ring2=new THREE.Mesh(new THREE.TorusGeometry(4.62,.028,8,160,Math.PI*1.5),mat(5,{glow,draw,c:'#ffc27a'})); ring2.rotation.z=.2+k*.5; ring2.position.copy(ring.position); up.add(ring2);
  g.add(up); const mir=up.clone(true); mir.scale.y=-1; mir.traverse(m=>m.layers.set(1)); g.add(mir);
  const fl=new THREE.Mesh(new THREE.PlaneGeometry(WID,L).rotateX(-Math.PI/2).translate(0,0,-L/2),mat(0,o)); fl.frustumCulled=false; g.add(fl);
  for(const x of [-WID/2,WID/2]){ const r=new THREE.Mesh(new THREE.BoxGeometry(.9,1.6,L),mat(7,{c:'#3a2a5c'})); r.position.set(x,.2,-L/2); g.add(r); const l=new THREE.Mesh(new THREE.BoxGeometry(.25,.25,L),mat(5,{glow,c:'#ffbf72'})); l.position.set(x,1.1,-L/2); g.add(l); }
  return {g,front,glow,draw,ring}; }
let par=city; for(let k=0;k<NP;k++){ const p=build(k); if(k>0){ p.g.position.z=-L; } par.add(p.g); par=p.g; panels.push(p); }

// —— 龙灯电车：沿第二道折缝横贯
const train=new THREE.Group(); { const cars=[]; for(let i=0;i<14;i++){ const c=new THREE.Group(); const b=new THREE.Mesh(new THREE.BoxGeometry(7.2,2.4,2.3),mat(7,{c:i?'#e9c9d2':'#f6e2de'})); const w=new THREE.Mesh(new THREE.BoxGeometry(6.4,.85,2.36),mat(5,{c:'#ffc48a',glow:{value:.75}})); w.position.y=.25; const t=new THREE.Mesh(new THREE.BoxGeometry(7.2,.14,2.42),mat(5,{c:'#ff8f98',glow:{value:.8}})); t.position.y=-.75; c.add(b,w,t); if(!i){ const l=new THREE.Mesh(new THREE.SphereGeometry(1.25,24,16),mat(5,{c:'#fff2e6',glow:{value:1.6}})); l.position.x=4.3; c.add(l); } cars.push(c); train.add(c); } train.userData.cars=cars;
  const rail=new THREE.Mesh(new THREE.BoxGeometry(WID+4,.35,.9),mat(7,{c:'#6a5aa0'})); rail.position.set(0,6.1,0); train.add(rail); for(let x=-75;x<=75;x+=12.5){ const s=new THREE.Mesh(box,mat(7,{c:'#5a4f94'})); s.scale.set(.5,6,.5); s.position.x=x; train.add(s); } train.position.set(0,0,-L); panels[1].g.add(train); }
// —— 撑伞人
const hero=new THREE.Group(); { const c=new THREE.Mesh(coat,mat(7,{c:'#2f7f8c'})); c.scale.set(1,1.02,.86); c.position.y=.42; const hem=new THREE.Mesh(new THREE.TorusGeometry(.305,.012,6,32).rotateX(Math.PI/2),mat(5,{c:'#ff9a94',glow:{value:.7}})); hem.position.y=.43; hem.scale.z=.86;
  const sash=new THREE.Mesh(new THREE.CylinderGeometry(.186,.19,.10,20),mat(7,{c:'#f0a35e'})); sash.position.y=1.06; sash.scale.z=.88; const hd=new THREE.Mesh(new THREE.SphereGeometry(.125,18,14),mat(7,{c:'#8f4f3c'})); hd.position.y=1.56; hd.scale.set(1,1.12,1.04);
  const hair=new THREE.Mesh(new THREE.LatheGeometry([[0,.20],[.09,.185],[.15,.11],[.168,0],[.175,-.09],[.15,-.15],[.10,-.16],[0,-.13]].reverse().map((a,i,A)=>a).reduce((o,a,i,A)=>{ if(!i) return new THREE.SplineCurve(A.map(v=>new THREE.Vector2(Math.max(v[0],0),v[1]))).getPoints(40).map(v=>new THREE.Vector2(Math.max(v.x,0),v.y)); return o; },null),48),mat(7,{c:'#a85f45'})); hair.position.y=1.575; hair.rotation.z=.05;
  const col=new THREE.Mesh(new THREE.TorusGeometry(.115,.052,10,24).rotateX(Math.PI/2),mat(7,{c:'#ff8f96'})); col.position.y=1.425; const tail=new THREE.Mesh(new THREE.BoxGeometry(.095,.42,.025).translate(0,-.21,0),mat(7,{c:'#ff8f96'})); tail.position.set(-.05,1.42,.165); tail.rotation.set(-.16,0,-.12);
  const arm=(a,b,r)=>{ const A=new THREE.Vector3(...a),B=new THREE.Vector3(...b),m=new THREE.Mesh(new THREE.CapsuleGeometry(r,A.distanceTo(B),6,12),mat(7,{c:'#2b7483'})); m.position.copy(A).add(B).multiplyScalar(.5); m.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),B.sub(A).normalize()); return m; }; hero.add(hair,col,tail,arm([-.19,1.33,0],[-.25,.92,.02],.052),arm([.19,1.33,0],[.27,1.10,-.05],.052),arm([.27,1.10,-.05],[.10,1.17,-.15],.045));
  const legs=[-1,1].map(s=>{ const l=new THREE.Mesh(new THREE.CylinderGeometry(.055,.042,.5,10).translate(0,-.25,0),mat(7,{c:'#28285c'})); l.position.set(s*.09,.5,0); hero.add(l); return l; });
  const u=new THREE.Group(), top=new THREE.Mesh(umb,mat(6)); top.scale.set(.72,.62,.72); top.position.y=.72; const st=new THREE.Mesh(new THREE.CylinderGeometry(.012,.012,.95,8),mat(7,{c:'#5a3f74'})); st.position.y=.5; u.add(top,st); u.position.set(.07,1.02,-.03);
  hero.add(c,hem,sash,hd,u); hero.userData={legs,u}; }
const heroM=hero.clone(true); heroM.traverse(m=>m.layers.set(1)); const hg=new THREE.Group(); hg.add(hero); scene.add(hg); const hm=new THREE.Group(); hm.scale.y=-1; hm.add(heroM); scene.add(hm);
const mLegs=[],mU={}; { heroM.children.forEach((c,i)=>{ if(hero.userData.legs.includes(hero.children[i])) mLegs.push(c); if(hero.children[i]===hero.userData.u) mU.u=c; }); }
// —— 燕形信使
const wing=new THREE.BufferGeometry(); wing.setAttribute('position',new THREE.Float32BufferAttribute([0,0,-.5, 1,.16,.25, .1,.03,.2, 0,0,-.5, -.1,.03,.2, -1,.16,.25, 0,0,.1, .16,0,.75, .0,.02,.35, 0,0,.1, 0,.02,.35, -.16,0,.75],3)); wing.computeVertexNormals(); wing.setAttribute('uv',new THREE.Float32BufferAttribute(new Array(24).fill(0),2));
const birds=[...Array(9)].map((_,i)=>{ const b=new THREE.Group(), m=new THREE.Mesh(wing,mat(7,{c:'#ffd8d0'})), l=new THREE.Mesh(new THREE.SphereGeometry(.09,8,6),mat(5,{c:i%2?'#ffb27a':'#ff98a0',glow:{value:1.2}})); l.position.set(0,-.05,.1); b.add(m,l); b.scale.setScalar(.5); b.userData={o:rnd(),x:(rnd()-.5)*3.6,y:rnd()*1.8}; scene.add(b); return b; });
// —— 天空与金云
const skyM=new THREE.Mesh(new THREE.SphereGeometry(1200,48,32),mat(9)); skyM.frustumCulled=false; skyM.layers.enable(1); scene.add(skyM);
const clouds=[[-74,60,-116,74,15,.12],[82,74,-124,84,17,.37],[-78,124,-150,72,15,.61],[70,134,-156,66,14,.83],[-150,96,-250,150,34,.44],[158,132,-260,160,38,.7],[-60,34,-98,44,9,.27]].map((c,i)=>{ const g={value:0}, m=new THREE.Mesh(new THREE.PlaneGeometry(c[3],c[4]),mat(8,{glow:g,a:new THREE.Vector4(c[5],0,c[3],c[4])})); m.position.set(c[0],c[1],c[2]); m.userData={x:c[0],g,d:6.3+i*.2}; m.frustumCulled=false; scene.add(m); return m; });
// —— 时间线
const ANG=[0,38,20,12].map(a=>a*Math.PI/180);
const ring0=(v)=>panels[0].g.traverse(m=>{ if(m.geometry&&m.geometry.type==='TorusGeometry') m.visible=v; });
function update(t){ G.uT.value=t; const beat=.5;
  for(let k=1;k<NP;k++){ const a=4.0+(k-1)*.38, x=(t-a)/2.5; panels[k].g.rotation.x=ANG[k]*(io(x)+.035*Math.sin(clamp((t-a-2.2)/1.4)*Math.PI)); panels[k].front.value=Math.max(k===1?ss(1.6,4.2,t)*20-2:-3,ss(0,1,(t-a-.35)/1.9)*(L+12)-3); panels[k].glow.value=ss(a+1.2,a+2.0,t); }
  // 灯跟着脚步，一拍亮一段
  const hz=mix(-57.6,-70.2,(()=>{ const x=clamp(t/6.4); return x<.82?x*1.06:mix(.8692,1,Math.sin((x-.82)/.18*Math.PI/2)); })()); const st=Math.floor(t/beat), fr=clamp((t/beat-st)/.45); panels[0].front.value=56+(st+1-(1-fr)*(1-fr))*2.6; panels[0].glow.value=1; panels[0].draw.value=clamp(io((t-1.4)/2.3))*1.001; ring0(t>1.4);
  const v=1-ss(5.7,6.4,t), ph=t*Math.PI*2/1.0, bob=Math.abs(Math.sin(ph))*.028*v; for(const g of [hg,hm]) g.position.set(.12,g===hm?-bob:bob,hz);
  const look=ss(5.6,6.9,t); const L2=[hero.userData.legs,mLegs]; for(const l of L2) if(l.length===2){ l[0].rotation.x=Math.sin(ph)*.42*v; l[1].rotation.x=-Math.sin(ph)*.42*v; } for(const u of [hero.userData.u,mU.u]) if(u){ u.rotation.x=mix(-.10,.52,look)+Math.sin(ph*2)*.012*v; u.rotation.z=.06+Math.sin(t*.9)*.02; }
  train.userData.cars.forEach((c,i)=>{ const x=-104+(t-6.3)*50-i*7.7; c.position.set(x,7.6+Math.sin(x*.09)*.35,Math.sin(x*.07)*.5); c.rotation.z=Math.cos(x*.09)*.03; c.visible=Math.abs(x)<WID/2+1; });
  birds.forEach((b,i)=>{ const u=t-(i<4?3.5:6.2)-b.userData.o*1.1, s=u*(i<4?9:6.5); b.visible=u>0; b.position.set(b.userData.x*(i<4?Math.max(.35,1-u*.08):1+u*2.2)+Math.sin(u*1.7+i)*.7,(i<4?2.9+b.userData.y+Math.pow(Math.max(u-.7,0),1.7)*3.2:3+b.userData.y*3+io(u/3.4)*42),(i<4?-63:-74)-s); b.rotation.set(clamp(u-.6)*.6,Math.sin(u*1.7+i)*.2,Math.cos(u*1.7+i)*.4); b.children[0].scale.set(1-.22*Math.abs(Math.sin(u*9+i)),1+2.2*Math.sin(u*9+i),1); });
  clouds.forEach((c,i)=>{ c.userData.g.value=ss(c.userData.d,c.userData.d+1.5,t); c.visible=c.userData.g.value>.01; c.position.x=c.userData.x+(t-8)*(i%2?-1.3:1.3); });
  const til=io((t-4.7)/2.6), up=(x=>{x=clamp(x);return x*x*x*(x*(6*x-15)+10);})((t-5.7)/4.6); cam.fov=mix(mix(36,62,til),74,up); cam.position.set(mix(-.42,0,ss(0,5,t))+Math.sin(t*.8)*.03,mix(mix(1.42,1.15,til),31,up),mix(-51.6,-66.3,ss(-1.4,7.0,t))); cam.rotation.set(mix(mix(.045,.36,til),.365,up),mix(-.035,0,ss(0,5,t)),Math.sin(t*.55)*.004,'YXZ'); cam.updateProjectionMatrix(); cam.updateMatrixWorld(); G.uCam.value.copy(cam.position); }
function render(t){ update(t); scene.updateMatrixWorld(); const {main,refl}=post; G.tRefl.value=null; G.uRes.value.set(refl.width,refl.height); cam.layers.set(1); R.setRenderTarget(refl); R.clear(); R.render(scene,cam);
  G.tRefl.value=refl.textures[0]; G.uRes.value.set(main.width,main.height); cam.layers.set(0); R.setRenderTarget(main); R.clear(); R.render(scene,cam); post.run(.34,ss(0,.5,t)*1); }
let playing=false,t0=0; const S=document.getElementById('s'),M=document.getElementById('m'); S.oninput=()=>{playing=false;render(+S.value);M.textContent=(+S.value).toFixed(2)+' 秒';};
document.getElementById('p').onclick=()=>{ playing=!playing; t0=performance.now()-S.value*1000; const f=()=>{ if(!playing)return; const t=((performance.now()-t0)/1000)%DUR; S.value=t; render(t); M.textContent=t.toFixed(2)+' 秒'; requestAnimationFrame(f); }; f(); };
const status={frame:0,total:0,done:false,error:null}; const save=async(name,i,fmt='jpg')=>{ const b=await new Promise(r=>cv.toBlob(r,fmt==='png'?'image/png':'image/jpeg',.95)); const r=await fetch(`/api/frame?shot=${name}&i=${i}&fmt=${fmt}`,{method:'POST',body:b}); if(!r.ok) throw new Error('保存失败 '+r.status); };
window.sb={render,status,stills:async(ts,name='stills')=>{ for(const t of ts){ render(t); await save(name,Math.round(t*100)); } return ts.length; },
  export:async(name='test10',from=0)=>{ playing=false; const n=DUR*FPS; Object.assign(status,{frame:from,total:n,done:false,error:null}); try{ for(let i=from;i<n;i++){ render(i/FPS); await save(name,i); status.frame=i+1; } status.done=true; }catch(e){ status.error=String(e); } }};
try{ const t=+(q.get('t')||0); S.value=t; render(t||.6); M.textContent='就绪'; window.sb.ready=true; }catch(e){ M.textContent=String(e); throw e; }
