import Foundation
import simd
func die(_ s: String) -> Never { FileHandle.standardError.write((s+"\n").data(using: .utf8)!); exit(1) }
func halton(_ i: Int,_ b: Int) -> Float { var f: Float = 1, r: Float = 0, i = i; while i > 0 { f /= Float(b); r += f*Float(i % b); i /= b }; return r }
struct Quad { var x: Int16 = 0, y: Int16 = 0, z: Int16 = 0; var f: UInt8 = 0, m: UInt8 = 0; var r: UInt8 = 0, g: UInt8 = 0, b: UInt8 = 0, e: UInt8 = 0; var w: UInt8 = 1, h: UInt8 = 1, p: UInt16 = 0 }
struct VLight { var p: V3, f: Int, h: V3, area: Float, c: V3, m: Int, k: Float; var omni = false }      // 局部坐标，米
let FD: [V3] = [V3(1,0,0),V3(-1,0,0),V3(0,1,0),V3(0,-1,0),V3(0,0,1),V3(0,0,-1)]
/// 一件底模：合并后的体素面 + 灯
final class Vox { var s: Float = 0.05; var q: [Quad] = []; var lights: [VLight] = []; var lo = V3(repeating: 1e9), hi = V3(repeating: -1e9); var name = ""; var lv: [Vox] = [], mo: [Vox] = []   // lv 粗一倍、粗两倍的样子；mo 相邻两档之间的过渡
  init() {}
  init(_ path: String) { name = (path as NSString).lastPathComponent; guard let d = try? Data(contentsOf: URL(fileURLWithPath: path)), d.prefix(4) == Data("VX06".utf8) else { die("读不到 \(path)") }
    d.withUnsafeBytes { r in s = r.loadUnaligned(fromByteOffset: 4,as: Float.self); let n = Int(r.loadUnaligned(fromByteOffset: 20,as: Int32.self)), l = Int(r.loadUnaligned(fromByteOffset: 24,as: Int32.self)); q = [Quad](unsafeUninitializedCapacity: n) { b,c in UnsafeMutableRawPointer(b.baseAddress!).copyMemory(from: r.baseAddress!+28,byteCount: n*16); c = n }; let o = 28+n*16
      for i in 0..<l { let v = (0..<12).map { r.loadUnaligned(fromByteOffset: o+i*48+$0*4,as: Float.self) }; lights.append(VLight(p: V3(v[0],v[1],v[2]),f: Int(v[3]),h: V3(v[4],v[5],v[6]),area: v[7],c: V3(v[8],v[9],v[10]),m: Int(v[11]),k: v[11]-floor(v[11]))) } }; bounds() }
  // 三渲二用的光滑面（有它就不看 q）
  var tp: [Float] = [], ti: [UInt32] = [], tf: [SIMD4<UInt32>] = []
  init(toon path: String) { name = (path as NSString).lastPathComponent; s = 1; guard let d = try? Data(contentsOf: URL(fileURLWithPath: path)) else { die("读不到 \(path)") }; d.withUnsafeBytes { r in let n = Int(r.loadUnaligned(fromByteOffset: 4,as: Int32.self)), t = Int(r.loadUnaligned(fromByteOffset: 8,as: Int32.self)); func arr<T>(_ o: Int,_ c: Int) -> [T] { [T](unsafeUninitializedCapacity: c) { b,k in UnsafeMutableRawPointer(b.baseAddress!).copyMemory(from: r.baseAddress!+o,byteCount: c*MemoryLayout<T>.stride); k = c } }; tp = arr(12,n*3); ti = arr(12+n*12,t*3); tf = arr(12+n*12+t*12,t) } }
  func bounds() { for a in q { let p = V3(Float(a.x),Float(a.y),Float(a.z))*s; lo = simd_min(lo,p); hi = simd_max(hi,p+s) } }
  /// 直接加一个长方体（格子坐标），用于手工搭的件
  func box(_ x: Int,_ y: Int,_ z: Int,_ w: Int,_ h: Int,_ d: Int,_ c: V3,_ m: UInt8 = 0,_ e: UInt8 = 0) { let cc = simd_clamp(c,.zero,V3(repeating: 1))*255
    func put(_ x: Int,_ y: Int,_ z: Int,_ f: Int,_ w: Int,_ h: Int) { var a = 0; while a < w { var b = 0; let ww = min(255,w-a); while b < h { let hh = min(255,h-b); let (dx,dy,dz) = f < 2 ? (0,a,b) : f < 4 ? (a,0,b) : (b,a,0); q.append(Quad(x: Int16(x+dx),y: Int16(y+dy),z: Int16(z+dz),f: UInt8(f),m: m,r: UInt8(cc.x),g: UInt8(cc.y),b: UInt8(cc.z),e: e,w: UInt8(ww),h: UInt8(hh))); b += hh }; a += ww } }
    put(x+w-1,y,z,0,h,d); put(x,y,z,1,h,d); put(x,y+h-1,z,2,w,d); put(x,y,z,3,w,d); put(x,y,z+d-1,4,h,w); put(x,y,z,5,h,w) } }
extension Vox { /// 由细档合成粗档：k 格并一格，颜色取平均再提一点饱和，窗占得多就整格亮
  func coarse(_ k: Int,_ wt: Float = 0.10,_ boost: Float = 1.5) -> Vox { let o = Vox(); o.s = s*Float(k); o.name = name+"/\(k)"; struct C { var n: Float = 0, w: Float = 0; var c = V3.zero, e = V3.zero; var ev: Float = 0 }; var m: [Int64: C] = [:]; func ky(_ x: Int,_ y: Int,_ z: Int) -> Int64 { Int64(x+4096)<<40|Int64(y+4096)<<20|Int64(z+4096) }; func fd(_ a: Int) -> Int { a >= 0 ? a/k : -((-a+k-1)/k) }
    for a in q { let f = Int(a.f); let col = V3(Float(a.r),Float(a.g),Float(a.b))/255; let x0 = Int(a.x), y0 = Int(a.y), z0 = Int(a.z); let W = Int(a.w), H = Int(a.h); let (dx,dy,dz) = f < 2 ? (1,W,H) : f < 4 ? (W,1,H) : (H,W,1); for z in fd(z0)...fd(z0+dz-1) { let nz = Float(min(z0+dz,(z+1)*k)-max(z0,z*k)); for y in fd(y0)...fd(y0+dy-1) { let ny = Float(min(y0+dy,(y+1)*k)-max(y0,y*k)); for x in fd(x0)...fd(x0+dx-1) { let nn = Float(min(x0+dx,(x+1)*k)-max(x0,x*k))*ny*nz; let key = ky(x,y,z); var t = m[key] ?? C(); t.n += nn; t.c += col*nn; if a.m == 1 { t.w += nn; t.e += col*nn; t.ev += Float(a.e)*nn }; m[key] = t } } } }
    let th = Float(k*k)*0.30; let D: [(Int,Int,Int)] = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]; m = m.filter { $0.value.n >= th }
    for (key,t) in m { let x = Int(key>>40)-4096, y = Int((key>>20) & 0xFFFFF)-4096, z = Int(key & 0xFFFFF)-4096; let win = t.w > t.n*wt; var c = win ? t.e/t.w : (t.c-t.e)/max(1,t.n-t.w); let l = dot(c,V3(0.3,0.59,0.11)); c = simd_clamp((V3(repeating: l)+(c-V3(repeating: l))*1.6)*(win ? 1 : boost)+(win ? .zero : V3(0.02,0.02,0.035)),.zero,V3(repeating: 1))*255; for f in 0..<6 { let d = D[f]; if m[ky(x+d.0,y+d.1,z+d.2)] != nil { continue }; o.q.append(Quad(x: Int16(x),y: Int16(y),z: Int16(z),f: UInt8(f),m: win ? 1 : 0,r: UInt8(c.x),g: UInt8(c.y),b: UInt8(c.z),e: win ? UInt8(t.ev/t.w) : 0,w: 1,h: 1)) } }
    o.bounds(); return o } }
func hash2(_ x: Int,_ y: Int) -> Float { var h = UInt32(truncatingIfNeeded: x &* 374761393 &+ y &* 668265263); h = (h ^ (h >> 13)) &* 1274126177; return Float((h ^ (h >> 16)) & 0xFFFF)/65535 }
func vn(_ p: SIMD2<Float>) -> Float { let i = floor(p), f = p-i; let u = f*f*(3-2*f); let x = Int(i.x), y = Int(i.y); let a = hash2(x,y), b = hash2(x+1,y), c = hash2(x,y+1), d = hash2(x+1,y+1); return (a*(1-u.x)+b*u.x)*(1-u.y)+(c*(1-u.x)+d*u.x)*u.y }
func fb(_ p: SIMD2<Float>,_ o: Int) -> Float { var a: Float = 0.5, s: Float = 0, q = p; for _ in 0..<o { s += a*vn(q); q = SIMD2(1.6*q.x-1.2*q.y,1.2*q.x+1.6*q.y); a *= 0.5 }; return s }
/// 高度场体素：每格一根柱，只出顶面和高出邻居的侧面；低于 lo 的不要
func heightVox(_ n: Int,_ s: Float,_ lo: Int,_ h: (Int,Int) -> Int,_ col: (Int,Int,Int) -> V3) -> Vox { let g = Vox(); g.s = s; var H = [Int](repeating: lo,count: (n+2)*(n+2)); for z in 0..<n { for x in 0..<n { H[(z+1)*(n+2)+x+1] = max(lo,h(x-n/2,z-n/2)) } }
  for z in 0..<n { for x in 0..<n { let i = (z+1)*(n+2)+x+1, y = H[i]; if y <= lo { continue }; let X = x-n/2, Z = z-n/2; func q(_ yy: Int,_ f: UInt8,_ hh: Int) { let c = simd_clamp(col(X,yy,Z),.zero,V3(repeating: 1))*255; g.q.append(Quad(x: Int16(X),y: Int16(yy),z: Int16(Z),f: f,m: 0,r: UInt8(c.x),g: UInt8(c.y),b: UInt8(c.z),e: 0,w: f < 2 ? UInt8(hh) : f > 3 ? UInt8(hh) : 1,h: 1)) }
    q(y-1,2,1); for (d,f) in [(1,UInt8(0)),(-1,1),(n+2,4),(-(n+2),5)] { var b = H[i+d]; while b < y { let hh = min(4,y-b); q(b,f,hh); b += hh } } } }; g.bounds(); return g }

/// 同一平面上颜色、材质、棱线标记都一样的相邻面拼成一张，样子一点不变，面数和内存降下来
extension Vox { func merge() { if q.count < 64 { return }; func ax(_ a: Quad) -> (Int,Int,Int) { let f = Int(a.f)&7; return f < 2 ? (Int(a.x),Int(a.z),Int(a.y)) : f < 4 ? (Int(a.y),Int(a.z),Int(a.x)) : (Int(a.z),Int(a.x),Int(a.y)) } // 平面、行（h）、列（w）
  func k(_ a: Quad) -> UInt64 { let (p,v,u) = ax(a); return UInt64(a.f&7)<<48|UInt64(p+32768)<<32|UInt64(v+32768)<<16|UInt64(u+32768) }
  var K = q.enumerated().map { (k($1),Int32($0)) }; K.sort { $0.0 < $1.0 }; @inline(__always) func same(_ a: Quad,_ b: Quad) -> Bool { a.f == b.f && a.m == b.m && a.r == b.r && a.g == b.g && a.b == b.b && a.e == b.e && a.p == b.p }
  var out: [Quad] = []; out.reserveCapacity(q.count/2); var prev: [Int] = [], cur: [Int] = [], pv: UInt64 = .max; var i = 0
  while i < K.count { let rk = K[i].0>>16; if pv == .max || rk != pv &+ 1 { prev = [] } else { prev = cur }; cur = []; var pi = 0; while i < K.count && K[i].0>>16 == rk { var a = q[Int(K[i].1)]; if a.w != 1 || a.h != 1 { out.append(a); i += 1; continue }; var n = 1; while i+n < K.count && n < 250 && K[i+n].0 == K[i].0+UInt64(n) { let b = q[Int(K[i+n].1)]; if b.w != 1 || b.h != 1 || !same(a,b) { break }; n += 1 }; a.w = UInt8(n); i += n; let u = ax(a).2; while pi < prev.count && ax(out[prev[pi]]).2 < u { pi += 1 }; if pi < prev.count { let j = prev[pi]; if ax(out[j]).2 == u && out[j].w == a.w && out[j].h < 250 && same(out[j],a) { out[j].h += 1; cur.append(j); continue } }; cur.append(out.count); out.append(a) }; pv = rk }
  q = out } }
