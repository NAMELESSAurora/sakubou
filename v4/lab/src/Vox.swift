import Foundation
import simd
// 把三角网格拆成均匀的小立方体（体素）。共面、同材质、贴图连续的格子合成一张大面，格子由着色器按 cnt 细分，
// 所以 2 厘米的体素在平墙上几乎不花三角形，只有真正起伏的地方（瓦、叶、栏杆）才花。
struct VHash { var key: UnsafeMutablePointer<Int>; var val: UnsafeMutablePointer<Int32>; var cap: Int; var n = 0
  init(_ c: Int) { cap = c; key = .allocate(capacity: c); val = .allocate(capacity: c); key.initialize(repeating: -1, count: c) }
  @inline(__always) func slot(_ k: Int) -> Int { var h = Int(truncatingIfNeeded: UInt64(bitPattern: Int64(k)) &* 0x9E3779B97F4A7C15 >> 20) & (cap-1); while key[h] != -1 && key[h] != k { h = (h+1) & (cap-1) }; return h }
  @inline(__always) func get(_ k: Int) -> Int32 { let h = slot(k); return key[h] == k ? val[h] : -1 }
  mutating func put(_ k: Int, _ v: Int32) { if n*10 > cap*6 { var b = VHash(cap*2); for i in 0..<cap where key[i] != -1 { b.put(key[i], val[i]) }; free(); self = b }; let h = slot(k); if key[h] == -1 { key[h] = k; n += 1 }; val[h] = v }
  func free() { key.deallocate(); val.deallocate() } }
/// 瓦的起伏（米）：一垄一垄的圆瓦，每片压着下一片
func tileH(_ uv: V2) -> Float { let x = abs(uv.x/0.265 - floor(uv.x/0.265) - 0.5)*0.265; let r: Float = 0.062; let barrel = x < r ? 0.058*sqrt(1-(x/r)*(x/r)) : 0; let c = uv.y/0.235; let f = c-floor(c); return 0.012 + barrel + 0.026*(1-f) + (f < 0.12 && x < r ? 0.014 : 0) }
func voxelize(_ m: Mesh, _ s: V3, _ ws: Float) -> Mesh {
  let out = Mesh(); out.lights = m.lights; if m.vtx.isEmpty { return out }
  var lo = V3(repeating: 1e9), hi = V3(repeating: -1e9); for v in m.vtx { let p = V3(v.px,v.py,v.pz); lo = simd_min(lo,p); hi = simd_max(hi,p) }
  let pad = Int(ceil(0.12/ws))+6; let o = V3(floor(lo.x/s.x)-Float(pad), floor(lo.y/s.y)-Float(pad), floor(lo.z/s.z)-Float(pad)); let nx = Int(ceil(hi.x/s.x)-o.x)+pad*2, ny = Int(ceil(hi.y/s.y)-o.y)+pad*2
  var H = VHash(1 << 16); var cell: [Int] = [], tri: [Int32] = [], w: [Float] = []; let inv = V3(1/s.x,1/s.y,1/s.z)
  let rel = ws < 0.06 && relief == 1; let hot: Set<UInt32> = [13,9,21,12,33]
  for t in 0..<m.triCount { let a = m.vtx[Int(m.idx[t*3])], b = m.vtx[Int(m.idx[t*3+1])], c = m.vtx[Int(m.idx[t*3+2])]
    let A = V3(a.px,a.py,a.pz)*inv, B = V3(b.px,b.py,b.pz)*inv, C = V3(c.px,c.py,c.pz)*inv; var n = cross(B-A,C-A); let ar = length(n); if ar < 1e-9 { continue }; n /= ar; if dot(n, V3(a.nx+b.nx+c.nx,a.ny+b.ny+c.ny,a.nz+b.nz+c.nz)) < 0 { n = -n }
    // 两条边分别取样，细长三角形不浪费
    let l1 = length(B-A), l2 = length(C-A); let k1 = max(1,Int(ceil(l1/0.6))), k2 = max(1,Int(ceil(l2/0.6))); let mt = m.mat[t]; let wt = ar/Float(k1*k2)*(hot.contains(mt) ? 40 : 1); let base = -n*0.30-o; let isT = rel && mt == 5 && n.y > 0.2
    let dl = min(0.3,0.04*length(C-B)/ar) // 取样点离斜边留 0.04 格，免得正好踩在格线上多占一格
    let ua = V2(a.u,a.v), ub = V2(b.u,b.v), uc = V2(c.u,c.v)
    func hit(_ p: V3) { let id = Int(p.x)+nx*(Int(p.y)+ny*Int(p.z)); let g = Int(H.get(id)); if g < 0 { H.put(id, Int32(cell.count)); cell.append(id); tri.append(Int32(t)); w.append(wt) } else if m.mat[Int(tri[g])] == mt { w[g] += wt } else { w[g] -= wt; if w[g] < 0 { w[g] = -w[g]; tri[g] = Int32(t) } } }
    for i in 0..<k1 { let x = (Float(i)+0.5)/Float(k1); for j in 0..<k2 { var y = (Float(j)+0.5)/Float(k2); if x+y > 1 { if x+y-1 > 0.5/Float(k2)+0.5/Float(k1) { break }; y = 1-x-dl; if y <= 0 { y = (1-x)*0.5 } }; let p = A+(B-A)*x+(C-A)*y+base
      if isT { let h = tileH(ua+(ub-ua)*x+(uc-ua)*y)/ws; var d: Float = 0; while d < h { hit(p+n*d); d += 0.8 }; hit(p+n*h) } else { hit(p) } } } }
  // 第二步：每个面格按材质往外垒几格，换材质（钉头、包角、青苔）
  var cm = [UInt32](repeating: 0, count: cell.count); for q in 0..<cell.count { cm[q] = m.mat[Int(tri[q])] }
  if layerOn && s.x < 0.034 { let S3 = [1,nx,nx*ny]; let cnt0 = cell.count; let want: Set<UInt32> = [1,2,3,4,6,7,19,20,24,30]; var info: [Int32: (V2,V2,Int,Int,Float,Bool)] = [:]
    for q in 0..<cnt0 where want.contains(cm[q]) { let t = tri[q]; let f: (V2,V2,Int,Int,Float,Bool); if let g = info[t] { f = g } else { let v = (0..<3).map { m.vtx[Int(m.idx[Int(t)*3+$0])] }; let P = v.map { V3($0.px,$0.py,$0.pz) }; var n = normalize(cross(P[1]-P[0],P[2]-P[0])); if dot(n,V3(v[0].nx,v[0].ny,v[0].nz)) < 0 { n = -n }; let an = simd_abs(n); let ax = an.x > an.y ? (an.x > an.z ? 0 : 2) : (an.y > an.z ? 1 : 2); let lo = V2(min(v[0].u,min(v[1].u,v[2].u)),min(v[0].v,min(v[1].v,v[2].v))), hi = V2(max(v[0].u,max(v[1].u,v[2].u)),max(v[0].v,max(v[1].v,v[2].v))); f = (lo,hi,an[ax] > 0.97 ? ax : -1,n[ax] > 0 ? 1 : -1,n.y,{ let e1 = P[1]-P[0], e2 = P[2]-P[0]; let a = V2(v[1].u-v[0].u,v[1].v-v[0].v), b = V2(v[2].u-v[0].u,v[2].v-v[0].v); let dt = a.x*b.y-b.x*a.y; if abs(dt) < 1e-9 { return true }; let dv = (e2*a.x-e1*b.x)/dt; return abs(dv.y) > 0.6*length(dv) }()); info[t] = f }
      if f.2 < 0 { continue }; let c = uvAt(q, ctr(cell[q])); let nu = Int(((f.1.x-f.0.x)/s.x).rounded()), nv = Int(((f.1.y-f.0.y)/s.x).rounded()); let iu = min(max(0,Int(floor((c.x-f.0.x)/s.x+1e-3))),max(0,nu-1)), iv = min(max(0,Int(floor((c.y-f.0.y)/s.x+1e-3))),max(0,nv-1)); let key = Int((f.0.x*37+f.0.y*91).rounded()); let (h,mo) = layer(cm[q],iu,iv,nu,nv,s.x,key,f.4,f.5); if h == 0 { cm[q] = mo; continue }
      for k in 1...h { let id = cell[q]+S3[f.2]*f.3*k; if H.get(id) < 0 { H.put(id,Int32(cell.count)); cell.append(id); tri.append(t); cm.append(mo) } } } }
  func uvAt(_ q: Int, _ p: V3) -> V2 { let t = Int(tri[q]); let a = m.vtx[Int(m.idx[t*3])], b = m.vtx[Int(m.idx[t*3+1])], c = m.vtx[Int(m.idx[t*3+2])]; let A = V3(a.px,a.py,a.pz), e1 = V3(b.px,b.py,b.pz)-A, e2 = V3(c.px,c.py,c.pz)-A, r = p-A; let d11 = dot(e1,e1), d12 = dot(e1,e2), d22 = dot(e2,e2), r1 = dot(r,e1), r2 = dot(r,e2), dt = d11*d22-d12*d12; if abs(dt) < 1e-14 { return V2(a.u,a.v) }; let x = (r1*d22-r2*d12)/dt, y = (r2*d11-r1*d12)/dt; return V2(a.u,a.v)+V2(b.u-a.u,b.v-a.v)*x+V2(c.u-a.u,c.v-a.v)*y }
  func ctr(_ id: Int) -> V3 { (V3(Float(id%nx),Float((id/nx)%ny),Float(id/(nx*ny)))+o+V3(repeating: 0.5))*s }
  let cuv = (0..<cell.count).map { uvAt($0, ctr(cell[$0])) }; let step = [1,nx,nx*ny]; let ord = (0..<cell.count).sorted { cell[$0] < cell[$1] }; let ax = [V3(1,0,0),V3(0,1,0),V3(0,0,1)]
  for f in 0..<3 { for sg in [1,-1] { var used = [Bool](repeating: false, count: cell.count); let a1 = (f+1)%3, a2 = (f+2)%3; let s1 = step[a1], s2 = step[a2], sf = step[f]*sg
    for q in ord where !used[q] { let id = cell[q]; if H.get(id+sf) >= 0 { used[q] = true; continue }; let mt = cm[q]
      func ok(_ i2: Int, _ pred: V2?) -> Int { let g = Int(H.get(i2)); if g < 0 || used[g] || cm[g] != mt || H.get(i2+sf) >= 0 { return -1 }; if let p = pred { let d = cuv[g]-p; if abs(d.x)+abs(d.y) > 0.004 { return -1 } }; return g }
      var d1 = V2.zero, d2 = V2.zero; var n1 = 1, n2 = 1; let u0 = cuv[q]
      let g1 = ok(id+s1,nil); if g1 >= 0 { d1 = cuv[g1]-u0; if abs(d1.x)+abs(d1.y) < 0.4 { n1 = 2; while n1 < 400, ok(id+s1*n1, u0+d1*Float(n1)) >= 0 { n1 += 1 } } else { d1 = .zero } }
      let g2 = ok(id+s2,nil); if g2 >= 0 { d2 = cuv[g2]-u0; if abs(d2.x)+abs(d2.y) < 0.4 { grow: while n2 < 400 { for k in 0..<n1 { if ok(id+s1*k+s2*n2, u0+d1*Float(k)+d2*Float(n2)) < 0 { break grow } }; n2 += 1 } } else { d2 = .zero } }
      for y in 0..<n2 { for x in 0..<n1 { used[Int(H.get(id+s1*x+s2*y))] = true } }
      let c0 = ctr(id)+ax[f]*(0.5*Float(sg)*s[f])-ax[a1]*(0.5*s[a1])-ax[a2]*(0.5*s[a2]); let E1 = ax[a1]*(s[a1]*Float(n1)), E2 = ax[a2]*(s[a2]*Float(n2)); let U0 = u0-d1*0.5-d2*0.5, U1 = d1*Float(n1), U2 = d2*Float(n2); let b0 = UInt32(out.vtx.count)
      let cs: [(V3,V2)] = sg > 0 ? [(c0,U0),(c0+E1,U0+U1),(c0+E1+E2,U0+U1+U2),(c0+E2,U0+U2)] : [(c0,U0),(c0+E2,U0+U2),(c0+E1+E2,U0+U1+U2),(c0+E1,U0+U1)]; let c1 = Float(sg > 0 ? n1 : n2), c2 = Float(sg > 0 ? n2 : n1)
      for (p,u) in cs { out.vtx.append(Vtx(px: p.x,py: p.y,pz: p.z,nx: c1,ny: c2,nz: 0,u: u.x,v: u.y)) }; out.idx += [b0,b0+1,b0+2,b0,b0+2,b0+3]; out.mat.append(mt); out.mat.append(mt) } } }
  H.free(); return out }
/// 网格内容指纹：同名同面数但内容不同的部件不会读错缓存
func meshHash(_ m: Mesh) -> String { var h: UInt64 = 0xcbf29ce484222325; m.vtx.withUnsafeBytes { b in for w in b.bindMemory(to: UInt32.self) { h = (h ^ UInt64(w)) &* 0x100000001b3 } }; for x in m.mat { h = (h ^ UInt64(x)) &* 0x100000001b3 }; for x in m.idx { h = (h ^ UInt64(x)) &* 0x100000001b3 }; return String(h, radix: 36) }
let layerOn = !CommandLine.arguments.contains("--nolayer")
let relief = CommandLine.arguments.contains("--norelief") ? 0 : 1
func cached(_ key: String, _ m0: Mesh, _ f: () -> Mesh) -> Mesh { let dir = ProcessInfo.processInfo.environment["SB_CACHE"] ?? root + "/cache"; try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true); let p = dir + "/" + key; if let d = try? Data(contentsOf: URL(fileURLWithPath: p), options: .mappedIfSafe) { return d.withUnsafeBytes { b in let nv = b.load(as: Int.self), nt = b.load(fromByteOffset: 8, as: Int.self); let m = Mesh(); m.lights = m0.lights; let q = b.baseAddress! + 16; m.vtx = Array(UnsafeBufferPointer(start: q.assumingMemoryBound(to: Vtx.self), count: nv)); m.idx = Array(UnsafeBufferPointer(start: (q+nv*32).assumingMemoryBound(to: UInt32.self), count: nt*3)); m.mat = Array(UnsafeBufferPointer(start: (q+nv*32+nt*12).assumingMemoryBound(to: UInt32.self), count: nt)); return m } }
  let m = f(); if m.triCount > 20000 { var d = Data(); var h = [m.vtx.count, m.triCount]; d.append(Data(bytes: &h, count: 16)); m.vtx.withUnsafeBytes { d.append(contentsOf: $0) }; m.idx.withUnsafeBytes { d.append(contentsOf: $0) }; m.mat.withUnsafeBytes { d.append(contentsOf: $0) }; try? d.write(to: URL(fileURLWithPath: p)) }; return m }
/// 全息生物会动：每一帧先摆好姿势，再拆成方块；顶点数留余量，用不完的塌成一点
func voxDyn(_ f: @escaping (Float) -> Mesh, _ s: V3, _ ws: Float) -> (Float) -> Mesh { let m0 = voxelize(f(7.4), s, ws); let cap = Int(Float(m0.vtx.count/4)*1.7)+64; print("全息方块面", m0.vtx.count/4)
  return { t in let m = voxelize(f(t), s, ws); let n = min(cap, m.vtx.count/4); m.vtx.removeLast(m.vtx.count-n*4); var z = m.vtx[0]; z.nx = 1; z.ny = 1; z.u = 9.5; m.vtx += [Vtx](repeating: z, count: (cap-n)*4); m.idx = (0..<cap).flatMap { q -> [UInt32] in let b = UInt32(q*4); return [b,b+1,b+2,b,b+2,b+3] }; m.mat = [UInt32](repeating: 22, count: cap*2); return m } }
extension Stage {
  func voxelizeHolo(_ f: FrameState, _ flag: inout [Float], _ size: inout [Float]) { for i in 0..<dyn.count { let k = dyn[i].0, nm = protos[k].name; guard let ws = voxSz[nm], Set(protos[k].mesh.mat) == [22], let it = f.insts.first(where: { $0.proto == k }) else { continue }; let c = it.xf.columns; let g = voxDyn(dyn[i].1, V3(ws/length(c.0),ws/length(c.1),ws/length(c.2)), ws); dyn[i].1 = g; protos[k].mesh = g(7.4); do { var lo = V3(repeating: 1e9), hi = -lo; for v in protos[k].mesh.vtx { lo = simd_min(lo,V3(v.px,v.py,v.pz)); hi = simd_max(hi,V3(v.px,v.py,v.pz)) }; print("全息方块 范围", nm, lo, hi) }; flag[k] = 1; size[k] = ws } }
  func voxelizeAll(_ base: Float, _ cam: V3, _ f: FrameState, _ dynP: Set<Int>) -> ([Float],[Float]) { var flag = [Float](repeating: 0, count: protos.count), size = [Float](repeating: base, count: protos.count); var job: [(Int, V3, Float)] = []
    let skip = ["glyph","ground","koi","lake","moon","holo","proj","genji","mount","hill","yama","cloud","lamp","flow","pond","sea"]
    for k in 0..<protos.count { let nm = protos[k].name; if dynP.contains(k) || skip.contains(where: { nm.hasPrefix($0) }) { if nm.hasPrefix("ground") { flag[k] = -base*1.5 }; if nm.hasPrefix("lake") { flag[k] = protos[k].mesh.mat.contains(Mat.water.rawValue) ? 0 : -(voxSz[nm] ?? 0.9) }; continue }
      let ins = f.insts.filter { $0.proto == k }; if ins.isEmpty { continue }; if protos[k].mesh.mat.contains(where: { $0 == 22 || $0 == 17 }) { continue }
      var best: Float = 1e9; var sc = V3(1,1,1); for i in ins { let c = i.xf.columns; let P0 = V3(c.3.x,c.3.y,c.3.z); let d = voxCams.isEmpty ? length(P0-cam) : voxCams.map { length(P0-$0) }.min()!; if d < best { best = d; sc = V3(length(c.0),length(c.1),length(c.2)) } }
      if best > 5000 { continue }; var s = base; if best > 9 { s = base*1.5 }; if best > 15 { s = base*2.4 }; if best > 26 { s = base*4 }
      if ["map","wil","pot","sus"].contains(where: { nm.hasPrefix($0) }) { s = base*1.15 }; if ["sign","lan","andon","neon"].contains(where: { nm.hasPrefix($0) }) { s = nm.hasPrefix("sign") ? base*0.5 : base*0.75 }; if nm.hasPrefix("tow") { s = max(s, base*3) }; if nm == "mega" { s = 2.0 }; if nm == "kin" { s = 2.5 }; if let z = voxSz[nm] { s = z < 0 ? -z*base/0.016 : z }
      var ar: Float = 0; let ms = protos[k].mesh; for t in 0..<ms.triCount { func P(_ q: Int) -> V3 { let v = ms.vtx[Int(ms.idx[t*3+q])]; return V3(v.px,v.py,v.pz)*sc }; ar += 0.5*length(cross(P(1)-P(0),P(2)-P(0))) }; if ar/(s*s) > 14_000_000 { print("保留原样", nm, Int(ar), s); continue }
      job.append((k, V3(s/sc.x,s/sc.y,s/sc.z), s)); flag[k] = 1; size[k] = s }
    let sem = DispatchSemaphore(value: 6); var res = [Mesh?](repeating: nil, count: job.count); let lk = NSLock(); DispatchQueue.concurrentPerform(iterations: job.count) { i in sem.wait(); let t0 = Date(); let mm = self.protos[job[i].0].mesh; let r = cached("\(self.protos[job[i].0].name)_\(mm.triCount)_\(Int(job[i].1.x*1e5))_\(Int(job[i].1.y*1e5))_\(Int(job[i].1.z*1e5))_\(Int(job[i].2*1e4))_r\(relief)v11\(layerOn ? "L" : "")_\(meshHash(mm))", mm) { voxelize(mm, job[i].1, job[i].2) }; let el = Date().timeIntervalSince(t0); if el > 4 || r.triCount > 900_000 { print(self.protos[job[i].0].name, String(format: "%.1fs %.3fm", el, job[i].2), r.triCount/2); fflush(stdout) }; sem.signal(); lk.lock(); res[i] = r; lk.unlock() }
    var tot = 0; for i in 0..<job.count { protos[job[i].0].mesh = res[i]!; tot += res[i]!.triCount/2 }; print("体素面（合并后） \(tot)"); return (flag,size) } }
