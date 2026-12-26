import Foundation
import simd
// ───────── 竹 × RGB 电线杆：节是箍了钢带的水泥，缝里流着彩色的光，横担上长竹枝；杆身开一扇椭圆的金襖 ─────────
let plH: Float = 1.55, plR: Float = 0.60, plD: Float = 1.98   // 一节多高、半径、门心高
func hueC(_ x: Float) -> V3 { // 黄 → 桃红 → 紫 → 青 → 绿，绕一圈回来
  let k = [V3(1.0,0.72,0.12),V3(1.0,0.22,0.44),V3(0.56,0.24,1.0),V3(0.14,0.62,1.0),V3(0.22,1.0,0.46)]; let u = fr1(x)*5; let i = Int(u)%5; return mix(k[i],k[(i+1)%5],ss(0,1,u-floor(u))) }
func plRad(_ y: Float) -> Float { let v = fr1(y/plH)*plH; let q = min(v,plH-v); return plR-0.0135*y+0.045*exp(-pow(q/0.055,2))-0.020*sin(PI*v/plH) }
func poleKit() { let s: Float = 0.025
  let conc = V3(0.30,0.295,0.315), steel = V3(0.42,0.44,0.50), gr = V3(0.16,0.52,0.22)
  func ell(_ p: V3) -> Float { (V2(p.x/0.40,(p.y-plD)/0.93)).lenE }
  func trunk(_ nm: String,_ y0: Float,_ y1: Float,_ door: Bool) { vP(nm,V3(-0.75,y0,-0.75),V3(0.75,y1,0.75),0,s) { p in let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); let R = plRad(p.y); if r > R+0.05 { return 0 }; let v = fr1(p.y/plH)*plH, q = min(v,plH-v)
      if door && p.z > 0 { let e = ell(p); if e < 1.0 { // 椭圆洞：里面是紫到蓝的一小间，门扇滑进两边
            if r > R-0.10 { return 0 }; let dep = R-0.10-r; if dep < 0.045 { let ax = abs(p.x); let open: Float = 0.20; if ax > open { // 门扇
                let u = ax-open; if u < 0.02 { return vx(V3(0.50,0.37,0.16),2) }; let cl = fbm3(V3(p.x*3.2,p.y*6.5,2),3); let line = abs(cl-0.50) < 0.022 || abs(cl-0.60) < 0.014; return vx(line ? V3(0.62,0.40,0.10) : cl > 0.55 ? V3(1.0,0.84,0.46) : V3(0.94,0.66,0.22),4) }; return 0 }
            if dep < 0.20 { return 0 }; let w = max(0,1-abs(p.x)/0.36), h = (p.y-plD)/0.93; return dep < 0.26 ? vx(mix(mix(V3(0.17,0.10,0.54),V3(0.50,0.15,0.46),ss(-0.9,0.6,h)),V3(0.50,0.38,0.46),pow(w,2.6)*0.75),2) : 0 }
        if e < 1.16 && r > R-0.12 { return e > 1.12 || e < 1.035 ? vx(V3(1.0,0.80,0.34),4) : vx(V3(0.46,0.30,0.11),2) } }
      if q < 0.050 { if r > R-0.03 { let bolt = nr(an*9/PI)*PI/9*R < 0.022 && q < 0.022; return bolt ? vx(V3(0.62,0.64,0.70),4) : vx(steel*(q > 0.038 ? 0.55 : 1),4) } }
      if r > R { return 0 }; if r < R-0.10 { return 0 }
      // 竖缝：十二道，里面走光（光另放）；缝口压暗
      let u = an*4/PI; let d = nr(u)*PI/4*R; if d < 0.026 && q > 0.085 && r > R-0.05 { return 0 }; if d < 0.05 && q > 0.07 { return vx(conc*0.42) }
      let n = vn3(V3(an*7,p.y*2.2,3)), n2 = vn3(V3(an*40,p.y*30,5)); let moss = ss(0.9,0.1,p.y)*ss(0.45,0.7,n); var c = conc*(0.72+0.38*n+0.20*(n2-0.5)); c = mix(c,V3(0.30,0.42,0.30),0.35*ss(0.5,0.8,vn3(V3(an*3,p.y*0.8,9)))); c = mix(c,V3(0.10,0.17,0.07),moss); return vx(c) } }
  trunk("@pl0",0,plH*3,true); trunk("@pl1",0,plH*3,false); trunk("@pl2",plH*3,plH*7,false)
  // 缝里的光：一小段一小段，各自上色，颜色就能顺着杆子往上流
  vP("@pls",V3(-0.7,0,-0.7),V3(0.7,0.15,0.7),0,s) { p in let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); let d = nr(an*4/PI)*PI/4*0.56; return d < 0.026 && r < 0.575 && r > 0.535 && p.y < 0.15 ? vx(V3(1,1,1),2) : 0 }
  // 门那一段：门脸前面不走光
  vP("@plsd",V3(-0.7,0,-0.7),V3(0.7,0.15,0.7),0,s) { p in if p.z > 0 && abs(p.x) < 0.50 { return 0 }; let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); let d = nr(an*4/PI)*PI/4*0.56; return d < 0.026 && r < 0.575 && r > 0.535 ? vx(V3(1,1,1),2) : 0 }
  vP("@plr",V3(-0.75,-0.03,-0.75),V3(0.75,0.03,0.75),0,s) { p in let r = length(V2(p.x,p.z)); return r < 0.665 && r > 0.60 && abs(p.y) < 0.0125 ? vx(V3(1,1,1),2) : 0 }
  // 竹拉手：三节青竹带两片叶
  vP("@plk",V3(-0.09,-0.34,-0.05),V3(0.22,0.34,0.09),0,0.0125) { p in let y = p.y+0.30; if y > 0 && y < 0.56 { let v = fr1(y/0.187)*0.187, q = min(v,0.187-v); if length(V2(p.x,p.z-0.02)) < (q < 0.014 ? 0.040 : 0.031) { return vx(q < 0.014 ? V3(0.50,0.86,0.34) : gr*(1.2+0.6*vn3(p*30))) } }; for (y0,k) in [(Float(0.10),Float(0.5)),(-0.07,-0.25)] { let u = p.x/0.19, c = y0+k*p.x-0.5*p.x*p.x; if u > 0.05 && u < 1 && abs(p.y-c) < 0.032*sin(PI*pow(u,0.75)) && abs(p.z-0.045) < 0.0125 { return vx(V3(0.30,0.78,0.26)) } }; return 0 }
  // 横担：两根方钢，瓷瓶一叠一叠；杆上变压器两只
  vP("@plc",V3(-0.14,-0.14,-1.35),V3(0.14,0.52,1.35),0,s) { p in let az = abs(p.z); if abs(p.y) < 0.055 && abs(p.x) < 0.055 && az < 1.3 { return vx(steel*(0.8+0.3*vn3(p*6)),4) }; for z in [Float(0.55),0.90,1.22] { let r = length(V2(p.x,az-z)); if p.y > 0.05 && p.y < 0.42 { let k = fr1((p.y-0.05)/0.092); if r < (k < 0.45 ? 0.088 : 0.045) { return vx(V3(0.86,0.88,0.90)*(k < 0.45 ? 1 : 0.7)) } }; if p.y >= 0.42 && p.y < 0.47 && r < 0.06 { return vx(V3(0.5,1.0,0.8),2) } }; return 0 }
  vP("@plt",V3(-0.42,-0.62,-0.42),V3(0.42,0.62,0.42),0,s) { p in let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); if abs(p.y) < 0.50 { let fin = fr1(an*14/PI) < 0.35; let R: Float = abs(p.y) < 0.36 && fin ? 0.38 : 0.34; if r < R { return abs(p.y-0.42) < 0.02 ? vx(V3(1,1,1),2) : r > 0.29 ? vx(V3(0.33,0.35,0.38)*(fin ? 1.1 : 0.75)) : p.y > 0.46 || p.y < -0.46 ? vx(V3(0.30,0.31,0.34)) : 0 } }; if p.y >= 0.5 && p.y < 0.60 { return length(V2(abs(p.x)-0.15,p.z)) < 0.045 ? vx(V3(0.85,0.87,0.9)) : 0 }; return 0 }
  // 竹枝：一根细枝，叶子成簇地垂
  for k in 0..<3 { var g = RNG(UInt64(41+k*13)); let V = VG(s,V3(-0.1,-1.1,-1.2),V3(2.5,1.7,1.2)); var tip: [(V3,V3)] = []; func stem(_ a: V3,_ b: V3,_ bow: Float,_ r: Float) { V.tube({ mix(a,b,$0)+V3(0,bow*sin(PI*$0),0) },{ r*(1-0.55*$0) },70) { u,_ in vx(fr1(u*4.0) < 0.05 ? V3(0.66,0.88,0.44) : V3(0.20,0.46,0.18)*(0.85+0.3*fr1(u*4.0))) } }
      let e = V3(1.75+0.3*g.f(),0.85+0.25*g.f(),0.25*(g.f()-0.5)); stem(V3(0,0,0),e,0.16,0.042); tip.append((e,V3(0.8,0.1,0))); for j in 0..<4 { let u = 0.34+0.17*Float(j); let p = mix(V3(0,0,0),e,u)+V3(0,0.16*sin(PI*u),0); let sd: Float = j%2 == 0 ? 1 : -1; let q = p+V3(0.42+0.2*g.f(),0.10+0.28*g.f(),sd*(0.42+0.30*g.f())); stem(p,q,0.05,0.026); tip.append((q,normalize(q-p))) }
      for (p,d0) in tip { for j in 0..<6 { let a = (Float(j)-2.5)*0.52+0.25*(g.f()-0.5); let sd = normalize(cross(d0,V3(0,1,0))); let d = normalize(d0*(0.55+0.3*cos(a))+sd*sin(a)*0.95+V3(0,-0.42-0.5*g.f(),0)); let L: Float = 0.42+0.34*g.f(), W: Float = 0.050+0.016*g.f(); let c = mix(V3(0.085,0.33,0.14),V3(0.34,0.62,0.20),g.f()); let b1 = normalize(cross(d,V3(0,1,0.01))), nn = cross(b1,d); for iu in 0..<34 { let u = Float(iu)/33; let w = W*min(1,u*7)*pow(1-u,0.62)*1.35; let o = p+d*(L*u)+V3(0,-0.16*u*u,0); var x: Float = -w; while x <= w { V.put(o+b1*x+nn*(abs(x)*0.28),vx(abs(x) < 0.013 ? mix(c,V3(0.62,0.86,0.42),0.45) : c,5)); x += 0.0125 } } } }
      voxLib["@plb\(k)"] = V.multi("@plb\(k)",1,1) }
  vP("@plw",V3(-0.03,-0.03,0),V3(0.03,0.03,1),0,s) { p in max(abs(p.x),abs(p.y)) < 0.0245 ? vx(V3(0.035,0.035,0.045)) : 0 }
  // 路面：柏油、白线、井盖边、杆脚的青苔石
  for k in 0..<3 { vP("@pla\(k)",V3(-4,-0.4,-4),V3(4,0.05,4),0,0.05) { p in if p.y > 0 { return 0 }; if p.y < -0.12 { return p.y < -0.34 ? vx(V3(0.05,0.05,0.06)) : 0 }; let n = hash2(Int(floor(p.x/0.05))+900,Int(floor(p.z/0.05))+900+k*77); let g = vn(V2(p.x*0.7+Float(k)*9,p.z*0.7)); var c = V3(0.075,0.078,0.092)*(0.7+0.5*n+0.5*g); let cr = abs(vn(V2(p.x*0.55+Float(k)*5,p.z*0.55+3))-0.5); if cr < 0.012 { c *= 0.35 }; if k == 1 && abs(p.z-2.6) < 0.10 && vn(V2(p.x*5,p.z*5)) > 0.28 { c = V3(0.62,0.62,0.60) }; return vx(c) } }
  vP("@plm",V3(-0.42,0,-0.10),V3(0.42,1.6,0.10),0,s) { p in if abs(p.x) < 0.17 && p.y > 0.2 && p.y < 1.5 && abs(p.z) < 0.03 { let e = min(0.17-abs(p.x),min(p.y-0.2,1.5-p.y)); return e < 0.025 ? vx(V3(0.8,0.9,0.86)) : vx(V3(0.05,0.26,0.20)) }; return 0 }
  do { let V = VG(s,V3(-0.25,0,-0.10),V3(0.25,1.7,0.10)); V.fill(V3(-0.2,0.2,-0.05),V3(0.2,1.5,0.05)) { p,_ in let e = min(0.17-abs(p.x),min(p.y-0.2,1.5-p.y)); return abs(p.z) < 0.03 && e > 0 ? (e < 0.025 ? vx(V3(0.8,0.9,0.86)) : vx(V3(0.05,0.26,0.20))) : 0 }; for (n,c) in ["月","読","一","丁","目"].enumerated() { for e in sgn(c,9) { V.put(V3((Float(e%9)-4)*s,1.36-Float(n)*0.25-Float(e/9)*s,0.0375),vx(V3(0.92,1.0,0.94),2)) } }; voxLib["@plm"] = V.multi("@plm",1,1) } }
extension SIMD2 where Scalar == Float { var lenE: Float { (x*x+y*y).squareRoot() } }
func fbm3(_ p: V3,_ o: Int) -> Float { var a: Float = 0.5, s: Float = 0, q = p; for _ in 0..<o { s += a*vn3(q); q = q*2.03+V3(3.1,1.7,5.3); a *= 0.5 }; return s/(1-pow(0.5,Float(o))) }
let plO = V3(60,0,20)
/// 立一根：kind 0 有门；ph 是颜色的起点
func poleAt(_ f: inout Fr,_ t: Float,_ O: V3,_ yaw: Float,_ door: Bool,_ ph: Float,_ gw: Float = 1) { let M = T4(O)*YR(yaw); f.add(door ? "@pl0" : "@pl1",vin(M)); f.add("@pl2",vin(M)); if door { for sd in [Float(-1),1] { f.add("@plk",vin(M*T4(V3(sd*0.27,plD-0.02,0.475))*YR(sd > 0 ? 0 : PI)*(sd > 0 ? matrix_identity_float4x4 : T4(V3(0,0,-0.04))),V3(1,1,1),1)) } }
  for i in 0..<72 { let y = Float(i)*0.15; let v = fr1((y+0.075)/plH)*plH; if min(v,plH-v) < 0.13 { continue }; let c = hueC(y*0.085-t*0.22+ph); let pu = 0.5+0.5*sin(y*1.25-t*4.2+ph*9); let k = plRad(y+0.07)/plR; f.add(door && y > 0.85 && y < 3.05 ? "@plsd" : "@pls",vin(M*T4(V3(0,y,0))*S4(V3(k,1,k)),c,(0.10+0.95*pu*pu)*gw)) }
  for i in 1...7 { let y = Float(i)*plH; let k = (plRad(y)+0.012)/0.665; for (q,dy) in [Float(-0.075),0.075].enumerated() { f.add("@plr",vin(M*T4(V3(0,y+dy,0))*S4(V3(k,1,k)),hueC(y*0.085-t*0.22+ph+0.04*Float(q)),0.85*gw)) } }
  for (y,w) in [(Float(8.95),Float(0)),(9.75,0)] { f.add("@plc",vin(M*T4(V3(0.42,y,0))*YR(w))); f.add("@plc",vin(M*T4(V3(-0.42,y,0))*YR(w))) }
  for sd in [Float(-1),1] { f.add("@plt",vin(M*T4(V3(0,7.75,sd*0.86)),hueC(ph+0.3-t*0.1),0.8)) }
  for i in 0..<10 { let nd = 3+i/2; let y = Float(nd)*plH+0.10; let a = Float(nd)*1.9+(i%2 == 0 ? 0 : 2.5)+ph*6; let R = plRad(y)*0.9; let sc: Float = 1.12-0.05*Float(nd-3)-(i%2 == 0 ? 0 : 0.22); f.add("@plb\(i%3)",vin(M*T4(V3(R*cos(a),y,R*sin(a)))*YR(-a+0.05*sin(t*1.1+Float(i)))*R4(0.10+0.04*sin(t*1.4+Float(i)*1.7),V3(0,0,1))*S4(V3(repeating: sc)))) }
  for i in 0..<7 { let y = 0.8+Float(i)*1.5; let a = ph*9+Float(i)*1.9; f.lamps.append(lmp(O+V3(1.1*cos(a),y,1.1*sin(a)),0.12,hueC(y*0.085-t*0.22+ph),26*gw)) } }
/// 电线：从瓷瓶拉到下一根，垂一点；光点顺着线跑，每一粒是一个小字
func wireAt(_ f: inout Fr,_ t: Float,_ a: V3,_ b: V3,_ sag: Float,_ h: Float) { let N = 22; func P(_ u: Float) -> V3 { mix(a,b,u)-V3(0,sag*4*u*(1-u),0) }; for i in 0..<N { let p = P(Float(i)/Float(N)), q = P(Float(i+1)/Float(N)); let d = q-p, L = length(d), fw = d/L; let r = normalize(cross(V3(0,1,0),fw)), u = cross(fw,r); f.add("@plw",vin(M4(V4(r,0),V4(u,0),V4(fw*L,0),V4(p,1)))) }; let ok = glyP.keys.sorted(); for i in 0..<9 { let u = fr1(Float(i)/9+t*0.10+h); let p = P(u)+V3(0,0.10,0); let F = normalize(f.cam.p-p), R = normalize(cross(V3(0,1,0),F)), U = cross(F,R); let z: Float = 0.20; f.add("@g\(ok[(i*5+Int(h*40))%ok.count])",vin(M4(V4(R*z,0),V4(U*z,0),V4(F*z,0),V4(p,1)),hueC(u+h),0.8)) } }
let plN: [(V3,Float)] = (0..<26).map { i -> (V3,Float) in let h = hash2(i,611), h2 = hash2(i,612), h3 = hash2(i,613); return (V3((h-0.5)*78,0,-30-58*h2),h3) }.reduce(into: plN0) { $0.append($1) }
let plN0: [(V3,Float)] = [(V3(9.5,0,-7.5),0.35),(V3(-9,0,-10),0.6),(V3(20,0,-17),0.8),(V3(-20,0,-19),0.15),(V3(3.5,0,-25),0.5),(V3(-7,0,-36),0.9),(V3(15,0,-40),0.25)]
func poleBuild() { lvCap = 1; demoGlyph(); poleKit() }
func poleView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t), u = fr1(t); let tt = t*0.6+3; f.t = tt; (f.vs,f.vm) = ruler(t,CS,[]); let O = plO; func Q(_ x: Float,_ y: Float,_ z: Float) -> V3 { O+V3(x,y,z) }
  let C = [Cam(Q(-2.6+u*0.3,1.35,9.2),Q(0.55,4.7,0),58),Cam(Q(-0.75+u*0.2,1.75,2.9),Q(0.02,1.98,0),46),Cam(Q(-1.9,0.7,3.6),Q(0.7,8.4,-1.4),70),Cam(Q(-6.5,2.2,13),Q(2.0,4.6,-6),52)]; f.cam = C[min(i,3)]
  for x in -4..<5 { for z in -7..<3 { f.add("@pla\(z == 0 ? 1 : abs(x*3+z*5)%3 == 1 ? 0 : 2)",vin(T4(Q(Float(x)*8,0,Float(z)*8)))) } }
  poleAt(&f,tt,O,0,true,0.05); for (p,h) in plN { poleAt(&f,tt,O+p,h*4,false,h,0.8) }; f.add("@plm",vin(T4(Q(0.02,3.35,0.60))*YR(0.0)))
  func ins(_ p: V3,_ w: Float,_ z: Float,_ y: Float) -> V3 { p+(YR(w)*V4(0.42,y+0.45,z,1)).xyz3 }
  for (a,b,wa,wb) in [(0,1,Float(0),Float(1.4)),(0,2,0,2.4),(1,3,1.4,3.2),(2,4,2.4,0.6),(1,5,1.4,2.0)] { let A = a == 0 ? O : O+plN[a-1].0, B = O+plN[b-1].0; for (k,z) in [Float(-1.22),-0.55,0.55,1.22].enumerated() { wireAt(&f,tt,ins(A,wa,z,k < 2 ? 8.95 : 9.75),ins(B,wb,z,k < 2 ? 8.95 : 9.75),0.8+0.15*Float(k),Float(a*3+k)*0.13) } }
  // 门里的光：扇形地洒到湿地上
  f.lamps.append(lmp(Q(0,plD,0.72),0.16,V3(1.0,0.62,0.80),20)); f.lamps.append(lmp(Q(0,1.2,1.3),0.10,V3(0.62,0.42,1.0),14)); f.lamps.append(lmp(Q(-6,5,9),0.6,V3(0.40,0.55,1.0),160)); f.lamps.append(lmp(Q(7,4,5),0.5,V3(1.0,0.45,0.55),110))
  var v: [Ins] = []; for i in 0..<9 { let a = (Float(i)-4)*0.17; let d = normalize(V3(sin(a),0.10*sin(Float(i)*2.1),cos(a))); v.append(Ins(M4(V4(0.16,0,0,0),V4(d*(4.2+1.2*sin(Float(i)*3+tt)),0),V4(0,0,0.16,0),V4(Q(0,plD+0.10*sin(Float(i)*1.7),0.42),1)),mix(V3(1.0,0.62,0.86),V3(1.0,0.90,0.70),fr1(Float(i)*0.37)),0.020,k: 27,y: 2.6,z: Float(i))) }; f.tra.append(("puff+",v))
  // 门缝里飘出来的字尘
  let ok = glyP.keys.sorted(); for i in 0..<150 { let h = hash2(i,801), h2 = hash2(i,802), h3 = hash2(i,803); let q = fr1(tt*0.09+h); let r = 0.35+2.9*q; let a = (h2-0.5)*(1.0+0.9*q); let p = Q(r*sin(a)*0.9,plD+(h3-0.5)*1.2+1.5*q*q,0.45+r*cos(a)*0.9); if length(p-f.cam.p) < 0.9 { hide(&f,"@g\(ok[i%ok.count])",p); continue }; let F = normalize(f.cam.p-p), R = normalize(cross(V3(0,1,0),F)), U = cross(F,R); let z = min(0.022+0.055*h3,length(p-f.cam.p)*0.016)*ss(0,0.1,q)*(1-ss(0.75,1,q)); f.add("@g\(ok[i%ok.count])",vin(M4(V4(R*z,0),V4(U*z,0),V4(F*z,0),V4(p,1)),mix(V3(1.0,0.74,0.36),V3(1.0,0.50,0.84),h2),1.0)) }
  f.near = 0.05; f.focus = i == 1 ? 2.45 : length(f.cam.p-Q(0,2.5,0)); f.ap = apPx(i == 1 ? 2.2 : 3.2,f.focus,f.cam.fov); f.moon = V4(normalize(V3(0.32,0.42,-0.85)),0.045); f.key = normalize(V3(0.32,0.55,-0.75)); f.keyc = V3(0.60,0.72,1.0); f.stars = 2; f.top = V3(0.0022,0.0070,0.0230); f.hor = V3(0.030,0.026,0.070); f.fog = V4(0.018,0.10,8,0); f.misc = V4(1.10,0.42,1,0)
  e.keyK = 1.3; e.soft = 0.03; e.cast = 1.6; e.range = 26; e.bloom = 0.075; e.vig = 0.5; e.fmin = 0.3; e.band = V4(0.21,0.118,0.105,0.050); e.bandA = 1.8; e.cine = 1; e.cell = 2.2; e.ray = V4(0.5,1,0.82,0.76); e.wet = V4(1.7,0,0,0); e.shut = 0.28; return (f,e) }
