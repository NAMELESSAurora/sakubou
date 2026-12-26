import Foundation
import simd
// ── 城的骨架：先有街，再有房子 ──
// d 是离河心多远（带正负），离河近的街完全跟着河弯，越往纸边越平缓。着色器 streetN 用同一套数，灯才会落在街上
let laneP: Float = 42, crossP: Float = 92
func planK(_ d: Float) -> Float { 1-0.55*ss(80,560,abs(d)) }
func planZ(_ s: Float,_ d: Float) -> Float { rz(s)*planK(d)+d }
func planH(_ a: Float,_ b: Float) -> Float { let x = (a*0.7391+b*0.3173+0.137)*17.31; let f = x-floor(x); let y = f*(f+11.17+abs(b)*0.013)*7.77; return y-floor(y) }
func laneW(_ j: Int) -> Float { j == 0 ? 4.6 : j%4 == 0 ? 9.5 : 3.6 }
/// 第 j 排街区里第 i 条横巷在哪；每四条一条贯通的大道，其余一排排错开
func crossS(_ i: Int,_ j: Int,_ sd: Float) -> (Float,Float) { i%4 == 0 ? (Float(i)*crossP,10.5) : (Float(i)*crossP+(planH(Float(j)+1,sd*3+Float(i&3))-0.5)*34,3.1) }
func planAng(_ s: Float,_ d: Float) -> Float { atan2(planZ(s+3,d)-planZ(s-3,d),6) }
/// 朝街的一栋：dir = +1 门朝 d 变大的一边
func facing(_ s: Float,_ d: Float,_ dir: Float) -> M4 { T4(V3(s,0,planZ(s,d)))*R4(-planAng(s,d)+(dir > 0 ? 0 : PI),V3(0,1,0)) }
func buildPlan(_ K: inout Kit,_ U: inout Kit) { var g = RNG(907); var occ: [(V2,Float)] = []
  func free(_ x: Float,_ z: Float,_ r: Float) -> Bool { for (p,q) in occ where abs(p.x-x) < q+r && abs(p.y-z) < q+r { if length(p-V2(x,z)) < q+r { return false } }; return true }
  func open(_ s: Float,_ d: Float,_ z: Float) -> Bool { if abs(z) > 606 || abs(s) > 2572 || inLandmark(s,z) { return false }; let a = abs(d); if s > 225 && s < 1310 && a < 82 { return false }; if abs(s-bowlS) < 96 && a < 98 { return false }; if s >= 1300 && s < 1720 && a < 116 { return false }; if length(V2(s-horaiS,z-rz(horaiS))) < 92 { return false }; return true }
  // 高塔：坐在街区正中，跟着街的方向转
  let cl: [(Float,Float,Int)] = [(-300,-330,4),(-620,300,5),(-1010,-380,5),(-1350,350,6),(-1760,-300,5),(-2100,300,5),(-2380,-330,4),(330,360,4),(640,-390,4),(930,420,4),(1250,-400,4),(1500,430,4),(1890,-380,5),(2340,330,5),(2390,-250,3)]
  for (cx,cz,n) in cl { let k0 = Int(g.f()*6); for i in 0..<n { let s0 = cx+g.r(-125,125), z0 = cz+g.r(-110,110); let sd: Float = z0 > rz(s0) ? 1 : -1; var d = z0-rz(s0); for _ in 0..<4 { d = z0-rz(s0)*planK(d) }; let j = max(2,Int(((abs(d)-rw(s0)-8)/laneP).rounded(.down))); let dd = sd*(rw(s0)+8+(Float(j)+0.5)*laneP); let ci = Int((s0/crossP).rounded(.down)); let s = (crossS(ci,j,sd).0+crossS(ci+1,j,sd).0)/2; let z = planZ(s,dd); let h = g.r(78,150)*(i == 0 ? 1.22 : 1), w = min(34,h*g.r(0.24,0.32)); if !open(s,dd,z) || !free(s,z,w*0.7) { continue }; occ.append((V2(s,z),w*0.62+3)); let M = facing(s,dd,1); if cx < 0 { U.tower(M,w,h,k0+i/2,true) } else { K.tower(M,w,h,k0+i/2,false) }; glowTowers.append(V3(s,h,z)) } }
  func hs(_ m: M4,_ idx: Int,_ w: Float,_ tn: V3,_ gl: Float,_ cold: Bool,_ mir: Bool,_ hy: Float) { let k = houseM[idx]; let s = w/k.1; if cold { U.vput(k.0,m*R4(-PI/2,V3(0,1,0))*S4(V3(s,s*hy,s*(mir ? -1 : 1))),tn,gl,1) } else { K.vput(k.0,m*R4(-PI/2,V3(0,1,0))*S4(V3(s,s*hy,s*(mir ? -1 : 1))),tn,gl,0) } }
  func pine(_ s: Float,_ d: Float,_ z: Float,_ q: Float) { let M = T4(V3(s,0,z))*R4(g.r(0,6),V3(0,1,0))*S4(V3(q,q*g.r(0.85,1.15),q)); if s < 0 { U.vput("@isle_pine",M,V3(0.86,0.96,1.05)) } else { K.vput("@isle_pine",M) } }
  func post(_ s: Float,_ d: Float,_ cold: Bool,_ q: Float) { let z = planZ(s,d); if !open(s,d,z) || !free(s,z,1) { return }; let M = T4(V3(s,0,z)); if cold { U.box(M,V3(0,1.5*q,0),V3(0.16,3.0*q,0.16),woodC*0.35); U.box(M,V3(0,0.15,0),V3(0.5,0.3,0.5),stoneC*0.6); U.vput("@lan",M*T4(V3(0,3.55*q,0))*S4(V3(1.15,1.15,1.15)*q),V3(1,1,1),1,1) } else { K.box(M,V3(0,1.5*q,0),V3(0.16,3.0*q,0.16),woodC*0.35); K.box(M,V3(0,0.15,0),V3(0.5,0.3,0.5),stoneC*0.6); K.vput("@lan",M*T4(V3(0,3.55*q,0))*S4(V3(1.15,1.15,1.15)*q)) } }
  let small: [[Int]] = [[1,4,7],[0,3,5],[8,5,0],[1,3,7],[4,8,3]], big = [2,6,9]
  for sd in [Float(-1),1] { for j in 0..<16 { for i in -29..<29 { let (a0,wa) = crossS(i,j,sd), (b0,wb) = crossS(i+1,j,sd); let a = a0+wa+1.2, b = b0-wb-1.2; let sm = (a+b)/2; let cold = sm < 0; let r0 = rw(sm)+8+Float(j)*laneP; let q = hash2(i*7+j*31,Int(sd)*5+j), q2 = hash2(i*13+3,j*17+Int(sd)), q3 = hash2(i+91,j*3+Int(sd)*7)
    let dm = sd*(r0+laneP/2), zm = planZ(sm,dm); if abs(zm) > 640 { continue }
    let dimB: Float = q3 < 0.20 ? 0.30 : 0.70+0.75*fract(q3*7.7); let tnB = mix(mix(V3(1.10,0.97,0.86),V3(0.82,0.95,1.12),fract(q*9.1)),V3(0.90,1.04,0.94),fract(q2*5.3)*0.6)*(0.78+0.40*fract(q2*11.3))
    // 寺和园子：整块街区只放一座主殿，四周是松
    if q < 0.085 && j > 1 && open(sm,dm,zm) && free(sm,zm,16) { if q < 0.05 { let M = facing(sm,dm,-sd); hs(M,big[Int(q2*3)%3],19,V3(1.0,0.94,0.86),0.9,cold,false,0.95); let px = sm+(q2 > 0.5 ? 25 : -25); let w: Float = 11; if free(px,planZ(px,dm),8) { let P = facing(px,dm,1); if cold { U.tower(P,w,38,0,true) } else { K.tower(P,w,38,0,false) } } }; for _ in 0..<9 { let s = g.r(a+3,b-3), dd = dm+g.r(-15,15); if abs(s-sm) < 13 && abs(dd-dm) < 11 { continue }; let z = planZ(s,dd); if open(s,dd,z) { pine(s,dd,z,g.r(0.55,1.0)) } }; continue }
    for side in 0..<2 { let lj = j+side; let edge = side == 0 ? r0+laneW(lj) : r0+laneP-laneW(lj); let dir: Float = side == 0 ? 1 : -1; let main = lj%4 == 0; let pal = small[Int(q2*4.99+Float(side)*0.7)%5]; var s = a
      while s < b-6 { let c0 = cos(planAng(s,sd*edge)); let bg = main && lj > 0 && g.f() < 0.62 || (lj == 0 && g.f() < 0.45); let idx = bg ? big[Int(g.f()*3)%3] : pal[Int(g.f()*3)%3]; let k = houseM[idx]; var w = bg ? k.1*g.r(0.92,1.12) : k.1*g.r(1.22,1.46); let left = (b-s)/c0; if left < w { if left < w*0.72 { break }; w = left }; let dep = k.2*w/k.1; let sc = s+w*c0/2, dd = sd*(edge+dir*(dep/2+g.r(0.2,0.9))); s += (w+g.r(0.25,1.3))*c0; let z = planZ(sc,dd); if !open(sc,dd,z) || !free(sc,z,w*0.42) { continue }; if g.f() < 0.018 { pine(sc,dd,z,g.r(0.6,0.95)); continue }
        let lit = dimB*(main ? 1.15 : 1)*(g.f() < 0.16 ? 0.10 : g.r(0.55,1.25)); hs(facing(sc,dd,-sd*dir),idx,w,tnB*g.r(0.88,1.12),lit*(cold ? 0.62 : 1),cold,g.f() < 0.5,g.r(0.92,1.14))
        // 后院：一棵树，或者一间小仓
        let bd = sd*(edge+dir*(dep+4.2)); if abs(abs(bd)-(r0+laneP/2)) < 9 { let zb = planZ(sc,bd); let v = g.f(); if v < 0.05 { pine(sc,bd,zb,g.r(0.38,0.60)) } } } }
    // 灯柱：河岸和大道两侧，隔一段一根
    for side in [0] where (j+side)%4 == 0 { let w0 = laneW(j)-0.9; var s = a; while s < b { post(s,sd*(r0+(j == 0 ? -w0 : w0)),cold,1); if j > 0 { post(s+11,sd*(r0-w0),cold,1) }; s += 23 } }
    if i%4 == 0 && j > 0 { for e in [Float(-1),1] { for dq in [Float(11),30] { post(a0+e*9.2,sd*(r0+dq),cold,1.1) } }; if g.f() < 0.6 { let s = a0, dd = sd*(r0+21); let z = planZ(s,dd); if open(s,dd,z) { pine(s,dd,z,0.5) } } } } } } }
