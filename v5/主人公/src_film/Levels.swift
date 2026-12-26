import Foundation
import simd
// ───────── 一场一把尺子：同一画面里所有东西用同样大的格子；要变细就一起变细 ─────────
// 每件东西先按最细的格子做好，再两两合并出粗一倍、粗两倍的样子。
// 粗变细的时候：多出来的角压平收掉，缺的细节从旁边长出来，颜色一起过渡。全程没有缝，也没有两种格子并排摆着。
nonisolated(unsafe) var lvCap = 9
extension VG {
  convenience init(raw s: Float,_ o: I3,_ n: I3) { self.init(s,o,n) }
  /// 合成粗一倍的格子：一大格里有 th 小格以上是实的才算实
  func half(_ th: Int) -> VG { let co = I3((o.x>>1)-1,(o.y>>1)-1,(o.z>>1)-1), hi = I3(((o.x+n.x)>>1)+2,((o.y+n.y)>>1)+2,((o.z+n.z)>>1)+2); let c = VG(raw: s*2,co,hi&-co); let cn = c.n, fo = o, fn = n; var any = [Bool](repeating: false,count: cn.z)
    g.withUnsafeBufferPointer { g in c.g.withUnsafeMutableBufferPointer { C in any.withUnsafeMutableBufferPointer { an in let q = C.baseAddress!, aa = an.baseAddress!; DispatchQueue.concurrentPerform(iterations: cn.z) { z in for y in 0..<cn.y { for x in 0..<cn.x { let b = I3((x+co.x)*2,(y+co.y)*2,(z+co.z)*2)&-fo; var k = 0, ke = 0, k4 = 0, k5 = 0, k6 = 0; var r = 0, gg = 0, bb = 0, er = 0, eg = 0, eb = 0; for i in 0..<8 { let u = I3(b.x+(i&1),b.y+((i>>1)&1),b.z+(i>>2)); if u.x < 0 || u.y < 0 || u.z < 0 || u.x >= fn.x || u.y >= fn.y || u.z >= fn.z { continue }; let v = g[u.x+fn.x*(u.y+fn.y*u.z)]; if v == 0 { continue }; k += 1; let m = (v>>24)-1; if m == 2 { ke += 1; er += Int(v&255); eg += Int((v>>8)&255); eb += Int((v>>16)&255) } else { if m == 4 { k4 += 1 } else if m == 5 { k5 += 1 } else if m == 6 { k6 += 1 }; r += Int(v&255); gg += Int((v>>8)&255); bb += Int((v>>16)&255) } }
      if k == 0 || k < th { continue }; aa[z] = true; let kn = k-ke; let id = x+cn.x*(y+cn.y*z); if ke*2 >= k { q[id] = UInt32(er/ke)|UInt32(eg/ke)<<8|UInt32(eb/ke)<<16|3<<24 } else { let m: UInt32 = k4*2 >= kn ? 4 : k5*2 >= kn ? 5 : k6*2 >= kn ? 6 : 0; q[id] = UInt32(r/kn)|UInt32(gg/kn)<<8|UInt32(bb/kn)<<16|(m+1)<<24 } } } } } } }
    if th > 1 && !any.contains(true) { return half(1) }; return c }
  /// 出面。levels：总共几档；th：合并时的门槛，薄的东西用 2，敦实的用 4
  func multi(_ name: String,_ levels0: Int,_ th: Int = 3,lamp: Float = 0) -> Vox { let levels = min(levels0,lvCap); let ko = keepOcc; var chain = [self as VG]; for _ in 1..<max(levels,1) { chain.append(chain.last!.half(th)) }
    // 避让用的占用格取第二档：只要小格里有一点实就算实，粗档细档都躲得开
    if ko { let c = chain.count > 1 ? chain[1] : self; let a = chain.count > 1 ? half(1) : self; occ[name] = Occ(a.s,a.o,a.n,zip(a.g,c.g).map { $0 != 0 || $1 != 0 ? 1 : 0 }) }
    var mo: [Vox] = []; for k in 1..<max(chain.count,1) where chain.count > 1 { mo.append(morphVox(chain[k-1],chain[k],name)) }; keepOcc = false; defer { keepOcc = ko }
    let lv = chain.enumerated().map { $1.vox(name,$0 == 0 ? lamp : 0) }; let v = lv[0]; v.lv = Array(lv.dropFirst()); v.mo = mo; return v } }
/// 把做好的 .vx 底模也放进格子里，好跟着一起变
func gridOf(_ v: Vox) -> VG { let G = VG(v.s,v.lo,v.hi); for a in v.q { let f = Int(a.f); let W = Int(a.w), H = Int(a.h); let (dx,dy,dz) = f < 2 ? (1,W,H) : f < 4 ? (W,1,H) : (H,W,1); let c = UInt32(a.r)|UInt32(a.g)<<8|UInt32(a.b)<<16|(a.m == 1 ? 3 : 1)<<24; for z in 0..<dz { for y in 0..<dy { for x in 0..<dx { let i = I3(Int(a.x)+x,Int(a.y)+y,Int(a.z)+z)&-G.o; if i.x < 1 || i.y < 1 || i.z < 1 || i.x > G.n.x-2 || i.y > G.n.y-2 || i.z > G.n.z-2 { continue }; G.g[i.x+G.n.x*(i.y+G.n.y*i.z)] = c } } } }; return G }
/// 粗档到细档之间的样子。每一面记着：属于不动的格（1）、要收掉的格（2）还是要长出来的格（3），靠着哪一面，开头和结尾的颜色
func morphVox(_ f: VG,_ c: VG,_ name: String) -> Vox { let v = Vox(); v.s = f.s; v.name = name; let n = f.n, nx = n.x, nxy = n.x*n.y, fo = f.o, co = c.o, cn = c.n; let dl = [1,-1,nx,-nx,nxy,-nxy], cdl = [1,-1,cn.x,-cn.x,cn.x*cn.y,-cn.x*cn.y]; let tot = nxy*n.z
  var st = [UInt8](repeating: 0,count: tot), dr = [UInt8](repeating: 7,count: tot); var parts = [[Quad]](repeating: [],count: n.z); let order = [3,2,0,1,4,5]
  @inline(__always) func ci(_ x: Int,_ y: Int,_ z: Int) -> Int { ((x+fo.x)>>1)-co.x+cn.x*(((y+fo.y)>>1)-co.y+cn.y*(((z+fo.z)>>1)-co.z)) }
  f.g.withUnsafeBufferPointer { g in c.g.withUnsafeBufferPointer { cg in st.withUnsafeMutableBufferPointer { S0 in dr.withUnsafeMutableBufferPointer { D0 in parts.withUnsafeMutableBufferPointer { P0 in let S = S0.baseAddress!, D = D0.baseAddress!, P = P0.baseAddress!
    DispatchQueue.concurrentPerform(iterations: n.z) { z in for y in 0..<n.y { for x in 0..<nx { let id = x+nx*(y+n.y*z); let b = g[id] != 0, a = cg[ci(x,y,z)] != 0; S[id] = a ? (b ? 1 : 2) : (b ? 3 : 0) } } }
    // 靠哪一面：旁边有不动的格，对面最好是空的
    DispatchQueue.concurrentPerform(iterations: n.z-2) { k in let z = k+1; for y in 1..<n.y-1 { for x in 1..<nx-1 { let id = x+nx*(y+n.y*z); if S[id] < 2 { continue }; var best = 7, sc = 0; for d in order where S[id+dl[d]] == 1 { let q = S[id-dl[d]] == 0 ? 2 : 1; if q > sc { sc = q; best = d } }; D[id] = UInt8(best) } } }
    DispatchQueue.concurrentPerform(iterations: n.z-2) { k in let z = k+1; for y in 1..<n.y-1 { for x in 1..<nx-1 { let id = x+nx*(y+n.y*z); if S[id] < 2 || D[id] != 7 { continue }; let pr = ci(x,y,z); for d in order { let e = id+dl[d]; if S[e] != S[id] || Int(D[e]) != d { continue }; let o = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)][d]; if ci(x+o.0,y+o.1,z+o.2) != pr { continue }; D[id] = UInt8(d|8); break } } } }
    let ax = [(2,3,4,5),(2,3,4,5),(0,1,4,5),(0,1,4,5),(0,1,2,3),(0,1,2,3)]
    DispatchQueue.concurrentPerform(iterations: n.z-2) { k in let z = k+1; var q: [Quad] = []; for y in 1..<n.y-1 { for x in 1..<nx-1 { let id = x+nx*(y+n.y*z); let s = S[id]; if s == 0 { continue }; let pr = ci(x,y,z); let fine = g[id], par = cg[pr]; let d = D[id]
      for f in 0..<6 { let nb = id+dl[f]; if s == 1 { if S[nb] == 1 { continue } } else { if S[nb] == 1 || Int(d&7) == f { continue }; if S[nb] == s && D[nb]&7 == d&7 && d != 7 { let o = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)][f]; if ci(x+o.0,y+o.1,z+o.2) == pr && (D[nb] == d || f == Int(d&7)^1) { continue } } }
        let a = ax[f]; let al = [a.1,a.0,a.3,a.2]; var p = 0
        if fine != 0 && g[nb] == 0 { for (i,h) in al.enumerated() { let e = id+dl[h]; let eu = e+dl[f]; if eu < 0 || eu >= tot { continue }; if g[eu] != 0 { p |= 16<<i } else if g[e] == 0 { p |= 1<<i } } }
        let odd = [(x+fo.x)&1,(y+fo.y)&1,(z+fo.z)&1][f/2]; if par != 0 && odd == (f%2 == 0 ? 1 : 0) && cg[pr+cdl[f]] == 0 { for (i,h) in al.enumerated() { let e = pr+cdl[h]; if cg[e+cdl[f]] != 0 { p |= 4096<<i } else if cg[e] == 0 { p |= 256<<i } } }
        var c1 = fine, c0 = par; if s == 2 { c1 = par } else if s == 3 { let sup = d&7 < 6 ? id+dl[Int(d&7)]*(d&8 != 0 ? 2 : 1) : id; if sup != id { let sz = sup/nxy, sy = (sup-sz*nxy)/nx, sx = sup-sz*nxy-sy*nx; let cp = cg[ci(sx,sy,sz)]; c0 = cp != 0 ? cp : fine } else { c0 = fine } }
        let m1 = UInt8((c1>>24)-1), e0: UInt8 = (c0>>24) == 3 ? 1 : 0; q.append(Quad(x: Int16(x+fo.x),y: Int16(y+fo.y),z: Int16(z+fo.z),f: UInt8(f)|s<<3|(d&8 != 0 ? 32 : 0)|e0<<6,m: m1|(d&7)<<3,r: UInt8(c1&255),g: UInt8((c1>>8)&255),b: UInt8((c1>>16)&255),e: UInt8(c0&255),w: UInt8((c0>>8)&255),h: UInt8((c0>>16)&255),p: UInt16(p))) } } }; P[z] = q } } } } } }
  v.q = Array(parts.joined()); v.lo = f.o3*f.s; v.hi = (f.o3+f.n3)*f.s; return v }
extension VG { var o3: V3 { V3(Float(o.x),Float(o.y),Float(o.z)) }; var n3: V3 { V3(Float(n.x),Float(n.y),Float(n.z)) } }
/// 每一大格早晚略有先后，跟着色器里用同一个算法
@inline(__always) func cellH(_ x: Int,_ y: Int,_ z: Int) -> Float { var h = UInt32(truncatingIfNeeded: (x &* 73856093)^(y &* 19349663)^(z &* 83492791)); h ^= h>>16; h = h &* 0x7feb352d; h ^= h>>15; h = h &* 0x846ca68b; h ^= h>>16; return Float(h&1023)/1023 }
let MJ: Float = 0.45
@inline(__always) func cellM(_ M: Float,_ h: Float) -> Float { let u = min(max(M*(1+MJ)-MJ*h,0),1); return u*u*(3-2*u) }
/// 过渡到 M 时，每一面四个角的位置
func morphVerts(_ q: UnsafePointer<Quad>,_ n: Int,_ s: Float,_ M: Float,_ p: UnsafeMutablePointer<Float>) { let ch = 64; DispatchQueue.concurrentPerform(iterations: ch) { c in for k in (n*c/ch)..<(n*(c+1)/ch) { let a = q[k]; let f = Int(a.f&7), st = (a.f>>3)&3; var lo = V3(Float(a.x),Float(a.y),Float(a.z)); var hi = lo+1
    if st > 1 { let m = cellM(M,cellH(Int(a.x)>>1,Int(a.y)>>1,Int(a.z)>>1)); let w = st == 2 ? 1-m : m; let d = Int(a.m>>3)&7; if d > 5 { let o = lo+0.5; lo = o-0.5*w; hi = o+0.5*w } else { let x = d/2; let dp: Float = a.f&32 != 0 ? 1 : 0; if d%2 == 0 { let pl = lo[x]+1+dp; lo[x] = pl-(dp+1)*w; hi[x] = pl-dp*w } else { let pl = lo[x]-dp; lo[x] = pl+dp*w; hi[x] = pl+(dp+1)*w } } }
    lo *= s; hi *= s; let o = p+k*12; @inline(__always) func w(_ j: Int,_ x: Float,_ y: Float,_ z: Float) { o[j] = x; o[j+1] = y; o[j+2] = z }
    if f < 2 { let x = f == 0 ? hi.x : lo.x; w(0,x,lo.y,lo.z); w(3,x,hi.y,lo.z); w(6,x,hi.y,hi.z); w(9,x,lo.y,hi.z) } else if f < 4 { let y = f == 2 ? hi.y : lo.y; w(0,lo.x,y,lo.z); w(3,hi.x,y,lo.z); w(6,hi.x,y,hi.z); w(9,lo.x,y,hi.z) } else { let z = f == 4 ? hi.z : lo.z; w(0,lo.x,lo.y,z); w(3,lo.x,hi.y,z); w(6,hi.x,hi.y,z); w(9,hi.x,lo.y,z) } } } }
/// 尺子走到哪了：base 最细那档的格子边长；每一段（起, 止）变细一倍。返回（这一段开始时的格子, 走了多少）
func ruler(_ t: Float,_ base: Float,_ seg: [(Float,Float)]) -> (Float,Float) { var s = base*Float(1<<seg.count); for (a,b) in seg { if t < b { return (s,min(max((t-a)/(b-a),0),1)) }; s /= 2 }; return (s,0) }
