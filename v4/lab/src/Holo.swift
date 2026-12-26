import Foundation
import simd
// 全息投影：只有这一类东西用 ASCII 显示。uv.x 的整数段：6 身体 7 高亮细节 8 花斑 9 投影光锥
func holoPart(_ m: Mesh, _ part: Float, _ f: () -> Void) { let s = m.vtx.count; f(); for i in s..<m.vtx.count { m.vtx[i].u = part+0.5; m.vtx[i].v = m.vtx[i].v } }
extension Mesh { func ellip(_ c: V3, _ r: V3, _ nu: Int = 36, _ nv: Int = 24, _ mt: Mat = .silk, xf: M4 = matrix_identity_float4x4) { surf(nu, nv, mt, uvS: V2(1,1)) { u, v in let t = -u*2 * .pi, a = (0.001+v*0.998) * .pi; return xp(xf, c+V3(sin(a)*cos(t)*r.x,-cos(a)*r.y,sin(a)*sin(t)*r.z)) } } }
/// 招手的全息猫，坐高约 1；t 控制招手
func holoCat(_ t: Float) -> Mesh { if hq { return holoCatHQ(t) }; let m = Mesh(); let wv = 0.35*sin(t*2.6)
  holoPart(m,6) { m.ellip(V3(0,0.28,-0.05),V3(0.235,0.300,0.230)); m.ellip(V3(0,0.40,0.04),V3(0.165,0.210,0.150)); m.ellip(V3(0,0.735,0.05),V3(0.235,0.185,0.190),44,28)
    for s in [Float(-1),1] { m.ellip(V3(s*0.095,0.10,0.150),V3(0.062,0.125,0.070)); m.ellip(V3(s*0.095,0.028,0.200),V3(0.074,0.034,0.080)) }
    // 举起的右前爪
    let A = T4(V3(0.17,0.42,0.07))*R4(-0.62+wv*0.5,V3(0,0,1)); m.ellip(V3(0,0.17,0),V3(0.062,0.215,0.062),24,16,xf: A); m.ellip(V3(0,0.385,0.015),V3(0.088,0.082,0.074),24,16,xf: A)
    m.limb([V3(-0.12,0.05,-0.20),V3(-0.32,0.05,-0.18),V3(-0.45,0.14,-0.12),V3(-0.47,0.32,-0.10),V3(-0.38,0.44+wv*0.1,-0.10)],0.050,0.040,.silk,seg: 14) }
  holoPart(m,10) { for s in [Float(-1),1] { m.surf(12,8,.silk,uvS: V2(1,1)) { u, v in let a = -u*2 * .pi; let r = 0.088*(1-v); return V3(s*(0.142+0.040*v)+cos(a)*r,0.850+0.200*v,0.045+sin(a)*r*0.55) } } }
  holoPart(m,10) { for s in [Float(-1),1] { for k in 0..<2 { let y = 0.700-Float(k)*0.050; m.limb([V3(s*0.235,y,0.10),V3(s*0.29,y+0.012-Float(k)*0.030,0.08),V3(s*0.355,y+0.026-Float(k)*0.060,0.05)],0.0075,0.004,.silk,seg: 5) } } }
  holoPart(m,7) { for s in [Float(-1),1] { m.limb((0...8).map { let a = (0.10+0.80*Float($0)/8) * .pi; return V3(s*0.092+cos(a)*0.056,0.728+sin(a)*0.052,0.232-0.012*abs(cos(a))) },0.015,0.015,.silk,seg: 8) }
    m.ellip(V3(0,0.535,0.205),V3(0.046,0.046,0.040),18,12) }
  holoPart(m,8) { m.ellip(V3(0,0.690,0.236),V3(0.030,0.020,0.018),14,10); for s in [Float(-1),1] { m.limb([V3(0,0.672,0.236),V3(s*0.030,0.648,0.232),V3(s*0.066,0.656,0.222)],0.010,0.008,.silk,seg: 6) }; for i in 0..<40 { let a = Float(i)/40*2 * .pi; m.ellip(V3(cos(a)*0.176,0.575-0.012*sin(a),0.045+sin(a)*0.154),V3(0.020,0.022,0.020),8,6) }; m.ellip(V3(-0.10,0.815,0.055),V3(0.150,0.118,0.168),30,18); m.ellip(V3(0.13,0.34,-0.06),V3(0.130,0.180,0.215),30,18) }
  return m }
/// 投影光锥：从投影机向上展开的薄光幕
func holoBeam(_ r0: Float, _ r1: Float, _ h: Float) -> Mesh { let m = Mesh(); let s = m.vtx.count; m.surf(40,6,.silk,uvS: V2(1,1)) { u, v in let a = -u*2 * .pi; let r = r0+(r1-r0)*v; return V3(cos(a)*r,h*v,sin(a)*r) }; for i in s..<m.vtx.count { m.vtx[i].u = 9.5 }; return m }
/// 沿样条游动的锦鲤（静帧用）：头在 s=0
/// from：起始时头在第几个结点；go：已经往前游了多远
func holoKoi(_ pts: [V3], _ L: Float, _ t: Float, up: V3 = V3(0,1,0), from: Int = 0, go: Float = 0) -> Mesh { let sp = Spline(k: pts.enumerated().map { (Float($0.0),$0.1) }); let n = Float(pts.count-1); var acc: [Float] = [0]; var p = sp.at(0); let N = 400; for i in 1...N { let q = sp.at(n*Float(i)/Float(N)); acc.append(acc[i-1]+length(q-p)); p = q }
  func at(_ d: Float) -> V3 { if d <= 0 { let a = sp.at(0), b = sp.at(n/Float(N)); return a+(a-b)/max(1e-5,length(a-b))*(-d) }; var i = 0; while i < N-1 && acc[i+1] < d { i += 1 }; let u = (d-acc[i])/max(1e-5,acc[i+1]-acc[i]); return sp.at(n*(Float(i)+u)/Float(N)) }
  let h0 = acc[min(N,Int((Float(from)/n*Float(N)).rounded()))]; koiFat = 1.14; defer { koiFat = 1 }; return koiMesh({ s in let d = h0-go+s*L; let a = at(d), b = at(d+0.05*L), c = at(d-0.05*L); let k = from == 0 ? 0 : ss(0,1.1*L,h0-d); return (a,normalize(c-b),k > 0 ? normalize(up+(V3(0,1,0)-up)*k) : up) }, L, t) }
/// 尾巴此刻朝哪边：尘尾顺着它散
func koiWake(_ pts: [V3], _ L: Float, from: Int, go: Float) -> V3 { let sp = Spline(k: pts.enumerated().map { (Float($0.0),$0.1) }); let n = Float(pts.count-1), N = 400; var acc: [Float] = [0]; var p = sp.at(0); for i in 1...N { let q = sp.at(n*Float(i)/Float(N)); acc.append(acc[i-1]+length(q-p)); p = q }; let h0 = acc[Int((Float(from)/n*Float(N)).rounded())]; func at(_ d: Float) -> V3 { if d > acc[N] { let a = sp.at(n), b = sp.at(n-0.02); return a+normalize(a-b)*(d-acc[N]) }; var i = 0; while i < N-1 && acc[i+1] < d { i += 1 }; return sp.at(n*Float(i)/Float(N)) }; return normalize(at(h0-go+1.15*L)-at(h0-go+0.72*L)) }
nonisolated(unsafe) var dustAxis: [Int: (Float) -> V3] = [:]
/// 腾跃的全息狐，体长约 1，朝 +x
func holoFox(_ t: Float) -> Mesh { if hq { return holoFoxHQ(t) }; let m = Mesh(); let s = sin(t*3.0)*0.02
  holoPart(m,6) { m.limb([V3(-0.26,0.02,0),V3(-0.12,0.075,0),V3(0.05,0.08,0),V3(0.20,0.055,0),V3(0.30,0.10,0),V3(0.375,0.155,0)],0.082,0.056,.silk,seg: 22); m.ellip(V3(0.185,0.045,0),V3(0.105,0.090,0.072)); m.ellip(V3(-0.235,0.012,0),V3(0.095,0.085,0.068))
    m.ellip(V3(0.405,0.172,0),V3(0.070,0.058,0.054)) }
  holoPart(m,10) { m.limb([V3(0.42,0.168,0),V3(0.48,0.148,0),V3(0.545,0.128,0)],0.040,0.012,.silk,seg: 14)
    for z in [Float(-0.030),0.030] { m.limb([V3(0.385,0.205,z),V3(0.365,0.255,z*1.2),V3(0.345,0.300,z*1.3)],0.030,0.004,.silk,seg: 10); m.limb([V3(0.235,0.00,z*1.3),V3(0.33,-0.075,z*1.3),V3(0.42,-0.060+s,z*1.3),V3(0.485,-0.095+s,z*1.3)],0.034,0.016,.silk,seg: 12); m.limb([V3(-0.265,-0.02,z*1.3),V3(-0.335,-0.105,z*1.3),V3(-0.43,-0.115-s,z*1.3),V3(-0.52,-0.165-s,z*1.3)],0.044,0.016,.silk,seg: 12) }
    m.limb([V3(-0.30,0.035,0),V3(-0.42,0.085,0),V3(-0.55,0.095+s,0),V3(-0.66,0.140+s,0)],0.040,0.108,.silk,seg: 18) }
  holoPart(m,8) { m.limb([V3(-0.655,0.138+s,0),V3(-0.73,0.180+s,0),V3(-0.80,0.245+s,0)],0.109,0.010,.silk,seg: 18); for z in [Float(-0.040),0.040] { m.ellip(V3(0.485,-0.095+s,z),V3(0.032,0.022,0.024),14,10); m.ellip(V3(-0.52,-0.165-s,z),V3(0.036,0.022,0.024),14,10) } }
  holoPart(m,7) { for z in [Float(-1),1] { m.ellip(V3(0.430,0.185,z*0.045),V3(0.021,0.014,0.014),12,8) }; m.ellip(V3(0.548,0.130,0),V3(0.013,0.012,0.012),12,8) }
  return m }

extension Mesh { /// 粗细可变的管：pts 为中心线，rs 为各点半径，kz 为 z 向压扁
  func tubeR(_ pts: [V3], _ rs: [Float], _ kz: Float = 1, nu: Int = 26, nv: Int = 40, from: Float = 0, to: Float = 1) { let n = Float(pts.count-1); let sp = Spline(k: pts.enumerated().map { (Float($0.0),$0.1) }), sr = Spline(k: rs.enumerated().map { (Float($0.0),V3($0.1,0,0)) })
    surf(nu,nv,.silk,uvS: V2(1,1)) { u, v in let x = (from+(to-from)*v)*n; let d = normalize(sp.at(min(n,x+0.02))-sp.at(max(0,x-0.02))); let e1 = normalize(cross(d,V3(0,0,1))), e2 = cross(e1,d); let t = -u*2 * .pi; let r = max(0.0005,sr.at(x).x); return sp.at(x)+e1*(cos(t)*r)+e2*(sin(t)*r*kz) } } }
/// 稻荷白狐（高模）：红眼线、红耳尖、颈系红绳金铃，长约 1.1，朝 +x
func holoFoxHQ(_ t: Float) -> Mesh { let m = Mesh(); let s = sin(t*3.0)*0.02
  holoPart(m,11) { m.tubeR([V3(-0.315,0.012,0),V3(-0.24,0.030,0),V3(-0.12,0.078,0),V3(0.02,0.088,0),V3(0.13,0.066,0),V3(0.21,0.074,0),V3(0.275,0.122,0),V3(0.345,0.180,0)],[0.012,0.080,0.060,0.064,0.088,0.082,0.058,0.040],0.80,nu: 36,nv: 80); m.ellip(V3(0.225,0.040,0),V3(0.052,0.066,0.052),24,16)
    m.ellip(V3(0.372,0.196,0),V3(0.060,0.054,0.056),30,20); m.tubeR([V3(0.385,0.186,0),V3(0.440,0.172,0),V3(0.490,0.160,0),V3(0.532,0.153,0)],[0.046,0.033,0.021,0.011],0.86)
    for z in [Float(-1),1] { m.tubeR([V3(0.392,0.176,z*0.034),V3(0.352,0.158,z*0.050),V3(0.306,0.138,z*0.050)],[0.026,0.034,0.002],0.6); m.tubeR([V3(0.352,0.222,z*0.030),V3(0.340,0.268,z*0.036),V3(0.318,0.346,z*0.044)],[0.040,0.030,0.002],0.45,to: 0.72) }
    for (z,a,b) in [(Float(0.046),Float(0),Float(0)),(-0.046,0.038,0.052)] { m.tubeR([V3(0.195,0.030,z*0.8),V3(0.255+a,-0.050+b*0.6,z),V3(0.335+a,-0.050+b,z),V3(0.400+a,-0.092+b*1.1+s,z)],[0.044,0.026,0.017,0.014],0.85); m.ellip(V3(0.412+a,-0.096+b*1.1+s,z),V3(0.026,0.016,0.018),14,10)
      m.tubeR([V3(-0.225,0.020,z*0.8),V3(-0.262-a,-0.070+b*0.6,z),V3(-0.365-a,-0.080+b,z),V3(-0.452-a,-0.150+b*1.2-s,z)],[0.070,0.044,0.020,0.015],0.72); m.ellip(V3(-0.466-a,-0.156+b*1.2-s,z),V3(0.028,0.016,0.018),14,10) } }
  let tp = [V3(-0.285,0.030,0),V3(-0.360,0.048,0),V3(-0.450,0.105,0),V3(-0.530,0.195,0),V3(-0.572,0.305+s,0),V3(-0.550,0.405+s,0),V3(-0.495,0.485+s,0)], tr: [Float] = [0.022,0.044,0.074,0.092,0.084,0.056,0.002]
  holoPart(m,11) { m.tubeR(tp,tr,0.9,nu: 32,nv: 60,to: 0.80) }; holoPart(m,12) { m.tubeR(tp,tr,0.9,nu: 32,nv: 24,from: 0.80,to: 1) }
  holoPart(m,12) { for z in [Float(-1),1] { m.tubeR([V3(0.352,0.222,z*0.030),V3(0.340,0.268,z*0.036),V3(0.318,0.346,z*0.044)],[0.040,0.030,0.002],0.45,nv: 16,from: 0.72,to: 1); m.limb([V3(0.434,0.186,z*0.036),V3(0.412,0.204,z*0.048),V3(0.376,0.216,z*0.056)],0.0075,0.0050,.silk,seg: 8) }
    m.ellip(V3(0.534,0.156,0),V3(0.013,0.011,0.012),12,8); let d = normalize(V3(0.065,0.052,0)); let e1 = cross(d,V3(0,0,1)); for k in 0..<44 { let a = Float(k)/44*2 * .pi; m.ellip(V3(0.262,0.112,0)+e1*(cos(a)*0.068)+V3(0,0,sin(a)*0.056),V3(0.013,0.013,0.013),8,6) } }
  holoPart(m,3) { for z in [Float(-1),1] { m.ellip(V3(0.408,0.193,z*0.044),V3(0.013,0.0095,0.010),14,10) } }
  holoPart(m,7) { m.ellip(V3(0.308,0.044,0.020),V3(0.022,0.024,0.022),16,12) }
  return m }
/// 招手猫（高模）：脸颊、鼻吻、大耳、肉垫；花斑长在皮毛上
func holoCatHQ(_ t: Float) -> Mesh { let m = Mesh(); let wv = 0.35*sin(t*2.6)
  holoPart0(m,14) { m.tubeR([V3(0,-0.005,-0.05),V3(0,0.10,-0.05),V3(0,0.26,-0.03),V3(0,0.42,0.02),V3(0,0.56,0.04),V3(0,0.62,0.04)],[0.12,0.232,0.236,0.190,0.140,0.10],0.94,nu: 44,nv: 44) }
  holoPart0(m,13) { m.surf(56,40,.silk,uvS: V2(1,1)) { u, v in let a = -u*2 * .pi, b = (0.001+v*0.998) * .pi; let y = -cos(b); let ch = 1+0.13*exp(-pow((y+0.38)/0.42,2)); return V3(sin(b)*cos(a)*0.226*ch,0.735+y*0.172,0.05+sin(b)*sin(a)*0.186) } }
  holoPart(m,6) { for s in [Float(-1),1] { m.ellip(V3(s*0.095,0.10,0.150),V3(0.062,0.125,0.070)); m.ellip(V3(s*0.095,0.028,0.205),V3(0.078,0.036,0.084)); m.ellip(V3(s*0.044,0.664,0.214),V3(0.054,0.040,0.040),22,16) }
    m.tubeR([V3(0.13,0.40,0.05),V3(0.205,0.47,0.07),V3(0.262,0.585,0.09),V3(0.285+wv*0.10,0.69,0.10)],[0.082,0.070,0.056,0.052],0.9); m.ellip(V3(0.288+wv*0.11,0.745,0.105),V3(0.078,0.078,0.066),26,18)
    m.limb([V3(-0.12,0.05,-0.20),V3(-0.32,0.05,-0.18),V3(-0.45,0.14,-0.12),V3(-0.47,0.32,-0.10),V3(-0.38,0.44+wv*0.1,-0.10)],0.055,0.042,.silk,seg: 14) }
  func ear(_ s: Float,_ r: Float,_ h: Float,_ z: Float,_ k: Float) { m.surf(20,12,.silk,uvS: V2(1,1)) { u, v in let a = -u*2 * .pi; let q = r*(1-pow(v,1.25)); return V3(s*(0.128+0.052*v)+cos(a)*q,0.815+h*v,z+sin(a)*q*k) } }
  holoPart(m,10) { for s in [Float(-1),1] { ear(s,0.102,0.235,0.045,0.52) }; for s in [Float(-1),1] { for k in 0..<3 { let y = 0.690-Float(k)*0.030; m.limb([V3(s*0.085,y,0.235),V3(s*0.20,y+0.014-Float(k)*0.020,0.21),V3(s*0.345,y+0.036-Float(k)*0.052,0.13)],0.0070,0.0035,.silk,seg: 5) } } }
  holoPart(m,7) { for s in [Float(-1),1] { m.limb((0...10).map { let a = (0.08+0.84*Float($0)/10) * .pi; return V3(s*0.098+cos(a)*0.056,0.712+sin(a)*0.070,0.262-0.026*abs(cos(a))) },0.0150,0.0150,.silk,seg: 8) }; m.ellip(V3(0,0.535,0.205),V3(0.046,0.046,0.040),18,12) }
  holoPart(m,8) { for s in [Float(-1),1] { ear(s,0.058,0.150,0.088,0.40) }; m.ellip(V3(0,0.694,0.250),V3(0.026,0.017,0.016),14,10); for s in [Float(-1),1] { m.limb([V3(0,0.676,0.252),V3(s*0.026,0.652,0.252),V3(s*0.060,0.656,0.240)],0.0090,0.007,.silk,seg: 6) }; let R: Float = 0.158; for i in 0..<44 { let a = Float(i)/44*2 * .pi; m.ellip(V3(cos(a)*R,0.578-0.012*sin(a),0.045+sin(a)*R*0.94),V3(0.018,0.022,0.018),8,6) }
    let c = V3(0.288+wv*0.11,0.735,0.166); m.ellip(c,V3(0.034,0.027,0.012),12,8); for k in 0..<3 { let a = Float(k-1)*0.72; m.ellip(c+V3(sin(a)*0.050,0.030+cos(a)*0.018,-0.002),V3(0.013,0.016,0.010),10,8) } }
  return m }
/// 保留原始 uv（花斑要用）：u 取小数、整数段记部位
func holoPart0(_ m: Mesh, _ part: Float, _ f: () -> Void) { let s = m.vtx.count; f(); for i in s..<m.vtx.count { m.vtx[i].u = part+min(0.999,max(0.0,m.vtx[i].u)) } }
