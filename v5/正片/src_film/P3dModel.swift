import Foundation
import simd
// ───────── 直接用底模的那一套：外形和颜色都是底模自己的（chibatex 采的 .cvt），这里只管拆件 ─────────
// 拆件的位置沿用原来的单位（一单位一厘米，全高 136 上下），格子细得多；所有转轴都落在格线上，所以不动的时候拼回去和底模一格不差。
final class TexFig { let o: I3, n: I3, nh: Float, q: Float, S: Float; var m: [UInt8], d: [UInt8], c: [UInt32]; var rg: Chibi.Rig! = nil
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
    if isl > 0 { let nb = [1,-1,n.x,-n.x,n.x*n.y,-n.x*n.y]; var seen = [Bool](repeating: false,count: m.count), keepA: [Int] = []; for k0 in A where !seen[k0] { var c = [k0], h = 0; seen[k0] = true; while h < c.count { let k = c[h]; h += 1; for e in nb { let g = k+e; if g >= 0 && g < m.count && T[g] && !seen[g] { seen[g] = true; c.append(g) } } }; if cutDbg && name.contains("_lk") { let q = c.map { U(pos($0)) }; print("块",name,c.count,"y",Int(q.map(\.y).min()!),Int(q.map(\.y).max()!),"x",Int(q.map(\.x).min()!),Int(q.map(\.x).max()!),"z",Int(q.map(\.z).min()!),Int(q.map(\.z).max()!)) }; if c.count >= isl { keepA += c } else if last { for k in c { m[k] = 0; self.c[k] = 0 } } }; A = keepA }
    if Chibi.isSk(name) { Chibi.skP[name] = A.map { (pos($0),c[$0],m[$0]-1) }; Chibi.skLoc.remove(name); Chibi.have.insert(name); for k in A { m[k] = 0; c[k] = 0 }; return } // 第九稿：身上的件都拼进一整张皮
    var lo = V3(repeating: 9999), hi = V3(repeating: -9999); var L: [(I3,UInt32)] = []; for k in A+K { let g = pos(k) &- P; L.append((g,c[k])); let f = V3(Float(g.x),Float(g.y),Float(g.z)); lo = simd_min(lo,f); hi = simd_max(hi,f) }
    if L.isEmpty { print("空件 "+name); lo = .zero; hi = .zero }; let B = CB(lo-V3(repeating: 2),hi+V3(repeating: 2)); for (g,v) in L { B.put(g,v) }; more?(B); B.save(name,0,S); for k in A { m[k] = 0; c[k] = 0 } }
  /// 材质号认错的地方改号（只影响拆件）
  func remap(_ f: (V3,Int) -> Int) { each { k,_,u,a in m[k] = UInt8(f(u,a)+1) } }
  /// 盖在里面、原来看不见的格子：颜色是从最近的外皮带进来的，拆开以后会露馅，按 f 重新上色
  func inner(_ f: (Int,V3,Int) -> V3?) { each { k,_,u,a in if d[k] > 0, let v = f(k,u,a) { c[k] = rgb8(v)|1<<24 } } }
}
let cutDbg = ProcessInfo.processInfo.environment["CUTDBG"] != nil
extension Chibi {
  /// 两条腿、两条胳膊的拆法和手工版一样，只是手也用底模自己的
  static func limbs(_ G: TexFig,_ n: String,_ R: Rig,_ L: [Bool],_ A: @escaping (V3,Int) -> Bool,_ tl: Float = 0) { for (i,w) in ["l","r"].enumerated() { let s: Float = i == 0 ? 1 : -1; func mi(_ v: V3) -> V3 { V3(v.x*s,v.y,v.z) }; let kn = R.kn.y, an = R.an.y
      G.cut(n+"_th"+w,mi(R.hip),{ k,u,_ in L[k] && u.x*s > 0 && u.y >= kn },{ k,u,_ in L[k] && u.x*s > 0 && u.y >= kn-3 && u.y < kn }); G.cut(n+"_sh"+w,mi(R.kn),{ k,u,_ in L[k] && u.x*s > 0 && u.y >= an && u.y < kn }); G.cut(n+"_ft"+w,mi(R.an),{ k,u,_ in L[k] && u.x*s > 0 && u.y < an })
      let d = normalize(mi(R.wr-R.sh)), e = mi(R.el), h = mi(R.wr); func me(_ u: V3,_ a: Int) -> Bool { u.x*s > 0 && A(u,a) }; let dn = normalize(V3(0,-1,0)+d*d.y); func cu(_ u: V3) -> Float { dot(u-e,d)+tl*max(0,dot(u-e,dn)-1) } // tl：袖子越往下，越归小臂
      let hd = G.grow({ u,a in a == R.skin && u.x*s > 0 && dot(u-h,d) > 1 && length(u-h) < 9 }) { u,a in u.x*s > 0 && dot(u-h,d) > -1.5 && length(u-h) < 13 && u.z > R.hz && (a == R.skin || R.hm.contains(a)) }
      G.cut(n+"_ha"+w,h,{ k,_,_ in hd[k] }) // 手是皮肤，连着腕子一起走
      G.cut(n+"_ua"+w,mi(R.sh),{ _,u,a in me(u,a) && cu(u) < 0 },{ _,u,a in me(u,a) && cu(u) >= 0 && cu(u) < 4 }); G.cut(n+"_fa"+w,e,{ _,u,a in me(u,a) }) } }
  /// 眼和嘴各一层：睁着、张着的就是底模原样；闭眼、合嘴只把这一小片换掉。eye：(内, 外, 下, 上)；mo：(半宽, 下, 上)
  /// 换哪些格子，看五官自己的轮廓：从眼珠、嘴里往外找不是肤色的格子，再放宽两格。这一片的颜色和深浅由四周的皮肤往里抹匀，
  /// 所以腮红、眉毛不会被切断，也不留原来那张嘴的上沿（2026-12-23 用户指出过嘴上方的灰印）
  static func lids(_ G: TexFig,_ n: String,_ R: Rig,_ eye: (Float,Float,Float,Float),_ mo: (Float,Float,Float),_ hair: [Bool],_ dk: V3,_ rd: V3,_ lip: V3,clean: Bool = false) { let N = G.cell(R.neck), mg: Float = 1.8
    var F: [I2:(Int,V3,Bool)] = [:] // 正脸每一格：多深、什么颜色、算不算皮肤
    func isSk(_ c: V3) -> Bool { c.y > 0.60 && c.x-c.y > 0.022 && c.x-c.y < 0.33 && c.x-c.z > 0.055 && c.x-c.z < 0.38 && c.y-c.z > -0.05 && c.y-c.z < 0.19 }
    G.each { k,p,u,_ in if u.z < 6 || hair[k] || abs(u.x) > eye.1+6 || u.y < mo.1-9 || u.y > eye.3+6 { return }; let q = I2(p.x,p.y); if let o = F[q], o.0 >= p.z { return }; let c = G.col(k); F[q] = (p.z,c,isSk(c)) }
    func un(_ q: I2) -> V2 { V2((Float(q.x)+0.5)/G.q,(Float(q.y)+0.5)/G.q) }
    // 发梢碰到睫毛的地方沾了红，换回发色
    G.bleed({ k,u,_ in hair[k] && abs(u.x) < eye.1+2 && u.y > eye.2 && u.y < eye.3+8 && u.z > 2 }) { $0.x-$0.y > 0.17 && $0.y < 0.42 && $0.x > $0.z+0.08 }
    // 正脸只到最前面往后 12 厘米：脖子、领口、两边垂下的头发都不算脸
    let zm = F.filter { abs(un($0.key).x) < eye.1 }.map { $0.value.0 }.max() ?? 0; F = F.filter { $0.value.0 >= zm-28 }
    // 前头有头发挡着的格子：可以换颜色，但不许往前鼓，不然皮肤会盖到鬓发上
    var oc = Set<I2>(); G.each { k,p,u,_ in if hair[k] && u.z > 2 { let q = I2(p.x,p.y); if let w = F[q], p.z > w.0 { oc.insert(q) } } }
    func inEye(_ q: I2,_ m: Float) -> Bool { let u = un(q); return abs(u.x) > eye.0-m && abs(u.x) < eye.1+m && u.y > eye.2-m && u.y < eye.3+m }; func inMo(_ q: I2,_ m: Float) -> Bool { let u = un(q); return abs(u.x) < mo.0+m && u.y > mo.1-m && u.y < mo.2+m }
    let n8 = [I2(1,0),I2(-1,0),I2(0,1),I2(0,-1),I2(1,1),I2(1,-1),I2(-1,1),I2(-1,-1)], n4 = Array(n8.prefix(4))
    /// 不是肤色的一团一团
    func blobs(_ ok: (I2) -> Bool) -> [[I2]] { var seen = Set<I2>(), O: [[I2]] = []; for (q,v) in F where !v.2 && ok(q) && !oc.contains(q) && !seen.contains(q) { var c = [q], h = 0; seen.insert(q); while h < c.count { let a = c[h]; h += 1; for d in n8 { let b = a &+ d; if !seen.contains(b), !oc.contains(b), ok(b), let w = F[b], !w.2 { seen.insert(b); c.append(b) } } }; O.append(c) }; return O }
    func grow(_ M: Set<I2>,_ k: Int) -> Set<I2> { var M = M; for _ in 0..<k { for q in M { for d in n4 where F[q &+ d] != nil { M.insert(q &+ d) } } }
      // 圈在里头的洞也算
      var lo = I2(9999,9999), hi = I2(-9999,-9999); for q in M { lo = I2(min(lo.x,q.x),min(lo.y,q.y)); hi = I2(max(hi.x,q.x),max(hi.y,q.y)) }; if M.isEmpty { return M }; lo = lo &- I2(1,1); hi = hi &+ I2(1,1); var out: Set<I2> = [lo], st = [lo]; while let a = st.popLast() { for d in n4 { let b = a &+ d; if b.x < lo.x || b.y < lo.y || b.x > hi.x || b.y > hi.y || M.contains(b) || out.contains(b) { continue }; out.insert(b); st.append(b) } }
      for y in lo.y...hi.y { for x in lo.x...hi.x { let q = I2(x,y); if !out.contains(q) && F[q] != nil { M.insert(q) } } }; return M }
    let mlo = (mo.2-mo.1)*0.4; /* 张开的嘴比合上的线低一截 */ var mM = Set(F.keys.filter { inMo($0,0) || inMo($0 &+ I2(0,Int(mlo*G.q)),0) }); for b in blobs({ inMo($0,mg) }) { mM.formUnion(b) }; mM = grow(mM,2)
    /// 由四周往里抹匀：颜色只取皮肤的，深浅取没被头发挡着的
    func fill(_ M: Set<I2>,_ n: Int,chin: Bool = false) -> ([I2:V3],[I2:Float]) { let L = M.sorted { ($0.y,$0.x) < ($1.y,$1.x) }; var id: [I2:Int] = [:]; for (i,q) in L.enumerated() { id[q] = i }; var cs = V3.zero, cn: Float = 0, zs: Float = 0, zn: Float = 0; var kc = [V3](repeating: .zero,count: L.count), ka = [Float](repeating: 0,count: L.count), kz = ka, ke = ka; var nb = [[Int]](repeating: [],count: L.count)
      for (i,q) in L.enumerated() { for d in n4 { let b = q &+ d; if let j = id[b] { nb[i].append(j) } else if let w = F[b], !oc.contains(b) { zs += Float(w.0); zn += 1; kz[i] += Float(w.0); ke[i] += 1; if w.2 { cs += w.1; cn += 1; kc[i] += w.1; ka[i] += 1 } } } }
      // 下巴：最底下一排钉在底模自己的深浅上，嘴下面的皮肤也往原样靠，不然整片会平着往前顶出去，成一道硬棱（2026-12-24 用户：“下巴会变得格外尖锐硬朗立体”）
      if chin { for (i,q) in L.enumerated() { let w = F[q]!, y = un(q).y; if oc.contains(q) { continue }; let b = F[q &+ I2(0,-1)]; let g: Float = b == nil || b!.0 < w.0-5 ? 6 : w.2 && y < mo.1+(mo.2-mo.1)*0.30 ? 0.8 : 0; kz[i] += Float(w.0)*g; ke[i] += g } }
      var C = [V3](repeating: cs/max(1,cn),count: L.count), Z = [Float](repeating: zs/max(1,zn),count: L.count); for it in 0..<n { for i0 in 0..<L.count { let i = it%2 == 0 ? i0 : L.count-1-i0; var c = kc[i], z = kz[i]; for j in nb[i] { c += C[j]; z += Z[j] }; let m = Float(nb[i].count); if ka[i]+m > 0 { C[i] = c/(ka[i]+m) }; if ke[i]+m > 0 { Z[i] = z/(ke[i]+m) } } }
      var co: [I2:V3] = [:], zo: [I2:Float] = [:]; for (i,q) in L.enumerated() { co[q] = C[i]; zo[q] = Z[i] }; return (co,zo) }
    /// 边上三格里颜色对不上的（睫毛尖、嘴角的碎点），或者比左邻右舍突出、陷下去的一小格，也收进来
    func tidy(_ M: Set<I2>,_ no: Set<I2>) -> Set<I2> { let W = grow(M,2).subtracting(no); let (c,_) = fill(W,400); var O = M; for q in W where !M.contains(q) && !oc.contains(q) { let w = F[q]!; var v: [Int] = []; for a in -2...2 { for b in -2...2 { let g = q &+ I2(a,b); if !M.contains(g), !oc.contains(g), let e = F[g] { v.append(e.0) } } }; v.sort(); if length(w.1-c[q]!) > 0.10 || abs(w.0-v[v.count/2]) > 2 { O.insert(q); for d in n4 where F[q &+ d] != nil && !no.contains(q &+ d) { O.insert(q &+ d) } } }; O.subtract(no); var seen = Set<I2>(); for q in O where !seen.contains(q) { var c = [q], h = 0; seen.insert(q); while h < c.count { let a = c[h]; h += 1; for d in n4 { let b = a &+ d; if O.contains(b) && !seen.contains(b) { seen.insert(b); c.append(b) } } }; if c.count < 14 { O.subtract(c) } }; return O } // 零星几格的不要
    // 眉毛是细细一条、挨着上边，留着不动
    var eM = Set<I2>(), bro = Set<I2>(); for b in blobs({ inEye($0,mg) }) { var y: Float = 0, lo: Float = 999; for q in b { y += un(q).y; lo = min(lo,un(q).y) }; if y/Float(b.count) > eye.3-3 && lo > eye.3-5 && b.count > 5 { bro.formUnion(b) } else { eM.formUnion(b) } }
    mM = tidy(mM,[]); eM = tidy(grow(eM,2).subtracting(mM).subtracting(bro),mM.union(bro))
    if let dd = ProcessInfo.processInfo.environment["FACEDBG"] { var T = ""; for (q,v) in F { T += "\(q.x) \(q.y) \(v.0) \(Int(v.1.x*255)) \(Int(v.1.y*255)) \(Int(v.1.z*255)) \(v.2 ? 1 : 0) \(oc.contains(q) ? 1 : 0) \(eM.contains(q) ? 1 : mM.contains(q) ? 2 : bro.contains(q) ? 3 : 0) \(G.m[G.at(I3(q.x,q.y,v.0))])\n" }; try? T.write(toFile: dd+"/"+n+".txt",atomically: true,encoding: .utf8); print("脸",n,"q",G.q,"格",F.count) }
    for (M,nm) in [(eM,"_ey"),(mM,"_mo")] { let isE = nm == "_ey"; let C = CB(V3(-60,-30,-20)*G.q/2,V3(60,60,60)*G.q/2), C2 = CB(V3(-60,-30,-20)*G.q/2,V3(60,60,60)*G.q/2), C3 = CB(V3(-60,-30,-20)*G.q/2,V3(60,60,60)*G.q/2); let L = M.sorted { ($0.y,$0.x) < ($1.y,$1.x) }
      let (col,zz) = fill(M,700,chin: !isE); if !isE && ProcessInfo.processInfo.environment["FACEDBG"] != nil { print("下巴",n,M.filter { $0.x == 0 }.sorted { $0.y > $1.y }.map { "\($0.y):\(F[$0]!.0)→\(Int(zz[$0]!.rounded()))" }.joined(separator: " ")) }; var ds: [I2:Int] = [:]
      // 离边多远：眼皮的鼓起和眼影从边上慢慢起
      var fr = L.filter { q in n4.contains { !M.contains(q &+ $0) } }; for q in fr { ds[q] = 0 }; while !fr.isEmpty { var nx: [I2] = []; for q in fr { for d in n4 { let b = q &+ d; if M.contains(b) && ds[b] == nil { ds[b] = ds[q]!+1; nx.append(b) } } }; fr = nx }
      // 睁着的眼睛：紧挨皮肤的那圈半灰不褐的碎格子换成皮肤（只有かぐや的贴图有；只动鼻侧两列，眼白和虹膜一格不动，放宽了会吃掉眼睛）
      if isE && clean { for _ in 0..<2 { var X: [I2] = []; for q in L where !oc.contains(q) && abs(un(q).x) < eye.0+1.35 { let w = F[q]!; if w.2 { continue }; let a = simd_reduce_max(w.1), b = simd_reduce_min(w.1); if a < 0.45 || a-b > 0.30 || b > 0.80 { continue }; if n4.contains(where: { F[q &+ $0]?.2 == true }) { X.append(q) } }; for q in X { let i = G.at(I3(q.x,q.y,F[q]!.0)); if i >= 0 { G.c[i] = rgb8(col[q]!)|1<<24 }; F[q]!.1 = col[q]!; F[q]!.2 = true } } }
      for q in L { let u = un(q), ax = abs(u.x), e = ss(0,6,Float(ds[q] ?? 0)); var v = col[q]!; let z0 = F[q]!.0; var zc = z0; if isE { for a in -2...2 { for b in -2...2 { let w = q &+ I2(a,b); if !oc.contains(w), let g = F[w] { zc = max(zc,g.0) } } } }; let zt = min(Int((zz[q]!+(isE ? 1.6*e : 0)).rounded()),oc.contains(q) ? z0 : isE ? zc+2 : 9999); let zq = max(zt,z0-5)
        if isE { let w = (eye.1-eye.0)/2, f = (ax-(eye.0+eye.1)/2)/w, yc = eye.2+(eye.3-eye.2)*(0.26+0.24*f*f), t = u.y-yc; v = mix(v,V3(0.93,0.60,0.58),0.26*e*ss(0.3,0.9,f)*ss(-1,3,t)); let th: Float = 0.78*(1-0.35*pow(max(0,-f),2)); if f > -0.88 && f < 0.97 && abs(t-0.1) < th { v = f > 0.55 ? mix(dk,rd,0.8) : dk } }
        else { let f = u.x/(mo.0*0.62), h = max(1.5,(mo.2-mo.1)*0.17), yc = mo.2-(mo.2-mo.1)*0.42+h*f*f, t = u.y-yc; if abs(f) < 1 && abs(t) < 0.50 { v = lip } }
        let cc = rgb8(simd_clamp(v,.zero,V3(repeating: 1)))|1<<24; for z in (z0-6)...zq { C.put(I3(q.x,q.y,z) &- N,cc) }
        // 小口型：唱歌特写用。上沿略弯，下面是个小圆弧，里头深、舌头浅；侧着看不会像鸟嘴
        if !isE { let hw = mo.0*0.46, top = mo.2-(mo.2-mo.1)*0.36, dp = min(4.0,(mo.2-mo.1)*0.50+0.6), f = u.x/hw; var w = col[q]!; if abs(f) < 1 { let yt = top+0.55*f*f, yb = top-dp*(1-f*f).squareRoot(); if u.y < yt && u.y > yb { let ed = u.y > yt-0.55 || u.y < yb+0.50 || abs(f) > 0.86; let tg = u.y < top-dp*0.50-0.25*f*f; w = ed ? mix(lip,V3(0.46,0.13,0.15),0.4) : tg ? V3(0.88,0.47,0.46) : V3(0.52,0.16,0.18) } }; let c2 = rgb8(simd_clamp(w,.zero,V3(repeating: 1)))|1<<24; for z in (z0-6)...zq { C2.put(I3(q.x,q.y,z) &- N,c2) }
          // 抿着：分别那段用
          let f3 = u.x/(mo.0*0.46), h3: Float = 0.42, y3 = mo.2-(mo.2-mo.1)*0.36-h3*f3*f3; let c3 = rgb8(simd_clamp(abs(f3) < 1 && abs(u.y-y3) < 0.50 ? lip : col[q]!,.zero,V3(repeating: 1)))|1<<24; for z in (z0-6)...zq { C3.put(I3(q.x,q.y,z) &- N,c3) } } }
      C.save(n+nm+"1",0,G.S); if !isE { C2.save(n+nm+"2",0,G.S); C3.save(n+nm+"3",0,G.S) }; G.cut(n+nm+"0",R.neck,{ k,_,_ in if hair[k] { return false }; let i = G.pos(k); let q = I2(i.x,i.y); return M.contains(q) && i.z > F[q]!.0-7 && i.z <= F[q]!.0 },nil,isl: 0) } }
}
