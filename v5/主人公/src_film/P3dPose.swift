import Foundation
import simd
// ───────── 姿势和对外接口 ─────────
extension Chibi {
  static let qI = simd_quatf(angle: 0,axis: V3(0,1,0)); static func Q(_ a: Float,_ x: Float,_ y: Float,_ z: Float) -> simd_quatf { simd_quatf(angle: a,axis: normalize(V3(x,y,z))) }
  /// 骨架和 P1Hero 同一套：胯、膝、踝、肩、肘、腕、颈、头。手的目标写在身体坐标里（格，相对肩）；nil 就是底模原来的站姿
  struct Pose { var root = V3.zero, rq = qI, hq = qI; var hand: [V3?] = [nil,nil], pole = [V3(0.4,-0.3,-1),V3(-0.4,-0.3,-1)], wr = [qI,qI], kind = [0,0]; var foot = [V3.zero,V3.zero], fp: [Float] = [0,0], fy: [Float] = [0,0]; var eye = 0, mo = 0; var hair = V3.zero, skirt = V3.zero, arm: [Float] = [0,0] }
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
  static func put(_ f: inout Fr,_ w: Int,_ P: Pose,_ M: M4,_ t: Float) { let n = nm[w], R = rig[w]; func m(_ q: M4) -> M4 { var r = q; r.columns.3 = V4(q.columns.3.xyz3*S,1); return r }; func A(_ nn: String,_ q: M4) { f.add("@h_"+nn,vin(M*m(q))) }; let far = (M*V4(0,-60,0,1)).xyz3
    func v(_ i: I3) -> V3 { V3(Float(i.x),Float(i.y),Float(i.z)) }; func T(_ p: V3) -> M4 { T4(p) }
    let pel = V3(0,R.yR,R.zC); let B = T(P.root+pel)*M4(P.rq)*T(-pel); func bp(_ q: V3) -> V3 { (B*V4(q,1)).xyz3 }
    A(n+"_bd",B*T(V3(0,R.wst,R.zC))); A(n+"_sk",B*T(V3(0,R.wst,R.zC))*M4(Q(P.skirt.x,1,0,0)*Q(P.skirt.z,0,0,1)))
    let nk = R.neck, H = B*T(nk)*M4(P.hq); if R.tex { A("\(n)_hd",H); for k in 0..<2 { if k == P.eye { A("\(n)_ey\(k)",H) } else { hide(&f,"@h_\(n)_ey\(k)",far) }; if k == P.mo { A("\(n)_mo\(k)",H) } else { hide(&f,"@h_\(n)_mo\(k)",far) } } } else { for k in 0..<2 { if k == P.eye { A("\(n)_hd\(k)",H) } else { hide(&f,"@h_\(n)_hd\(k)",far) } } }
    for (i,l) in ["l","r"].enumerated() { let s: Float = i == 0 ? 1 : -1; func mi(_ q: V3) -> V3 { V3(q.x*s,q.y,q.z) }; let sh = mi(R.sh), el = mi(R.el), wr = mi(R.wr); let a = bp(sh); let d1 = el-sh, d2 = wr-el
      // 胳膊
      var U = B*T(sh)*M4(Q(P.arm[i]*s,0,0,1)), F: M4; if let h = P.hand[i] { let (e,g) = ik(a,bp(sh+h),length(d1),length(d2),(B*V4(P.pole[i],0)).xyz3); let fw = (B*V4(0,0.3,1,0)).xyz3; U = T(a)*fm(e-a,fw)*fm(d1,V3(0,0.3,1)).inverse; F = T(e)*fm(g-e,fw)*fm(d2,V3(0,0.3,1)).inverse } else { F = U*T(d1) }
      A("\(n)_ua\(l)",U); A("\(n)_fa\(l)",F); let G = F*T(d2)*M4(P.wr[i]); if R.tex { A("\(n)_ha\(l)",G) } else { for k in 0..<3 { if k == P.kind[i] { A("\(n)_ha\(k)\(l)",G) } else { hide(&f,"@h_\(n)_ha\(k)\(l)",far) } } }
      // 腿
      let hp = bp(mi(R.hip)), an = mi(R.an)+P.foot[i]; let kd = V3(sin(P.fy[i]),0,cos(P.fy[i])); let h0 = mi(R.hip), k0 = mi(R.kn), a0 = mi(R.an); if P.foot[i] == .zero && P.fp[i] == 0 { A("\(n)_th\(l)",T(P.root*V3(1,0,1)*0.5+h0)); A("\(n)_sh\(l)",T(P.root*V3(1,0,1)*0.2+k0)); A("\(n)_ft\(l)",T(a0)) } else { let (kn,ak) = ik(hp,an,length(k0-h0),length(a0-k0),kd); let z = V3(0,0,1); A("\(n)_th\(l)",T(hp)*fm(kn-hp,kd)*fm(k0-h0,z).inverse); A("\(n)_sh\(l)",T(kn)*fm(ak-kn,kd)*fm(a0-k0,z).inverse); A("\(n)_ft\(l)",T(ak)*R4(P.fy[i],V3(0,1,0))*R4(P.fp[i],V3(1,0,0))) }
      // 垂下来的头发：挂在头上，但大体保持往下垂
      let sw = simd_slerp(qI,P.hq.inverse,0.75)*Q(P.hair.x,1,0,0)*Q(P.hair.z+0.01*s,0,0,1); let hb = mi(R.hb)
      switch w { case 0: A("kg_bk\(l)",H*T(hb-nk)*M4(sw)); A("kg_lk\(l)",H*T(mi(R.lk)-nk)*M4(simd_slerp(qI,P.hq.inverse,0.85)*Q(-0.6*P.hair.x,1,0,0)))
      case 1: if i == 0 { A("ir_tl",B*T(tail)*M4(Q(0.10*sin(t*1.6),0,1,0)*Q(0.04*sin(t*0.9),1,0,0))) }
      default: A("ya_tw\(l)",H*T(hb-nk)*M4(sw)); if i == 0 { let b = sin(t*2*PI/3.4+0.6); A("ya_oc",B*T(oc)*M4(Q(0.012*b,1,0,0)*Q(0.014*sin(t*1.1),0,0,1))); A("ya_ss",B*T(slug)*M4(Q(-0.16,0,0,1)*Q(0.22+0.05*sin(t*0.8),0,1,0)*Q(0.03*b,0,0,1))) } } } }
  /// 章鱼趴的位置（底边中心）、海蛞蝓蹲的位置（肚子底下），都在身体坐标里
  static let oc = V3(0,66.6,17.2), slug = V3(11.6,75.6,7.6)
  static var tail = V3(0,40,-6)
}
/// 对外接口。who：0 かぐや 1 彩葉 2 ヤチヨ；p 脚下的位置（米）；yaw 朝向（弧度，零是朝 z 正）；act：0 站立 1 招牌姿势 2 一动不动（和底模对照用）3 同 2 但闭眼合嘴；k 整体放大
func heroAt(_ f: inout Fr,_ who: Int,_ p: V3,_ yaw: Float,_ t: Float,_ act: Int,_ k: Float = 1) { Chibi.put(&f,who,act == 0 ? Chibi.stand(t,who) : act == 1 ? Chibi.sign(t,who) : Chibi.still(act),T4(p)*R4(yaw,V3(0,1,0))*S4(V3(repeating: k)),t) }
/// FUSHI：单独一只，蹲在地上，团身高约 15 厘米（她膝盖上下）。p 落地点（米），yaw 朝向；慢慢呼吸
func fushiAt(_ f: inout Fr,_ p: V3,_ yaw: Float,_ t: Float,_ k: Float = 1) { let b = sin(t*2*PI/4.2); f.add("@h_fs",vin(T4(p)*R4(yaw,V3(0,1,0))*S4(V3(k*(1+0.006*b),k*(1-0.010*b),k*(1+0.006*b))))) }
