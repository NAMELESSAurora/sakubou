import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
// 灯管字的画具，和 lyrart.swift 一起用。
// 当命令用：swiftc -O -D NEON -parse-as-library tools/lyrart.swift tools/neon.swift -o neon
//   ./neon 出图目录 名字 字 颜色hex [font=HiraMaruProN-W4] [size=760] [w=40] [mode=line|edge] [fat=0] [dy=0] [glow=1]
// 当库用：把这个文件和 lyrart.swift、你的 main.swift 一起编译，调 neon(目录,名字,管子,颜色,w:…)
// 出三张：名字_off.png 灭着的玻璃管（管头、支架、投影都在）；名字_on.png 亮着的管子（管芯、色圈、柔晕，管头那截空着）；名字_on@ord.png 光走的先后
// 摆的时候：先画 _off，再在同一位置画 _on（md 1，lit 2 左右）。on 从 0 走到 1 就是光从起笔流到收笔，走完停在 1；收的时候 on 从 1 退回 0
/// 一根管子：点的先后就是光走的先后
public struct Tube { public var p: [P2]; public var closed = false; public init(_ p: [P2],_ c: Bool = false) { self.p = p; closed = c } }
func dst(_ a: P2,_ b: P2) -> Double { hypot(a.x-b.x,a.y-b.y) }
/// 折线按等距重新取点
func resamp(_ p: [P2],_ st: Double) -> [P2] { if p.count < 2 { return p }; var o = [p[0]], left = st; for i in 1..<p.count { var a = p[i-1]; let b = p[i]; var d = dst(a,b); while d >= left && d > 0 { let u = left/d; a = pt(a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u); o.append(a); d = dst(a,b); left = st }; left -= d }; if dst(o.last!,p.last!) > st*0.3 { o.append(p.last!) }; return o }
/// 抹平：每个点取前后几个点的平均，两头不动
func smth(_ p: [P2],_ k: Int,_ closed: Bool) -> [P2] { let n = p.count; if n < 5 || k < 1 { return p }; return (0..<n).map { i in var x = 0.0, y = 0.0, w = 0.0; let r = closed ? k : min(k,i,n-1-i); for j in -r...r { let g = exp(-2.0*Double(j*j)/Double(max(1,r*r))); let q = p[((i+j)%n+n)%n]; x += q.x*g; y += q.y*g; w += g }; return pt(x/w,y/w) } }
func pathOf(_ t: Tube) -> CGPath { let o = CGMutablePath(); if t.p.isEmpty { return o }; o.move(to: t.p[0]); for q in t.p.dropFirst() { o.addLine(to: q) }; if t.closed { o.closeSubpath() }; return o }
/// 起笔在哪头：横的从左，竖的、弯的从上
func dirFix(_ p: [P2]) -> [P2] { let a = p.first!, b = p.last!; let dx = b.x-a.x, dy = b.y-a.y; let flip = abs(dx) > abs(dy)*1.6 ? dx < 0 : dy > 0; return flip ? p.reversed() : p }
/// 笔画的先后：上面的、左边的先
func sortT(_ t: [Tube]) -> [Tube] { func k(_ t: Tube) -> Double { let y = t.p.map { $0.y }.max()!, x = t.p.map { $0.x }.min()!; return -y+0.30*x }; return t.sorted { k($0) < k($1) } }
/// 单线管：从字形里取中线
public func tubeLine(_ path: CGPath,smooth: Int = 11,trim: Double = 0) -> [Tube] { let N = 512; var px = [UInt8](repeating: 0,count: N*N); px.withUnsafeMutableBytes { b in let c = CGContext(data: b.baseAddress,width: N,height: N,bitsPerComponent: 8,bytesPerRow: N,space: CGColorSpaceCreateDeviceGray(),bitmapInfo: 0)!; c.scaleBy(x: 0.5,y: 0.5); c.addPath(path); c.setFillColor(gray: 1,alpha: 1); c.fillPath() }
  var g = px.map { $0 > 127 }; let area = g.lazy.filter { $0 }.count
  func at(_ x: Int,_ y: Int) -> Bool { x >= 0 && y >= 0 && x < N && y < N && g[y*N+x] }
  let nb = [(0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1)]
  // Zhang–Suen 细化
  var ch = true; while ch { ch = false; for ps in 0..<2 { var kill: [Int] = []; for y in 1..<N-1 { for x in 1..<N-1 where g[y*N+x] { let v = nb.map { at(x+$0.0,y+$0.1) }; let b = v.lazy.filter { $0 }.count; if b < 2 || b > 6 { continue }; var a = 0; for i in 0..<8 where !v[i] && v[(i+1)%8] { a += 1 }; if a != 1 { continue }; if ps == 0 ? (v[0] && v[2] && v[4] || v[2] && v[4] && v[6]) : (v[0] && v[2] && v[6] || v[0] && v[4] && v[6]) { continue }; kill.append(y*N+x) } }; for k in kill { g[k] = false }; if !kill.isEmpty { ch = true } } }
  // 多余的拐角点去掉，让每条线只有一格宽
  for y in 1..<N-1 { for x in 1..<N-1 where g[y*N+x] { let u = at(x,y-1), r = at(x+1,y), d = at(x,y+1), l = at(x-1,y); if (u && r && !at(x-1,y+1)) && !d && !l || (r && d && !at(x-1,y-1)) && !u && !l || (d && l && !at(x+1,y-1)) && !u && !r || (l && u && !at(x+1,y+1)) && !d && !r { g[y*N+x] = false } } }
  let len = g.lazy.filter { $0 }.count; let thick = Double(area)/Double(max(1,len)) // 笔画多粗（512 格）
  func deg(_ k: Int) -> Int { nb.lazy.filter { at(k%N+$0.0,k/N+$0.1) }.count }
  // 交叉点并成一团，记一个中心
  var node = [Int](repeating: -1,count: N*N), nc: [P2] = []; for k in 0..<N*N where g[k] && deg(k) > 2 && node[k] < 0 { var st = [k], all: [Int] = []; node[k] = nc.count; while let q = st.popLast() { all.append(q); for d in nb { let x = q%N+d.0, y = q/N+d.1; if at(x,y), node[y*N+x] < 0, deg(y*N+x) > 2 { node[y*N+x] = nc.count; st.append(y*N+x) } } }; nc.append(pt(Double(all.reduce(0) { $0+$1%N })/Double(all.count)+0.5,Double(N)-0.5-Double(all.reduce(0) { $0+$1/N })/Double(all.count))) }
  struct Ed { var a: Int; var b: Int; var p: [P2] }; var seen = [Bool](repeating: false,count: N*N); var es: [Ed] = []
  func walk(_ s: Int,_ from: Int) { var p: [P2] = from >= 0 ? [nc[from]] : []; var k = s; while true { seen[k] = true; p.append(pt(Double(k%N)+0.5,Double(N)-0.5-Double(k/N))); var nx = -1, nd = -1; for d in nb { let x = k%N+d.0, y = k/N+d.1; if !at(x,y) { continue }; let q = y*N+x; if node[q] >= 0 { if node[q] != from || p.count > 4 { nd = node[q] } } else if !seen[q] && nx < 0 { nx = q } }; if nd >= 0 && (nx < 0 || p.count > 2) { p.append(nc[nd]); es.append(Ed(a: from,b: nd,p: p)); return }; if nx < 0 { es.append(Ed(a: from,b: -1,p: p)); return }; k = nx } }
  for k in 0..<N*N where g[k] && node[k] < 0 && !seen[k] && deg(k) <= 1 { walk(k,-1) }
  for k in 0..<N*N where g[k] && node[k] >= 0 { for d in nb { let x = k%N+d.0, y = k/N+d.1; if at(x,y), node[y*N+x] < 0, !seen[y*N+x] { walk(y*N+x,node[k]) } } }
  var loops: [[P2]] = []; for k in 0..<N*N where g[k] && node[k] < 0 && !seen[k] { let n0 = es.count; walk(k,-1); if es.count > n0 { loops.append(es.removeLast().p) } }
  func L(_ p: [P2]) -> Double { zip(p,p.dropFirst()).reduce(0) { $0+dst($1.0,$1.1) } }
  // 细化留下的小毛刺去掉
  es.removeAll { ($0.a < 0) != ($0.b < 0) && L($0.p) < thick*0.95 }
  // 交叉处：两两对得最直的接成一笔，剩下的到这儿为止
  for n in 0..<nc.count { while true { var best = (0.55,-1,-1,false,false); func out(_ e: Ed,_ atB: Bool) -> P2 { let q = atB ? e.p.reversed() : e.p; let m = q[min(q.count-1,max(3,Int(thick*1.3)))]; let d = max(1e-6,dst(q[0],m)); return pt((m.x-q[0].x)/d,(m.y-q[0].y)/d) }
      var ends: [(Int,Bool)] = []; for i in es.indices { if es[i].a == n { ends.append((i,false)) }; if es[i].b == n { ends.append((i,true)) } }; for u in 0..<ends.count { for v in (u+1)..<max(u+1,ends.count) where ends[u].0 != ends[v].0 { let a = out(es[ends[u].0],ends[u].1), b = out(es[ends[v].0],ends[v].1); let s = -(a.x*b.x+a.y*b.y); if s > best.0 { best = (s,ends[u].0,ends[v].0,ends[u].1,ends[v].1) } } }
      if best.1 < 0 { break }; let A = es[best.1], B = es[best.2]; let pa = best.3 ? A.p : A.p.reversed(), pb = best.4 ? B.p.reversed() : B.p; let e = Ed(a: best.3 ? A.a : A.b,b: best.4 ? B.a : B.b,p: pa+pb.dropFirst()); es.remove(at: max(best.1,best.2)); es.remove(at: min(best.1,best.2)); es.append(e.a == n && e.b == n ? Ed(a: -2,b: -2,p: e.p) : e) } }
  var o: [Tube] = []; for e in es { var p = resamp(e.p.map { pt($0.x*2,$0.y*2) },6); p = smth(p,smooth,false); if p.count < 2 { continue }; if e.a == -2 { o.append(Tube(p,true)); continue }
    // 细化会吃掉一点笔头，自由的那头补回来；顶在别的笔画上的那头让开一点
    func ex(_ q: inout [P2],_ d: Double) { let m = q[min(3,q.count-1)], a = q[0]; let l = max(1e-6,dst(m,a)); if d > 0 { q.insert(pt(a.x+(a.x-m.x)/l*d,a.y+(a.y-m.y)/l*d),at: 0) } else { var c = -d; while q.count > 2 && c > 0 { let s = dst(q[0],q[1]); if s > c { let u = c/s; q[0] = pt(q[0].x+(q[1].x-q[0].x)*u,q[0].y+(q[1].y-q[0].y)*u); break }; c -= s; q.removeFirst() } } }
    ex(&p,e.a < 0 ? thick*0.40 : -trim); p.reverse(); ex(&p,e.b < 0 ? thick*0.40 : -trim); p.reverse(); o.append(Tube(dirFix(p))) }
  for l in loops { o.append(Tube(smth(resamp(l.map { pt($0.x*2,$0.y*2) },6),smooth,true),true)) }
  return sortT(o) }
/// 双线管：沿着外轮廓走一圈。off 往外推多少（负的往里）
public func tubeEdge(_ path: CGPath,off: Double = 0,smooth: Int = 3) -> [Tube] { var p = path.normalized(using: .winding); if off > 0 { p = fat(p,off) } else if off < 0 { p = p.subtracting(p.copy(strokingWithWidth: -off*2,lineCap: .round,lineJoin: .round,miterLimit: 2)) }
  var o: [Tube] = [], cur: [P2] = []; func add(_ f: (Double) -> P2,_ n: Int) { for i in 1...n { cur.append(f(Double(i)/Double(n))) } }; func done() { if cur.count > 8 { var q = resamp(cur,6); if dst(q[0],q.last!) < 4 { q.removeLast() }; q = smth(q,smooth,true)
      // 从左上角起，顺时针
      var s = 0, bk = 1e18; for (i,a) in q.enumerated() { let k = -a.y+0.8*a.x; if k < bk { bk = k; s = i } }; q = Array(q[s...]+q[..<s]); var ar = 0.0; for i in q.indices { let a = q[i], b = q[(i+1)%q.count]; ar += a.x*b.y-a.y*b.x }; if ar > 0 { q = [q[0]]+q.dropFirst().reversed() }; if zip(q,q.dropFirst()).reduce(0,{ $0+dst($1.0,$1.1) }) > 60 { o.append(Tube(q,true)) } }; cur = [] }
  p.applyWithBlock { e in let q = e.pointee.points; switch e.pointee.type { case .moveToPoint: done(); cur = [q[0]]; case .addLineToPoint: let a = cur.last!, b = q[0]; add({ u in pt(a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u) },max(1,Int(dst(a,b)/4))); case .addQuadCurveToPoint: let a = cur.last!, b = q[0], c = q[1]; add({ u in let v = 1-u; return pt(v*v*a.x+2*v*u*b.x+u*u*c.x,v*v*a.y+2*v*u*b.y+u*u*c.y) },12); case .addCurveToPoint: let a = cur.last!, b = q[0], c = q[1], d = q[2]; add({ u in let v = 1-u; let A = v*v*v, B = 3*v*v*u, C = 3*v*u*u, D = u*u*u; return pt(A*a.x+B*b.x+C*c.x+D*d.x,A*a.y+B*b.y+C*c.y+D*d.y) },16); case .closeSubpath: if let f = cur.first, dst(f,cur.last!) > 1 { let a = cur.last!; add({ u in pt(a.x+(f.x-a.x)*u,a.y+(f.y-a.y)*u) },max(1,Int(dst(a,f)/4))) }; default: break } }; done(); return sortT(o) }
func mixC(_ a: Int,_ b: Int,_ u: Double) -> Int { func c(_ s: Int) -> Int { Int((Double(a >> s & 255)*(1-u)+Double(b >> s & 255)*u).rounded()) << s }; return c(16)+c(8)+c(0) }
/// 画三张。w 管径；glow 柔晕多宽（管径的几倍，字小、笔画密就调小）；caps 要不要管头和支架；ov 前后两笔重叠多少（0 一笔接一笔，1 全部一起走）；guide 自己给笔顺：一笔一串点（画布坐标，粗略就行），每段管子跟着离它最近的那一笔走，不给就按管子自己的先后
public func neon(_ dir: String,_ n: String,_ ts: [Tube],_ col: Int,w: Double = 40,glow: Double = 1.0,caps: Bool = true,ov: Double = 0,offImg: Bool = true,guide: [[P2]]? = nil) { let white = 0xFFFFFF; func cut(_ p: [P2],_ a: Double) -> [P2] { func c1(_ p: [P2]) -> [P2] { var q = p, c = a; while q.count > 2 && c > 0 { let s = dst(q[0],q[1]); if s > c { let u = c/s; q[0] = pt(q[0].x+(q[1].x-q[0].x)*u,q[0].y+(q[1].y-q[0].y)*u); break }; c -= s; q.removeFirst() }; return q }; return c1(c1(p).reversed()).reversed() }
  func lenT(_ t: Tube) -> Double { zip(t.p,t.p.dropFirst()).reduce(0.0) { $0+dst($1.0,$1.1) } }; func capL(_ t: Tube) -> Double { min(w*0.9,lenT(t)*0.13) } /* 管头多长，短笔画就短一点 */
  let lit = ts.map { $0.closed || !caps ? $0 : Tube(cut($0.p,capL($0)+w*0.05)) }
  if offImg { let A = Art(); let c = A.c
    c.saveGState(); c.setShadow(offset: CGSize(width: w*0.30,height: -w*0.42),blur: w*0.55,color: rgb(0x05040C,0.55)); c.beginTransparencyLayer(auxiliaryInfo: nil); for t in ts { A.line(pathOf(t),rgb(0x747E90),w) }; c.endTransparencyLayer(); c.restoreGState()
    if caps { for t in ts { let p = resamp(t.p,6); let m = max(1,Int((Double(p.count)*6/260).rounded())); for j in 0..<m { let i = min(p.count-2,max(1,Int((Double(j)+0.5)/Double(m)*Double(p.count)))); let a = p[i-1], b = p[i+1]; let l = max(1e-6,dst(a,b)); let nx = -(b.y-a.y)/l*w*0.82, ny = (b.x-a.x)/l*w*0.82; let q = CGMutablePath(); q.move(to: pt(p[i].x-nx,p[i].y-ny)); q.addLine(to: pt(p[i].x+nx,p[i].y+ny)); A.line(q,rgb(0x23222C),w*0.26) } } }
    for t in ts { for (k,cl) in [(1.0,0x7C8698),(0.82,0xA9B2C0),(0.62,0xCCD3DC),(0.40,0xE6EAEF)] { A.line(pathOf(t),rgb(cl),w*k) }; c.saveGState(); c.translateBy(x: -w*0.17,y: w*0.17); A.line(pathOf(t),rgb(0xFFFFFF,0.85),w*0.13); c.restoreGState() }
    if caps { for t in ts where !t.closed { for q in [t.p,t.p.reversed()] { let a = q[0]; var i = 1; while i < q.count-1 && dst(a,q[i]) < capL(t) { i += 1 }; let s = CGMutablePath(); s.move(to: a); s.addLine(to: q[i]); A.line(s,rgb(0x17161E),w*1.10); let l = max(1e-6,dst(a,q[i])); let m = pt(a.x+(q[i].x-a.x)*0.9,a.y+(q[i].y-a.y)*0.9), nx = -(q[i].y-a.y)/l*w*0.5, ny = (q[i].x-a.x)/l*w*0.5; let r = CGMutablePath(); r.move(to: pt(m.x-nx,m.y-ny)); r.addLine(to: pt(m.x+nx,m.y+ny)); A.line(r,rgb(0x6C6A78),w*0.20) } } }
    A.save(dir,n+"_off") }
  do { let A = Art(); let c = A.c; let g = CGMutablePath(); for t in lit { g.addPath(pathOf(t)) }
    // 柔晕：用影子的模糊来做，只留影子
    for (b,a) in [(1.7*glow,0.42),(0.75*glow,0.55)] { c.saveGState(); c.setShadow(offset: CGSize(width: 3000,height: 0),blur: w*b,color: rgb(col,a)); c.translateBy(x: -3000,y: 0); A.line(g,rgb(col),w*0.9); c.restoreGState() }
    let K = 7; for k in 0...K { let u = Double(k)/Double(K); A.line(g,rgb(mixC(col,white,min(0.94,pow(u,1.5)*1.05))),w*(1-0.66*u)) }
    A.save(dir,n+"_on") }
  // 光走的先后：每个像素跟着最近的那一段管子
  do { let N = 512; var s: [(Float,Float,Float)] = []; let lit = guide.map { $0.map { Tube($0) } } ?? lit; let ls = lit.map { t in zip(t.p,t.p.dropFirst()).reduce(0.0) { $0+dst($1.0,$1.1) }+(t.closed ? dst(t.p[0],t.p.last!) : 0) }; let tot = max(1,ls.reduce(0,+)); var acc = 0.0; for (k,t) in lit.enumerated() { let q = resamp(t.closed ? t.p+[t.p[0]] : t.p,5); let st0 = acc/tot*(1-ov), sp = ls[k]/tot*(1-ov)+ov; for (i,a) in q.enumerated() { s.append((Float(a.x/2),Float(a.y/2),Float(st0+sp*Double(i)/Double(max(1,q.count-1))))) }; acc += ls[k] }
    var px = [UInt8](repeating: 0,count: N*N*4); px.withUnsafeMutableBufferPointer { b in for y in 0..<N { for x in 0..<N { let X = Float(x)+0.5, Y = Float(N-1-y)+0.5; var d: Float = 1e12, v: Float = 0; for q in s { let e = (q.0-X)*(q.0-X)+(q.1-Y)*(q.1-Y); if e < d { d = e; v = q.2 } }; let k = (y*N+x)*4, u = UInt8(max(0,min(255,v*255+0.5))); b[k] = u; b[k+1] = u; b[k+2] = u; b[k+3] = 255 } } }
    let im = px.withUnsafeMutableBytes { CGContext(data: $0.baseAddress,width: N,height: N,bitsPerComponent: 8,bytesPerRow: N*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()! }; let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: dir+"/"+n+"_on@ord.png") as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,im,nil); if !CGImageDestinationFinalize(d) { print("没存上 \(n)") } } }
#if NEON
@main struct Neon { static func main() { let a = CommandLine.arguments; if a.count < 5 { print("用法：neon 出图目录 名字 字 颜色hex [font=…] [size=760] [w=40] [mode=line|edge] [fat=0] [dy=0] [glow=1]"); return }; var o: [String:String] = [:]; for s in a.dropFirst(5) { let q = s.split(separator: "=",maxSplits: 1).map(String.init); if q.count == 2 { o[q[0]] = q[1] } }; func d(_ k: String,_ v: Double) -> Double { o[k].flatMap(Double.init) ?? v }
    let e = o["mode"] == "edge"; let w = d("w",40); let g = glyph(a[3],font(o["font"] ?? "HiraMaruProN-W4",d("size",760)),pt(512,512+d("dy",0))); neon(a[1],a[2],e ? tubeEdge(g,off: d("fat",0)) : tubeLine(d("fat",0) > 0 ? fat(g,d("fat",0)) : g,trim: w*1.05),Int(a[4],radix: 16) ?? 0x7FE3F0,w: w,glow: d("glow",1)); print("好了 \(a[2])_off \(a[2])_on") } }
#endif
