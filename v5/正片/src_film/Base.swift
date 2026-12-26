import Foundation
import Metal
import simd
import CoreText
import CoreGraphics
import CoreVideo
typealias V2 = SIMD2<Float>; typealias V3 = SIMD3<Float>; typealias V4 = SIMD4<Float>; typealias M4 = simd_float4x4
func T4(_ p: V3) -> M4 { var m = matrix_identity_float4x4; m.columns.3 = V4(p,1); return m }
func S4(_ s: V3) -> M4 { M4(diagonal: V4(s,1)) }
func R4(_ a: Float,_ x: V3) -> M4 { M4(simd_quatf(angle: a, axis: normalize(x))) }
func ss(_ a: Float,_ b: Float,_ x: Float) -> Float { let q = min(max((x-a)/(b-a),0),1); return q*q*(3-2*q) }
func lin(_ a: Float,_ b: Float,_ x: Float) -> Float { min(max((x-a)/(b-a),0),1) }
func mix(_ a: Float,_ b: Float,_ t: Float) -> Float { a+(b-a)*t }
func mix(_ a: V3,_ b: V3,_ t: Float) -> V3 { a+(b-a)*t }
struct RNG { var s: UInt64; init(_ v: UInt64) { s = v &* 0x9E3779B97F4A7C15 | 1 }; mutating func f() -> Float { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return Float(s >> 40)/Float(1 << 24) }; mutating func r(_ a: Float,_ b: Float) -> Float { a+(b-a)*f() } }
struct Vx { var x, y, z, nx, ny, nz: Float; var u, v: Float }
struct Ins { var m: M4; var col: V4; var par: V4; var ext = V4.zero; init(_ m: M4,_ c: V3,_ e: Float = 0, k: Float = 0, y: Float = 0, z: Float = 0, bend: Float = 0) { self.m = m; col = V4(c,e); par = V4(k,y,z,bend) } }
final class MB { var v: [Vx] = [], i: [UInt32] = []
  func pt(_ p: V3,_ n: V3,_ uv: V2 = .zero) -> UInt32 { v.append(Vx(x: p.x,y: p.y,z: p.z,nx: n.x,ny: n.y,nz: n.z,u: uv.x,v: uv.y)); return UInt32(v.count-1) }
  func quad(_ a: V3,_ b: V3,_ c: V3,_ d: V3,_ uv: [V2] = [.zero,.zero,.zero,.zero]) { let n = normalize(cross(b-a,c-a)); let q = [pt(a,n,uv[0]),pt(b,n,uv[1]),pt(c,n,uv[2]),pt(d,n,uv[3])]; i += [q[0],q[1],q[2],q[0],q[2],q[3]] }
  /// 参数曲面，法线由差分得到
  func surf(_ nu: Int,_ nv: Int,_ f: (Float,Float) -> V3) { let b = UInt32(v.count); for a in 0...nu { for c in 0...nv { let u = Float(a)/Float(nu), w = Float(c)/Float(nv), e: Float = 0.002; let p = f(u,w); let du = f(min(1,u+e),w)-f(max(0,u-e),w), dv = f(u,min(1,w+e))-f(u,max(0,w-e)); var n = cross(dv,du); n = length(n) > 1e-12 ? normalize(n) : V3(0,1,0); _ = pt(p,n,V2(u,w)) } }; for a in 0..<UInt32(nu) { for c in 0..<UInt32(nv) { let q = b+a*UInt32(nv+1)+c; let r = q+UInt32(nv+1); i += [q,q+1,r+1,q,r+1,r] } } } }
struct Geo { let vb: MTLBuffer, ib: MTLBuffer, n: Int }
struct U { var vp = M4(), lvp = M4(), ivp = M4(); var cam = V4.zero, key = V4.zero, keyc = V4.zero, top = V4.zero, hor = V4.zero, fog = V4.zero, moon = V4.zero, t = V4.zero, wave = V4.zero, dim = V4(0,0,0,1), crack = V4.zero, misc = V4(1,1,1,0)
  var lp: (V4,V4,V4,V4,V4,V4,V4,V4,V4,V4,V4,V4) = (.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero); var lc: (V4,V4,V4,V4,V4,V4,V4,V4,V4,V4,V4,V4) = (.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero,.zero) }
struct Cam { var p: V3, f: V3, u: V3, fov: Float, d: Float = 0 /* 盯着的那一点多远 */; init(_ p: V3,_ look: V3,_ fov: Float,_ roll: Float = 0) { self.p = p; self.d = length(look-p); let d = normalize(look-p); let r = normalize(cross(d,abs(d.y) > 0.999 ? V3(0,0,1) : V3(0,1,0))), q = cross(r,d); f = d; u = q*cos(roll)+r*sin(roll); self.fov = fov }; init(p: V3,f: V3,u: V3,fov: Float) { self.p = p; self.f = f; self.u = u; self.fov = fov } }
struct Post { var a = V4(1,1,1,0), b = V4(0,0,0,0) }
struct Fr { var lyc: [String:Int] = [:]; var t: Float = 0; var cam = Cam(V3(0,0,5),.zero,50); var stat: [String] = []; var dyn: [String:[Ins]] = [:]; var tra: [(String,[Ins])] = []; var holo: [(String,HU)] = []; var hlp: [(V3,Float,V3)] = [] /* 字自己打出去的光：好几段摆完字以后会把 lamps 整个重设，所以单放一份 */; var top = V3(0.030,0.034,0.085), hor = V3(0.13,0.12,0.22); var key = normalize(V3(0.4,0.8,0.3)), keyc = V3(0.62,0.66,0.86); var fog = V4(0.0003,0.004,20,0); var moon = V4.zero; var lamps: [(V3,Float,V3)] = []; var roll: Float = 0; var stars: Float = 0; var wave = V4(0,200,1,0); var dim = V4(0,0,0,1); var crack = V4.zero; var misc = V4(1.4,1,1,0); var table: [V4] = []; var vs: Float = 0, vm: Float = 0; var ex: Float = 1; var bloom: Float = 1; var fade = V4.zero; var skin: [SkA] = []; var uk: [String:[UkI]] = [:], ukP = UkP(); var shR: Float = 300; var tilt = V4.zero /* 移轴：清楚的那条带的中心（画面高 0–1，从上往下）、半宽、往外多宽虚到底、最虚几像素 */; var ap: Float = 0, focus: Float = 10; var near: Float = 0.1; var shut: Float = 0.5; var pn = V4.zero; var pt: [V4] = []; var boat: [V4] = []; var drp: [V4] = [] /* 那团大水珠：见 film.metal 的 dropD */; var earth = V4.zero, eR = V3(1,0,0), eU = V3(0,1,0), moonOn = false, shine: Float = 0, mapk = V4.zero, eL = V3(0,1,0), soil = V3.zero, mound: Float = 0
  mutating func add(_ n: String,_ i: Ins) { dyn[n,default: []].append(i) } }
/// 只收网格和摆放，画的事交给 Rend
final class Eng { let dev = MTLCreateSystemDefaultDevice()!; var mb: [String:MB] = [:]; var bag: [String:[String:[Ins]]] = [:]; var gly: MTLTexture! = nil
  func mesh(_ n: String,_ b: MB) { mb[n] = b }
  func still(_ g: String,_ d: [String:[Ins]]) { bag[g] = d } }
func persp(_ fov: Float,_ a: Float,_ n: Float,_ f: Float) -> M4 { let y = 1/tan(fov * .pi/360); return M4(V4(y/a,0,0,0),V4(0,y,0,0),V4(0,0,f/(n-f),-1),V4(0,0,n*f/(n-f),0)) }
func viewM(_ p: V3,_ f: V3,_ u: V3) -> M4 { let z = -normalize(f), x = normalize(cross(u,z)), y = cross(z,x); return M4(V4(x.x,y.x,z.x,0),V4(x.y,y.y,z.y,0),V4(x.z,y.z,z.z,0),V4(-dot(x,p),-dot(y,p),-dot(z,p),1)) }
let flatTable: [V4] = (0..<TBN).map { V4(TB0+Float($0)*4,0,0,0) }+[V4.zero]
/// 整张纸的弧线表：k(s) 曲率，从右端往左积分
func paperTable(_ base: Float = 2700,_ k: (Float) -> Float) -> [V4] { let b = Int((base-TB0)/4); var o = [V4](repeating: .zero, count: TBN+1); o[b] = flatTable[b]; for i in stride(from: b-1, through: 0, by: -1) { let x = TB0+(Float(i)+0.5)*4; let a = o[i+1].z-k(x)*4, m = (a+o[i+1].z)/2; o[i] = V4(o[i+1].x-cos(m)*4,o[i+1].y-sin(m)*4,a,0) }; for i in b+1..<TBN { let x = TB0+(Float(i)-0.5)*4; let a = o[i-1].z+k(x)*4, m = (a+o[i-1].z)/2; o[i] = V4(o[i-1].x+cos(m)*4,o[i-1].y+sin(m)*4,a,0) }; return o }
func arc(_ s: Float,_ c: Float,_ w: Float,_ deg: Float) -> Float { let q = (s-c)/w+0.5; if q <= 0 || q >= 1 { return 0 }; let e: Float = 0.22; return deg * .pi/180/w*ss(0,e,q)*(1-ss(1-e,1,q))/(1-e) }
func bendCam(_ c: Cam,_ tb: [V4],_ kz: Float) -> Cam { func P(_ q: V3) -> V3 { var p = q; if kz > 1e-6 { let R = 1/kz, a = p.z*kz; p = V3(p.x,R-(R-q.y)*cos(a),(R-q.y)*sin(a)) }; let f = min(max((p.x-TB0)/4,0),Float(TBN-2)); let i = Int(f); let e = tb[i]+(tb[i+1]-tb[i])*(f-Float(i)); if tb[TBN].x > 0.5 { let a = min(max((p.x-TB0)/PDS,0),Float(PS)-1.001), b = min(max((p.z+PHalf)/PDZ,0),Float(PZ)-1.001); let x = Int(a), y = Int(b), u = a-Float(x), v = b-Float(y); let o = TBN+1+x*PZ+y; p.y += mix(mix(tb[o].x,tb[o+1].x,v),mix(tb[o+PZ].x,tb[o+PZ+1].x,v),u) }; return V3(e.x-sin(e.z)*p.y,e.y+cos(e.z)*p.y,p.z) }; let p = P(c.p); return Cam(p: p,f: normalize(P(c.p+c.f)-p),u: normalize(P(c.p+c.u)-p),fov: c.fov) }
