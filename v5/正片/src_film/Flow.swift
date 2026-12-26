import Foundation
import simd
// ───────── 粒子绕开实体：先把场景里的体素量成一张“离最近的实体有多远”的图，粒子每走一步都查它 ─────────
/// 出面以前把占用格留一份，给避让和验收用
final class Occ { let s: Float; let o: I3, n: I3; let b: [UInt8]; init(_ s: Float,_ o: I3,_ n: I3,_ b: [UInt8]) { self.s = s; self.o = o; self.n = n; self.b = b }
  @inline(__always) func hit(_ p: V3) -> Bool { let i = I3(Int(floor(p.x/s)),Int(floor(p.y/s)),Int(floor(p.z/s)))&-o; if i.x < 0 || i.y < 0 || i.z < 0 || i.x >= n.x || i.y >= n.y || i.z >= n.z { return false }; return b[i.x+n.x*(i.y+n.y*i.z)] != 0 } }
nonisolated(unsafe) var glyP: [Int:[V3]] = [:]
nonisolated(unsafe) var occ: [String:Occ] = [:], keepOcc = false
/// 距离场：格子粗一点，够躲就行
final class Fld { let lo: V3, s: Float, n: I3; var d: [Float]
  init(_ lo: V3,_ hi: V3,_ s: Float) { self.lo = lo; self.s = s; n = I3(Int(ceil((hi.x-lo.x)/s))+1,Int(ceil((hi.y-lo.y)/s))+1,Int(ceil((hi.z-lo.z)/s))+1); d = [Float](repeating: 1e9,count: n.x*n.y*n.z) }
  func mark(_ p: V3) { let q = (p-lo)/s; let i = I3(Int(floor(q.x)),Int(floor(q.y)),Int(floor(q.z))); if i.x < 0 || i.y < 0 || i.z < 0 || i.x >= n.x || i.y >= n.y || i.z >= n.z { return }; d[i.x+n.x*(i.y+n.y*i.z)] = 0 }
  func ball(_ c: V3,_ r: Float) { let k = Int(ceil(r/s)); for z in -k...k { for y in -k...k { for x in -k...k { let v = V3(Float(x),Float(y),Float(z))*s; if length(v) <= r+s*0.5 { mark(c+v) } } } } }
  func add(_ name: String,_ M: M4) { guard let a = occ[name] else { die("没有 \(name) 的占用格") }; var i = 0; for z in 0..<a.n.z { for y in 0..<a.n.y { for x in 0..<a.n.x { if a.b[i] != 0 { let q = M*V4((Float(x+a.o.x)+0.5)*a.s,(Float(y+a.o.y)+0.5)*a.s,(Float(z+a.o.z)+0.5)*a.s,1); mark(V3(q.x,q.y,q.z)) }; i += 1 } } } }
  /// 精确的平方距离，三个方向各扫一遍
  func done() { let n = self.n; func line(_ m: Int,_ p: UnsafeMutablePointer<Float>,_ st: Int) { var f = [Float](repeating: 0,count: m), v = [Int](repeating: 0,count: m), z = [Float](repeating: 0,count: m+1); for i in 0..<m { f[i] = p[i*st] }; var k = 0; z[0] = -1e18; z[1] = 1e18; if m > 1 { for q in 1..<m { var s: Float = 0; while true { let a = v[k]; s = ((f[q]+Float(q*q))-(f[a]+Float(a*a)))/Float(2*(q-a)); if s <= z[k] && k > 0 { k -= 1 } else { break } }; if s <= z[k] { v[k] = q } else { k += 1; v[k] = q; z[k] = s; }; z[k+1] = 1e18 } }; k = 0; for q in 0..<m { while z[k+1] < Float(q) { k += 1 }; let e = Float(q-v[k]); p[q*st] = e*e+f[v[k]] } }
    d.withUnsafeMutableBufferPointer { b in nonisolated(unsafe) let p = b.baseAddress!; DispatchQueue.concurrentPerform(iterations: n.z) { z in for y in 0..<n.y { line(n.x,p+n.x*(y+n.y*z),1) }; for x in 0..<n.x { line(n.y,p+x+n.x*n.y*z,n.x) } }; DispatchQueue.concurrentPerform(iterations: n.y) { y in for x in 0..<n.x { line(n.z,p+x+n.x*y,n.x*n.y) } }; for i in 0..<n.x*n.y*n.z { p[i] = sqrt(p[i])*s } } }
  /// 图外面算很远
  func at(_ p: V3) -> Float { let q = (p-lo)/s-0.5; let c = simd_clamp(q,.zero,V3(Float(n.x)-1.001,Float(n.y)-1.001,Float(n.z)-1.001)); let i = floor(c), f = c-i; let x = Int(i.x), y = Int(i.y), z = Int(i.z); func g(_ a: Int,_ b: Int,_ e: Int) -> Float { d[min(n.x-1,x+a)+n.x*(min(n.y-1,y+b)+n.y*min(n.z-1,z+e))] }; let u = mix(mix(g(0,0,0),g(1,0,0),f.x),mix(g(0,1,0),g(1,1,0),f.x),f.y), v = mix(mix(g(0,0,1),g(1,0,1),f.x),mix(g(0,1,1),g(1,1,1),f.x),f.y); return mix(u,v,f.z)+length(q-c)*s }
  func nrm(_ p: V3) -> V3 { let e = s; let g = V3(at(p+V3(e,0,0))-at(p-V3(e,0,0)),at(p+V3(0,e,0))-at(p-V3(0,e,0)),at(p+V3(0,0,e))-at(p-V3(0,0,e))); let l = length(g); return l > 1e-5 ? g/l : V3(0,1,0) }
  /// 从 p 出发走 k 步，始终离实体至少 r；快到跟前就提前拐弯，贴着面滑过去。实在走不开返回空
  func walk(_ p0: V3,_ r: Float,_ k: Int,_ dt: Float,_ ahead: Float,_ v: (V3,Float) -> V3) -> [V3]? { var p = p0, o: [V3] = []; o.reserveCapacity(k); let R = r+s*0.9; var vel = v(p,0); func out() { for _ in 0..<10 { let a = at(p); if a >= R { return }; p += nrm(p)*(R-a+0.02*s) } }; out(); if at(p) < R*0.98 { return nil }
    for i in 0..<k { o.append(p); let t = Float(i)*dt; var w = v(p,t); let a = at(p); if a < R+ahead { let m = nrm(p), c = dot(w,m), k = 1-(a-R)/ahead; if c < 0 { let l = length(w); w -= m*c*k; let l2 = length(w); if l2 > 1e-4 { w *= mix(1,l/l2,0.7) } }; w += m*(0.25*length(w)*k*k) }; vel += (w-vel)*min(1,dt*5); p += vel*dt; out(); if at(p) < R*0.98 { return nil } }; return o } }
/// 一粒字：走好的路、起步时刻、大小、转法
struct Mote { var p: [V3]; var ph: Float; var z: Float; var k: Int; var c: V3; var g: Float; var a: Float; var w: Float }
/// 看不见的时候也占着自己的编号，不然后面的全都错一位
func hide(_ f: inout Fr,_ n: String,_ p: V3) { f.add(n,vin(T4(p)*S4(V3(repeating: 1e-4)),V3(1,1,1),0)) }
/// 粒子出生和熄灭时都缩到看不见，回到起点那一帧不会拉出一道亮痕
func moteAdd(_ f: inout Fr,_ m: Mote,_ t: Float,_ dt: Float,_ face: V3,_ ramp: Float = 0.5) { let T = Float(m.p.count-2)*dt; let u = fmod(t+m.ph*T+T*4,T); let x = u/dt; let i = min(m.p.count-2,Int(x)); let p = mix(m.p[i],m.p[i+1],x-Float(i)); let on = ss(0.02,ramp,u)*ss(0.03,1.3,T-u); if on < 0.004 { hide(&f,"@g\(m.k)",p); return }; let tw = 0.72+0.28*sin(u*3.1+m.a*9); let yaw = atan2(face.x-p.x,face.z-p.z)+0.55*sin(u*m.w+m.a); f.add("@g\(m.k)",vin(T4(p)*R4(yaw,V3(0,1,0))*R4(0.35*sin(u*m.w*0.8+m.a*3),V3(0,0,1))*S4(V3(repeating: m.z*mix(0.25,1,on))),m.c,m.g*tw*on)) }
/// 验收：这一帧有多少粒字嵌进了实体
nonisolated(unsafe) var hitBy: [String:Int] = [:]
/// 镜头离最近的实体还有多远：在镜头周围一圈圈往外探，碰到就停。返回距离和撞到的名字
func camGap(_ f: Fr) -> (Float,String) { let c = f.cam.p; var dir: [V3] = []; for i in 0..<90 { let y = 1-2*(Float(i)+0.5)/90, a = Float(i)*2.39996; let r = (1-y*y).squareRoot(); dir.append(V3(cos(a)*r,y,sin(a)*r)) }
  var best: (Float,String) = (99,"-"); for (n,a) in f.dyn { if n.hasPrefix("@g"), Int(n.dropFirst(2)) != nil { continue }; guard let o = occ[n] else { continue }; let a0 = V3(Float(o.o.x),Float(o.o.y),Float(o.o.z))*o.s, b0 = V3(Float(o.o.x+o.n.x),Float(o.o.y+o.n.y),Float(o.o.z+o.n.z))*o.s
    for x in a { if abs(x.m.determinant) < 1e-12 { continue } /* 缩到没有的件 */; let I = x.m.inverse; let l = I*V4(c,1); let L = V3(l.x,l.y,l.z); let sc = length(V3(I[1].x,I[1].y,I[1].z)); let bx = length(max(V3.zero,max(a0-L,L-b0)))/max(sc,1e-6); if bx >= min(best.0,8) { continue }
      var d: Float = 0; while d < min(best.0,8) { var h = false; for v in (d == 0 ? [V3.zero] : dir) { let q = I*V4(c+v*d,1); if o.hit(V3(q.x,q.y,q.z)) { h = true; break } }; if h { best = (d,n); break }; d = d == 0 ? 0.03 : d*1.12 } } }; return best }
/// 收尾：飞着的小字快碰到实体时先缩小，真碰上就收掉，不留半截插在里面。cln 记下收掉了多少、撞的是谁
nonisolated(unsafe) var cln: [String:Int] = [:]
func moteClean(_ f: inout Fr) {
  var sol: [(String,Occ,M4,V3,V3,Float)] = [], sph: [V4] = [] // 先用外接球筛一遍，东西多的时候快得多
  for (n,a) in f.dyn { if n.hasPrefix("@g"), Int(n.dropFirst(2)) != nil { continue }; guard let o = occ[n] else { continue }
    let a0 = V3(Float(o.o.x),Float(o.o.y),Float(o.o.z))*o.s, b0 = V3(Float(o.o.x+o.n.x),Float(o.o.y+o.n.y),Float(o.o.z+o.n.z))*o.s
    let c0 = V4((a0+b0)/2,1), r0 = length(b0-a0)/2; for x in a { let I = x.m.inverse; let sc = length(V3(I[1].x,I[1].y,I[1].z)); sol.append((n,o,I,a0,b0,sc)); let q = x.m*c0; sph.append(V4(q.x,q.y,q.z,r0/max(sc,1e-6))) } }
  if sol.isEmpty { return }
  // 每粒小字互不相干，分块给所有核心一起算；各块只写自己那一段，撞击计数最后再合
  let lk = NSLock()
  for (n,a) in f.dyn { guard n.hasPrefix("@g"), let k = Int(n.dropFirst(2)), let P = glyP[k], !a.isEmpty else { continue }; var b = a; var ch = false; let N = a.count, st = 256, nc = (N+st-1)/st
    b.withUnsafeMutableBufferPointer { bp in nonisolated(unsafe) let B = bp; let sol = sol, sph = sph; nonisolated(unsafe) var any = false
      DispatchQueue.concurrentPerform(iterations: nc) { q0 in var my: [String:Int] = [:], hitAny = false
        for i in (q0*st)..<min(N,(q0+1)*st) { let m = B[i].m; let z = length(V3(m[1].x,m[1].y,m[1].z)); if z < 0.0012 { continue }; let c = V4(m[3].x,m[3].y,m[3].z,1); var lv = 0, wi = -1
          sph.withUnsafeBufferPointer { sp in for si in sp.indices { let e = sp[si]; let dx = e.x-c.x, dy = e.y-c.y, dz = e.z-c.z, rr = e.w+z*2; if dx*dx+dy*dy+dz*dz > rr*rr { continue }; let (_,o,I,a0,b0,sc) = sol[si]; let l = I*c; let r = z*1.6*sc; if l.x < a0.x-r || l.y < a0.y-r || l.z < a0.z-r || l.x > b0.x+r || l.y > b0.y+r || l.z > b0.z+r { continue }; let M = I*m
            for p in P { let e = M*V4(p,1); if o.hit(V3(e.x,e.y,e.z)) { lv = 2; wi = si; break }; if lv == 0 { let w = M*V4(p*1.7,1); if o.hit(V3(w.x,w.y,w.z)) { lv = 1 } } }; if lv == 2 { break } } }
          if lv == 0 { continue }; hitAny = true; let g: Float = lv == 2 ? 1e-4/z : 0.6; B[i].m = M4(m[0]*g,m[1]*g,m[2]*g,m[3]); if lv == 2 { B[i].col.w = 0; my[sol[wi].0,default: 0] += 1 } }
        if hitAny { lk.lock(); any = true; for (w,x) in my { cln[w,default: 0] += x }; lk.unlock() } }
      ch = any }
    if ch { f.dyn[n] = b } } }
func moteHits(_ f: Fr) -> (n: Int,bad: Int,ex: [String]) { var sol: [(String,Occ,M4)] = [], gl: [(Int,Ins)] = []; for (n,a) in f.dyn { if n.hasPrefix("@g"), let k = Int(n.dropFirst(2)) { for x in a where length(V3(x.m[1].x,x.m[1].y,x.m[1].z)) > 0.0012 { gl.append((k,x)) } } else if let o = occ[n] { for x in a { sol.append((n,o,x.m.inverse)) } } }; let pts = glyP; var bad = 0, ex: [String] = []
  for (k,x) in gl { var h: String? = nil; let c = V3(x.m[3].x,x.m[3].y,x.m[3].z), r = length(V3(x.m[1].x,x.m[1].y,x.m[1].z))*0.9; outer: for (n,o,I) in sol { let lc = I*V4(c,1); let sc = length(V3(I[1].x,I[1].y,I[1].z)); let a = V3(Float(o.o.x),Float(o.o.y),Float(o.o.z))*o.s-r*sc, b = V3(Float(o.o.x+o.n.x),Float(o.o.y+o.n.y),Float(o.o.z+o.n.z))*o.s+r*sc; if lc.x < a.x || lc.y < a.y || lc.z < a.z || lc.x > b.x || lc.y > b.y || lc.z > b.z { continue }; let M = I*x.m; for p in pts[k]! { let q = M*V4(p,1); if o.hit(V3(q.x,q.y,q.z)) { h = n; break outer } } }; if let h = h { bad += 1; hitBy[h,default: 0] += 1; if ex.count < 3 { ex.append(String(format: "%@ (%.1f,%.1f,%.1f)",h,c.x,c.y,c.z)) } } }; return (gl.count,bad,ex) }
/// 验收：渲染器按“同名第几件”找上一帧的位置；编号错位就会算出巨大的位移，拖出一道亮痕
/// 环境变量 SMK=1：每次报拖痕时，按件名列出数目和最大的一步
let smk = ProcessInfo.processInfo.environment["SMK"] != nil
func moteSmear(_ a: Fr,_ b: Fr,_ lim: Float) -> Int { var n = 0; var by: [String:(Int,Float)] = [:]; defer { if smk && !by.isEmpty { print("   ",by.sorted { $0.value.0 > $1.value.0 }.prefix(6).map { "\($0.key) \($0.value.0) 粒 最大 \($0.value.1)" }.joined(separator: "，")) } }; for (k,x) in b.dyn where k.hasPrefix("@") { guard let y = a.dyn[k], y.count == x.count else { continue }; for i in x.indices { let s = length(V3(x[i].m[1].x,x[i].m[1].y,x[i].m[1].z)); if s < 0.0012 { continue } /* 藏着的不算 */; let p = x[i].m[3]-y[i].m[3]; let pl = length(V3(p.x,p.y,p.z)); if pl > lim { n += 1; if smk { let o = by[k] ?? (0,0); by[k] = (o.0+1,max(o.1,pl)) }; if twV.first == 9 { print("  拖痕",k,i,p,s) } } } }; return n }
/// 调光用的旋钮：--tw 1,0.5,…，不给就是默认值
nonisolated(unsafe) var twV: [Float] = []
func TW(_ i: Int,_ d: Float) -> Float { i < twV.count && !twV[i].isNaN ? twV[i] : d }
