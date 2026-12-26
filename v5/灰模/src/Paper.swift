import Foundation
import simd
// 一整张纸：裱边、竹轴、末端的卷，和真的会抖的薄板
let TBN = 1501, TB0: Float = -3000, PEnd: Float = 2880, PHalf: Float = 800
let PS = 151, PZ = 21, PDS: Float = 40, PDZ: Float = 80   // 薄板的网格：沿长 40 米一格，沿宽 80 米一格
/// 末端卷起来的角度（度）。纸在轴上卷久了，一松开就自己往回卷；落地以后轴滚出去，把它压平
func curlDeg(_ t: Float) -> Float { if t < tDrop { return 0 }; let e = t-tDrop; let up = 250*osc(e-0.15,3.4,1.5); let f = t-tLand; if f < 0 { return up }; return mix(250,16,ss(0,1.7,f)) }
/// 盖在纸上的东西被卷进去的时候贴平，展开了再站起来，像立体书
func curlFlat(_ s: Float,_ deg: Float) -> Float { ss(-2370,-2450,s)*ss(20,110,deg) }
func cityCurve(_ t: Float) -> [V4] { let d = foldD(t); let w = mix(620,2100,ss(170,30,d)); let lag = min(60,max(0,foldD(t-0.7)-d))*0.55; let e = t-tLand; let sc: Float = -2300+1500*e, A: Float = e > 0 ? 40*exp(-e*0.22)*(1-ss(1300,2000,sc)) : 0, sg: Float = 135; let br = 1.2*sin(t*1.7), cu = curlDeg(t); let rs: Float = t < tDrop ? 0 : 16*osc(t-tDrop,2,2)
  var o = paperTable(2400) { s in var k = arc(s,-30,w,d+br*ss(0,40,d))+arc(s,-1500,1700,lag)+arc(s,-2640,480,cu)+arc(s,2700,360,rs); if A > 0 { let x = (s-sc)/sg; if abs(x) < 5 { k += A/(sg*sg)*(x*x-1)*exp(-x*x/2) } }; return k }
  if cu > 20 { for i in 0..<170 { o[i].w = curlFlat(TB0+Float(i)*4,cu) } }; return o }
/// 薄板：h_tt = −D∇⁴h − c·h_t − K·h − β·a + 阵风。a 是整张纸在动时每一点的法向加速度，所以抖动是甩出来的，不是画上去的
final class Plate { let t0: Float, dt: Float = 1/60; var F: [[Float]] = []; var mx: Float = 0
  init() { t0 = tDrop-0.5; let n = Int((tLand+9.6-t0)/dt); let NN = PS*PZ; var h = [Float](repeating: 0,count: NN), v = h, L = h, B = h; let D: Float = 5.2e4*5.2e4; let sub = 6; let ds = dt/Float(sub)
    var P: [[V4]] = []; for k in -1...n { let c = cityCurve(t0+Float(k)*dt); P.append((0..<PS).map { c[$0*10] }) }
    func lap(_ a: [Float],_ o: inout [Float]) { a.withUnsafeBufferPointer { a in o.withUnsafeMutableBufferPointer { o in for i in 0..<PS { let im = max(3,min(PS-4,i-1)), ip = max(3,min(PS-4,i+1)), ic = max(3,min(PS-4,i)); for j in 0..<PZ { let jm = max(0,j-1), jp = min(PZ-1,j+1); let c = a[ic*PZ+j]; o[i*PZ+j] = (a[im*PZ+j]+a[ip*PZ+j]-2*c)/(PDS*PDS)+(a[ic*PZ+jm]+a[ic*PZ+jp]-2*c)/(PDZ*PDZ) } } } } }
    for k in 0..<n-1 { let t = t0+Float(k)*dt; let p0 = P[k], p1 = P[k+1], p2 = P[k+2]; let gone = t > tLand ? ss(0,3.2,t-tLand) : 0
      for q in 0..<sub { let tt = t+Float(q)*ds; lap(h,&L); lap(L,&B); for i in 3..<PS-3 { let s = TB0+Float(i)*PDS; let c = p1[i]; let ac = (V2(p0[i].x,p0[i].y)+V2(p2[i].x,p2[i].y)-2*V2(c.x,c.y))/(dt*dt); let a = max(-2600,min(2600,ac.x * -sin(c.z)+ac.y*cos(c.z))); let air = ss(8,120,c.y); let grd = 1-air; let K: Float = 7+grd*mix(26,60,gone), cc: Float = 1.15+grd*mix(2.2,5.0,gone); let own = ss(150,-900,s)
          for j in 0..<PZ { let z = (Float(j)-10)/10; let id = i*PZ+j; let ed = 0.55+0.75*z*z; let gu = air*own*ed*1.6*(210*sin(s*0.0052+tt*2.3+z*1.4)*sin(s*0.0021-tt*1.1+z*2.6+0.7)+130*sin(s*0.0105-tt*3.7+z*2.1+2)); let sk = 1+0.34*z*sin(tt*0.9+s*0.0011+0.4); let f = -D*B[id]-cc*v[id]-K*h[id]-0.60*a*sk*own+gu; v[id] += f*ds } }
        for i in 3..<PS-3 { for j in 0..<PZ { let id = i*PZ+j; h[id] += v[id]*ds; let fl = -p1[i].y-4; if h[id] < fl*max(0.2,cos(p1[i].z)) && p1[i].y < 200 { h[id] = fl; v[id] *= -0.12 } } }
        // 竹轴是硬的：末端那一排只能整体平移和倾斜
        for i in [3,4,PS-5,PS-4] { var m: Float = 0, sl: Float = 0, mv: Float = 0, sv: Float = 0; for j in 0..<PZ { let z = Float(j)-10; m += h[i*PZ+j]; sl += z*h[i*PZ+j]; mv += v[i*PZ+j]; sv += z*v[i*PZ+j] }; m /= Float(PZ); mv /= Float(PZ); sl /= 770; sv /= 770; for j in 0..<PZ { let z = Float(j)-10; h[i*PZ+j] = m+sl*z; v[i*PZ+j] = mv+sv*z } }
        for j in 0..<PZ { for i in 0..<3 { h[i*PZ+j] = h[3*PZ+j]; h[(PS-1-i)*PZ+j] = h[(PS-4)*PZ+j] } } }
      for x in h { mx = max(mx,abs(x)) }; F.append(h) } }
  /// 每个格点存 (高度, 沿长斜率, 沿宽斜率)
  func at(_ t: Float) -> [V4]? { let x = (t-t0)/dt; if x < 0 || x >= Float(F.count-1) { return nil }; let i = Int(x), k = x-Float(i); let a = F[i], b = F[i+1]; let on = 1-ss(tLand+7.0,tLand+9.4,t); var h = [Float](repeating: 0,count: PS*PZ); for q in 0..<h.count { h[q] = mix(a[q],b[q],k)*on }; var o = [V4](repeating: .zero,count: PS*PZ); for i in 0..<PS { let im = max(0,i-1), ip = min(PS-1,i+1); for j in 0..<PZ { let jm = max(0,j-1), jp = min(PZ-1,j+1); o[i*PZ+j] = V4(h[i*PZ+j],(h[ip*PZ+j]-h[im*PZ+j])/(Float(ip-im)*PDS),(h[i*PZ+jp]-h[i*PZ+jm])/(Float(jp-jm)*PDZ),0) } }; return o } }
let plate = Plate()
var tabC: (Float,[V4]) = (-1,[])
func cityTable(_ t: Float) -> [V4] { if t == tabC.0 { return tabC.1 }; if t > tLand+9.5 { return flatTable }; var o = cityCurve(t); if t > tDrop-0.4, let g = plate.at(t) { o[TBN] = V4(1,0,0,0); o += g }; tabC = (t,o); return o }
/// 裱边和竹轴。单独一组：卷成竹子那一段不需要它
func buildMount(_ E: Eng) { let m = MB(); func strip(_ x0: Float,_ x1: Float,_ z0: Float,_ z1: Float,_ nz: Int) { let nx = Int((x1-x0)/8); for i in 0..<nx { let a = x0+Float(i)*8, b = a+8; for j in 0..<nz { let c = mix(z0,z1,Float(j)/Float(nz)), d = mix(z0,z1,Float(j+1)/Float(nz)); m.quad(V3(a,0,d),V3(b,0,d),V3(b,0,c),V3(a,0,c)) } } }
  strip(-2600,2600,650,PHalf,5); strip(-2600,2600,-PHalf,-650,5); strip(-PEnd,-2600,-PHalf,PHalf,40); strip(2600,PEnd,-PHalf,PHalf,40); E.mesh("mount",m)
  var K = Kit(71,1); K.put("mount",matrix_identity_float4x4,V3(0.80,0.70,0.53),0,k: 12,y: 1)
  for sd in [Float(-1),1] { let M = T4(V3(sd*PEnd,20,0))*R4(PI/2,V3(1,0,0)); K.put("rod",M*S4(V3(46,1720,46)),V3(0.40,0.50,0.24),0,k: 14); for q in 0..<9 { K.put("cyl",M*T4(V3(0,(Float(q)/8-0.5)*1560,0))*S4(V3(50,5,50)),V3(0.50,0.52,0.32)) }; for e in [Float(-1),1] { K.put("cyl",M*T4(V3(0,e*885,0))*S4(V3(58,52,58)),V3(0.10,0.05,0.05)); K.put("cyl",M*T4(V3(0,e*866,0))*S4(V3(61,7,61)),goldC,0.9,k: 5) } }
  E.still("mount",K.bag.mapValues { $0.map { var i = $0; i.par.w = 0.8; return i } }) }
