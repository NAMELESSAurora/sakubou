import Foundation
import simd
// ───────── 第八稿：三位主角（かぐや、彩葉、ヤチヨ 的体素小人）进片子。道具、演出动作、站在哪一镜，都在这里 ─────────
/// 一拍多长，和整首歌对齐
func castB(_ t: Float) -> Float { (t-B(0))/0.64516 }
extension Chibi {
  /// 彩葉的键盘：浅薄荷色的长楔形，琴键朝外；琴头那边往她左手上翘。原点在琴身中间，格子和人一样大
  static func keytar() { let B = CB(V3(-78,-34,-12),V3(80,20,14)); let bd = V3(0.74,0.90,0.87), ed = V3(0.17,0.50,0.52), dk = V3(0.09,0.10,0.14)
    for x in -72...76 { let X = Float(x); let hi: Float = X < 34 ? 15-0.055*(X+72) : 9.2-0.09*(X-34), lo: Float = X < 34 ? -15+0.050*(X+72) : -9.7+0.11*(X-34); let cutL = X+72, cutR = 76-X
      for y in -17...17 { let Y = Float(y); if Y > hi || Y < lo || Y-lo > 6+cutL*1.5 || hi-Y > 8+cutR*1.4 { continue }; let e = Y > hi-1.6 || Y < lo+1.6 || cutL < 2 || cutR < 2
        for z in -4...4 { B.put(I3(x,y,z),tn(e ? ed : abs(z) == 4 ? bd : bd*0.82,I3(x,y,z),0.010)) } } }
    // 琴键：白键三格一条，黑键压在上半截
    for k in 0..<21 { let x0 = -62+k*4; for x in x0..<(x0+3) { for y in -9...6 { for z in 4...5 { B.put(I3(x,y,z),tn(V3(0.95,0.95,0.93),I3(x,y,z),0.008)) } } }; for y in -9...6 { B.put(I3(x0+3,y,4),vx(dk)) }; if ![2,6].contains(k%7) { for x in (x0+2)...(x0+4) { for y in -1...6 { for z in 5...7 { B.put(I3(x,y,z),vx(dk)) } } } } }
    // 旋钮和小灯
    for (i,c) in [V3(1.0,0.36,0.58),V3(0.36,0.92,1.0),V3(1.0,0.80,0.34),V3(0.46,1.0,0.66)].enumerated() { for x in 0..<3 { for y in 0..<3 { B.put(I3(-58+i*7+x,9+y-i/2,5),vx(c,2)) } } }; for x in 34...66 { for y in -1...1 { B.put(I3(x,y,5),vx(x%6 < 4 ? V3(0.36,0.92,0.95) : dk,x%6 < 4 ? 2 : 0)) } }
    // 琴尾挂着的粉色小章鱼
    for y in -15...(-13) { B.put(I3(-64,y,5),vx(dk)) }; for x in -6...6 { for y in -6...6 { for z in -5...5 { let q = Float(x*x)/30+Float(y*y)/27+Float(z*z)/22; if q <= 1 { let ey = z >= 3 && abs(x) == 2 && (y == 0 || y == -1); B.put(I3(-64+x,-21+y,5+z),ey ? vx(dk) : tn(V3(0.95,0.50,0.68),I3(x,y,z),0.02)) } } } }; for k in 0..<4 { let a = Float(k)*PI/2+0.4; for j in 0..<6 { let r = 2.6+0.5*Float(j); let p = I3(-64+Int((r*cos(a)).rounded()),-26-j,5+Int((r*sin(a)).rounded())); for d in 0...1 { B.put(p &+ I3(d,0,0),tn(V3(0.92,0.44,0.62),p,0.02)) } } }
    B.save("ir_kb",0.5,0.00425) }
  /// ヤチヨ 的红纸伞：原点在握着的地方，伞面在上头
  static func umbrella(_ nm: String = "ya_um",_ k0: V3 = V3(0.72,0.075,0.085),_ k1: V3 = V3(0.93,0.88,0.80),_ k2: V3 = V3(0.62,0.055,0.075)) { let R: Float = 112; let B = CB(V3(-116,-34,-116),V3(116,256,116)); for y in -30...238 { for x in -2...2 { for z in -2...2 where x*x+z*z < 5 { B.put(I3(x,y,z),tn(y < 6 ? V3(0.14,0.10,0.12) : V3(0.40,0.20,0.12),I3(x,y,z),0.03)) } } }
    for x in -114...114 { for z in -114...114 { let r = (Float(x*x+z*z)).squareRoot(); if r > R || r < 1 { continue }; let a = (atan2(Float(z),Float(x))+PI)/(2*PI)*32, fa = abs(fr1(a)-0.5)*2; let sc = 1.2*(1-fa*fa)*r/R; let y = 240-0.22*r-0.0012*r*r-sc; let Y = Int(y.rounded()); let rib = fa > 1-3.2/max(6,r*0.2)
        var c = k0; if r > 72 && r < 86 { c = k1 } else if r > 107.5 || r < 9 { c = V3(0.16,0.055,0.070) } else if r > 86 { c = k2 }; if rib { c *= 0.72 }
        for q in 0..<3 { B.put(I3(x,Y-q,z),tn(q == 2 ? (rib ? V3(0.46,0.28,0.17) : c*0.80+V3(0.10,0.05,0.03)) : c,I3(x,Y,z),0.018)) } } }
    for k in 0..<16 { let a = Float(k)*PI/8; for i in 0..<46 { let u = Float(i)/45; let r = 4+52*u, y = 196+Float(28)*u; B.put(I3(Int((r*cos(a)).rounded()),Int(y.rounded()),Int((r*sin(a)).rounded())),vx(V3(0.50,0.31,0.19))) } }
    for y in 192...198 { for x in -4...4 { for z in -4...4 where x*x+z*z < 20 { B.put(I3(x,y,z),vx(V3(0.16,0.055,0.070))) } } }; for y in 238...247 { for x in -4...4 { for z in -4...4 where x*x+z*z < 18 { B.put(I3(x,y,z),vx(V3(0.16,0.055,0.070))) } } }; B.save(nm,0,0.00425) }
  /// 光刃：かぐや的柄是一只小槌，彩葉的是一截短柄
  static func blades() { for (nm,c,L) in [("kg_sb",V3(1.0,0.74,0.34),104),("ir_sb",V3(0.30,0.94,1.0),92)] { let B = CB(V3(-14,-18,-14),V3(14,116,14)); for y in -14...12 { for x in -2...2 { for z in -2...2 where x*x+z*z < 6 { B.put(I3(x,y,z),tn(V3(0.30,0.17,0.10),I3(x,y,z),0.03)) } } }
      if nm == "kg_sb" { for z in -9...9 { for x in -7...7 { for y in 6...20 { let q = (Float(x*x)+Float((y-13)*(y-13))).squareRoot(); if q < 7 { B.put(I3(x,y,z),tn(abs(z) > 7 ? V3(0.80,0.62,0.30) : q > 5.9 && abs(z)%5 == 0 ? V3(0.22,0.10,0.07) : V3(0.58,0.30,0.16),I3(x,y,z),0.03)) } } } } } else { for y in 8...13 { for x in -4...4 { for z in -4...4 where x*x+z*z < 18 { B.put(I3(x,y,z),vx(V3(0.13,0.15,0.20))) } } } }
      for y in 18...L { let w: Float = Float(L-y) < 10 ? 2.4*Float(L-y)/10 : 2.4; for x in -2...2 { for z in -2...2 where Float(x*x+z*z) < w*w { B.put(I3(x,y,z),vx(mix(c,V3(1,1,1),x*x+z*z < 2 ? 0.55 : 0),2)) } } }; B.save(nm,4) } }
  static func castKit() { kit(); _ = kaguya("kr"); wearKit(); blades(); keytar(); umbrella(); umbrella("ir_um",V3(0.16,0.42,0.52),V3(0.86,0.93,0.92),V3(0.11,0.30,0.42)); for (n,w) in [("kg",0),("ir",1),("ya",2),("kr",0),("kl",0),("il",1),("yl",2)] { skinBuild(n,w) } }
  /// 八拍一轮的手：每一拍一个姿势，前半拍到位，后半拍停住
  static func seq(_ K: [V3],_ b: Float,_ q: Float = 0.52) -> V3 { let i = Int(floor(b)), n = K.count; func at(_ j: Int) -> V3 { K[((j%n)+n)%n] }; let u = fr1(b)/q; let e = u >= 1 ? 1 : 1-pow(1-u,3)*(1+1.4*u); return mix(at(i-1),at(i),e) }
  static func live(_ t: Float,_ w: Int) -> Pose { var P = Pose(); let b = castB(t); let s = sin(PI*b), dn = pow(0.5+0.5*cos(2*PI*b),1.4); func m(_ v: V3) -> V3 { V3(-v.x,v.y,v.z) }
    P.root = V3(2.0*s,-1.5*dn,0); P.eye = blink(t+Float(w)*1.3); P.hair = V3(0.05*dn-0.03,0.03*s,0.10*sin(PI*b-0.7)); P.skirt = V3(0.03*dn,0,-0.035*sin(PI*b-0.5)); for i in 0..<2 { let up = max(0,sin(PI*b+(i == 0 ? 0 : PI))); P.foot[i] = V3(i == 0 ? 0.8 : -0.8,0.02+3.2*up*up,1.5*up); P.fp[i] = 0.30*up; P.fy[i] = i == 0 ? 0.18 : -0.18 }
    switch w {
    case 0: let up = V3(17,20,8), lo = V3(20,-14,10), fr = V3(-9.5,-6,21), wd = V3(26,5,6), hp = V3(9,-20,11)
      P.hand = [seq([up,lo,up,fr,up,wd,fr,hp],b),m(seq([lo,up,lo,fr,up,wd,fr,V3(14,23,6)],b))]; P.pole = [V3(0.8,-0.6,-0.4),V3(-0.8,-0.6,-0.4)]; P.rq = Q(-0.075*s,0,0,1)*Q(0.16*s,0,1,0); P.hq = Q(0.11*s,0,0,1)*Q(-0.05+0.07*dn,1,0,0); P.mo = hash2(Int(floor(b*2))+7,31) < 0.70 ? 0 : 1; if Int(floor(b))%8 == 3 || Int(floor(b))%8 == 6 { P.eye = 1 }
    case 1: P.root = V3(1.3*s,-1.7*dn,0); P.rq = Q(0.05*s-0.03,0,0,1)*Q(-0.10+0.07*s,0,1,0)*Q(0.05*dn,1,0,0); P.hq = Q(-0.07*s,0,0,1)*Q(0.12,0,1,0)*Q(0.04+0.12*dn,1,0,0); P.prop = 1; P.pp = V3(2,54,23); P.pq = Q(0.40,0,0,1)*Q(-0.16,1,0,0)
      let k = floor(b*4), tp = exp(-fr1(b*4)*4); let x = 5.5*(hash2(Int(k),77)-0.5); func on(_ v: V3) -> V3 { P.pp+P.pq.act(v) }; P.hand = [on(V3(31,-1.5,1.0))-rig[1].sh,on(V3(-9+x,-2-1.2*tp,5.0))-m(rig[1].sh)]; P.pole = [V3(1,-0.35,-0.2),V3(-1,-0.5,-0.4)]
    default: let c = b/2; P.root = V3(1.6*sin(PI*c),-0.8*dn,0); P.hand = [seq([V3(24,8,10),V3(8,-6,21),V3(25,-7,10),V3(17,14,13)],c,0.9),m(seq([V3(22,-10,12),V3(24,10,10),V3(25,-7,10),V3(17,14,13)],c,0.9))]; P.pole = [V3(0.7,-1,-0.1),V3(-0.7,-1,-0.1)]; P.rq = Q(0.05*sin(PI*c),0,0,1)*Q(0.20*sin(PI*c+0.6),0,1,0); P.hq = Q(-0.08*sin(PI*c),0,0,1)*Q(0.04*dn,1,0,0); P.mo = hash2(Int(floor(b))+3,57) < 0.72 ? 0 : 1; P.foot = [V3(0,0.02,0),V3(0,0.02+1.8*max(0,sin(PI*c)),1)]; P.fp = [0,0] }
    return P }
  /// ヤチヨ 撑伞站着：伞靠在右肩上，慢慢转；look 是往哪边看（弧度）
  static func umb(_ t: Float,_ look: Float) -> Pose { var P = stand(t,2); P.prop = 2; P.pp = V3(-31,60,13); P.pq = Q(-0.13,0,0,1)*Q(-0.13,1,0,0)*Q(t*0.5,0,1,0); P.hand = [V3(20,-17,9),P.pp-V3(-rig[2].sh.x,rig[2].sh.y,rig[2].sh.z)]; P.pole = [V3(0.7,-1,-0.1),V3(-0.7,-1,-0.1)]; P.hq = Q(look,0,1,0)*Q(0.05,0,0,1)*P.hq; P.mo = 1; return P }
  /// かぐや 往月亮里升：脸朝着我们，手伸过来，头发和袖子往下带
  static func fly(_ t: Float) -> Pose { var P = Pose(); let a = sin(t*1.7), c = sin(t*1.1+1); P.rq = Q(0.10*a,0,0,1)*Q(-0.18,1,0,0); P.hq = Q(-0.10*a,0,0,1)*Q(0.16+0.04*c,1,0,0); P.hand = [V3(20,10+1.5*a,15),V3(-9,2+1.5*c,25)]; P.pole = [V3(0.8,-0.6,-0.2),V3(-0.8,-0.6,-0.2)]; P.foot = [V3(1,1.0,-5+1.5*a),V3(-1,4,-9-1.5*a)]; P.fp = [0.6,0.8]; P.hair = V3(0.42+0.06*a,0,0.10*c); P.skirt = V3(0.10+0.03*c,0,0.03*a); P.eye = blink(t); P.mo = 1; return P }
}
/// 台上的一位：p 脚下，yaw 朝向，k 放大
func liveHero(_ f: inout Fr,_ w: Int,_ p: V3,_ yaw: Float,_ t: Float,_ k: Float) { Chibi.put(&f,w,Chibi.live(t,w),T4(p)*YR(yaw)*S4(V3(repeating: k)),t); f.lamps.append(lmp(p+V3(sin(yaw),0,cos(yaw))*k*2.2+V3(0,k*1.9,0),0.5,V3(1.0,0.93,0.88),15*k*k)); f.lamps.append(lmp(p-V3(sin(yaw),0,cos(yaw))*k*1.7+V3(0,k*1.8,0),0.4,[V3(1.0,0.62,0.50),V3(0.40,0.86,1.0),V3(0.74,0.62,1.0)][w],13*k*k)) }
func face2(_ p: V3,_ c: V3) -> Float { atan2(c.x-p.x,c.z-p.z) }
let umS0 = V3(uX+4,1.45,0), lgY0 = V3(lgS-1,0.62,lgZ+3.0)
/// 画卷世界里的几处：雨后的河（ヤチヨ）、初见 live（彩葉）、大盃三人 live
func castAt(_ f: inout Fr,_ t: Float) { let c = f.cam; if t > 104.4 && t < 119 { plzAt(&f,t) }; if sbOn { return }
  if t > 106 && t < 114.5 { let y = face2(lgY0,c.p); let base = PI/2+0.25; var d = y-base; while d > PI { d -= 2*PI }; while d < -PI { d += 2*PI }; d = max(-1.9,min(1.9,d)); Chibi.tint = V3(0.36,0.37,0.42); defer { Chibi.tint = V3(1,1,1) }; Chibi.put(&f,2,Chibi.umb(t,max(-0.75,min(0.75,d*0.5))),T4(lgY0)*YR(base+d*0.5)*S4(V3(repeating: 1.35)),t); fushiAt(&f,lgY0+V3(0.7,0,-1.0),base+0.5,t,1.35); let n = normalize(V3(c.p.x,0,c.p.z)-V3(lgY0.x,0,lgY0.z)); f.lamps.append(lmp(lgY0+n*2.6+V3(0,2.4,0),0.5,V3(1.0,0.88,0.76),9)); f.lamps.append(lmp(lgY0-n*1.8+V3(0,2.6,0),0.4,V3(0.70,0.66,1.0),14)) }
  if t > 115 && t < 127 { liveHero(&f,1,umS0,PI/2+0.35*sin((t-115)*0.5),t,2.2) }
  if t > 145.6 && t < 167 { let w = 0.55; for (i,p) in [soW(-3.4,0.02,0),soW(0.4,0.02,5.2),soW(0.4,0.02,-5.2)].enumerated() { var d = face2(p,c.p)+PI/2; while d > PI { d -= 2*PI }; while d < -PI { d += 2*PI }; liveHero(&f,i,p,-PI/2+Float(w)*max(-1.8,min(1.8,d)),t,2.3) } } }
// ───────── 山门前的参道：空地上补摊子、纸伞、灯柱和逛夜市的人。只在 1:44 以后出场，前半段的画面不动 ─────────
nonisolated(unsafe) var plzS: [(n: String,s: Float,z: Float,w: Float)] = [], plzP: [(k: Int,s: Float,z: Float,w: Float,v: Float,h: Float)] = []
func plzBuild() { plzS = []; plzP = []; var g = RNG(20261223); let X0: Float = -148, X1: Float = -64
  // 每个点离最近的东西有多远：房子、树、河岸、台阶、圆池
  let near = lots.filter { $0.h < 1 && $0.s > X0-6 && $0.s < X1+6 }.map { l -> (V2,Float) in let h = tHW[l.n] ?? (0.55,0.55); return (V2(l.s,l.z),l.n.hasPrefix("@mc") ? (h.0+h.1)*0.5+0.25 : l.n.hasPrefix("@mtt") ? 0.55 : l.n.hasPrefix("@st") || l.n.hasPrefix("@um") ? 0.95 : l.n.hasPrefix("@tw") || l.n.hasPrefix("@pg") ? 3.2 : 0.35) }
  func D(_ s: Float,_ z: Float) -> Float { if s < X0 || s > X1 || abs(z-rvZ(s)) > 25 || inMt(s,z,0.8) { return -1 }; var d = abs(z-rvZ(s))-5.1; d = min(d,max(abs(z)-7.4,s+137.6)); if s < -145 { d = min(d,s+148) }; d = min(d,kinAll(s,z)*0.9); for (p,r) in near { d = min(d,length(p-V2(s,z))-r) }; return d }
  func own(_ s: Float,_ z: Float) -> Float { var d: Float = 99; for q in plzS { d = min(d,length(V2(q.s-s,q.z-z))-(q.n == "@mlp" ? 0.3 : 0.85)) }; return d }
  var c: [(Float,Float)] = []; for _ in 0..<9000 { c.append((g.r(X0,X1),g.r(-30,30))) }
  // 摊子背靠房子或树，脸朝空地
  for (s,z) in c where plzS.count < 96 { let d = D(s,z); if d < 0.95 || d > 2.6 || own(s,z) < 0.95 { continue }; let e: Float = 0.4; let n = V2(D(s+e,z)-D(s-e,z),D(s,z+e)-D(s,z-e)); if length(n) < 0.2 { continue }; let yw = (atan2(n.x,n.y)/(PI/2)).rounded()*PI/2+rvYaw(s); let fx = s+sin(yw)*1.7, fz = z+cos(yw)*1.7; if D(fx,fz) < 0.8 || own(fx,fz) < 0.3 { continue }; let q = g.f(); plzS.append((q < 0.66 ? "@st\(Int(g.f()*3.99))" : q < 0.86 ? "@um\(Int(g.f()*1.99))" : "@mlp",s,z,yw))
    if q < 0.66 { for k in 0..<(1+Int(g.f()*2.99)) { let a = (Float(k)-0.8)*0.42+g.r(-0.06,0.06); plzP.append((Int(g.f()*9.99),fx-sin(yw)*0.55+cos(yw)*a,fz-cos(yw)*0.55-sin(yw)*a,yw+PI+g.r(-0.4,0.4),0,g.f())) } } }
  // 人：走着的先挑一条走得通的直路，站着的三三两两
  func ok(_ s: Float,_ z: Float) -> Bool { D(s,z) > 0.22 && own(s,z) > 0.18 }
  for i in 0..<6000 where plzP.count < 780 { let s = g.r(X0,X1), z = g.r(-30,30); if !ok(s,z) || plzP.contains(where: { abs($0.s-s) < 0.42 && abs($0.z-z) < 0.42 }) { continue }; if i%5 < 3 { let w = (g.f() < 0.72 ? (g.f() < 0.5 ? PI/2 : -PI/2) : g.r(0,6.28))+rvYaw(s), v = g.r(0.20,0.40); var free = true; for u in stride(from: Float(-10),through: 10,by: 1.2) where !ok(s+sin(w)*v*u,z+cos(w)*v*u) { free = false; break }; if free { plzP.append((Int(g.f()*9.99),s,z,w,v,g.f())); continue } }
    let w = g.r(0,6.28); plzP.append((Int(g.f()*9.99),s,z,w,0,g.f())); if g.f() < 0.55 { let a = V2(sin(w),cos(w))*0.46; if ok(s+a.x,z+a.y) { plzP.append((Int(g.f()*9.99),s+a.x,z+a.y,w+PI+g.r(-0.3,0.3),0,g.f())) } } }
  print("参道 摊伞灯 \(plzS.count) 人 \(plzP.count)") }
/// 山门台阶和平台上的人：成群往海边走，靠边的停下来看
let plzG: [(k: Int,x: Float,z: Float,v: Float,h: Float)] = { var g = RNG(5150); var o: [(k: Int,x: Float,z: Float,v: Float,h: Float)] = []; for i in 0..<900 where o.count < 120 { let x = g.r(-9,32), z = (g.f() < 0.5 ? -1 : 1)*g.r(0.5,5.0); if o.contains(where: { abs($0.x-x) < 0.5 && abs($0.z-z) < 0.45 }) { continue }; o.append((Int(g.f()*9.99),x,z,i%3 == 0 ? 0 : (g.f() < 0.7 ? -1 : 1)*g.r(0.22,0.42),g.f())) }; return o }()
func plzAt(_ f: inout Fr,_ t: Float) { let S = Sht(t); for m in plzG { let u = t-113; let x = max(-9.4,min(32.5,m.x+m.v*u)); /* 台阶脚在 x=33.2 那头，平台在 8.48 以下的一头 */ let ph = m.v != 0 ? t*abs(m.v)*17+m.h*6.28 : t*0.9+m.h*6.28; f.add("@pp\(m.k)",vin(T4(V3(gtX+x,gtFloor(x)+(m.v != 0 ? 0.018*abs(sin(ph)) : 0),m.z))*YR(m.v == 0 ? m.h*6.28 : m.v < 0 ? -PI/2 : PI/2)*R4((m.v != 0 ? 0.035 : 0.012)*sin(ph),V3(0,0,1)))) }; for q in plzS { f.add(q.n,vin(S.at(q.s,q.z,0,q.w))); if q.n.hasPrefix("@st") { f.lamps.append(lmp(S.pt(q.s+sin(q.w)*0.9,q.z+cos(q.w)*0.9,1.0),0.35,V3(1.0,0.62,0.34),26)) } else if q.n == "@mlp" { f.lamps.append(lmp(S.pt(q.s,q.z,2.0),0.5,V3(1.0,0.58,0.36),60)) } }
  for m in plzP { let u = t-110, ph = m.v > 0 ? t*m.v*17+m.h*6.28 : t*(0.9+0.5*m.h)+m.h*6.28; let A = S.at(m.s+sin(m.w)*m.v*u,m.z+cos(m.w)*m.v*u,m.v > 0 ? 0.015+0.018*abs(sin(ph)) : 0.012,m.w+(m.v > 0 ? 0 : 0.16*sin(ph*0.6))); f.add("@pp\(m.k)",vin(A*R4((m.v > 0 ? 0.035 : 0.012)*sin(ph),V3(0,0,1)))) } }
// ───────── 升天、竹林、月面 ─────────
/// 升天：かぐや从我们身边升过去，回头伸手；最后往月亮里去
func castTube(_ f: inout Fr,_ t: Float,_ cold: Float) { if t < 168.7 || t > 188.7 { return }; let c = tubeCam(t), u = tubeCam(t-0.28).u; let F = normalize(c.f); let U = normalize(u-F*dot(u,F)), R = cross(F,U); let d = kf([(168.7,-1.5),(170.2,4.4),(172,5.2),(180.5,5.4),(183.5,11),(186.4,34),(188.4,54)],t); let s = 1-ss(169,172,t); let k: Float = 2.4
  let p = c.p+F*d+R*(0.9*sin(t*0.55)+2.6*s)*(1-ss(181,186,t))+U*(-1.75-2.4*s+0.35*sin(t*1.1))*(1-0.85*ss(181,186,t)); let tw = ss(182.2,184.6,t); let a = 0.16*sin(t*0.8); let Z0 = normalize(-F*0.86+U*0.42+R*a), Z = normalize(mix(Z0,normalize(F*0.75-U*0.5+R*0.55*sin(PI*tw)),tw)); let Y0 = normalize(U*0.90+F*0.42); let Y = normalize(Y0-Z*dot(Y0,Z)), X = cross(Y,Z)
  Chibi.put(&f,0,Chibi.fly(t),M4(V4(X*k,0),V4(Y*k,0),V4(Z*k,0),V4(p,1)),t); let h = p+Y*k*0.8; f.lamps.append(lmp(h-F*3.6+U*2.0-R*1.4,0.6,mix(V3(1,0.90,0.80),V3(0.80,0.90,1.0),cold),84)); f.lamps.append(lmp(h+F*3.4+U*1.6,0.6,mix(V3(1,0.72,0.44),V3(0.60,0.80,1.0),cold),mix(48,150,cold))); if d > 3 { f.focus = mix(f.focus,d,1-ss(183.5,186,t)) } }
/// 竹林：三个人的全息一个接一个从云海里立起来，围着这片竹子
func castGrove(_ f: inout Fr,_ t: Float) { if t < 198 || t > 213.4 { return }; let tail = 1-ss(211.6,213.0,t)
  wfBig(&f,"ir",V3(318,-6,168),200,ss(199.0,200.6,t)*(1-ss(206.6,208.4,t)),0.05,V3(0.42,0.84,1.0),6e4,tilt: 0.3,lift: 0.15,g: 1.35)
  wfBig(&f,"ya",V3(168,-6,352),210,ss(201.6,203.2,t)*(1-ss(208.8,210.4,t)),0.05,V3(0.74,0.66,1.0),6e4,tilt: 0.3,lift: 0.15,g: 1.25)
  wfBig(&f,"kg",V3(-165,-8,70),235,ss(205.2,206.8,t)*tail,0.05,V3(1.0,0.68,0.58),7e4,tilt: 0.35,lift: 0.15,g: 1.25) }
/// 片尾：她站在月面上看着那颗笋，最后抬头看地球
func castEnd(_ f: inout Fr,_ t: Float) { let x: Float = -0.45, z: Float = 6.75; var y: Float = -9; for a in 0..<5 { y = max(y,mHf(x+0.07*Float(a%3-1),z+0.07*Float(a/2-1),0.02)) }; let t0 = B(84); actA0 = t0; sbNow = 36
  let q = V3(x,y,z); let yw = atan2(edS.x-x,edS.z-z); // 低头瞧着笋（不蹲、不颠，头发才稳），再抬头找地球，朝那边挥挥手
  func mo(_ u: Float) -> Mo { let t = u+t0; let C = pose { $0.hL = V3(-5,-14,17); $0.hR = V3(5,-14,17); $0.eL = V3(0.8,-0.9,-0.1); $0.eR = V3(-0.8,-0.9,-0.1); $0.nr = V3(0.10,0,0.06) }; var m = seq(t,[(200,C),(220.0,pose(C) { $0.cr.x = 0.05; $0.nr = V3(0.18,0,-0.10) }),(222.6,pose(C) { $0.hL = V3(16,-14,12); $0.hR = V3(-16,-14,12); $0.nr = V3(0.10,0,0.10) }),(225.1,pose(MV.clap) { $0.nr = V3(0.12,0,0) }),(228.0,pose(MV.back) { $0.nr = V3(-0.42,0,0.05); $0.cr.x = -0.10 }),(231.2,pose(MV.back) { $0.nr = V3(-0.56,0.10,-0.06); $0.cr.x = -0.12; $0.h.y = 0.8; $0.gL.x = 0.3; $0.gR.x = 0.3 }),(234.2,pose(MV.wave((t-234)/1.5)) { $0.nr = V3(-0.56,0.05,-0.08); $0.cr.x = -0.12 }),(238.5,pose(MV.back) { $0.nr = V3(-0.56,0,0.06); $0.cr.x = -0.10 })],0.9); m.nr.z += 0.03*sin(t*1.3); return m }
  let k9: Float = 0.44; go(&f,0,t-t0,k9,{ _ in Rt(q,yw) },mo,m: t > 225.1 && t < 227.6 ? 0 : 1) { $0.robe = true; $0.hz = 0.8 }; let on = ss(214.2,216,t); f.lamps.append(lmp(q+V3(sin(yw)*1.0+0.35,0.72,cos(yw)*1.0),0.25,V3(0.92,0.95,1.0),2.9*on)); f.lamps.append(lmp(q+V3(-0.65,0.85,-0.70),0.18,V3(0.58,0.76,1.0),1.4*on)); let k = ss(223.8,225.1,t)*(1-ss(227.2,228.4,t)); f.focus = exp(mix(log(f.focus),log(length(q+V3(0,0.4,0)-f.cam.p)),k)) }
/// 山门那条路的脚底高（和 gateKit 里的台阶同一套数），在台阶沿上抹平一点，人上下不跳
func gtFloor(_ x: Float) -> Float { func st(_ x: Float) -> Float { if x < 8.48 { return min(gtY,0.3+(floor((x+10)/0.88)+1)*(gtY-0.3)/21) }; if x < 24.5 { return gtY }; return max(0.1,gtY-(floor((x-24.5)/0.4375)+1)*(gtY-0.1)/20) }; var s: Float = 0; for i in -3...3 { s += st(x+Float(i)*0.035) }; return s/7 }
