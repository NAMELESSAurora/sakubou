import AppKit
import ImageIO
import UniformTypeIdentifiers
// laykey 原图 出目录 键r g b 层1 层2 …（从后到前）。看得见的像素用原图，挡住的用拆层图，再往里延伸一圈
typealias V3f = (Float,Float,Float)
let EV = ProcessInfo.processInfo.environment; let glassOn = EV["GLASS"] != nil, glassL = Int(EV["GLASS"] ?? "-1")!; setvbuf(stdout,nil,_IOLBF,0); let a = CommandLine.arguments; let W = 1664, H = 2432, MW = 1824; let cs = CGColorSpace(name: CGColorSpace.sRGB)!; let bi = CGImageAlphaInfo.premultipliedLast.rawValue
func load(_ p: String,_ w: Int,_ h: Int) -> [UInt8] { let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL,nil)!; let im = CGImageSourceCreateImageAtIndex(s,0,nil)!; var d = [UInt8](repeating: 0,count: w*h*4); d.withUnsafeMutableBytes { let c = CGContext(data: $0.baseAddress,width: w,height: h,bitsPerComponent: 8,bytesPerRow: w*4,space: cs,bitmapInfo: bi)!; c.interpolationQuality = .high; c.draw(im,in: CGRect(x: 0,y: 0,width: w,height: h)) }; return d }
let ext = Int16(EV["EXT"] ?? "46")!; var O = load(a[1],W,H); if let q = EV["FRINGE"], let R = Int(q) { // 贴着透明处的一圈白边去掉
  var near = [Bool](repeating: false,count: W*H); for y in 0..<H { var c = -99; for x in 0..<W { if O[(y*W+x)*4+3] < 60 { c = x }; if x-c <= R { near[y*W+x] = true } }; c = 9999; for x in stride(from: W-1,through: 0,by: -1) { if O[(y*W+x)*4+3] < 60 { c = x }; if c-x <= R { near[y*W+x] = true } } }
  for x in 0..<W { var c = -99; for y in 0..<H { if O[(y*W+x)*4+3] < 60 { c = y }; if y-c <= R { near[y*W+x] = true } }; c = 9999; for y in stride(from: H-1,through: 0,by: -1) { if O[(y*W+x)*4+3] < 60 { c = y }; if c-y <= R { near[y*W+x] = true } } }
  for i in 0..<W*H where near[i] && O[i*4+3] > 0 { let A = Int(O[i*4+3]); let m = min(Int(O[i*4]),min(Int(O[i*4+1]),Int(O[i*4+2])))*255/A; if m > 205 && A > 60 { for n in 0..<4 { O[i*4+n] = 0 } } } }
let key = [Float(a[3])!,Float(a[4])!,Float(a[5])!].map { $0*255 }; let fs = Array(a[6...]); let N = fs.count; let ox = (MW-W)/2
var col = [[UInt8]](), msk = [[Bool]]()
let alphaMode = EV["ALPHA"] != nil
func place(_ f: String) -> [UInt8] { let sc = Float(H)/Float(EV["CANVASH"] ?? "2336")!; let im = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: f) as CFURL,nil)!,0,nil)!; let w = Int((Float(im.width)*sc).rounded()), h = Int((Float(im.height)*sc).rounded()); let p = load(f,w,h)
  var pts = [(Int,Int)](); for y in stride(from: 1,to: h-1,by: 5) { for x in stride(from: 1,to: w-1,by: 5) where p[(y*w+x)*4+3] > 235 { pts.append((x,y)) } }; let k = max(1,pts.count/2500); pts = pts.enumerated().filter { $0.offset%k == 0 }.map { $0.element }
  func er(_ dx: Int,_ dy: Int,_ lim: Float) -> Float { var e: Float = 0; for (n,(x,y)) in pts.enumerated() { let X = x+dx-(MW-W)/2, Y = y+dy; if X < 0 || Y < 0 || X >= W || Y >= H { e += 200 } else { let i = (y*w+x)*4, j = (Y*W+X)*4; e += O[j+3] < 200 ? 200 : min(200,abs(Float(p[i])-Float(O[j]))+abs(Float(p[i+1])-Float(O[j+1]))+abs(Float(p[i+2])-Float(O[j+2]))) }; if n & 63 == 63 && e > lim { return 1e9 } }; return e }
  // 整包下载的层本来就是整张画布，位置不动
  let full = abs(w-MW) < 6 && abs(h-H) < 6
  var b = (Float(1e9),0,0); if full { b = (er(0,0,1e12),0,0) } else { for dy in stride(from: -8,through: H-h+8,by: 8) { for dx in stride(from: -8,through: MW-w+8,by: 8) { let e = er(dx,dy,b.0); if e < b.0 { b = (e,dx,dy) } } }; }; for st in full ? [1] : [4,2,1] { let c = b; for u in -2...2 { for v in -2...2 { let e = er(c.1+u*st,c.2+v*st,b.0); if e < b.0 { b = (e,c.1+u*st,c.2+v*st) } } } }
  print((f as NSString).lastPathComponent,"\(w)×\(h) 放在",b.1,b.2,"差",b.0/Float(max(1,pts.count)),"点",pts.count)
  var m = [UInt8](repeating: 0,count: MW*H*4); for i in 0..<MW*H { for n in 0..<3 { m[i*4+n] = UInt8(key[n]) }; m[i*4+3] = 255 }
  for y in 0..<h { for x in 0..<w { let i = (y*w+x)*4; if p[i+3] < (glassOn ? 30 : 110) { continue }; let X = x+b.1, Y = y+b.2; if X < 0 || Y < 0 || X >= MW || Y >= H { continue }; let j = (Y*MW+X)*4; for n in 0..<3 { m[j+n] = UInt8(min(255,Int(p[i+n])*255/Int(p[i+3]))) } } }; return m }
for f in fs { let m = alphaMode ? place(f) : load(f,MW,H); var c = [UInt8](repeating: 0,count: W*H*4), k = [Bool](repeating: false,count: W*H)
  // 量错位：缩放和平移一起量，先粗后细
  func on(_ x: Int,_ y: Int) -> Bool { let i = (y*MW+x)*4; let r = Float(m[i])-key[0], g = Float(m[i+1])-key[1], b = Float(m[i+2])-key[2]; return (r*r+g*g+b*b).squareRoot() > 105 }
  var pts = [(Int,Int)](); var cx: Float = 0, cy: Float = 0; for y in stride(from: 6,to: H-6,by: 11) { for x in stride(from: 6,to: MW-6,by: 11) where on(x,y) && on(x-5,y) && on(x+5,y) && on(x,y-5) && on(x,y+5) { pts.append((x,y)); cx += Float(x); cy += Float(y) } }; cx /= Float(max(1,pts.count)); cy /= Float(max(1,pts.count)); if pts.count > 4000 { let k = pts.count/4000+1; pts = pts.enumerated().filter { $0.offset%k == 0 }.map { $0.element } }
  func er(_ s: Float,_ dx: Float,_ dy: Float) -> Float { var e: Float = 0; for (x,y) in pts { let X = Int(cx+(Float(x)-cx)*s+dx)-ox, Y = Int(cy+(Float(y)-cy)*s+dy); if X < 0 || X >= W || Y < 0 || Y >= H { e += 200; continue }; let i = (y*MW+x)*4, j = (Y*W+X)*4; if O[j+3] < 200 { e += 200; continue }; e += min(200,abs(Float(m[i])-Float(O[j]))+abs(Float(m[i+1])-Float(O[j+1]))+abs(Float(m[i+2])-Float(O[j+2]))) }; return e/Float(max(1,pts.count)) }
  let zero = er(1,0,0); var best = (zero,Float(1),Float(0),Float(0)); let wide = EV["WIDE"] != nil
  func scan(_ ss: Float,_ sn: Int,_ d: Float,_ dn: Int) { let c = best; for a in -sn...sn { for u in -dn...dn { for v in -dn...dn { let q = (c.1+Float(a)*ss,c.2+Float(u)*d,c.3+Float(v)*d); let e = er(q.0,q.1,q.2); if e < best.0 { best = (e,q.0,q.1,q.2) } } } } }
  if wide && !alphaMode { scan(0.025,6,10,12); scan(0.008,3,4,3); scan(0.003,2,1.5,3) }; if !alphaMode { scan(0.002,wide ? 1 : 0,1,2) }
  print((f as NSString).lastPathComponent,"点",pts.count,"原位差",zero,"缩放",best.1,"平移",best.2,best.3,"差",best.0)
  for y in 0..<H { for x in 0..<W { let sx = Int(((Float(x+ox)-best.2-cx)/best.1+cx).rounded()), sy = Int(((Float(y)-best.3-cy)/best.1+cy).rounded()); if sx < 0 || sx >= MW || sy < 0 || sy >= H { continue }; if on(sx,sy) { let i = (sy*MW+sx)*4, j = y*W+x; k[j] = true; c[j*4] = m[i]; c[j*4+1] = m[i+1]; c[j*4+2] = m[i+2]; c[j*4+3] = 255 } } }
  // 键色边：往里收 2 像素，免得带蓝边
  var e = k; for y in 2..<H-2 { for x in 2..<W-2 where k[y*W+x] { if !k[y*W+x-2] || !k[y*W+x+2] || !k[(y-2)*W+x] || !k[(y+2)*W+x] { e[y*W+x] = false } } }; col.append(c); msk.append(e) }
// 每个看得见的像素归给最前面的那一层，没人认领的归最近的
var lab = [Int8](repeating: -1,count: W*H); var q = [Int](); for i in 0..<W*H where O[i*4+3] > 8 { for l in stride(from: N-1,through: 0,by: -1) where msk[l][i] { lab[i] = Int8(l); q.append(i); break } }
// 颜色对不上的，看看后面哪层对得上，就归给它；再用小邻域投票去掉零碎
if EV["WIDE"] != nil { func bl(_ B: [UInt8],_ i: Int,_ n: Int) -> Int { let x = min(W-4,max(3,i%W)), y = min(H-4,max(3,i/W)); var s = 0; for (u,v) in [(0,0),(3,0),(-3,0),(0,3),(0,-3)] { s += Int(B[((y+v)*W+x+u)*4+n]) }; return s/5 }
  func df(_ l: Int,_ i: Int) -> Int { (0..<3).reduce(0) { $0+abs(bl(col[l],i,$1)-bl(O,i,$1)) } }
  for i in q { let l0 = Int(lab[i]); let d0 = df(l0,i); if d0 < 60 { continue }; var b = (d0-45,l0); for l in 0..<l0 where msk[l][i] { let d = df(l,i); if d < b.0 { b = (d,l) } }; lab[i] = Int8(b.1) }
  for _ in 0..<3 { var L2 = lab; for y in 10..<H-10 { for x in 10..<W-10 { let i = y*W+x; if lab[i] < 0 { continue }; let v0 = lab[i]; if lab[i-10] == v0 && lab[i+10] == v0 && lab[i-10*W] == v0 && lab[i+10*W] == v0 { continue }; var n = [Int](repeating: 0,count: N); for dy in stride(from: -10,through: 10,by: 5) { for dx in stride(from: -10,through: 10,by: 5) { let v = lab[i+dy*W+dx]; if v >= 0 { n[Int(v)] += 1 } } }; var bi = Int(v0); for l in 0..<N where n[l] > n[bi]+1 { bi = l }; L2[i] = Int8(bi) } }; lab = L2 } }
if EV["BACK1"] != nil { for i in q where lab[i] == 1 && msk[0][i] { func df(_ l: Int) -> Int { abs(Int(col[l][i*4])-Int(O[i*4]))+abs(Int(col[l][i*4+1])-Int(O[i*4+1]))+abs(Int(col[l][i*4+2])-Int(O[i*4+2])) }; if i/W > 900 && df(0) < 70 { lab[i] = 0 } }
  // 去掉零碎：小邻域里多数归谁就归谁
  var L2 = lab; for y in 8..<H-8 { for x in 8..<W-8 { let i = y*W+x; if lab[i] == 0 || lab[i] == 1 { var a = 0, b = 0; for dy in stride(from: -8,through: 8,by: 4) { for dx in stride(from: -8,through: 8,by: 4) { let v = lab[i+dy*W+dx]; if v == 0 { a += 1 } else if v == 1 { b += 1 } } }; L2[i] = a > b ? 0 : 1 } } }; lab = L2 }
if let g = EV["GLASS"], let gl = Int(g) { for i in 0..<W*H where O[i*4+3] > 8 && O[i*4+3] < 235 { if msk[gl][i] || lab[i] < 0 { let y = i/W; if y < 1100 { if lab[i] < 0 { q.append(i) }; lab[i] = Int8(gl) } } } }
let glow = Int(EV["GLOW"] ?? "-1")!; var gd = [Int32](repeating: 0,count: W*H); let seen = q.count; var h = 0; while h < q.count { let i = q[h]; h += 1; let x = i%W, y = i/W; for (dx,dy) in [(1,0),(-1,0),(0,1),(0,-1)] { let X = x+dx, Y = y+dy; if X < 0 || Y < 0 || X >= W || Y >= H { continue }; let j = Y*W+X; if lab[j] < 0 && O[j*4+3] > 8 { gd[j] = gd[i]+1; lab[j] = glow >= 0 && gd[j] > 5 && O[j*4+3] < 210 && Int(O[j*4])*255 > 175*Int(O[j*4+3]) ? Int8(glow) : lab[i]; q.append(j) } } }
print("认领",seen,"补认",q.count-seen); try? FileManager.default.createDirectory(atPath: a[2],withIntermediateDirectories: true)
for l in 0..<N { var o = [UInt8](repeating: 0,count: W*H*4); var dist = [Int16](repeating: -1,count: W*H); var qq = [Int]()
  for i in 0..<W*H { if Int(lab[i]) == l { for n in 0..<4 { o[i*4+n] = O[i*4+n] }; dist[i] = 0; if O[i*4+3] > 230 { qq.append(i) } } else if Int(lab[i]) > l && msk[l][i] { for n in 0..<4 { o[i*4+n] = col[l][i*4+n] }; dist[i] = 0; qq.append(i) } }
  // 先求离边多远，再从离边 11 像素以里的颜色往外铺，越过墨线，只铺到被前面挡住的 34 像素
  var inn = [Int16](repeating: 0,count: W*H); for y in 1..<H { for x in 1..<W { let i = y*W+x; if dist[i] == 0 { inn[i] = min(30,min(inn[i-1],inn[i-W])+1) } } }; for y in stride(from: H-2,through: 0,by: -1) { for x in stride(from: W-2,through: 0,by: -1) { let i = y*W+x; if inn[i] > 0 { inn[i] = min(inn[i],min(inn[i+1],inn[i+W])+1) } } }
  var fc = o, fd = [Int16](repeating: -1,count: W*H); var q2 = [Int](); for i in 0..<W*H where inn[i] == 11 { fd[i] = 0; q2.append(i) }
  var p = 0; while p < q2.count { let i = q2[p]; p += 1; if fd[i] >= (glassL == l ? 4 : ext) { continue }; let x = i%W, y = i/W; for (dx,dy) in [(1,0),(-1,0),(0,1),(0,-1)] { let X = x+dx, Y = y+dy; if X < 0 || Y < 0 || X >= W || Y >= H { continue }; let j = Y*W+X; if fd[j] < 0 && inn[j] < 11 && (dist[j] == 0 || Int(lab[j]) > l) { fd[j] = fd[i]+1; for n in 0..<4 { fc[j*4+n] = fc[i*4+n] }; q2.append(j); if dist[j] != 0 { for n in 0..<3 { o[j*4+n] = fc[j*4+n] }; o[j*4+3] = 255 } } } }
  // 挡住的部分里，拆层图自带的蓝边和墨边也用里面的颜色盖掉
  for i in 0..<W*H where Int(lab[i]) > l && dist[i] == 0 && inn[i] < 5 && fd[i] >= 0 { for n in 0..<3 { o[i*4+n] = fc[i*4+n] } }
  // GLASS=层号：透明的伞，挡住的部分去掉底色，换成淡淡的青白，半透明
  if let g = EV["GLASS"], Int(g) == l { for i in 0..<W*H where Int(lab[i]) != l && o[i*4+3] > 0 { let L = (0.3*Float(o[i*4])+0.35*Float(o[i*4+1])+0.35*Float(o[i*4+2]))/255; let a: Float = 0.34+0.4*L; let c = V3f(0.62+0.38*L,0.70+0.30*L,0.80+0.20*L); o[i*4] = UInt8(c.0*a*255); o[i*4+1] = UInt8(c.1*a*255); o[i*4+2] = UInt8(c.2*a*255); o[i*4+3] = UInt8(a*255) } }
  o.withUnsafeMutableBytes { let c = CGContext(data: $0.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: bi)!; let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: "\(a[2])/\(l).png") as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,nil); CGImageDestinationFinalize(d) } }
