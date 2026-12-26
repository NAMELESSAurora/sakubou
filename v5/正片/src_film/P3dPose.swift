import Foundation
import simd
// ───────── 姿势和对外接口 ─────────
extension Chibi {
  static let qI = simd_quatf(angle: 0,axis: V3(0,1,0)); static func Q(_ a: Float,_ x: Float,_ y: Float,_ z: Float) -> simd_quatf { simd_quatf(angle: a,axis: normalize(V3(x,y,z))) }
  /// 骨架和 P1Hero 同一套：胯、膝、踝、肩、肘、腕、颈、头。手的目标写在身体坐标里（格，相对肩）；nil 就是底模原来的站姿
  struct Pose { var root = V3.zero, rq = qI, hq = qI; var hand: [V3?] = [nil,nil], pole = [V3(0.4,-0.3,-1),V3(-0.4,-0.3,-1)], wr = [qI,qI], kind = [0,0]; var foot = [V3.zero,V3.zero], fp: [Float] = [0,0], fy: [Float] = [0,0]; var eye = 0, mo = 0; var hair = V3.zero, skirt = V3.zero, arm: [Float] = [0,0]; var prop = 0, pp = V3.zero, pq = qI /* 道具：1 键盘 2 红伞；位置和转向写在身体坐标里 */ ; var robe = false, fit = 0 /* 换装：见 K8Wear */, sb: [V3?] = [nil,nil]}
  static func fm(_ d: V3,_ fw: V3) -> M4 { let y = -normalize(d); var z = fw-y*dot(fw,y); z = length(z) > 1e-3 ? normalize(z) : V3(0,0,1); return M4(V4(cross(y,z),0),V4(y,0),V4(z,0),V4(0,0,0,1)) }
  static func ik(_ a: V3,_ t: V3,_ l1: Float,_ l2: Float,_ pole: V3) -> (V3,V3) { var d = t-a; let m = l1+l2-0.05; if length(d) > m { d *= m/length(d) }; let l = max(abs(l1-l2)+0.05,length(d)), u = normalize(d); let c = (l1*l1+l*l-l2*l2)/(2*l); let h = max(0,l1*l1-c*c).squareRoot(); var n = pole-u*dot(pole,u); n = length(n) > 1e-3 ? normalize(n) : V3(0,0,1); return (a+u*c+n*h,a+u*l) }
  static func blink(_ t: Float) -> Int { let k = floor(t/3.3); let a = t-k*3.3-0.9-1.4*hash2(Int(k)+40,8); return a > 0 && a < 0.13 ? 1 : 0 }
  static func still(_ a: Int) -> Pose { var P = Pose(); if a == 3 { P.eye = 1; P.mo = 1 }; return P }
  /// 站着：呼吸，重心慢慢挪
  static func stand(_ t: Float,_ w: Int) -> Pose { var P = Pose(); let b = sin(t*2*PI/3.4), s = sin(t*2*PI/7.2+Float(w)*1.7); P.root = V3(0.35*s,0.12*b-0.12,0); P.rq = Q(0.010*s,0,0,1)*Q(0.016*s,0,1,0); P.hq = Q(0.035*sin(t*0.62+Float(w)),0,1,0)*Q(0.022*sin(t*0.45+Float(w)),0,0,1)*Q(0.010*b,1,0,0); P.arm = [0.020*b+0.012*s,0.020*b-0.012*s]; P.eye = blink(t+Float(w)); P.hair = V3(0.016*b+0.012*sin(t*1.3),0.012*s,0.016*sin(t*1.1+1)); P.skirt = V3(0.006*b,0,-0.008*s); return P }
  /// 各自的招牌姿势
  static func sign(_ t: Float,_ w: Int) -> Pose { var P = stand(t,w); let b = sin(t*2*PI/3.4), v = sin(t*2*PI*93/60/2); switch w {
    case 0: P.rq = Q(-0.07,0,0,1)*Q(0.14,0,1,0)*P.rq; P.hq = Q(0.13,0,0,1)*Q(-0.10,0,1,0)*Q(-0.05,1,0,0)*P.hq; P.hand = [nil,V3(-22+1.6*v,17,9)]; P.pole = [V3(0.4,-0.3,-1),V3(-0.6,-0.8,-0.2)]; P.wr[1] = Q(0.20*v,0,0,1); P.kind = [1,1]; P.arm[0] = 0.32+0.03*b; P.foot[0] = V3(1.5,3.5,-6); P.fp = [0.55,0]
    case 1: P.rq = Q(0.03,0,0,1)*Q(-0.10,0,1,0)*P.rq; P.hq = Q(-0.05,0,0,1)*Q(0.10,0,1,0)*Q(0.03,1,0,0)*P.hq; P.hand = [nil,V3(-9,-15+0.3*b,17)]; P.pole = [V3(0.4,-0.3,-1),V3(-1,-0.5,-0.1)]; P.kind = [0,2]; P.arm[0] = -0.12; P.foot = [V3(2.5,0,2),V3(-1,0,-1)]; P.fy = [0.25,-0.12]
    default: P.rq = Q(0.04,0,0,1)*Q(0.10,0,1,0)*P.rq; P.hq = Q(-0.09,0,0,1)*Q(-0.05,0,1,0)*Q(0.03,1,0,0)*P.hq; P.hand = [V3(18,5+0.4*b,17),nil]; P.pole = [V3(0.7,-1,-0.1),V3(-0.4,-0.3,-1)]; P.kind = [1,0]; P.arm[1] = 0.14; P.foot[1] = V3(0,0,1.5) }; return P }
  /// 放进画面。M 是她脚下那个点（米）
  /// 周围灯太亮的地方，把人整体压暗一点，不然白头发会糊成一片
  nonisolated(unsafe) static var tint = V3(1,1,1)
  static func eulOf(_ q: simd_quatf) -> V3 { let m = simd_float3x3(q); let x = atan2(-m[2].y,0+(m[1].y*m[1].y+m[2].y*m[2].y).squareRoot()); _ = x; /* 次序 y·z·x */ let z = asin(simd_clamp(m[0].y,-1,1)); let y = atan2(-m[0].z,m[0].x), xx = atan2(-m[2].y,m[1].y); return V3(xx,y,z) }
  static func moOf(_ P: Pose,_ w: Int) -> Mo { var o = Mo(); let R = rig[w]; func r(_ i: Int) -> V3 { let s: Float = i == 0 ? 1 : -1; return V3((R.wr.x-R.sh.x)*s,R.wr.y-R.sh.y,R.wr.z-R.sh.z) }; o.h = P.root; o.hr = eulOf(P.rq); o.nr = eulOf(P.rq*P.hq); o.hL = P.hand[0] ?? r(0); o.hR = P.hand[1] ?? r(1); o.eL = P.pole[0]; o.eR = P.pole[1]; o.wL = eulOf(P.wr[0]); o.wR = eulOf(P.wr[1]); o.fL = P.foot[0]; o.fR = P.foot[1]; o.gL = V3(P.fp[0],P.fy[0],0); o.gR = V3(P.fp[1],P.fy[1],0); if let b = P.sb[0] { o.bL = b }; if let b = P.sb[1] { o.bR = b }; return o }
  /// 只摆一个姿势，不演（看样、灯箱用）。演的走 Chibi.play
  static func put(_ f: inout Fr,_ w: Int,_ P: Pose,_ M: M4,_ t: Float) { let k = length(M[0]); let q = simd_quatf(simd_float3x3(M[0].xyz3/k,M[1].xyz3/k,M[2].xyz3/k)); let p = M[3].xyz3; var r = Role(); r.w = w; r.fit = P.fit; r.robe = P.robe; r.k = k; r.prop = P.prop; r.pp = P.pp; r.pq = P.pq; r.idle = 0; r.gait = 0; r.u0 = -0.5; r.blade = (P.sb[0] != nil ? 1 : 0)|(P.sb[1] != nil ? 2 : 0); let mo = moOf(P,w); let a = Act9(r,0,{ _ in Rt(p,q: q,fly: false) },{ _ in mo }); a.run(0); emit(&f,a,t,P.eye,P.mo,tint) }
  /// 章鱼趴的位置（底边中心）、海蛞蝓蹲的位置（肚子底下），都在身体坐标里
  static let oc = V3(0,66.6,17.2), slug = V3(11.6,75.6,7.6)
  static var tail = V3(0,40,-6)
}
/// 对外接口。who：0 かぐや 1 彩葉 2 ヤチヨ；p 脚下的位置（米）；yaw 朝向（弧度，零是朝 z 正）；act：0 站立 1 招牌姿势 2 一动不动（和底模对照用）3 同 2 但闭眼合嘴；k 整体放大
func heroAt(_ f: inout Fr,_ who: Int,_ p: V3,_ yaw: Float,_ t: Float,_ act: Int,_ k: Float = 1) { Chibi.put(&f,who,act == 0 ? Chibi.stand(t,who) : act == 1 ? Chibi.sign(t,who) : Chibi.still(act),T4(p)*R4(yaw,V3(0,1,0))*S4(V3(repeating: k)),t) }
/// FUSHI：单独一只，蹲在地上，团身高约 15 厘米（她膝盖上下）。p 落地点（米），yaw 朝向；慢慢呼吸
func fushiAt(_ f: inout Fr,_ p: V3,_ yaw: Float,_ t: Float,_ k: Float = 1) { let b = sin(t*2*PI/4.2); f.add("@h_fs",vin(T4(p)*R4(yaw,V3(0,1,0))*S4(V3(k*(1+0.006*b),k*(1-0.010*b),k*(1+0.006*b))))) }
extension Chibi {
  /// 垂发贴着衣服走：头一转，发根会退到身子里，发梢就从裙子里扎出来。沿头发取几点，陷得比原来深就往外抬，抬到刚好露出为止
  static func lkOut(_ P: Pose,_ R: Rig,_ s: Float,_ q: simd_quatf) -> simd_quatf { let W: [(Float,Float)] = [(36,22.6),(43,22.6),(46,21.7),(51,19.6),(57,18.3),(64,17.0),(70,16.6),(76,13.9),(90,13)]; let nk = R.neck, lk = V3(R.lk.x*s,R.lk.y,R.lk.z); let sk = Q(P.skirt.x,1,0,0)*Q(P.skirt.z,0,0,1), wv = V3(0,R.wst,R.zC)
    func cz(_ p: V3) -> Float { let x = p.x/k1(W,p.y); return x*x >= 1 ? -99 : 9+16.4*sqrt(1-x*x) }
    func gap(_ th: Float) -> Float { let r = q*Q(-th,1,0,0); var g: Float = 99; for y in stride(from: Float(74),through: 38,by: -6) { for x in [Float(9),14] { let p0 = V3(x*s,y,8+max(0,82-y)*0.16); var p = nk+P.hq.act(lk-nk+r.act(p0-lk)); if p.y < R.wst { p = wv+sk.inverse.act(p-wv) }; let c0 = cz(p0); g = min(g,(p.z-cz(p))-(p0.z-c0)) } }; return g }
    if gap(0) > -0.4 { return q }; var a: Float = 0, b: Float = 0.9; for _ in 0..<12 { let m = (a+b)*0.5; if gap(m) > -0.4 { b = m } else { a = m } }; return q*Q(-b,1,0,0) }
}
