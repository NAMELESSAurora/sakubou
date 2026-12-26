import Foundation
import simd
// ───────── 第九稿：动作库 ─────────
// 只写“摆到哪儿”，弹簧管“怎么过去”。时间多数用拍子（b）。
func pose(_ b: Mo = Mo(),_ f: (inout Mo) -> Void) -> Mo { var m = b; f(&m); return m }
/// 到了某一拍换成某个姿势，用 w 拍换过去
func seq(_ b: Float,_ k: [(Float,Mo)],_ w: Float = 0.45) -> Mo { var m = k[0].1; for i in 1..<max(1,k.count) where i < k.count && b > k[i].0 { m = m.to(k[i].1,ss(k[i].0,k[i].0+w,b)) }; return m }
/// 起跳到落地：b 时刻的高度；H 厘米，悬空时间按真实重力来
func airT(_ H: Float) -> Float { 2*(2*H/981).squareRoot() }
func hop(_ t: Float,_ t0: Float,_ H: Float) -> Float { let T = airT(H), s = (t-t0)/T; return s <= 0 || s >= 1 ? 0 : 4*H*s*(1-s) }
/// 起跳前蹲一下、落地再蹲一下：给胯加的下沉
func hopSq(_ t: Float,_ t0: Float,_ H: Float) -> Float { let T = airT(H), d = 4+H*0.18; return -d*ss(t0-0.24,t0-0.08,t)*(1-ss(t0-0.05,t0+0.03,t))-d*0.9*ss(t0+T-0.02,t0+T+0.07,t)*(1-ss(t0+T+0.10,t0+T+0.36,t)) }
enum MV {
  // 手：相对肩。胳膊全长かぐや 28、彩葉 31、ヤチヨ 30
  static let rest = Mo()
  static let up = pose { $0.hL = V3(21,18,7); $0.hR = V3(-21,18,7); $0.eL = V3(1,-0.3,-0.4); $0.eR = V3(-1,-0.3,-0.4); $0.cr.x = -0.10; $0.nr.x = -0.16; $0.h.y = 0.8; $0.s.x = 0.03 }
  static let open = pose { $0.hL = V3(26,-3,8); $0.hR = V3(-26,-3,8); $0.cr.x = -0.06; $0.nr.x = -0.06 }
  static let wide = pose { $0.hL = V3(27,3,1); $0.hR = V3(-27,3,1); $0.eL = V3(0.2,-1,-0.4); $0.eR = V3(-0.2,-1,-0.4) }
  static let chest = pose { $0.hL = V3(-7,-12,17); $0.hR = V3(7,-12,17); $0.eL = V3(1,-0.5,0); $0.eR = V3(-1,-0.5,0) } // 两手收在胸前
  static let clap = pose(chest) { $0.hL = V3(-11,-3,20); $0.hR = V3(11,-3,20) }
  static let back = pose { $0.hL = V3(3,-22,-13); $0.hR = V3(-3,-22,-13); $0.eL = V3(1,0.2,-0.6); $0.eR = V3(-1,0.2,-0.6); $0.cr.x = 0.05 } // 背着手
  static let hip = pose { $0.hL = V3(9,-20,5); $0.hR = V3(-9,-20,5); $0.eL = V3(1,0,-0.3); $0.eR = V3(-1,0,-0.3); $0.cr.x = -0.05 } // 叉腰
  static let duck = pose { $0.h.y = -9; $0.hr.x = 0.22; $0.cr.x = 0.20; $0.nr.x = -0.02; $0.hL = V3(16,-14,-10); $0.hR = V3(-16,-14,-10) }
  static let fly = pose { $0.hL = V3(24,6,-6); $0.hR = V3(-24,6,-6); $0.hr.x = 0.35; $0.nr.x = -0.30 }
  static let point = pose { $0.hR = V3(-14,16,20); $0.hL = V3(10,-19,-4); $0.cr = V3(-0.05,0.25,0.05); $0.nr = V3(-0.20,-0.15,0.06); $0.hr.z = -0.05 }
  static let reach = pose { $0.hR = V3(-3,2,28); $0.hL = V3(12,-19,-6); $0.cr = V3(0.10,0.30,0); $0.hr.x = 0.08; $0.h.z = 3 }
  static func wave(_ b: Float) -> Mo { pose { $0.hR = V3(-22-4*sin(b*2*PI),16-1.5*cos(b*4*PI),8); $0.eR = V3(-0.8,-0.8,-0.2); $0.wR = V3(0,0,0.45*sin(b*2*PI-0.7)); $0.hr.z = 0.05; $0.nr.z = -0.10; $0.cr.z = 0.05 } }
  /// 八拍一组的舞：摇、摇、拍手、蹲、跳、转、亮相。w 每人错开一点花样
  static func dance(_ b0: Float,_ w: Int,_ amp: Float = 1) -> Mo { let c = floor(b0/8), b = b0-c*8; let alt = (Int(c)+w)&1 == 1; let dn = 0.5-0.5*cos(2*PI*b0)
    let s1 = pose { $0.h = V3(5,-1,0); $0.hr = V3(0,0.18,-0.12); $0.cr = V3(0,-0.30,0.18); $0.nr = V3(0,0.10,0.12); $0.fL = V3(5,0,1); $0.hL = V3(23,14,8); $0.hR = V3(-14,-15,10) }
    let s2 = s1.flip
    let p3 = pose { $0.h = V3(0,-3,1); $0.hL = V3(24,-2,12); $0.hR = V3(-24,-2,12); $0.nr.x = 0.06; $0.fL.x = 3; $0.fR.x = -3 }
    let cl = pose(clap) { $0.h.y = -3; $0.cr.x = 0.08; $0.nr = V3(-0.04,0,0.10) }
    let end = pose { $0.h = V3(-3,-2,0); $0.hr = V3(0,-0.25,0.10); $0.cr = V3(-0.06,0.20,-0.14); $0.nr = V3(-0.10,0.20,-0.12); $0.hR = V3(-19,20,9); $0.hL = V3(9,-19,4); $0.eL = V3(1,0,-0.3); $0.fL = V3(4,0,2); $0.gL = V3(0.25,0.3,0) }
    var m = seq(b,[(-1,alt ? end.flip : end),(0,s1),(1,s2),(2,s1),(2.5,s2),(3,cl),(3.5,p3),(4,duck),(4.55,up),(5.5,wide),(6.7,end)],0.38); if alt { m = m.flip }; m.h.y -= 2.4*dn*amp; m.nr.x += 0.05*dn; return m }
  /// 舞步对应的脚下：第 4.5 拍起跳，第 5.4–6.8 拍转一圈
  static func danceRt(_ b0: Float,_ w: Int,_ p: V3,_ yaw: Float,_ H: Float = 20) -> Rt { let c = floor(b0/8), b = b0-c*8; let s: Float = (Int(c)+w)&1 == 1 ? -1 : 1; return Rt(p,yaw+s*2*PI*ss(5.3,6.9,b),j: hop(b*bt,4.55*bt,H)) }
}
// ── 动作检查台 ──  --s mv：每 8 秒一段
func mvView(_ t: Float) -> (Fr,Env) { var (f,e) = chView(0.5); f.dyn = [:]; f.skin = []; f.add("@hv_fl",vin(T4(V3(0,-0.05,0)))); f.t = t; let i = Int(t/8), u = t-Float(i)*8; f.cam = Cam(V3(0,1.6,17),V3(0,0.75,0),11); let a0 = actA0; actA0 = Float(i)*8; defer { actA0 = a0 }
  func R(_ w: Int,_ fit: Int = 0,_ g: (inout Role) -> Void = { _ in }) -> Role { var r = Role(); r.w = w; r.fit = fit; r.k = 1; g(&r); return r }
  switch i {
  case 0: for w in 0..<3 { let x = Float(w-1)*1.6; let om: Float = 1.5; Chibi.play(&f,"a",R(w),u,{ u in let a = u*om; return Rt(V3(x+0.45*sin(a),0,0.45*cos(a)),a+PI/2) },{ _ in Mo() }) } // 绕小圈走
case 1: func ov(_ u: Float,_ w: Int) -> Rt { let z = Float(w-1)*0.75; let v = 0.9+Float(w)*0.5; let a = u*v/1.9; let c = V3(0,0,z); return Rt(c+V3(-2.6*cos(a),0,1.1*sin(a)),atan2(2.6*sin(a),1.1*cos(a))) }; for w in 0..<3 { Chibi.play(&f,"b",R(w,1),u,{ ov($0,w) },{ _ in Mo() }) }; let cw = ProcessInfo.processInfo.environment["RW"].flatMap { Float($0) } ?? 1; let cx = ov(u-0.1,Int(cw)).p.x; f.cam = Cam(V3(cx*0.8+2,1.7,17),V3(cx*0.86,0.66,0),8.2) // 走、小跑、快跑
  case 2: for w in 0..<3 { Chibi.play(&f,"c",R(w),u,{ u in MV.danceRt(u/bt,w,V3(Float(w-1)*1.5,0,0),0) },{ u in MV.dance(u/bt,w) }) }
  case 3: for w in 0..<3 { Chibi.play(&f,"d",R(w,1),u,{ u in MV.danceRt(u/bt,w,V3(Float(w-1)*1.5,0,0),0) },{ u in MV.dance(u/bt,w) }) }
  case 4: for w in 0..<3 { Chibi.play(&f,"e",R(w),u,{ u in Rt(V3(Float(w-1)*1.5,0,0),u > 5 ? (u-5)*1.2 : 0) },{ u in seq(u,[(-1,Mo()),(0.5,MV.wave(u/bt)),(2,MV.back),(3,MV.chest),(4,MV.hip),(5,MV.point),(6,MV.reach),(7,MV.up)],0.3) }) }
  case 5: for w in 0..<3 { Chibi.play(&f,"f",R(w,1),u,{ u in Rt(V3(Float(w-1)*1.5,0,0),u > 5 ? (u-5)*1.2 : 0) },{ u in seq(u,[(-1,Mo()),(0.5,MV.wave(u/bt)),(2,MV.back),(3,MV.chest),(4,MV.hip),(5,MV.point),(6,MV.reach),(7,MV.up)],0.3) }) }
  // 布料检查：猛转猛停、甩头、飞着打转
  case 6: for w in 0..<3 { Chibi.play(&f,"g",R(w),u,{ u in Rt(V3(Float(w-1)*1.5+0.5*ss(4.2,4.6,u)-0.5*ss(5.4,5.8,u),0,0),2*PI*ss(0.6,1.5,u)-4*PI*ss(2.3,3.7,u),j: hop(u,6.2,30)) },{ u in seq(u,[(-1,Mo()),(0.5,MV.wide),(1.9,Mo()),(2.2,MV.wide),(3.8,pose { $0.nr = V3(0.5,0,0); $0.cr.x = 0.25 }),(4.7,pose { $0.nr = V3(-0.45,0,0.2); $0.cr.x = -0.15 }),(6.1,MV.up)],0.25) }) }
  case 7: for w in 0..<2 { Chibi.play(&f,"h",R(0) { $0.robe = true; $0.hago = 185; $0.wind = V3(0,w == 0 ? -900 : -140,0) },u,{ u in Rt(V3(Float(w)*2.4-1.2,0.9,0),q: simd_quatf(angle: 0.4+6*ss(1.5,4.0,u)+0.5*sin(u),axis: V3(0,1,0))*simd_quatf(angle: 0.15*sin(u*1.7),axis: V3(0,0,1))) },{ u in seq(u,[(-1,MV.soar(u)),(2,MV.wide),(5,MV.soar(u))],0.5) }); if let a = acts9["h/0/0/\(actA0)"] , let g = a.cl?.hg, g.on { ribbon9(&f,a,g,u,1) }; actA0 += 0.001 }; f.cam = Cam(V3(0,1.4,17),V3(0,0.95,0),14)
  default: Chibi.play(&f,"z",R(0),u,{ u in Rt(.zero,0) },{ _ in Mo() }) }
  if let z = ProcessInfo.processInfo.environment["CZ"]?.split(separator: ",").compactMap({ Float($0) }), z.count == 4 { f.cam = Cam(V3(z[0]+17*sin(z[3]),1.2,17*cos(z[3])),V3(z[0],z[1],0),z[2]) } // CZ=左右,高,视角,绕多少
  return (f,e) }
