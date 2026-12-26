import Foundation
import simd
// ───────── 第九稿：人物是一整张会弯的皮 ─────────
// 以前是十几个硬零件各转各的，关节必然裂开。现在拆件规则只用来认“这一格是哪儿”，所有格子拼回一个整人，
// 每个格角按骨头加权跟着弯：该连的地方（肩、肘、腕、膝、腰、脖子）共用格角，永远不裂；该分的地方（胳膊和身侧、头发和衣服、两腿）各有各的面。
/// 骨头：0 胯 1 腰 2 胸 3 脖 4 头 5/6 锁骨 7/8 上臂 9/10 小臂 11/12 手 13/14 大腿 15/16 小腿 17/18 脚，19 起是头发、袖子、裙摆、尾巴
enum BN { static let hip = 0, spine = 1, chest = 2, neck = 3, head = 4, clav = 5, ua = 7, fa = 9, ha = 11, th = 13, sh = 15, ft = 17, ch = 19 }
/// 一条链子：头发、袖子、裙摆的一竖、尾巴、耳朵。pts 是站着不动时的折线，第 0 点钉在 par 上
struct Chn { var nm: String, par: Int, pts: [V3], b0: Int; var kind = 0 /* 0 头发 1 裙 2 袖 3 尾 4 耳 */; var side = 0, col = 0; var rr: [Float] = [] /* 每一节多粗 */; var K: Int { pts.count-1 } }
struct SkM { var q: [Quad] = [], w: [SIMD2<UInt32>] = [], s: Float = 0.00425, ch: [Chn] = [], nb = 0 }
struct SkA { var n: String, M: M4, dq: [V4], tint: V3 }
nonisolated(unsafe) var skLib: [String:SkM] = [:]
extension Chibi {
  nonisolated(unsafe) static var skP: [String:[(I3,UInt32,UInt8)]] = [:], skLoc = Set<String>(), skL: [String:[V3]] = [:]
  /// 归进整张皮里的件，不再单独存成体素模型
  static let skT = ["_bd","_sk","_ual","_uar","_fal","_far","_hal","_har","_thl","_thr","_shl","_shr","_ftl","_ftr","_hd","_lkl","_lkr","_bkl","_bkr","_twl","_twr","_tl","_pt"]
  static func isSk(_ n: String) -> Bool { n.count > 3 && ["kg","kr","kl","ir","il","ya","yl"].contains(String(n.prefix(2))) && skT.contains(String(n.dropFirst(2))) }
  static let skCols = 14, skRows = 4
  typealias WV = (SIMD8<UInt8>,SIMD8<Float>)
  @inline(__always) static func wadd(_ a: inout WV,_ b: Int,_ w: Float) { if w <= 1e-4 { return }; let B = UInt8(b); var mi = 0; for i in 0..<8 { if a.1[i] > 0 && a.0[i] == B { a.1[i] += w; return }; if a.1[i] < a.1[mi] { mi = i } }; if a.1[mi] <= 0 { a.0[mi] = B; a.1[mi] = w } else if w > a.1[mi] { a.0[mi] = B; a.1[mi] = w } }
  /// 沿折线走到第几节；返回 0…K
  static func along(_ P: [V3],_ u: V3) -> Float { var b: Float = 1e9, s: Float = 0; for i in 0..<P.count-1 { let d = P[i+1]-P[i]; var t = dot(u-P[i],d)/max(1e-4,dot(d,d)); t = simd_clamp(t,0,1); let e = length_squared(u-P[i]-d*t); if e < b-1e-4 { b = e; s = Float(i)+t } }; return s }
  static func chW(_ a: inout WV,_ c: Chn,_ s: Float,_ w: Float,_ par: (inout WV,Float) -> Void) { let x = s-0.5, j = Int(floor(x)); var f = x-Float(j); f = f*f*(3-2*f); func one(_ j: Int,_ q: Float) { if q <= 0 { return }; if j < 0 { par(&a,q*w) } else { wadd(&a,c.b0+min(j,c.K-1),q*w) } }; one(j,1-f); one(j+1,f) }
  /// 一层层切：按 y 从上到下 K+1 个点，每点取那一层的中心
  static func slices(_ C: [V3],_ K: Int,_ top: Float? = nil) -> [V3] { let ys = C.map(\.y).sorted(); if ys.count < 20 { return (0...K).map { V3(0,-Float($0),0) } }; let hi = top ?? ys[ys.count-1-ys.count/400], lo = ys[ys.count/400]; let h = (hi-lo)/Float(K); return (0...K).map { k in let y = hi-h*Float(k); var s = V3.zero, n: Float = 0; for u in C where abs(u.y-y) < h*0.30 { s += u; n += 1 }; if n < 1 { return V3(C[0].x,y,C[0].z) }; s /= n; return V3(s.x,y,s.z) } }
  /// 从根漫开，按路程切
  static func geod(_ C: [(I3,V3)],_ root: V3,_ K: Int) -> [V3] { var id: [I3:Int] = [:]; for (i,c) in C.enumerated() { id[c.0] = i }; var D = [Int](repeating: -1,count: C.count), q: [Int] = []; for (i,c) in C.enumerated() where length(c.1-root) < 4 { D[i] = 0; q.append(i) }; if q.isEmpty { let i = C.indices.min { length(C[$0].1-root) < length(C[$1].1-root) }!; D[i] = 0; q = [i] }; var h = 0; let nb = [I3(1,0,0),I3(-1,0,0),I3(0,1,0),I3(0,-1,0),I3(0,0,1),I3(0,0,-1)]; while h < q.count { let i = q[h]; h += 1; for d in nb { if let j = id[C[i].0 &+ d], D[j] < 0 { D[j] = D[i]+1; q.append(j) } } }
    let mx = Float(D.max() ?? 1); return (0...K).map { k in if k == 0 { return root }; let a = mx*Float(k)/Float(K); var s = V3.zero, n: Float = 0; for i in C.indices where D[i] >= 0 && abs(Float(D[i])-a) < mx/Float(K)*0.28 { s += C[i].1; n += 1 }; return n > 0 ? s/n : root-V3(0,Float(k),0) } }
  /// 拼成一个整人
  static func skinBuild(_ N: String,_ w: Int) { let R = rig[w], tex = !["kl","il","yl"].contains(N); let q: Float = 1/cu; let t0 = Date()
    func ce(_ v: V3) -> I3 { let r = (v*q).rounded(.toNearestOrAwayFromZero); return I3(Int(r.x),Int(r.y),Int(r.z)) }; func mi(_ v: V3,_ i: Int) -> V3 { i == 0 ? v : V3(-v.x,v.y,v.z) }
    func pvt(_ t: String) -> V3 { let i = t.hasSuffix("r") ? 1 : 0; switch t { case "_bd","_sk": return V3(0,R.wst,R.zC); case "_ual","_uar": return mi(R.sh,i); case "_fal","_far": return mi(R.el,i); case "_thl","_thr": return mi(R.hip,i); case "_shl","_shr": return mi(R.kn,i); case "_ftl","_ftr": return mi(R.an,i); case "_pt": return pony[N] ?? .zero; default: return .zero } }
    // 先到先得：头、手、身子优先，袖子裙子让着
    let ord = ["_hd","_hal","_har","_bd","_ual","_uar","_fal","_far","_sk","_lkl","_lkr","_twl","_twr","_bkl","_bkr","_tl","_pt","_ftl","_ftr","_shl","_shr","_thl","_thr"]; var P: [(String,[(I3,UInt32,UInt8)])] = []; for t in ord { if let L = skP[N+t], !L.isEmpty { let o = skLoc.contains(N+t) ? ce(pvt(t)) : I3(0,0,0); P.append((t,L.map { ($0.0 &+ o,$0.1,$0.2) })) } }
    var lo = I3(9999,9999,9999), hi = I3(-9999,-9999,-9999); for (_,L) in P { for c in L { lo = pointwiseMin(lo,c.0); hi = pointwiseMax(hi,c.0) } }; let o = lo &- I3(3,3,3), n = hi &- lo &+ I3(7,7,7); let nx = n.x, nxy = n.x*n.y, T = nxy*n.z; var lab = [UInt8](repeating: 0,count: T), col = [UInt32](repeating: 0,count: T), mat = [UInt8](repeating: 0,count: T)
    @inline(__always) func at(_ i: I3) -> Int { let g = i &- o; return g.x+nx*(g.y+n.y*g.z) }; @inline(__always) func pos(_ k: Int) -> I3 { I3(k%nx,k/nx%n.y,k/nxy) &+ o }; @inline(__always) func U(_ i: I3) -> V3 { V3(Float(i.x)+0.5,Float(i.y)+0.5,Float(i.z)+0.5)*cu }
    for (pi,(_,L)) in P.enumerated() { for c in L { let k = at(c.0); if lab[k] == 0 { lab[k] = UInt8(pi+1); col[k] = c.1; mat[k] = c.2 } } }
    let ty = P.map { $0.0 }; let sd = ty.map { $0.count > 3 && $0.hasSuffix("r") ? 1 : 0 }; let kd = ty.map { t -> String in t == "_hd" || t == "_bd" || t == "_sk" || t == "_tl" || t == "_pt" ? t : String(t.dropLast()) }
    // ── 链子 ──
    var ch: [Chn] = [], nb = BN.ch; func add(_ c: Chn) { var c = c; c.b0 = nb; nb += c.K; ch.append(c) }
    func cells(_ t: String,_ f: (V3) -> Bool = { _ in true }) -> [(I3,V3)] { guard let e = P.first(where: { $0.0 == t }) else { return [] }; var r: [(I3,V3)] = []; for c in e.1 { let u = U(c.0); if f(u) { r.append((c.0,u)) } }; return r }
    /// 这一缕每一节有多粗：表面离中线平均多远
    func thk(_ c: Chn,_ C: [(I3,V3)]) -> Chn { var c = c; var n = [Float](repeating: 0,count: c.K+1), m = n; for (j,u) in C.enumerated() where j%5 == 0 { let s = along(c.pts,u.1); let i = min(c.K-1,Int(s)); let d = u.1-mix(c.pts[i],c.pts[i+1],s-Float(i)); let k = Int(s.rounded()); n[k] += 1; m[k] += length(d) }; c.rr = zip(m,n).map { $1 > 0 ? $0/$1*1.35 : 3 }; return c }
    // 裙摆：一圈竖条，每条四节
    let skc = cells("_sk"); let hem: Float = { let y = skc.map { $0.1.y }.sorted(); return y.isEmpty ? 20 : y[y.count/200] }(); let v0: Float = 0.16, zc = R.zC; for c in 0..<skCols { let th = (Float(c)+0.5)/Float(skCols)*2*PI-PI; let dir = V2(sin(th),cos(th)); let pts = (0...skRows).map { k -> V3 in let y = R.wst-(R.wst-hem)*(v0+(1-v0)*Float(k)/Float(skRows)); var r: Float = 6; for (_,u) in skc where abs(u.y-y) < 1.2 { let d = V2(u.x,u.z-zc), l = dot(d,dir); if abs(d.x*dir.y-d.y*dir.x) < 2.2 && l > r { r = l } }; return V3(dir.x*(r-0.8),y,zc+dir.y*(r-0.8)) }; add(Chn(nm: "sk",par: BN.hip,pts: pts,b0: 0,kind: 1,col: c)) }; let skB0 = BN.ch
    var arD: [V3] = [], arN: [V3] = []; for i in 0..<2 { let d = normalize(mi(R.wr-R.sh,i)); arD.append(d); arN.append(normalize(V3(0,-1,0)+d*d.y)) }
    let La = length(R.el-R.sh), Lb = length(R.wr-R.el); func arm(_ u: V3,_ i: Int) -> (Float,Float) { let v = u-mi(R.sh,i); return (dot(v,arD[i]),dot(v,arN[i])) }
    // 袖子：胳膊底下垂着的布，肘边一条、腕边一条，各两节
    var slD = [Float](repeating: 0,count: 2), slB = [0,0]; if tex { for i in 0..<2 { let l = i == 0 ? "l" : "r"; let C = cells("_fa"+l)+cells("_ua"+l); let ds = C.map { arm($0.1,i).1 }.sorted(); let D = ds.isEmpty ? 0 : ds[ds.count-1-ds.count/300]; slD[i] = D; if D < 7 { continue }; slB[i] = nb; for c in 0..<2 { let t = c == 0 ? La*0.80 : La+Lb*0.82; let a = mi(R.sh,i)+arD[i]*t; add(Chn(nm: "sl",par: BN.fa+i,pts: (0...3).map { a+arN[i]*(3.5+(D-3.5)*Float($0)/3) },b0: 0,kind: 2,side: i,col: c)) } } }
    func par(_ nm: String,_ i: Int) -> Chn? { ch.first { $0.nm == nm && $0.side == i } }
    for i in 0..<2 { let l = i == 0 ? "l" : "r"; let A = cells("_lk"+l); if !A.isEmpty { add(thk(Chn(nm: "lk",par: BN.head,pts: slices(A.map { $0.1 },4),b0: 0,side: i),A)) }
      let Bk = cells("_bk"+l) { $0.z < -6 }, Er = cells("_bk"+l) { $0.z > -3 && abs($0.x) > 15 }; if !Bk.isEmpty { add(thk(Chn(nm: "bk",par: BN.head,pts: slices(Bk.map { $0.1 },7),b0: 0,side: i),Bk)) }; if Er.count > 400 { add(thk(Chn(nm: "er",par: BN.head,pts: slices(Er.map { $0.1 },3),b0: 0,side: i),Er)) }
      let Tw = cells("_tw"+l); if !Tw.isEmpty { add(thk(Chn(nm: "tw",par: BN.head,pts: slices(Tw.map { $0.1 },7),b0: 0,side: i),Tw)) } }
    if let L = skL[N+"_pt"], let t = pony[N] { let Q = zip((0..<L.count).map { Float($0)/Float(L.count-1) },L).map { ($0,$1) }; add(thk(Chn(nm: "pt",par: BN.head,pts: (0...7).map { spl(Q,Float($0)/7)+t },b0: 0),cells("_pt"))) }
    let Tc = cells("_tl"); if !Tc.isEmpty { add(Chn(nm: "tl",par: BN.hip,pts: geod(Tc,tail,6),b0: 0,kind: 3)) }
    // 狐耳、头顶的发环：根在头上，轻轻弹一下
    func isTop(_ u: V3,_ m: UInt8) -> Bool { N == "ir" ? u.y > 108 && (4...6).contains(m) && abs(u.x) > 9 : N == "ya" ? u.y > 119 && abs(u.x) > 11 && u.z < 2 : false }
    if N == "ir" || N == "ya" { for i in 0..<2 { let E = P.first { $0.0 == "_hd" }!.1.compactMap { c -> V3? in let u = U(c.0); return isTop(u,c.2) && (u.x > 0) == (i == 0) ? u : nil }; if E.count > 300 { let y = E.map(\.y).sorted(); let a = y[E.count/50], b = y[E.count-1-E.count/50]; func ctr(_ lo: Float,_ hi: Float) -> V3 { var s = V3.zero, n: Float = 0; for u in E where u.y >= lo && u.y <= hi { s += u; n += 1 }; return s/max(1,n) }; let p0 = ctr(a,a+(b-a)*0.18), p1 = ctr(b-(b-a)*0.18,b); add(Chn(nm: "ea",par: BN.head,pts: [p0,p1],b0: 0,kind: 4,side: i)) } } }
    // ── 每一格跟哪几根骨头 ──
    func torso(_ a: inout WV,_ u: V3,_ w: Float) { let W = R.wst; let p = 1-ss(W-5,W+3,u.y), c = ss(W+3,W+12,u.y); wadd(&a,BN.hip,p*w); wadd(&a,BN.chest,c*w); wadd(&a,BN.spine,(1-p-c)*w) }
    func shoulder(_ a: inout WV,_ u: V3,_ i: Int,_ w: Float) { let k = ss(12,3,length(u-mi(R.sh,i)))*0.75; wadd(&a,BN.clav+i,k*w); torso(&a,u,(1-k)*w) }
    let fr0 = nb; _ = fr0
    func skirt(_ a: inout WV,_ u: V3,_ w: Float) { let v = (R.wst-u.y)/(R.wst-hem); let s = (v-v0)/(1-v0)*Float(skRows); let c = (atan2(u.x,u.z-zc)+PI)/(2*PI)*Float(skCols)-0.5; let c0 = Int(floor(c)); var f = c-Float(c0); f = f*f*(3-2*f); for (j,g) in [(c0,1-f),(c0+1,f)] { let J = ((j%skCols)+skCols)%skCols; chW(&a,ch[J],s,w*g) { a,q in torso(&a,u,q) } } }; _ = skB0
    func weight(_ p: Int,_ u: V3,_ m: UInt8) -> WV { var a: WV = (.zero,.zero); let i = sd[p]
      switch kd[p] {
      case "_hd": if isTop(u,m), let c = par("ea",u.x > 0 ? 0 : 1) { let d = c.pts[1]-c.pts[0]; let s = dot(u-c.pts[0],d)/dot(d,d); let k = ss(-0.05,0.55,s); wadd(&a,c.b0,k); wadd(&a,BN.head,1-k); return a }; let r = length(V2(u.x,u.z-R.neck.z)); let k = 1-ss(R.neck.y+3.5,R.neck.y-2.5,u.y)*ss(10,6,r); wadd(&a,BN.head,k); wadd(&a,BN.neck,1-k)
      case "_bd": let r = length(V2(u.x,u.z-R.neck.z)); let nk = ss(R.neck.y-6,R.neck.y,u.y)*ss(12,6,r); let hdw = ss(R.neck.y-2.5,R.neck.y+3.5,u.y)*nk; wadd(&a,BN.head,hdw); wadd(&a,BN.neck,nk-hdw); let j = u.x > 0 ? 0 : 1; let ar = ss(-4,4,arm(u,j).0)*ss(11,5,length(u-mi(R.sh,j)))*(1-nk); wadd(&a,BN.ua+j,ar); shoulder(&a,u,j,1-nk-ar)
      case "_sk": skirt(&a,u,1)
      case "_ua","_fa","_ha": let (c,d) = arm(u,i); let r = length(u-mi(R.sh,i)-arD[i]*c); let W0 = ss(-4,4,c)*(d > 6 ? 1 : 1); let drop: Float = tex ? 0.7*max(0,d-1) : 0; let el = ss(-4,4,c-La+drop); let wr = ss(-1.2,1.4,c-La-Lb)*ss(8,5,r); shoulder(&a,u,i,1-W0); var arr: WV = (.zero,.zero); wadd(&arr,BN.ha+i,wr); wadd(&arr,BN.fa+i,(1-wr)*el); wadd(&arr,BN.ua+i,(1-wr)*(1-el))
        var sl: Float = 0; if slB[i] > 0 && kd[p] != "_ha" { sl = ss(3.0,3.5+(slD[i]-3.5)*0.42,d) }; for k in 0..<8 where arr.1[k] > 0 { wadd(&a,Int(arr.0[k]),arr.1[k]*W0*(1-sl)) }; if sl > 0 { let f = ss(La*0.70,La+Lb*0.90,c), y = simd_clamp((d-3.5)/(slD[i]-3.5)*3-0.5,0,1.999); let j = Int(y), b = y-Float(j); for (cl,g) in [(0,1-f),(1,f)] { wadd(&a,slB[i]+cl*3+j,W0*sl*g*(1-b)); wadd(&a,slB[i]+cl*3+j+1,W0*sl*g*b) } }
      case "_th","_sh","_ft": let k = ss(3.2,-3.2,u.y-R.kn.y), f = ss(1.8,-1.2,u.y-R.an.y); wadd(&a,BN.ft+i,f); wadd(&a,BN.sh+i,(1-f)*k); wadd(&a,BN.th+i,(1-f)*(1-k))
      case "_lk","_tw": let c = par(kd[p] == "_lk" ? "lk" : "tw",i)!; chW(&a,c,along(c.pts,u),1) { a,q in wadd(&a,BN.head,q) }
      case "_bk": let e = par("er",i), b = par("bk",i); let f: Float = e == nil ? 0 : b == nil ? 1 : ss(-7.5,-1.5,u.z)*ss(12,16,abs(u.x)); if f < 1, let b = b { chW(&a,b,along(b.pts,u),1-f) { a,q in wadd(&a,BN.head,q) } }; if f > 0, let e = e { chW(&a,e,along(e.pts,u),f) { a,q in wadd(&a,BN.head,q) } }
      case "_pt": let c = par("pt",0)!; chW(&a,c,along(c.pts,u)+0.35,1) { a,q in wadd(&a,BN.head,q) }
      case "_tl": let c = par("tl",0)!; chW(&a,c,along(c.pts,u),1) { a,q in skirt(&a,u,q) }
      default: wadd(&a,BN.hip,1) }; return a }
    // ── 哪些相邻的格子连着 ──  0 不连 1 连 2 肩 3 脖子 4 发根 5 尾根
    let np = P.count; var KD = [Int](repeating: 0,count: np*np); for a in 0..<np { for b in 0..<np { let x = kd[a], y = kd[b], s = sd[a] == sd[b]; var r = 0; if a == b { r = 1 } else { let S = Set([x,y]); if S == ["_bd","_sk"] { r = 1 } else if S == ["_bd","_ua"] || S == ["_bd","_fa"] { r = 2 } else if s && (S == ["_ua","_fa"] || S == ["_fa","_ha"] || S == ["_th","_sh"] || S == ["_sh","_ft"]) { r = 1 } else if S == ["_hd","_bd"] { r = 3 } else if x == "_hd" && ["_lk","_bk"].contains(y) || y == "_hd" && ["_lk","_bk"].contains(x) { r = 1 } else if S == ["_hd","_tw"] { r = 4 } else if S == ["_hd","_pt"] { r = 0 } else if S == ["_sk","_tl"] { r = 5 } }; KD[a*np+b] = r } }
    let shR: Float = tex ? 9.5 : 6
    @inline(__always) func weld(_ a: UInt8,_ b: UInt8,_ u: V3) -> Bool { if a == b { return true }; switch KD[(Int(a)-1)*np+Int(b)-1] { case 0: return false; case 1: return true; case 2: return length(V3(abs(u.x),u.y,u.z)-R.sh) < shR; case 3: return length(V2(u.x,u.z-R.neck.z)) < 9.5; case 4: return u.y > 103; default: return length(u-tail) < 7 } }
    let dl = [1,-1,nx,-nx,nxy,-nxy]; var lv = [UInt8](repeating: 0,count: T) // 1 外皮，2 紧挨着的一层
    lv.withUnsafeMutableBufferPointer { L in let l = L.baseAddress!; lab.withUnsafeBufferPointer { lab in DispatchQueue.concurrentPerform(iterations: n.z-2) { zz in let z = zz+1; for y in 1..<n.y-1 { for x in 1..<nx-1 { let k = x+nx*(y+n.y*z); if lab[k] == 0 { continue }; let u = U(I3(x,y,z) &+ o); for d in dl { let b = lab[k+d]; if b == 0 || !weld(lab[k],b,u) { l[k] = 1; break } } } } } } }
    var S: [Int32] = []; var idx = [Int32](repeating: -1,count: T); for z in 1..<n.z-1 { for y in 1..<n.y-1 { for x in 1..<nx-1 { let k = x+nx*(y+n.y*z); if lab[k] == 0 { continue }; if lv[k] == 0 { var e = false; for a in -1...1 { for b in -1...1 { for c in -1...1 where lv[k+a+b*nx+c*nxy] == 1 { e = true } } }; if !e { continue } }; idx[k] = Int32(S.count); S.append(Int32(k)) } } }
    var Wt = [WV](repeating: (.zero,.zero),count: S.count); Wt.withUnsafeMutableBufferPointer { W in let p = W.baseAddress!; DispatchQueue.concurrentPerform(iterations: 64) { t in for i in stride(from: t,to: S.count,by: 64) { let k = Int(S[i]); p[i] = weight(Int(lab[k])-1,U(pos(k)),mat[k]) } } }
    // 抹匀接缝两边
    var NB = [Int32](repeating: -1,count: S.count*6); NB.withUnsafeMutableBufferPointer { q in let p = q.baseAddress!; DispatchQueue.concurrentPerform(iterations: 64) { t in for i in stride(from: t,to: S.count,by: 64) { let k = Int(S[i]); let u = U(pos(k)); for (j,d) in dl.enumerated() { let b = lab[k+d]; if b != 0 && idx[k+d] >= 0 && weld(lab[k],b,u) { p[i*6+j] = idx[k+d] } } } } }
    for _ in 0..<12 { var O = Wt; O.withUnsafeMutableBufferPointer { o in let p = o.baseAddress!; Wt.withUnsafeBufferPointer { W in NB.withUnsafeBufferPointer { NB in DispatchQueue.concurrentPerform(iterations: 64) { t in for i in stride(from: t,to: S.count,by: 64) { var a = W[i]; var n: Float = 1; for j in 0..<6 { let e = NB[i*6+j]; if e < 0 { continue }; let b = W[Int(e)]; for c in 0..<8 where b.1[c] > 0 { wadd(&a,Int(b.0[c]),b.1[c]) }; n += 1 }; a.1 /= a.1.sum(); _ = n; p[i] = a } } } } }; Wt = O }
    // ── 出面 ──
    var M = SkM(); M.ch = ch; M.nb = nb; M.s = S == [] ? 0.00425 : Chibi.S*cu; var parts = [([Quad],[SIMD2<UInt32>])](repeating: ([],[]),count: n.z); let axs = [(nx,nxy),(nx,nxy),(1,nxy),(1,nxy),(1,nx),(1,nx)]
    let blk: [I3] = (0..<8).map { I3($0&1,($0>>1)&1,$0>>2) }
    parts.withUnsafeMutableBufferPointer { PP in let pp = PP.baseAddress!; DispatchQueue.concurrentPerform(iterations: n.z-2) { zz in let z = zz+1; var qs: [Quad] = [], ws: [SIMD2<UInt32>] = []; for y in 1..<n.y-1 { for x in 1..<nx-1 { let k = x+nx*(y+n.y*z); let la = lab[k]; if la == 0 || lv[k] != 1 { continue }; let u = U(I3(x,y,z) &+ o), c = col[k]
      for f in 0..<6 { let up = dl[f], nbv = lab[k+up]; let tear = nbv != 0; if tear && weld(la,nbv,u) { continue }; var m = 32768; if !tear { let (a,b) = axs[f]; for (i,d) in [-a,a,-b,b].enumerated() { let e = k+d; if lab[e+up] != 0 { m |= 16<<i } else if lab[e] == 0 { m |= 1<<i } } }
        qs.append(Quad(x: Int16(x+o.x),y: Int16(y+o.y),z: Int16(z+o.z),f: UInt8(f),m: UInt8(max(1,c>>24)-1),r: UInt8(c&255),g: UInt8((c>>8)&255),b: UInt8((c>>16)&255),e: 0,w: 1,h: 1,p: UInt16(m)))
        let e = f%2 == 0 ? 1 : 0; let bs: I3, uu: I3, vv: I3; if f < 2 { bs = I3(x+e,y,z); uu = I3(0,1,0); vv = I3(0,0,1) } else if f < 4 { bs = I3(x,y+e,z); uu = I3(1,0,0); vv = I3(0,0,1) } else { bs = I3(x,y,z+e); uu = I3(0,1,0); vv = I3(1,0,0) }
        for cn in [bs,bs &+ uu,bs &+ uu &+ vv,bs &+ vv] { // 这个格角周围八格里，和这一格连着的那几格取平均
          let g0 = cn &- I3(1,1,1); let me = I3(x,y,z) &- g0; var ks = [Int](repeating: 0,count: 8); for j in 0..<8 { let g = g0 &+ blk[j]; ks[j] = g.x+nx*(g.y+n.y*g.z) }; var on = 1<<(me.x+me.y*2+me.z*4), st = [me.x+me.y*2+me.z*4]; while let j = st.popLast() { for ax in 0..<3 { let i = j^(1<<ax); if on&(1<<i) != 0 || lab[ks[i]] == 0 { continue }; if weld(lab[ks[j]],lab[ks[i]],U(blk[j] &+ g0 &+ o)) { on |= 1<<i; st.append(i) } } }
          var a: WV = (.zero,.zero); for j in 0..<8 where on&(1<<j) != 0 { let i = idx[ks[j]]; if i < 0 { continue }; let b = Wt[Int(i)]; for c in 0..<8 where b.1[c] > 0 { wadd(&a,Int(b.0[c]),b.1[c]) } }
          // 只留四根
          var B: [UInt8] = [0,0,0,0], V: [Float] = [0,0,0,0]; for s in 0..<4 { var mi = 0; for c in 1..<8 where a.1[c] > a.1[mi] || a.1[c] == a.1[mi] && a.0[c] < a.0[mi] { mi = c }; B[s] = a.0[mi]; V[s] = max(0,a.1[mi]); a.1[mi] = -1 }; let t = V[0]+V[1]+V[2]+V[3]; var I = V.map { Int(($0/t*255).rounded()) }; I[0] += 255-I[0]-I[1]-I[2]-I[3]
          ws.append(SIMD2(UInt32(B[0])|UInt32(B[1])<<8|UInt32(B[2])<<16|UInt32(B[3])<<24,UInt32(I[0])|UInt32(I[1])<<8|UInt32(I[2])<<16|UInt32(I[3])<<24)) } } } }; pp[z] = (qs,ws) } }
    for (a,b) in parts { M.q += a; M.w += b }; skLib[N] = M; for t in ord { skP[N+t] = nil }; print("皮 \(N) \(M.q.count/1000)k 面 骨 \(nb) 链 \(ch.count) \(String(format: "%.1f",Date().timeIntervalSince(t0))) 秒") }
}
func pointwiseMin(_ a: I3,_ b: I3) -> I3 { I3(min(a.x,b.x),min(a.y,b.y),min(a.z,b.z)) }
func pointwiseMax(_ a: I3,_ b: I3) -> I3 { I3(max(a.x,b.x),max(a.y,b.y),max(a.z,b.z)) }
