// 几何构件：单位一律是米；y 向上；uv 也用米（木纹沿 v 方向）
import Foundation
import simd
typealias V3 = SIMD3<Float>; typealias V2 = SIMD2<Float>; typealias M4 = simd_float4x4
struct Vtx { var px, py, pz, nx, ny, nz, u, v: Float }
enum Mat: UInt32 { case plain=0, woodDark, woodLight, plaster, plasterWhite, tile, pave, bank, paper, lantern, lacquerBlack, cloth, signWood, signLit, willow, maple, bark, water, bamboo, copper, vermilion, glow, silk, earth, moss, glass, room, trainBody, trainWindow, led, gold, umbrella, garment, glowPaper, bronze, flow, brocade, ridgeTile }
/// 光源。sphere：半径 r；rect：中心 p，半轴 u、v，朝 n 发光（单面）
struct Light { var p: V3; var n = V3(0,0,1); var u = V3(0,0,0); var v = V3(0,0,0); var r: Float = 0; var color: V3; var phase: Float = 0 }
struct RNG { var s: UInt64; init(_ x: Int) { s = UInt64(bitPattern: Int64(x &* 7919 &+ 13)) | 1 }
  mutating func f() -> Float { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return Float(s >> 40) / Float(1 << 24) }
  mutating func r(_ a: Float, _ b: Float) -> Float { a + (b - a) * f() }
  mutating func i(_ n: Int) -> Int { min(n - 1, Int(f() * Float(n))) }
  mutating func pick<T>(_ a: [T]) -> T { a[i(a.count)] } }
func T4(_ p: V3) -> M4 { var m = matrix_identity_float4x4; m.columns.3 = SIMD4(p, 1); return m }
func S4(_ s: V3) -> M4 { M4(diagonal: SIMD4(s, 1)) }
func R4(_ a: Float, _ ax: V3) -> M4 { M4(simd_quatf(angle: a, axis: normalize(ax))) }
func xp(_ m: M4, _ p: V3) -> V3 { let q = m * SIMD4(p, 1); return V3(q.x, q.y, q.z) }
func xd(_ m: M4, _ p: V3) -> V3 { let q = m * SIMD4(p, 0); return V3(q.x, q.y, q.z) }
/// 当前构件的体素边长（0 = 不对齐）。设了以后，长方体、格子、竹帘都落在整数格上，不会和体素格打架
var vxs: Float = 0; var voxBase: Float = 0.016; let voxOn = CommandLine.arguments.contains("--vox"); var hq = !voxOn || { let a = CommandLine.arguments; if let i = a.firstIndex(of: "--style"), i+1 < a.count { return a[i+1] == "4" }; return false }() /* 高模：不拆体素，倒角、曲面、细木条全部保留 */
func snap(_ c: V3, _ s: V3) -> (V3, V3) { let v = vxs; func r(_ a: Float) -> Float { (a/v).rounded()*v }; var lo = V3(r(c.x-s.x/2),r(c.y-s.y/2),r(c.z-s.z/2)); var hi = lo; for i in 0..<3 { hi[i] = lo[i]+max(v,r(s[i])) }; lo = simd_min(lo,hi); return ((lo+hi)/2,hi-lo) }
final class Mesh { var vtx: [Vtx] = []; var idx: [UInt32] = []; var mat: [UInt32] = []; var lights: [Light] = []
  var triCount: Int { mat.count }
  @discardableResult func vert(_ p: V3, _ n: V3, _ uv: V2) -> UInt32 { vtx.append(Vtx(px: p.x, py: p.y, pz: p.z, nx: n.x, ny: n.y, nz: n.z, u: uv.x, v: uv.y)); return UInt32(vtx.count - 1) }
  func tri(_ a: UInt32, _ b: UInt32, _ c: UInt32, _ m: Mat) { idx += [a, b, c]; mat.append(m.rawValue) }
  /// 平面四边形 a→b→c→d（逆时针为正面），uv 按米计，v 沿 a→d
  func quad(_ a: V3, _ b: V3, _ c: V3, _ d: V3, _ m: Mat, uv0: V2 = .zero) { let n = normalize(cross(b - a, d - a)), w = length(b - a), h = length(d - a); let i = [vert(a, n, uv0), vert(b, n, uv0 + V2(w, 0)), vert(c, n, uv0 + V2(w, h)), vert(d, n, uv0 + V2(0, h))]; tri(i[0], i[1], i[2], m); tri(i[0], i[2], i[3], m) }
  /// 轴对齐长方体。c=中心 s=尺寸；木纹自动沿最长边；bevel>0 时倒角（近景木构件用 0.004–0.01，高光才像真的）
  func box(_ c0: V3, _ s0: V3, _ m: Mat, bevel: Float = 0, xf: M4? = nil) { let sn = vxs > 0 && xf == nil; let (c,s) = sn ? snap(c0,s0) : (c0,s0); let h = s * 0.5, b = sn ? 0 : min(bevel, min(h.x, min(h.y, h.z)) * 0.45); let o = V2(Float((vtx.count * 37) % 101) * 0.173, Float((vtx.count * 53) % 97) * 0.219)
    let long = (s.x >= s.y && s.x >= s.z) ? 0 : (s.y >= s.z ? 1 : 2); let ax: [V3] = [V3(1,0,0), V3(0,1,0), V3(0,0,1)]
    func emit(_ q: [V3], _ n: V3) { var up = ax[long]; if abs(dot(up, n)) > 0.9 { up = ax[(long + 1) % 3] }; let side = cross(up, n); let i = q.map { p -> UInt32 in let l = p; var P = c + p, N = n; if let x = xf { P = xp(x, P); N = normalize(xd(x, N)) }; return vert(P, N, o + V2(dot(l, side), dot(l, up))) }; for k in 1..<(i.count - 1) { tri(i[0], i[k], i[k+1], m) } }
    for a in 0..<3 { let u = ax[(a+1)%3], v = ax[(a+2)%3], n = ax[a]; let hu = h[(a+1)%3] - b, hv = h[(a+2)%3] - b, hn = h[a]
      for sg in [Float(1), -1] { let q = [n*hn*sg - u*hu*sg - v*hv, n*hn*sg + u*hu*sg - v*hv, n*hn*sg + u*hu*sg + v*hv, n*hn*sg - u*hu*sg + v*hv]; emit(q, n * sg) } }
    if b > 0 { for a in 0..<3 { let e = ax[a], u = ax[(a+1)%3], v = ax[(a+2)%3]; let he = h[a] - b, hu = h[(a+1)%3], hv = h[(a+2)%3]
        for su in [Float(1), -1] { for sv in [Float(1), -1] { let p1 = u*hu*su + v*(hv-b)*sv, p2 = u*(hu-b)*su + v*hv*sv; let n = normalize(u*su + v*sv); var q = [p1 - e*he, p2 - e*he, p2 + e*he, p1 + e*he]; if dot(cross(q[1]-q[0], q[3]-q[0]), n) < 0 { q.reverse() }; emit(q, n) } } } } }
  /// 沿 y 轴的圆柱/圆台
  func cyl(_ base: V3, _ r0: Float, _ r1: Float, _ h: Float, _ m: Mat, seg: Int = 12, caps: Bool = true, xf: M4? = nil) { func P(_ p: V3) -> V3 { xf.map { xp($0, p) } ?? p }; func N(_ p: V3) -> V3 { normalize(xf.map { xd($0, p) } ?? p) }
    var a: [UInt32] = [], b: [UInt32] = []; for i in 0...seg { let t = Float(i) / Float(seg) * 2 * .pi, d = V3(cos(t), 0, sin(t)); let n = N(V3(d.x, (r0 - r1) / max(h, 1e-4), d.z)); a.append(vert(P(base + d * r0), n, V2(t * r0, 0))); b.append(vert(P(base + d * r1 + V3(0,h,0)), n, V2(t * r0, h))) }
    for i in 0..<seg { tri(a[i], b[i], b[i+1], m); tri(a[i], b[i+1], a[i+1], m) }
    if caps { for (y, r, s) in [(Float(0), r0, Float(-1)), (h, r1, Float(1))] where r > 1e-4 { let c = vert(P(base + V3(0,y,0)), N(V3(0,s,0)), .zero); var ring: [UInt32] = []; for i in 0...seg { let t = Float(i) / Float(seg) * 2 * .pi; ring.append(vert(P(base + V3(cos(t)*r, y, sin(t)*r)), N(V3(0,s,0)), V2(cos(t)*r, sin(t)*r))) }; for i in 0..<seg { tri(c, ring[i], ring[i+1], m) } } } }
  /// 旋转体：profile 为 (半径, 高度)
  func lathe(_ c: V3, _ prof: [V2], _ m: Mat, seg: Int = 24, squash: Float = 1) { let n = prof.count; let s0 = UInt32(vtx.count); for i in 0...seg { let t = Float(i) / Float(seg) * 2 * .pi; for j in 0..<n { let d = prof[min(j+1, n-1)] - prof[max(j-1, 0)]; let nn = normalize(V3(d.y * cos(t), -d.x, d.y * sin(t)) + V3(0, 1e-6, 0)); vert(c + V3(cos(t) * prof[j].x, prof[j].y, sin(t) * prof[j].x * squash), nn, V2(Float(i) / Float(seg), Float(j) / Float(n - 1))) } }
    for i in 0..<seg { for j in 0..<(n-1) { let a = s0 + UInt32(i*n + j), b = a + UInt32(n); tri(a, a+1, b+1, m); tri(a, b+1, b, m) } } }
  /// 参数曲面网格 f(u,v)，u、v ∈ [0,1]；法线用差分；uvS 把参数换成米
  func surf(_ nu: Int, _ nv: Int, _ m: Mat, uvS: V2 = V2(1,1), flip: Bool = false, _ f: (Float, Float) -> V3) { let s0 = UInt32(vtx.count); let e: Float = 1e-3; for i in 0...nu { for j in 0...nv { let u = Float(i)/Float(nu), v = Float(j)/Float(nv); let du = f(min(u+e,1), v) - f(max(u-e,0), v), dv = f(u, min(v+e,1)) - f(u, max(v-e,0)); var n = cross(du, dv); n = length(n) > 1e-12 ? normalize(n) : V3(0,1,0); if flip { n = -n }; vert(f(u,v), n, V2(u,v) * uvS) } }
    let w = UInt32(nv + 1); for i in 0..<UInt32(nu) { for j in 0..<UInt32(nv) { let a = s0 + i*w + j, b = a + w; if flip { tri(a, a+1, b+1, m); tri(a, b+1, b, m) } else { tri(a, b+1, a+1, m); tri(a, b, b+1, m) } } } }
  /// 两点之间的细杆（电线、绳、枝）
  func rod(_ a: V3, _ b: V3, _ r: Float, _ m: Mat, seg: Int = 6, r1: Float? = nil) { let d = b - a, l = length(d); guard l > 1e-5 else { return }; let q = simd_quatf(from: V3(0,1,0), to: d / l); cyl(.zero, r, r1 ?? r, l, m, seg: seg, caps: false, xf: T4(a) * M4(q)) }
  func add(_ o: Mesh, _ x: M4) { let b = UInt32(vtx.count); let nm = simd_transpose(simd_inverse(x)); for t in o.vtx { let p = xp(x, V3(t.px,t.py,t.pz)), n = normalize(xd(nm, V3(t.nx,t.ny,t.nz))); vtx.append(Vtx(px: p.x, py: p.y, pz: p.z, nx: n.x, ny: n.y, nz: n.z, u: t.u, v: t.v)) }; idx += o.idx.map { $0 + b }; mat += o.mat; for l in o.lights { var q = l; q.p = xp(x, l.p); q.n = normalize(xd(x, l.n)); q.u = xd(x, l.u); q.v = xd(x, l.v); lights.append(q) } }
  /// 发光矩形（纸窗等）：同时加几何和光源。a→b→c→d 逆时针
  func litQuad(_ a: V3, _ b: V3, _ c: V3, _ d: V3, _ m: Mat, _ color: V3, phase: Float = 0) { quad(a, b, c, d, m); lights.append(Light(p: (a + c) * 0.5, n: normalize(cross(b - a, d - a)), u: (b - a) * 0.5, v: (d - a) * 0.5, color: color, phase: phase)) }
}
/// 一个可实例化的原型
struct Proto { var name: String; var mesh: Mesh }
/// 场景实例：xf 是屏风局部坐标；panel<0 表示直接放在世界里
struct Inst { var proto: Int; var xf: M4; var panel: Int = 0; var tint = V3(1,1,1); var seed: Float = 0; var on: Float = 1; var tag: Int = 0; var dream = false }
