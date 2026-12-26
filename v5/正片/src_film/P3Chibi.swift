import Foundation
import simd
// ───────── 三位主角的 chibi 体素人物：かぐや、酒寄彩葉、月見ヤチヨ（月读里的装束）─────────
// 形体来自我们自己的底模（主人公/底模/*.glb，chibake 按同一种格子采成 .cv），脸、发饰、家纹、手和花纹是手工一格一格补的。
// 长度单位都是“格”，一格一厘米，三个人同一种格子。她的左手边是 x 正，脸朝 z 正，脚底 y = 0。对外只用 Chibi.kit() 和 heroAt(...)。
/// 一件东西的格子
final class CB { let o: I3, n: I3; var g: [UInt32]
  init(_ lo: V3,_ hi: V3) { o = I3(Int(floor(lo.x))-3,Int(floor(lo.y))-3,Int(floor(lo.z))-3); n = I3(Int(ceil(hi.x))+4,Int(ceil(hi.y))+4,Int(ceil(hi.z))+4)&-o; g = [UInt32](repeating: 0,count: n.x*n.y*n.z) }
  @inline(__always) func at(_ i: I3) -> Int { let q = i&-o; return q.x < 1 || q.y < 1 || q.z < 1 || q.x > n.x-2 || q.y > n.y-2 || q.z > n.z-2 ? -1 : q.x+n.x*(q.y+n.y*q.z) }
  func get(_ i: I3) -> UInt32 { let k = at(i); return k < 0 ? 0 : g[k] }
  func put(_ i: I3,_ v: UInt32) { let k = at(i); if k >= 0 { g[k] = v } }
  func save(_ nm: String,_ lamp: Float = 0,_ sz: Float = Chibi.S) { Chibi.have.insert(nm); if Chibi.isSk(nm) { var L: [(I3,UInt32,UInt8)] = []; for k in g.indices where g[k] != 0 { L.append((I3(k%n.x,k/n.x%n.y,k/(n.x*n.y)) &+ o,g[k],0)) }; Chibi.skP[nm] = L; Chibi.skLoc.insert(nm); return }; let V = VG(sz,o,n); V.g = g; voxLib["@h_"+nm] = V.multi("@h_"+nm,1,1,lamp: lamp) } }
/// 一整个人的格子：材质号＋细部明暗；hand 是手工补的格子，颜色直接写死
final class Fig { let o: I3, n: I3; var m: [UInt8], s: [UInt8], c: [UInt32]; static let hand = 200
  init(_ file: String) { let d = try! Data(contentsOf: URL(fileURLWithPath: file)); func i32(_ k: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: k,as: Int32.self) }) }; let N = i32(0), H = 8+12*i32(4); var lo = I3(999,999,999), hi = I3(-999,-999,-999); var L: [(I3,UInt8,UInt8)] = []; L.reserveCapacity(N)
    d.withUnsafeBytes { r in for k in 0..<N { let q = H+k*8; let p = I3(Int(r.loadUnaligned(fromByteOffset: q,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: q+2,as: Int16.self)),Int(r.loadUnaligned(fromByteOffset: q+4,as: Int16.self))); lo = I3(min(lo.x,p.x),min(lo.y,p.y),min(lo.z,p.z)); hi = I3(max(hi.x,p.x),max(hi.y,p.y),max(hi.z,p.z)); L.append((p,r[q+6],r[q+7])) } }
    o = lo &- I3(8,8,8); n = hi &- lo &+ I3(17,17,17); let T = n.x*n.y*n.z; m = .init(repeating: 0,count: T); s = .init(repeating: 0,count: T); c = .init(repeating: 0,count: T); for (p,a,b) in L { let k = at(p); m[k] = a+1; s[k] = b }; crease() }
  /// 凹缝加深：周围三格内的空处越少，越往暗里压。耳朵贴着长发、领子叠着衣服的那些缝靠它显出来
  func crease() { var D: [Int] = []; for x in -3...3 { for y in -3...3 { for z in -3...3 where x*x+y*y+z*z <= 10 { D.append(x+n.x*(y+n.y*z)) } } }; let T = m.count, nb = [1,-1,n.x,-n.x,n.x*n.y,-n.x*n.y]; let R = 3*(1+n.x+n.x*n.y); var out = s
    for k in R..<(T-R) where m[k] > 0 && s[k] > 0 { if !nb.contains(where: { m[k+$0] == 0 }) { continue }; var e = 0; for d in D where m[k+d] == 0 { e += 1 }; let a = Float(e)/Float(D.count); let w = max(0,min(1,(0.31-a)/0.14)); if w > 0 { out[k] = UInt8(max(1,Float(s[k])-95*w)) } }; s = out }
  @inline(__always) func at(_ i: I3) -> Int { let q = i &- o; return q.x < 1 || q.y < 1 || q.z < 1 || q.x > n.x-2 || q.y > n.y-2 || q.z > n.z-2 ? -1 : q.x+n.x*(q.y+n.y*q.z) }
  @inline(__always) func pos(_ k: Int) -> I3 { I3(k%n.x,k/n.x%n.y,k/(n.x*n.y)) &+ o }
  /// 材质号；空的是 −1
  @inline(__always) func mt(_ i: I3) -> Int { let k = at(i); return k < 0 ? -1 : Int(m[k])-1 }
  func mt(_ x: Int,_ y: Int,_ z: Int) -> Int { mt(I3(x,y,z)) }
  func set(_ i: I3,_ mat: Int) { let k = at(i); if k >= 0 { m[k] = UInt8(mat+1); if s[k] == 0 { s[k] = 128 }; c[k] = 0 } }
  func dab(_ i: I3,_ v: UInt32) { let k = at(i); if k >= 0 { m[k] = UInt8(Fig.hand+1); s[k] = 128; c[k] = v } }
  func dab(_ p: V3,_ v: UInt32) { dab(I3(Int(floor(p.x)),Int(floor(p.y)),Int(floor(p.z))),v) }
  func clr(_ i: I3) { let k = at(i); if k >= 0 { m[k] = 0; c[k] = 0 } }
  func front(_ x: Int,_ y: Int) -> Int? { for z in stride(from: o.z+n.z-2,through: o.z+1,by: -1) { if mt(x,y,z) >= 0 { return z } }; return nil }
  func back(_ x: Int,_ y: Int) -> Int? { for z in (o.z+1)...(o.z+n.z-2) { if mt(x,y,z) >= 0 { return z } }; return nil }
  func each(_ f: (Int,I3,Int) -> Void) { for k in m.indices where m[k] > 0 { f(k,pos(k),Int(m[k])-1) } }
  /// 从种子漫开，只走 ok 的格子
  func grow(_ seed: (I3,Int) -> Bool,_ ok: (I3,Int) -> Bool) -> Set<Int> { var S = Set<Int>(), st: [Int] = []; each { k,p,a in if seed(p,a) && ok(p,a) { S.insert(k); st.append(k) } }; let nb = [1,-1,n.x,-n.x,n.x*n.y,-n.x*n.y]; while let k = st.popLast() { for d in nb { let q = k+d; if q > 0 && q < m.count && m[q] > 0 && !S.contains(q) && ok(pos(q),Int(m[q])-1) { S.insert(q); st.append(q) } } }; return S }
  /// 切一件出来存好：pv 是转轴的格点；keep 里的格子抄一份但不拿走（接缝底下垫着）
  func cut(_ name: String,_ pv: I3,_ col: (Int,Float,I3) -> UInt32,_ take: (Int,I3,Int) -> Bool,_ keep: ((Int,I3,Int) -> Bool)? = nil,_ more: ((CB) -> Void)? = nil,del: Bool = true) { var L: [(I3,UInt32)] = [], gone: [Int] = []; var lo = V3(repeating: 999), hi = V3(repeating: -999); each { k,p,a in let t = take(k,p,a); if t || keep?(k,p,a) == true { let q = p &- pv; L.append((q,a == Fig.hand ? c[k] : col(a,s[k] == 0 ? 0 : (Float(s[k])-128)/128,p))); lo = simd_min(lo,V3(Float(q.x),Float(q.y),Float(q.z))); hi = simd_max(hi,V3(Float(q.x),Float(q.y),Float(q.z))) }; if t { gone.append(k) } }
    if L.isEmpty { print("空件 "+name); lo = .zero; hi = .zero }; let B = CB(lo-V3(repeating: 14),hi+V3(repeating: 14)); for (q,v) in L { B.put(q,v) }; more?(B); B.save(name); if del { for k in gone { m[k] = 0; c[k] = 0 } } } }
enum Chibi { static let S: Float = 0.01, dir = root+"/../主人公/底模/体素/"
  /// 每格颜色差一点点
  @inline(__always) static func tn(_ c: V3,_ p: I3,_ k: Float = 0.016,_ m: UInt32 = 0) -> UInt32 { vx(simd_clamp(c*(1+k*(hash3(p.x+301,p.y+77,p.z+149)-0.5)*2),.zero,V3(repeating: 1)),m) }
  static let skin = V3(0.995,0.885,0.815), skinS = V3(0.955,0.735,0.665)
  // ── 脸：一张小图纸一格对一格。每只眼从鼻侧往外写；L 睫毛会高出一格 ──
  struct Face { var eye: [String], col: [Character:V3], top: Int, gap: Int, mouth: [String], mcol: [Character:V3], my: Int, brow: V3? = nil, browY: Int = 0, cy: Int, chin: Int, half: Float, sh: Int = 3 }
  /// 先把脸刮平（鼻子只留一格，眼窝和嘴填平），再画
  static func face(_ G: Fig,_ F: Face,_ sk: Int) { let H = Int(F.half); func inside(_ x: Int,_ y: Int) -> Bool { let h = Float(F.chin+9-y)/10; return y >= F.chin && y <= F.top && abs(Float(x)+0.5) < F.half*(h > 0 ? pow(max(0,1-pow(h,2.3)),1/2.3) : 1) } // 下巴收圆
    var zf: [I2: Int] = [:]; for y in F.chin...F.top { for x in -H-1...H { if inside(x,y), let z = G.front(x,y) { zf[I2(x,y)] = z } } }
    for _ in 0..<3 { var q = zf; for (p,_) in zf { var v: [Int] = []; for b in -2...2 { for a in -2...2 { if let z = zf[p &+ I2(a,b)] { v.append(z) } } }; v.sort(); q[p] = v[v.count/2] }; zf = q }
    for y in F.chin...(F.chin+9) { for x in -H-1...H where !inside(x,y) { if let z = G.front(x,y), z > 9, abs(Float(x)+0.5) < F.half { var k = z; while k > 4 && G.mt(x,y,k) == sk { G.clr(I3(x,y,k)); k -= 1 } } } }
    for (p,z) in zf { for k in (z+1)...(z+9) { G.clr(I3(p.x,p.y,k)) }; for k in (z-5)...z { G.set(I3(p.x,p.y,k),sk); G.s[G.at(I3(p.x,p.y,k))] = 128 } }
    func paint(_ x: Int,_ y: Int,_ c: V3,_ up: Bool = false) { guard let z = G.front(x,y), z > 4 else { return }; let v = tn(c,I3(x,y,z),0.006); G.dab(I3(x,y,z),v); if up { G.dab(I3(x,y,z+1),v) } }
    // 脸红：椭圆，里头三道细斜线
    for s in [1,-1] { for y in -2...2 { for x in -4...4 { let q = Float(x*x)/18+Float(y*y)/5.5; if q > 1 { continue }; let X = s > 0 ? F.gap+7+x : -F.gap-8+x; let h = (x == -2 || x == 0 || x == 2) && abs(y) < 2; paint(X,F.cy+y,mix(skin,V3(0.985,0.560,0.560),h ? 0.72 : 0.46*(1.15-0.5*q))) } } }
    let W = F.mouth[0].count; for (r,l) in F.mouth.enumerated() { for (c,ch) in l.enumerated() where ch != "." { paint(c-W/2,F.my-r,F.mcol[ch] ?? V3(1,0,1)) } }
    if let b = F.brow { for s in [1,-1] { for c in 2...7 { let x = s > 0 ? F.gap+c : -F.gap-1-c; if let z = G.front(x,F.browY), G.mt(x,F.browY,z) == sk || true { paint(x,F.browY+(c == 2 || c == 7 ? 0 : 1),b) } } } } }
  static func eyes(_ G: Fig,_ F: Face,_ shut: Bool) -> [(I3,UInt32)] { var L: [(I3,UInt32)] = []; func paint(_ x: Int,_ y: Int,_ c: V3,_ up: Bool = false) { guard let z = G.front(x,y), z > 4 else { return }; if !up && G.mt(x,y,z) == 0 { return }; let v = tn(c,I3(x,y,z),0.006); L.append((I3(x,y,z),v)); if up { L.append((I3(x,y,z+1),v)) } }
    for s in [1,-1] { func X(_ c: Int) -> Int { s > 0 ? F.gap+c : -F.gap-1-c }
      if shut { let b = F.top-6; for (c,y) in [(0,2),(1,1),(2,0),(3,0),(4,-1),(5,-1),(6,-1),(7,0),(8,0),(9,1),(10,2),(1,2),(2,1),(3,1),(4,0),(5,0),(6,0),(7,1),(8,1),(9,2),(10,3)] { paint(X(c),b+y,c > 8 ? F.col["R"]! : F.col["L"]!,true) } }
      else { for (r,l) in F.eye.enumerated() { let ir = l.enumerated().filter { "ABC".contains($0.element) }.map { $0.offset }; for (c,ch) in l.enumerated() where ch != "." { paint(X(c),F.top-r,(F.col[ch] ?? V3(1,0,1))*(c == ir.first || c == ir.last ? 0.74 : 1),ch == "L" || ch == "R") } }
        // 高光：两只眼都在画面左上，右下再点一小格
        let ir = s > 0 ? F.gap+3 : -F.gap-1-7; for (a,b) in [(0,3),(1,3),(0,4),(1,4)] { paint(ir+a,F.top-b,V3(1,1,1)) }; for (a,b) in [(4,7),(4,8)] { paint(ir+a,F.top-b,mix(F.col["C"]!,V3(1,1,1),0.75)) } } }; return L }
  /// 手：a 是手腕，d 是往指尖的方向，th 是拇指那边，k 0 放松 1 张开 2 握着；s 是左右
  static func hand(_ B: CB,_ a: V3,_ d: V3,_ th: V3,_ k: Int) { let y = normalize(d), z = normalize(th-y*dot(th,y)), x = cross(y,z); func P(_ v: V3) -> V3 { a+x*v.x+y*v.y+z*v.z }
    func ell(_ c: V3,_ r: V3,_ q: Float = 0) { let R = Int(ceil(max(r.x,r.y,r.z)))+1, C = P(c); for i in -R...R { for j in -R...R { for l in -R...R { let p = V3(floor(C.x)+Float(i)+0.5,floor(C.y)+Float(j)+0.5,floor(C.z)+Float(l)+0.5); let w = p-C; let e = V3(dot(w,x),dot(w,y),dot(w,z))/r; if dot(e,e) <= 1 { let I = I3(Int(floor(p.x)),Int(floor(p.y)),Int(floor(p.z))); B.put(I,tn(mix(skin,skinS,q),I,0.008)) } } } } }
    func cap(_ p0: V3,_ p1: V3,_ r: Float,_ q: Float = 0) { let n = Int(length(p1-p0)/0.5)+1; for i in 0...n { ell(mix(p0,p1,Float(i)/Float(n)),V3(repeating: r),q) } }
    cap(V3(0,-3,0),V3(0,1,0),2.3); switch k {
    case 0: ell(V3(0,3.4,0),V3(2.2,3.8,3.0)); for (i,q) in [Float(1.9),0.0,-1.9].enumerated() { cap(V3(0,5,q),V3(0.6,8.2-abs(q)*0.4,q*1.05),1.15,i == 1 ? 0.10 : 0) }; cap(V3(0,2,2.2),V3(0.6,5.0,4.6),1.2)
    case 1: ell(V3(0,3.4,0),V3(2.0,3.6,3.3)); for (i,q) in [Float(0.50),0.14,-0.22,-0.58].enumerated() { let s = V3(0,5,[Float(2.2),0.8,-0.7,-2.1][i]); cap(s,s+V3(0,cos(q),sin(q))*[4.2,4.8,4.4,3.6][i],1.1,Float(i%2)*0.10) }; cap(V3(0,1.6,2.4),V3(0,3.8,6.6),1.2)
    default: ell(V3(0.4,3.6,0),V3(2.9,3.2,3.4)); for q in [Float(1.9),0,-1.9] { cap(V3(2.6,4.6,q),V3(2.9,2.4,q),1.15,q == 0 ? 0.12 : 0) }; cap(V3(1.2,1.6,2.6),V3(3.4,3.8,2.2),1.2,0.06) } }
  /// 发丝：绕着 (cx, cz) 一绺一绺分，绺缝压暗，每绺深浅不同
  static func strand(_ p: I3,_ cx: Float,_ cz: Float,_ N: Float,_ sd: Int,_ b: V3,_ d: V3,_ sh: Float) -> V3 { let a = atan2(Float(p.x)+0.5-cx,Float(p.z)+0.5-cz)/(2*PI)+0.5+0.0012*Float(p.y); let f = a*N, id = Int(floor(f)), v = abs((f-floor(f))*2-1); let h = hash2(id+sd,5); return mix(b,d,(v > 0.84 ? 0.34 : 0)+0.12*h)*(1+0.30*sh) }
  /// 关节（格）：都量自底模的站姿
  struct Rig { var yR: Float, neck: V3, sh: V3, el: V3, wr: V3, hip: V3, kn: V3, an: V3, wst: Float, zC: Float, hb: V3, lk = V3(14,86,14), tex = false, skin = 3, hm: Set<Int> = [2], hz: Float = 1.5 } // tex：颜色直接取自底模贴图的那一套，眼和嘴是单独一层
  static var rig: [Rig] = []; static let nm = ["kg","ir","ya"]
  static func kit() { rig = [kaguya(),iroha(),yachiyo()]; octopus(); seaslug(); fushi() }
  /// 两条腿：大腿、小腿、脚。take 说哪些格子算腿
  static func legs(_ G: Fig,_ n: String,_ R: Rig,_ L: Set<Int>,_ col: (Int,Float,I3) -> UInt32) { for (i,w) in ["l","r"].enumerated() { let s = i == 0; func side(_ p: I3) -> Bool { s ? p.x >= 0 : p.x < 0 }; func pv(_ v: V3) -> I3 { I3(s ? Int(v.x) : -Int(v.x),Int(v.y),Int(v.z)) }; let k = Int(R.kn.y), a = Int(R.an.y)
      G.cut(n+"_th"+w,pv(R.hip),col,{ q,p,_ in L.contains(q) && side(p) && p.y >= k },{ q,p,_ in L.contains(q) && side(p) && p.y >= k-3 && p.y < k }); G.cut(n+"_sh"+w,pv(R.kn),col,{ q,p,_ in L.contains(q) && side(p) && p.y >= a && p.y < k }); G.cut(n+"_ft"+w,pv(R.an),col,{ q,p,_ in L.contains(q) && side(p) && p.y < a }) } }
  /// 两条胳膊：上臂、前臂连袖口、三种手。A 说哪些格子算胳膊，H 说哪些是原来的手（丢掉重做）
  static func arms(_ G: Fig,_ n: String,_ R: Rig,_ A: @escaping (I3,Int) -> Bool,_ H: @escaping (I3,Int) -> Bool,_ col: (Int,Float,I3) -> UInt32) { for (i,w) in ["l","r"].enumerated() { let q: Float = i == 0 ? 1 : -1; func mi(_ v: V3) -> V3 { V3(v.x*q,v.y,v.z) }; func pv(_ v: V3) -> I3 { let u = mi(v); return I3(Int(u.x),Int(u.y),Int(u.z)) }; let d = normalize(mi(R.wr-R.sh)), e = mi(R.el)
      var bad: [I3] = []; G.each { _,p,a in if (Float(p.x)+0.5)*q > 0 && A(p,a) && H(p,a) { bad.append(p) } }; for p in bad { G.clr(p) }
      func t(_ p: I3) -> Float { dot(V3(Float(p.x)+0.5,Float(p.y)+0.5,Float(p.z)+0.5)-e,d) }; func me(_ p: I3,_ a: Int) -> Bool { (Float(p.x)+0.5)*q > 0 && A(p,a) }
      G.cut(n+"_ua"+w,pv(R.sh),col,{ _,p,a in me(p,a) && t(p) < 0 },{ _,p,a in me(p,a) && t(p) >= 0 && t(p) < 4 }); G.cut(n+"_fa"+w,pv(R.el),col,{ _,p,a in me(p,a) })
      for k in 0..<3 { let B = CB(V3(repeating: -16),V3(repeating: 16)); hand(B,V3(0.5,0.5,0.5),d,V3(0,0.45,1),k); B.save(n+"_ha\(k)"+w) } } } }
