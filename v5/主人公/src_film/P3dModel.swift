import Foundation
import simd
// ───────── 直接用底模的那一套：外形和颜色都是底模自己的（chibatex 采的 .cvt），这里只管拆件 ─────────
// 拆件的位置沿用原来的单位（一单位一厘米，全高 136 上下），格子细得多；所有转轴都落在格线上，所以不动的时候拼回去和底模一格不差。
final class TexFig { let o: I3, n: I3, nh: Float, q: Float, S: Float; var m: [UInt8], d: [UInt8], c: [UInt32]
  /// H：这个人全高多少单位（厘米）
  init(_ file: String,_ H: Float) { let D = try! Data(contentsOf: URL(fileURLWithPath: file)); func i32(_ k: Int) -> Int { Int(D.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: k,as: Int32.self) }) }; let N = i32(0); nh = D.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 8,as: Float.self) }; q = nh/H; S = H*Chibi.S/nh; var lo = I3(999,999,999), hi = I3(-999,-999,-999)
    D.withUnsafeBytes { r in for k in 0..<N { let b = 12+k*11; let p = I3(Int(r.loadUnaligned(fromByteOffset: b,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: b+2,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: b+4,as: Int16.self))); lo = I3(min(lo.x,p.x),min(lo.y,p.y),min(lo.z,p.z)); hi = I3(max(hi.x,p.x),max(hi.y,p.y),max(hi.z,p.z)) } }
    let o = lo &- I3(4,4,4), n = hi &- lo &+ I3(9,9,9); let T = n.x*n.y*n.z; var m = [UInt8](repeating: 0,count: T), d = m, c = [UInt32](repeating: 0,count: T)
    D.withUnsafeBytes { r in for k in 0..<N { let b = 12+k*11; let p = I3(Int(r.loadUnaligned(fromByteOffset: b,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: b+2,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: b+4,as: Int16.self))) &- o; let i = p.x+n.x*(p.y+n.y*p.z); m[i] = r[b+6]+1; d[i] = r[b+7]; c[i] = UInt32(r[b+8])|UInt32(r[b+9])<<8|UInt32(r[b+10])<<16|1<<24 } }; self.o = o; self.n = n; self.m = m; self.d = d; self.c = c }
  @inline(__always) func at(_ i: I3) -> Int { let g = i &- o; return g.x < 1 || g.y < 1 || g.z < 1 || g.x > n.x-2 || g.y > n.y-2 || g.z > n.z-2 ? -1 : g.x+n.x*(g.y+n.y*g.z) }
  @inline(__always) func pos(_ k: Int) -> I3 { I3(k%n.x,k/n.x%n.y,k/(n.x*n.y)) &+ o }
  @inline(__always) func U(_ p: I3) -> V3 { V3(Float(p.x)+0.5,Float(p.y)+0.5,Float(p.z)+0.5)/q }
  func mt(_ i: I3) -> Int { let k = at(i); return k < 0 ? -1 : Int(m[k])-1 }
  /// 单位坐标 → 最近的格线
  func cell(_ v: V3) -> I3 { let r = (v*q).rounded(.toNearestOrAwayFromZero); return I3(Int(r.x),Int(r.y),Int(r.z)) }
  func sn(_ x: Float,_ y: Float,_ z: Float) -> V3 { let i = cell(V3(x,y,z)); return V3(Float(i.x),Float(i.y),Float(i.z))/q }
  func front(_ x: Int,_ y: Int) -> Int? { for z in stride(from: o.z+n.z-2,through: o.z+1,by: -1) { if mt(I3(x,y,z)) >= 0 { return z } }; return nil }
  func put(_ i: I3,_ mat: Int,_ v: UInt32) { let k = at(i); if k >= 0 { m[k] = UInt8(mat+1); d[k] = 0; c[k] = v } }
  func clr(_ i: I3) { let k = at(i); if k >= 0 { m[k] = 0; c[k] = 0 } }
  func each(_ f: (Int,I3,V3,Int) -> Void) { for k in m.indices where m[k] > 0 { let p = pos(k); f(k,p,U(p),Int(m[k])-1) } }
  func grow(_ seed: (V3,Int) -> Bool,_ ok: (V3,Int) -> Bool) -> [Bool] { var G = [Bool](repeating: false,count: m.count), st: [Int] = []; each { k,_,u,a in if seed(u,a) && ok(u,a) { G[k] = true; st.append(k) } }; let nb = [1,-1,n.x,-n.x,n.x*n.y,-n.x*n.y]; while let k = st.popLast() { for e in nb { let g = k+e; if g > 0 && g < m.count && m[g] > 0 && !G[g] && ok(U(pos(g)),Int(m[g])-1) { G[g] = true; st.append(g) } } }; return G }
  func col(_ k: Int) -> V3 { let v = c[k]; return V3(Float(v&255),Float(v>>8&255),Float(v>>16&255))/255 }
  /// 贴图渗色：选中的一片里，合 bad 的格子换成这一片其余格子的平均色
  func bleed(_ on: (Int,V3,Int) -> Bool,_ bad: (V3) -> Bool) { var a = V3.zero, w: Float = 0, B: [Int] = []; each { k,_,u,m in if on(k,u,m) { let v = col(k); if bad(v) { B.append(k) } else if d[k] == 0 { a += v; w += 1 } } }; if w > 0 { for k in B { c[k] = rgb8(a/w)|1<<24 } } }
  /// 切一件：pv 是转轴（单位坐标，已经落在格线上）；keep 里的抄一份垫在接缝底下，不拿走。连不上大块的零碎（少于 isl 格）不归这件，留给后面的件；last 的件直接去掉
  func cut(_ name: String,_ pv: V3,_ take: (Int,V3,Int) -> Bool,_ keep: ((Int,V3,Int) -> Bool)? = nil,isl: Int = 90,last: Bool = false,_ more: ((CB) -> Void)? = nil) { let P = cell(pv); var T = [Bool](repeating: false,count: m.count), K: [Int] = [], A: [Int] = []; each { k,_,u,a in if take(k,u,a) { T[k] = true; A.append(k) } else if keep?(k,u,a) == true { K.append(k) } }
    if isl > 0 { let nb = [1,-1,n.x,-n.x,n.x*n.y,-n.x*n.y]; var seen = [Bool](repeating: false,count: m.count), keepA: [Int] = []; for k0 in A where !seen[k0] { var c = [k0], h = 0; seen[k0] = true; while h < c.count { let k = c[h]; h += 1; for e in nb { let g = k+e; if g >= 0 && g < m.count && T[g] && !seen[g] { seen[g] = true; c.append(g) } } }; if c.count >= isl { keepA += c } else if last { for k in c { m[k] = 0; self.c[k] = 0 } } }; A = keepA }
    var lo = V3(repeating: 9999), hi = V3(repeating: -9999); var L: [(I3,UInt32)] = []; for k in A+K { let g = pos(k) &- P; L.append((g,c[k])); let f = V3(Float(g.x),Float(g.y),Float(g.z)); lo = simd_min(lo,f); hi = simd_max(hi,f) }
    if L.isEmpty { print("空件 "+name); lo = .zero; hi = .zero }; let B = CB(lo-V3(repeating: 2),hi+V3(repeating: 2)); for (g,v) in L { B.put(g,v) }; more?(B); B.save(name,0,S); for k in A { m[k] = 0; c[k] = 0 } }
  /// 材质号认错的地方改号（只影响拆件）
  func remap(_ f: (V3,Int) -> Int) { each { k,_,u,a in m[k] = UInt8(f(u,a)+1) } }
  /// 盖在里面、原来看不见的格子：颜色是从最近的外皮带进来的，拆开以后会露馅，按 f 重新上色
  func inner(_ f: (Int,V3,Int) -> V3?) { each { k,_,u,a in if d[k] > 0, let v = f(k,u,a) { c[k] = rgb8(v)|1<<24 } } }
}
extension Chibi {
  /// 两条腿、两条胳膊的拆法和手工版一样，只是手也用底模自己的
  static func limbs(_ G: TexFig,_ n: String,_ R: Rig,_ L: [Bool],_ A: @escaping (V3,Int) -> Bool,_ tl: Float = 0) { for (i,w) in ["l","r"].enumerated() { let s: Float = i == 0 ? 1 : -1; func mi(_ v: V3) -> V3 { V3(v.x*s,v.y,v.z) }; let kn = R.kn.y, an = R.an.y
      G.cut(n+"_th"+w,mi(R.hip),{ k,u,_ in L[k] && u.x*s > 0 && u.y >= kn },{ k,u,_ in L[k] && u.x*s > 0 && u.y >= kn-3 && u.y < kn }); G.cut(n+"_sh"+w,mi(R.kn),{ k,u,_ in L[k] && u.x*s > 0 && u.y >= an && u.y < kn }); G.cut(n+"_ft"+w,mi(R.an),{ k,u,_ in L[k] && u.x*s > 0 && u.y < an })
      let d = normalize(mi(R.wr-R.sh)), e = mi(R.el), h = mi(R.wr); func me(_ u: V3,_ a: Int) -> Bool { u.x*s > 0 && A(u,a) }; let dn = normalize(V3(0,-1,0)+d*d.y); func cu(_ u: V3) -> Float { dot(u-e,d)+tl*max(0,dot(u-e,dn)-1) } // tl：袖子越往下，越归小臂
      let hd = G.grow({ u,a in a == R.skin && u.x*s > 0 && dot(u-h,d) > 1 && length(u-h) < 9 }) { u,a in u.x*s > 0 && dot(u-h,d) > -1.5 && length(u-h) < 13 && u.z > R.hz && (a == R.skin || R.hm.contains(a)) }
      G.cut(n+"_ha"+w,h,{ k,_,_ in hd[k] }) // 手是皮肤，连着腕子一起走
      G.cut(n+"_ua"+w,mi(R.sh),{ _,u,a in me(u,a) && cu(u) < 0 },{ _,u,a in me(u,a) && cu(u) >= 0 && cu(u) < 4 }); G.cut(n+"_fa"+w,e,{ _,u,a in me(u,a) }) } }
  /// 眼和嘴各一层：睁着、张着的就是底模原样；闭眼、合嘴只把这一小片换掉。eye：(内, 外, 下, 上)；mo：(半宽, 下, 上)
  static func lids(_ G: TexFig,_ n: String,_ R: Rig,_ eye: (Float,Float,Float,Float),_ mo: (Float,Float,Float),_ hair: [Bool],_ dk: V3,_ rd: V3,_ lip: V3) { let N = G.cell(R.neck); var zf: [I2: Int] = [:]
    func reg(_ u: V3) -> Int { let x = abs(u.x); if x > eye.0 && x < eye.1 && u.y > eye.2 && u.y < eye.3 { return 1 }; return x < mo.0 && u.y > mo.1 && u.y < mo.2 ? 2 : 0 }
    var sum = V3.zero, cnt: Float = 0; G.each { k,p,u,a in if u.z < 6 || hair[k] { return }; let r = reg(u); if r > 0 { zf[I2(p.x,p.y)] = max(zf[I2(p.x,p.y)] ?? -999,p.z) }; if G.d[k] == 0 && abs(u.x) < eye.0-0.5 && u.y > eye.2 && u.y < eye.3-2 { let v = G.c[k]; sum += V3(Float(v&255),Float(v>>8&255),Float(v>>16&255))/255; cnt += 1 } }
    let sk = sum/max(cnt,1); func inP(_ p: V3,_ k: Int,_ r: Int) -> Bool { if hair[k] || reg(p) != r { return false }; let i = G.pos(k); guard let z = zf[I2(i.x,i.y)] else { return false }; return i.z > z-7 }
    for (r,nm) in [(1,"_ey"),(2,"_mo")] { let lo = V3(-60,-30,-20)*G.q/2, hi = V3(60,60,60)*G.q/2; let C = CB(lo,hi)
      // 合上的眼皮、合上的嘴是一张顺着脸的面：同一行左右两头的深度连成线，凹进去的地方填到这条线
      var rows: [I2: [(Int,Int)]] = [:]; for (q,z) in zf { let u = V3((Float(q.x)+0.5)/G.q,(Float(q.y)+0.5)/G.q,0); if reg(u) == r { rows[I2(q.y,r == 1 ? (q.x < 0 ? 0 : 1) : 0),default: []].append((q.x,z)) } }
      var ZT: [I2: Int] = [:]; for (ry,L0) in rows { let L = L0.sorted { $0.0 < $1.0 }; guard let a = L.first, let b = L.last else { continue }; for (x,z) in L { let t = b.0 > a.0 ? Float(x-a.0)/Float(b.0-a.0) : 0; let bulge: Float = r == 1 ? 1.2*4*t*(1-t) : 0; ZT[I2(x,ry.x)] = max(z,Int((Float(a.1)+(Float(b.1)-Float(a.1))*t+bulge).rounded())) } }
      for (ry,L) in rows { for (x,z) in L { var zs = 0, zn = 0; for dy in -5...5 { for dx in -1...1 { if let v = ZT[I2(x+dx,ry.x+dy)] { zs += v; zn += 1 } } } // 上下抹匀，眼皮上不留横台阶
          let zt = max(z,Int((Float(zs)/Float(max(1,zn))).rounded())); let u = G.U(I3(x,ry.x,0)); var v = sk; let ax = abs(u.x)
          if r == 1 { let w = (eye.1-eye.0)/2, f = (ax-(eye.0+eye.1)/2)/w, yc = eye.2+(eye.3-eye.2)*(0.26+0.24*f*f), t = u.y-yc; if abs(f) < 0.88 && t > -0.6 && t < 0.8 { v = f > 0.5 ? mix(dk,rd,0.8) : dk } else if f > 0.6 && f < 0.97 && abs(t-(f-0.6)*5-1.0) < 0.5 { v = rd } else { v = mix(v,V3(0.93,0.60,0.58),0.30*ss(0.5,1.0,f)*ss(-2,3,t)) } }
          else { let f = u.x/mo.0, yc = mo.2-(mo.2-mo.1)*(0.42-0.42*f*f), t = u.y-yc; if abs(f) < 0.60 && abs(t) < 0.45 { v = lip } }
          let cc = rgb8(simd_clamp(v,.zero,V3(repeating: 1)))|1<<24; for zz in (z-6)...zt { C.put(I3(x,ry.x,zz) &- N,cc) } } }
      C.save(n+nm+"1",0,G.S); G.cut(n+nm+"0",R.neck,{ k,u,_ in inP(u,k,r) },nil,isl: 0) } }
}
