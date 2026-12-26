import Foundation
import simd
// ───────── 裂缝就是纸缝：竹壳剖开，镜头从两层城之间穿进去 ─────────
let tSlit = B(21.25), slitR: Float = 500, slitC = V2(2560,134)
func slitX(_ e: Float) -> Float { mix(slitC.x+slitR+335,330,easeIO(e/1.2903,1.75)) }
/// 上下两层城之间的航线：正中间最空，过了石钵再压到水面上，接住下一镜的起点
func slitP(_ e: Float) -> V3 { let x = slitX(e); let y = mix(9,134,ss(330,1080,x))+66*exp(-pow((x-1972)/300,2)); let z = mix(rz(330)-5,0,0); let zz = spl([(330,V3(z,0,0)),(480,V3(rz(480)-2,0,0)),(760,V3(rz(760)*0.7,0,0)),(1300,V3(20,0,0)),(1972,V3(rz(-2050),0,0)),(2160,V3(slitZ,0,0)),(2900,V3(0,0,0)),(3500,V3(0,0,0))],x).x; return V3(x,y,zz) }
let slitZ: Float = { var b: (Float,Float) = (-1,0); for k in 0..<41 { let z = -330+Float(k)*16.5; if abs(z-rz(horaiS)) < 125 { continue }; var m: Float = 999; for q in glowTowers { if q.x > 1500 && q.x < 2700 { let zt = mix(20,z,ss(1300,2080,q.x))*(1-ss(2080,2900,q.x)*0.6); if q.y > 100 { m = min(m,abs(q.z-zt)) } }; if q.x < -1500 { let x = -60-q.x; let zt = mix(20,z,ss(1300,2080,x)); if 267-q.y < 168 { m = min(m,abs(q.z-zt)) } } }; m -= abs(z)*0.12; if m > b.0 { b = (m,z) } }; print("穿纸缝 横偏 \(b.1) 净空 \(b.0)"); return b.1 }()
func slitO(_ e: Float) -> Float { 0.012+1.55*pow(lin(-0.22,0.52,e),2.1) }
/// 竹壳上离裂口 d 米的一点，和那里的切向（着色器里同一个积分）
func shellP(_ e: Float,_ d: Float,_ sd: Float) -> (V3,V3) { let A: Float = 105/57.2958, L = A*slitR; let da = (L-d)/40; let op = slitO(e); var ph = A; var p = slitC+slitR*V2(cos(A),sin(A)*sd); for i in 0..<40 { let g = ss(L*0.12,L,(Float(i)+0.5)*da); ph -= da/slitR*(1-op*g); p += da*V2(sin(ph),-cos(ph)*sd) }; return (V3(p.x,p.y,0),V3(-sin(ph),cos(ph)*sd,0)) }
func cSlit(_ t: Float) -> Cam { let e = t-tSlit; let p = slitP(e); let l = slitP(e+0.16); let k = ss(0.55,1.25,e); let d0 = normalize(V3(-1,(l.y-p.y)*0.0022,(l.z-p.z)*0.0022)); let d1 = V3(-cos(0.06),sin(0.06),0); return Cam(p,p+normalize(mix(d0,d1,k))*100,spl([(0,V3(64,0,0)),(0.55,V3(92,0,0)),(1.29,V3(78,0,0))],e).x,0.05*sin(e*2.4)) }
func sSlit(_ t: Float,_ f: inout Fr) { sCity(t,&f); f.dyn["plate"] = nil; let e = t-tSlit; for sd in [Float(-1),1] { f.add("shell",Ins(matrix_identity_float4x4,V3(0.34,0.46,0.24),1.25*exp(-e*4.5),k: 13,y: slitO(e),z: sd)) }; f.near = 0.5; f.ex = 1.05+0.55*exp(-e*3.0); f.fade = V4(1,0.93,0.78,0.20*exp(-pow((e-0.30)/0.12,2))) }
// ───────── 海 ─────────
let seaY: Float = -8
struct Islet { var x, z, r, h, ph: Float; var k: Int }   // k 0 洲浜  1 立岩  2 高峰
let islets: [Islet] = [
  // 纸的近岸（开卷那一镜的前景）
  Islet(x: -760,z: 1260,r: 120,h: 34,ph: 0.4,k: 0),Islet(x: -520,z: 1080,r: 44,h: 70,ph: 2.1,k: 1),Islet(x: -585,z: 1050,r: 24,h: 40,ph: 4.0,k: 1),Islet(x: 640,z: 1180,r: 80,h: 24,ph: 3.1,k: 0),
  // 对岸：蓬莱和它的一串岛
  Islet(x: -1500,z: -3900,r: 560,h: 980,ph: 1.2,k: 2),Islet(x: -2250,z: -3500,r: 260,h: 430,ph: 2.7,k: 2),Islet(x: -760,z: -3500,r: 230,h: 330,ph: 5.0,k: 2),Islet(x: -300,z: -2700,r: 190,h: 46,ph: 0.9,k: 0),Islet(x: -1150,z: -2350,r: 90,h: 120,ph: 3.7,k: 1),
  // 塔町外面（羽衣那几镜往下看见的）
  Islet(x: 1330,z: -1420,r: 170,h: 42,ph: 1.9,k: 0),Islet(x: 1560,z: -1210,r: 40,h: 66,ph: 0.2,k: 1),Islet(x: 2450,z: -1950,r: 240,h: 52,ph: 2.4,k: 0),Islet(x: 2790,z: -1700,r: 60,h: 110,ph: 4.4,k: 1),Islet(x: 2850,z: -1640,r: 32,h: 58,ph: 1.4,k: 1),
  Islet(x: 3560,z: -420,r: 150,h: 38,ph: 3.3,k: 0),Islet(x: 3900,z: 520,r: 210,h: 50,ph: 0.7,k: 0),Islet(x: 3480,z: 960,r: 46,h: 84,ph: 5.4,k: 1),
  // 卷首外面
  Islet(x: -3900,z: -820,r: 210,h: 48,ph: 4.6,k: 0),Islet(x: -3650,z: 760,r: 170,h: 40,ph: 2.0,k: 0),Islet(x: -4700,z: 420,r: 260,h: 380,ph: 1.0,k: 2)]
func isletR(_ a: Float,_ ph: Float) -> Float { 1+0.20*sin(a*2+ph)+0.11*sin(a*3+ph*1.7)+0.05*sin(a*5+ph*2.3) }
/// 从海里一路走到纸上的鸟居：越远越大
let seaGates: [(V3,Float,Float)] = [(V3(-3080,0,-70),62,0.10),(V3(-3330,0,-150),84,0.22),(V3(-3680,0,-190),118,0.30),(V3(-4200,0,-120),170,0.18),(V3(-5000,0,60),250,0.02),
  (V3(3110,0,rz(2600)+10),58,0.05),(V3(3380,0,rz(2600)-60),92,-0.18),(V3(3860,0,rz(2600)-90),150,-0.10),(V3(2620,0,-1500),40,0.9),(V3(1450,0,-1130),30,1.5),(V3(-300,0,-2300),110,1.35),(V3(-610,0,1190),26,0.8)]
func pine(_ K: inout Kit,_ p: V3,_ h: Float,_ a: Float) { let M = T4(p)*R4(a,V3(0,1,0)); var q = V3.zero; var tl: Float = 0.30; for i in 0..<4 { let L = h*0.27; let d = V3(sin(tl),cos(tl),0); K.put("cyl",M*T4(q+d*L*0.5)*R4(-tl,V3(0,0,1))*S4(V3(h*(0.060-0.010*Float(i)),L*1.1,h*(0.060-0.010*Float(i)))),V3(0.19,0.13,0.10)); q += d*L; tl = [Float(-0.42),0.20,-0.05,0][i]; if i >= 1 { for s in [Float(-1),1] { let w = h*K.g.r(0.34,0.50)*(1-0.13*Float(i)); K.put("sph",M*T4(q+V3(s*w*0.55,h*0.01*Float(i),K.g.r(-0.2,0.2)*w))*S4(V3(w*1.35,w*0.30,w)),V3(0.10,0.17,0.13)*K.g.r(0.8,1.3)) } } }; K.put("sph",M*T4(q+V3(0,h*0.05,0))*S4(V3(h*0.46,h*0.15,h*0.38)),V3(0.11,0.19,0.14)) }
func buildSea(_ E: Eng) {
  // 竹壳（只是网格，形状在着色器里算）、岛、龙背、船帆
  let sh = MB(); sh.surf(200,60) { u,v in V3(u,0,v-0.5) }; E.mesh("shell",sh)
  func isl(_ n: String,_ f: @escaping (Float,Float) -> Float) { let b = MB(); b.surf(120,44) { u,v in let a = -u*2*PI; let r = v; return V3(cos(a)*r,f(r,a),sin(a)*r) }; E.mesh(n,b) }
  func nz(_ a: Float,_ r: Float,_ k: Float) -> Float { sin(a*5+r*k)*0.5+sin(a*9-r*k*1.7+1)*0.3+sin(a*17+r*k*2.3)*0.2 }
  isl("isl0") { r,a in let q = 1-pow(r,2.6); return q <= 0 ? -0.10 : pow(q,0.62)*(1+0.10*nz(a,r,6)*r)-0.10*r }
  isl("isl1") { r,a in max(-0.10,1.02*pow(max(0,1-pow(r,3.4)),0.9)*(1+0.16*nz(a,r,9)*r)-0.10*r) }
  let pk: [(Float,Float,Float,Float)] = [(0.02,0.02,0.98,0.46),(-0.24,0.10,0.66,0.34),(0.27,-0.08,0.54,0.36),(0.10,0.32,0.40,0.34),(-0.12,-0.30,0.46,0.32),(-0.50,-0.12,0.24,0.28),(0.52,0.22,0.22,0.28)]; func rn(_ x: Float,_ z: Float) -> Float { var h: Float = 0, w: Float = 0.5, k: Float = 5.2; for i in 0..<4 { let c = Float(i)*1.7; let v = sin(x*k+c+1.3*sin(z*k*0.7+c))*sin(z*k*0.9-c*1.3+1.1*sin(x*k*0.8)); h += w*(1-abs(v)*2); w *= 0.5; k *= 2.05 }; return h }
  isl("isl2") { r,a in let x = cos(a)*r, z = sin(a)*r; var h: Float = 0; for (px,pz,ph,pr) in pk { let d = length(V2(x-px,z-pz))/pr; h = max(h,ph*(0.62*exp(-d*d*2.6)+0.38*max(0,1-d*0.9))) }; let n = rn(x,z); let base = 0.10*(1-pow(r,3)); h = max(h,base)*(1+0.22*n)+0.03*n*(1-r); return r > 0.985 ? -0.06 : h*ss(1.0,0.82,r)-0.02 }
  let hp = MB(); tube(hp,80,18,{ u in let a = u*PI; return V3(cos(a),sin(a)*1.05-0.10,0.10*sin(u*7)) },{ u in 0.17*(0.72+0.28*sin(u*PI)) }); E.mesh("hump",hp)
  let hl = MB(); hl.surf(40,14) { u,v in let x = u*2-1, a = (v-0.5)*PI; let w = pow(max(0,1-pow(abs(x),2.6)),0.6); let sheer = 0.42*pow(abs(x),2.4)*(x > 0 ? 1.3 : 0.9); return V3(x,sheer-cos(a)*0.30*w,sin(a)*0.26*w) }; E.mesh("hull",hl)
  var K = Kit(61,0)
  for q in islets { let S = V3(q.r,q.h,q.r); var i = Ins(T4(V3(q.x,seaY,q.z))*R4(0,V3(0,1,0))*S4(S),q.k == 0 ? V3(0.15,0.17,0.15) : V3(0.17,0.17,0.20),0,k: 15,y: q.ph,z: Float(q.k)); i.par.w = 0; K.bag["isl\(q.k)",default: []].append(i)
    func top(_ u: Float,_ a: Float) -> V3 { let R = q.r*isletR(a,q.ph)*u; let h = q.k == 2 ? 0.06 : pow(1-pow(u,q.k == 0 ? 2.6 : 3.4),q.k == 0 ? 0.62 : 0.9); return V3(q.x+cos(a)*R,seaY+q.h*h*0.97-q.h*0.10*u-0.5,q.z+sin(a)*R) }
    if q.k == 0 { let n = Int(3+q.r/40); for j in 0..<n { let a = q.ph+Float(j)*2.4+0.6; pine(&K,top(0.30+0.34*fract(Float(j)*0.62),a),q.r*K.g.r(0.26,0.42)+14,a) }; let a = q.ph+1.2; let p = top(0.12,a); if q.r > 100 { K.house(T4(p)*R4(a,V3(0,1,0)),q.r*0.17,q.r*0.13,q.r*0.09,false,2.0); K.torii(T4(top(0.62,a+0.5))*R4(-(a+0.5),V3(0,1,0)),q.r*0.15,q.r*0.15) }; for j in 0..<3 { K.lantern(T4(top(0.80,a-0.7+Float(j)*0.5)),V3(0,3.5,0),2.0,3.0) } }
    if q.k == 1 { pine(&K,top(0.12,q.ph),q.r*0.75+10,q.ph) }
    if q.k == 2 { for j in 0..<16 { let a = Float(j)*2.4+q.ph, u = 0.80+0.10*fract(Float(j)*0.618); pine(&K,top(u,a)+V3(0,q.r*0.02,0),q.r*K.g.r(0.10,0.17)+10,a) }; if q.r > 400 { let p = V3(q.x+q.r*0.03,seaY+q.h*0.93,q.z+q.r*0.03); K.pagoda(T4(p),86,150,5,false); K.put("cyl",T4(p-V3(0,30,0))*S4(V3(110,64,110)),V3(0.20,0.19,0.21)) } } }
  for (p,w,a) in seaGates { K.torii(T4(V3(p.x,seaY-w*0.10,p.z))*R4(a,V3(0,1,0)),w,w*0.94) }
  // 夫妇岩之间的注连绳
  let A = V3(2790,seaY+92,-1700), Bp = V3(2850,seaY+48,-1640); for i in 0..<26 { let u = Float(i)/25; let p = mix(A,Bp,u)-V3(0,34*u*(1-u)*2,0); K.put("sph",T4(p)*S4(V3(6.5,6,6.5)),V3(0.70,0.60,0.38)); if i%6 == 3 { K.box(T4(p),V3(0,-9,0),V3(5,13,1),V3(0.85,0.84,0.80)) } }
  E.still("sea",K.bag) }
/// 渔火：几条松松的弧线，留大片空水
let fleet: [(V3,Float,Float)] = { var g = RNG(23); var o: [(V3,Float,Float)] = []; func line(_ a: V2,_ b: V2,_ bow: Float,_ n: Int) { for i in 0..<n { let gp = Float(i/3)+0.16*Float(i%3)*(1+g.f()); let u = min(1,(gp+g.r(0,0.35))/(Float((n+2)/3)-0.4)); let d = b-a, m = normalize(V2(-d.y,d.x)); let p = a+d*u+m*(bow*4*u*(1-u))+V2(g.r(-55,55),g.r(-70,70)); o.append((V3(p.x,seaY,p.y),atan2(d.y,d.x)+g.r(-0.4,0.4),g.r(1.5,2.3))) } }
  line(V2(-1100,-1200),V2(1050,-2300),260,13); line(V2(1700,-1500),V2(3500,-1100),-190,10); line(V2(3250,-150),V2(4400,1250),180,8); line(V2(-420,1330),V2(980,1420),-90,7); line(V2(-3300,-1150),V2(-4700,-420),160,7); return o }()
let shipP0 = V3(620,seaY,-1950)
func seaAdd(_ f: inout Fr) { let t = f.t; if !f.stat.contains("sea") { f.stat.append("sea") }; let c = f.cam.p; var gl: [Ins] = [], v: [Ins] = [], dc: [Ins] = []
  func streak(_ p: V3,_ w: Float,_ L: Float,_ col: V3,_ a: Float) { let d = V2(c.x-p.x,c.z-p.z); let l = max(1,length(d)); let D = d/l; let LL = min(L*min(3.5,l/max(60,c.y-seaY)*0.55),l*0.6); gl.append(Ins(T4(V3(p.x+D.x*LL*0.5,seaY+2.6,p.z+D.y*LL*0.5))*R4(atan2(-D.y,D.x),V3(0,1,0))*S4(V3(LL,1,w)),col,a,k: 23,y: p.x*0.013,z: L)) }
  for (i,b) in fleet.enumerated() { let dr = V3(cos(b.1),0,sin(b.1))*(3.0*(t-70)*0.6); let bob = 0.9*sin(t*1.1+Float(i)*1.9); let p = b.0+dr+V3(0,1.2+bob,0); let M = T4(p)*R4(-b.1,V3(0,1,0))*R4(0.05*sin(t*0.9+Float(i)),V3(1,0,0))*S4(V3(repeating: b.2*10.5)); f.add("hull",Ins(M*S4(V3(1.25,1.5,1.1)),V3(0.16,0.11,0.09))); f.add("box",Ins(M*T4(V3(-0.15,0.22,0))*S4(V3(0.62,0.26,0.34)),V3(1,0.58,0.24),1.5,k: 5)); f.add("roof",Ins(M*T4(V3(-0.15,0.34,0))*S4(V3(0.86,0.24,0.56)),roofC*1.3)); f.add("sph",Ins(M*T4(V3(1.05,0.72,0))*S4(V3(0.22,0.28,0.22)),V3(1,0.52,0.20),4.2,k: 5)); streak(p,b.2*9,170,V3(1,0.56,0.24),0.52); v.append(Ins(T4(p+V3(0,b.2*5,0))*S4(V3(b.2*30,b.2*30,1)),V3(1,0.55,0.24),0.20,k: 21,z: 1)) }
  // 寻龙的大船：满帆，帆里透着灯
  do { let s: Float = 96; let p = shipP0+V3(5.0*(t-70),3+2.5*sin(t*0.7),-1.6*(t-70)); let M = T4(p)*R4(0.30,V3(0,1,0))*R4(0.045*sin(t*0.62),V3(0,0,1))*R4(0.05*sin(t*0.5+1),V3(1,0,0))*S4(V3(repeating: s)); f.add("hull",Ins(M*S4(V3(1.25,1.25,1.25)),V3(0.30,0.09,0.06))); f.add("box",Ins(M*T4(V3(-0.80,0.40,0))*S4(V3(0.50,0.34,0.40)),V3(1,0.60,0.28),0.9,k: 5)); f.add("roof",Ins(M*T4(V3(-0.80,0.57,0))*S4(V3(0.72,0.24,0.62)),roofC*1.4)); for (x,h,w) in [(Float(0.14),Float(1.72),Float(1.02)),(0.78,1.15,0.66)] { f.add("cyl",Ins(M*T4(V3(x,h*0.55,0))*S4(V3(0.05,h*1.15,0.05)),V3(0.20,0.13,0.09))); f.add("cloth",Ins(M*T4(V3(x+0.05,h*0.62,0))*R4(PI/2-0.24,V3(0,1,0))*S4(V3(w,h*0.80,0.7)),V3(0.88,0.80,0.66),0,k: 16,y: 0.13,z: x*5)); for q in 0..<6 { f.add("box",Ins(M*T4(V3(x+0.05,h*(0.25+0.148*Float(q)),0))*R4(PI/2-0.24,V3(0,1,0))*S4(V3(w*1.04,0.018,0.03)),V3(0.22,0.14,0.09))) } }; for q in 0..<5 { f.add("sph",Ins(M*T4(V3(-0.95+0.46*Float(q),0.36,0.24))*S4(V3(repeating: 0.075)),V3(1,0.52,0.20),4,k: 5)) }; streak(p,60,170,V3(1,0.58,0.28),0.6); v.append(Ins(T4(p+V3(0,s*0.7,0))*S4(V3(s*4.6,s*4.6,1)),V3(1,0.62,0.32),0.13,k: 21,z: 1)) }
  // 龙：几道背脊从水里起伏过去，绕着大船
  for i in 0..<6 { let u = Float(i); let w = t*0.17-u*0.235; let q = V3(shipP0.x+250+cos(w)*760,0,shipP0.z-90+sin(w)*430); let tg = normalize(V3(-sin(w)*760,0,cos(w)*430)); let sz: Float = [96,122,112,92,70,46][i]; let up = 0.5+0.5*sin(t*0.9-u*1.15); let y = seaY-sz*0.55+sz*0.62*up; let M = T4(V3(q.x,y,q.z))*R4(atan2(-tg.z,tg.x),V3(0,1,0))*S4(V3(sz,sz,sz)); f.add("hump",Ins(M,V3(0.15,0.36,0.34),0.06,k: 10)); for k in 1..<10 { let a = Float(k)/10*PI; f.add("cone",Ins(M*T4(V3(cos(a),sin(a)*1.05-0.10,0)*1.10)*R4(a-PI/2,V3(0,0,1))*S4(V3(0.20,0.26,0.05)),V3(0.30,0.55,0.48))) }; dc.append(Ins(T4(V3(q.x,seaY+2.2,q.z))*R4(atan2(-tg.z,tg.x),V3(0,1,0))*S4(V3(sz*4.6,1,sz*2.6)),V3(0.74,0.82,0.94),0.55,k: 25,y: up)) }
  for q in islets where q.r < 300 { let R = q.r*1.9+40; dc.append(Ins(T4(V3(q.x,seaY+2.0,q.z))*S4(V3(R*2,1,R*2)),V3(0.74,0.82,0.94),0.60,k: 24,y: q.ph,z: q.r/R)) }
  for (p,w,_) in seaGates { for s in [Float(-1),1] { _ = s }; streak(p+V3(0,w*0.5,0),w*0.9,w*1.1,V3(0.85,0.16,0.10),0.20) }
  // 压着海面的几层薄霞，隔开远近
  for (x,z,w,h,a) in [(Float(-1700),Float(-3100),Float(2600),Float(150),Float(0.34)),(-300,-3250,1900,120,0.30),(900,-2850,1700,100,0.24),(2600,-2500,1900,120,0.26),(-3900,-1400,1900,130,0.26),(4300,200,1500,110,0.22),(-4300,900,1700,120,0.24)] { for q in 0..<5 { let u = Float(q)-2; v.append(Ins(T4(V3(x+u*w*0.20+14*sin(t*0.05+u),seaY+44+18*sin(u*1.7+x),z+u*70))*S4(V3(w*0.52,h*(1.15-0.14*abs(u)),1)),V3(0.40,0.40,0.62),a*0.6,k: 21,y: x*0.01+u)) } }
  f.tra.insert(("plate+",gl),at: 0); f.tra.insert(("plate",dc),at: 0); f.tra.append(("puff+",v.filter { $0.par.z > 0.5 })); f.tra.append(("puff",v.filter { $0.par.z < 0.5 })) }
// ───────── 富士前的鸟居：一座比一座大，左右错开 ─────────
struct Gate { var r, off, w: Float }
let gates: [Gate] = [Gate(r: 1250,off: 1.2,w: 9),Gate(r: 1232,off: -2.4,w: 12.5),Gate(r: 1207,off: 3.2,w: 10.5),Gate(r: 1170,off: -4.2,w: 20),Gate(r: 1143,off: 4.6,w: 30),Gate(r: 1121,off: -4.0,w: 23),Gate(r: 1084,off: 1.0,w: 62)]
func gateA(_ r: Float) -> Float { 0.02+0.00016*(1250-r) }
func gateP(_ i: Int) -> (p: V3,d: V3,s: V3) { let g = gates[i], a = gateA(g.r); let d = V3(cos(a),0,sin(a)), s = V3(-sin(a),0,cos(a)); return (d*g.r+s*g.off,d,s) }
func gatesBuild(_ K: inout Kit) { for i in gates.indices { let g = gates[i], q = gateP(i); let y = max(-2,fujiY(q.p.x,q.p.z)); K.torii(T4(V3(q.p.x,y-1,q.p.z))*R4(-gateA(g.r),V3(0,1,0)),g.w,g.w*(i%2 == 0 ? 0.96 : 0.90)) }
  // 不在航线上的：近的擦边，远的压着岸，拉开几层速度
  for (r,off,w,ro) in [(Float(1243),Float(27),Float(8.5),Float(-0.25)),(1205,-46,13,0.35),(1136,96,34,-0.25),(1092,-190,78,0.22),(1074,300,44,-0.3)] { let a = gateA(r); let d = V3(cos(a),0,sin(a)), s = V3(-sin(a),0,cos(a)); let p = d*r+s*off; let y = max(-3,fujiY(p.x,p.z)); K.torii(T4(V3(p.x,y-w*0.06,p.z))*R4(-a+ro,V3(0,1,0)),w,w*0.92) }
  for (r,off,s) in [(Float(1228),Float(-15),Float(2.6)),(1192,30,4.4),(1150,-58,6),(1112,60,7)] { let a = gateA(r); let d = V3(cos(a),0,sin(a)), sv = V3(-sin(a),0,cos(a)); let p = d*r+sv*off; K.box(T4(V3(p.x,0,p.z)),V3(0,s*0.3,0),V3(s*0.32,s*1.3,s*0.32),stoneC); K.put("hip",T4(V3(p.x,s*1.35,p.z))*S4(V3(s*1.0,s*0.40,s*1.0)),stoneC*0.8); K.box(T4(V3(p.x,0,p.z)),V3(0,s*1.12,0),V3(s*0.5,s*0.42,s*0.5),V3(1,0.58,0.24),2.4) } }
