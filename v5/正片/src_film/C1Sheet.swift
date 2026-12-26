import Foundation
import simd
// ───────── 一整张纸：沿长边算每一处转了多少角，积分出弯曲的截面。纸上的东西整件跟着那一处的坐标架走 ─────────
let shA: Float = -150, shL: Float = 220, shB: Float = 430, shW: Float = 150 // 近端、弯的那段长、远端、半宽
let tLift: Float = 66.0, tFall: Float = 74.3
@inline(__always) func s5(_ x: Float) -> Float { let q = min(max(x,0),1); return q*q*q*(q*(6*q-15)+10) }
/// 从对折到立起来到落平。纸边先动，弯处后动；掀的时候重，落的时候越落越快，贴近水面被空气托一下
func shG(_ s: Float,_ t: Float) -> Float { let lag = 1.15*(1-min(1,max(0,s)/shB)); let u = t-lag; let up = s5((u-tLift)/3.1), dn = s5((u-tFall)/3.7); return 1-0.455*up-0.030*ss(tLift+3,tFall,u)*(1-dn)-0.545*pow(dn,1.22) }
/// 一道波沿着纸传：掀起来时从纸边传向弯处，落下时从弯处传向纸边
func shR(_ s: Float,_ t: Float) -> Float { func w(_ c: Float,_ a: Float,_ L: Float) -> Float { let x = (s-c)/L; return a*x*exp(-x*x)*2.33 }; var r: Float = 0; let a = t-tLift+0.1; if a > 0 { r += w(shB+10-78*a,0.125*exp(-a*0.8)*ss(0,0.5,a),21) }; let b = t-tFall-2.9; if b > 0 { r -= w(6+62*b,0.105*exp(-b*0.7)*ss(0,0.4,b),23) }; r += 0.012*sin(s*0.055-t*1.3)*ss(tLift,tLift+2,t)*(1-ss(tFall+3,tFall+6,t)); return r*ss(0,30,s) }
nonisolated(unsafe) var swell: Float = 0
struct Sht { var p: [V2] = [], a: [Float] = []; let d: Float = 0.5; var tt: Float = 0
  init(_ t: Float) { tt = t; let n = Int((shB-shA)/0.5)+1; p.reserveCapacity(n); a.reserveCapacity(n); var q = V2(shA,0); for i in 0..<n { let s = shA+Float(i)*0.5; let f = s <= 0 ? 0 : PI*ss(0,shL,s)*shG(s,t)+shR(s,t); p.append(q); a.append(f); q += V2(cos(f),sin(f))*0.5 } }
  /// 纸上 (s,z) 高 h 处的坐标架：x 沿纸往远端，y 离开纸面，z 横着
  func at(_ s: Float,_ z: Float,_ h: Float = 0,_ yaw: Float = 0) -> M4 { let x = min(max((s-shA)/d,0),Float(p.count)-1.001); let i = Int(x), f = x-Float(i); let g = a[i]+(a[i+1]-a[i])*f; var q = p[i]+(p[i+1]-p[i])*f; let ex = s-min(max(s,shA),shB); q += V2(cos(g),sin(g))*ex; let T = V3(cos(g),sin(g),0), N = V3(-sin(g),cos(g),0); let bob: Float = swell > 0 ? 0.55*ss(0.62,1,max(abs(z)/shW,abs(s-(shA+shB)/2)/((shB-shA)/2)))*(sin(s*0.030+tt*0.93)+0.6*sin(z*0.041-tt*0.71+s*0.012)) : 0; let P = V3(q.x,q.y+bob,z)+N*h; if yaw == 0 { return M4(V4(T,0),V4(N,0),V4(0,0,1,0),V4(P,1)) }; let c = cos(yaw), k = sin(yaw); return M4(V4(T*c-V3(0,0,1)*k,0),V4(N,0),V4(T*k+V3(0,0,1)*c,0),V4(P,1)) }
  func pt(_ s: Float,_ z: Float,_ h: Float) -> V3 { let m = at(s,z,h); return V3(m[3].x,m[3].y,m[3].z) } }
/// 河：弯弯曲曲沿着纸的长边走，一直翻到头顶上去
func rvZ(_ s: Float) -> Float { 9.5*sin(s*0.036+0.6)+2.5*sin(s*0.081) }
let rvW: Float = 3.7
/// 金云：每朵由几条横的圆头长条叠成 (s, z起, z止, 半高)
let kinun: [[(Float,Float,Float,Float)]] = kinRaw.filter { b in !b.contains { c in stride(from: min(c.1,c.2),through: max(c.1,c.2),by: 3).contains { inMt0(c.0,$0) } } }
func inMt0(_ s: Float,_ z: Float) -> Bool { mts.contains { let u = (s-$0.s)/($0.a*1.1+6), v = (z-$0.z)/($0.b*1.1+6); return u*u+v*v < 1 } || his.contains { length(V2(s-$0.s,z-$0.z)) < 9 } || length(V2(s-lgS,z-lgZ)) < 32 || length(V2(s-ringS,z-ringZ)) < 26 }
let kinRaw: [[(Float,Float,Float,Float)]] = [
  [(-128,-60,-30,4.4),(-121,-52,-18,3.8),(-114.5,-60,-34,3.4)],[(-96,20,58,4.4),(-89,34,60,3.8)],[(-70,-60,-22,4.6),(-62.5,-60,-36,3.6)],
  [(-36,26,60,4.8),(-28.5,18,46,3.6),(-22,34,60,3.4)],[(-8,-60,-28,4.6),(-0.5,-48,-20,3.6)],[(22,22,60,4.6),(29.5,38,60,3.6)],
  [(54,-60,-24,5.0),(62,-60,-40,3.8),(47,-46,-20,3.0)],[(88,20,54,4.6),(95.5,34,60,3.8)],[(112,-60,-34,4.4),(119,-52,-20,4.0),(126,-60,-40,3.2)],
  [(142,26,60,4.8),(150,16,44,3.6)],[(166,-60,-22,5.0),(174,-60,-38,3.8)],[(192,22,58,4.6),(199,34,60,3.4)]]+kinOut
nonisolated(unsafe) var kinT: [(String,Float,Float)] = []
func kinD(_ b: [(Float,Float,Float,Float)],_ s: Float,_ z: Float) -> Float { var d: Float = 1e9; for c in b { let u = z-min(max(z,min(c.1,c.2)),max(c.1,c.2)), v = s-c.0; d = min(d,(u*u+v*v).squareRoot()-c.3) }; return d }
func kinAll(_ s: Float,_ z: Float) -> Float { var d: Float = 1e9; for b in kinun { d = min(d,kinD(b,s,z)) }; return d }
