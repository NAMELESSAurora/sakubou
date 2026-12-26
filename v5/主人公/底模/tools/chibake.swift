import Foundation
import simd
import ImageIO
import CoreGraphics
import UniformTypeIdentifiers
// 人物底模 → 实心体素体：chibake 模型.glb 输出.cv --n 全高格数 [--pal 色数] [--jpg 预览.png] [--yaw 度] [--sat 饱和] [--lift 提亮]
// 每格取“占面积最大的那种颜色”，不取平均；里面填实，颜色跟最近的外皮；去掉零星杂色。
// --palf 色板.txt：每行 r g b [面积倍数] [材质号]，# 后是说明，几行可以归到同一个材质；给了它就只在这些颜色里选（明暗差别看得轻，色相看得重）
// .cv：Int32 格数、Int32 色数、色表 float3×色数，再逐格 Int16 x y z、UInt8 材质号、UInt8 细部明暗（0 是里面，128 是平均，只留发丝衣褶这种小起伏，大片明暗已去掉）。x 以身体中线为 0，y 从脚底 0 起，z 以身体中线为 0，脸朝 +z
typealias V3 = SIMD3<Float>
setvbuf(stdout,nil,_IONBF,0)
var A = Array(CommandLine.arguments.dropFirst())
func opt(_ k: String) -> String? { guard let i = A.firstIndex(of: k), i+1 < A.count else { return nil }; let v = A[i+1]; A.removeSubrange(i...i+1); return v }
let PF = opt("--palf"), LW = Float(opt("--lw") ?? "0.55")!; let NH = Int(opt("--n") ?? "100")!, PAL = Int(opt("--pal") ?? "28")!, jpg = opt("--jpg"), YAW = Float(opt("--yaw") ?? "0")!, SAT = Float(opt("--sat") ?? "1")!, LIFT = Float(opt("--lift") ?? "1")!, PX = Int(opt("--px") ?? "8")!
let d = try! Data(contentsOf: URL(fileURLWithPath: A[0]),options: .mappedIfSafe); func u32(_ o: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o,as: UInt32.self) }) }
guard d.count > 20, u32(0) == 0x46546C67 else { print("不是 GLB"); exit(1) }
let jl = u32(12), J = try! JSONSerialization.jsonObject(with: d.subdata(in: 20..<(20+jl))) as! [String: Any], BO = 20+jl+8
func arr(_ k: String) -> [[String: Any]] { J[k] as? [[String: Any]] ?? [] }
let acc = arr("accessors"), bv = arr("bufferViews"), ms = arr("meshes"), mats = arr("materials"), texs = arr("textures"), imgs = arr("images")
func view(_ a: Int) -> (Int,Int,Int,Int) { let q = acc[a], v = bv[q["bufferView"] as! Int]; let ct = q["componentType"] as! Int; let nc = ["SCALAR": 1,"VEC2": 2,"VEC3": 3,"VEC4": 4][q["type"] as! String]!; let cs = [5121: 1,5123: 2,5125: 4,5126: 4][ct]!; return (BO+(v["byteOffset"] as? Int ?? 0)+(q["byteOffset"] as? Int ?? 0),v["byteStride"] as? Int ?? nc*cs,q["count"] as! Int,ct) }
struct Img { var w = 1, h = 1; var px: [UInt8] = [150,150,150,255] }
func image(_ i: Int) -> Img { guard i >= 0, let b = imgs[i]["bufferView"] as? Int else { return Img() }; let v = bv[b]; let o = BO+(v["byteOffset"] as? Int ?? 0); let data = d.subdata(in: o..<(o+(v["byteLength"] as! Int)))
  guard let s = CGImageSourceCreateWithData(data as CFData,nil), let c = CGImageSourceCreateThumbnailAtIndex(s,0,[kCGImageSourceCreateThumbnailFromImageAlways: true,kCGImageSourceThumbnailMaxPixelSize: 4096,kCGImageSourceCreateThumbnailWithTransform: false] as CFDictionary) else { return Img() }
  var r = Img(w: c.width,h: c.height,px: [UInt8](repeating: 0,count: c.width*c.height*4)); r.px.withUnsafeMutableBytes { p in CGContext(data: p.baseAddress,width: r.w,height: r.h,bitsPerComponent: 8,bytesPerRow: r.w*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.draw(c,in: CGRect(x: 0,y: 0,width: c.width,height: c.height)) }; return r }
let ca = cos(YAW * .pi/180), sa = sin(YAW * .pi/180); func rot(_ p: V3) -> V3 { V3(p.x*ca+p.z*sa,p.y,-p.x*sa+p.z*ca) }
var lo = V3(repeating: 1e9), hi = V3(repeating: -1e9); var tris = 0
for m in ms { for p in m["primitives"] as? [[String: Any]] ?? [] { guard let a = (p["attributes"] as? [String: Int])?["POSITION"] else { continue }; let (o,s,n,_) = view(a); d.withUnsafeBytes { r in for i in 0..<n { let f = (r.baseAddress!+o+i*s).loadUnaligned(as: (Float,Float,Float).self); let v = rot(V3(f.0,f.1,f.2)); lo = min(lo,v); hi = max(hi,v) } }; if let ia = p["indices"] as? Int { tris += view(ia).2/3 } } }
let k = Float(NH)/(hi.y-lo.y), org = V3((lo.x+hi.x)/2,lo.y,(lo.z+hi.z)/2), half = (hi-lo)*k/2; let PD = 3
let nx = Int(ceil(half.x))*2+PD*2, ny = NH+PD*2, nz = Int(ceil(half.z))*2+PD*2; let off = V3(Float(nx)/2,Float(PD),Float(nz)/2); let N = nx*ny*nz
print("三角面 \(tris)；格 \(nx)×\(ny)×\(nz)；原尺寸 \(hi-lo)")
// Lab
func lin(_ x: Float) -> Float { x <= 0.04045 ? x/12.92 : pow((x+0.055)/1.055,2.4) }
func lab(_ c: V3) -> V3 { let l = V3(lin(c.x),lin(c.y),lin(c.z)); let a = 0.4122*l.x+0.5363*l.y+0.0515*l.z, b = 0.2119*l.x+0.6807*l.y+0.1074*l.z, e = 0.0883*l.x+0.2817*l.y+0.63*l.z; let q = V3(cbrt(a),cbrt(b),cbrt(e)); return V3(0.2105*q.x+0.7936*q.y-0.0041*q.z,1.978*q.x-2.4286*q.y+0.4506*q.z,0.0259*q.x+0.7828*q.y-0.8087*q.z) }
var lut = [V3](repeating: .zero,count: 32768); for i in 0..<32768 { lut[i] = lab(V3(Float(i & 31),Float(i >> 5 & 31),Float(i >> 10))/31) }
@inline(__always) func key(_ c: V3) -> Int { Int(c.x*31+0.5) | Int(c.y*31+0.5) << 5 | Int(c.z*31+0.5) << 10 }
func tone(_ c: V3) -> V3 { let g = dot(c,V3(0.3,0.59,0.11)); return simd_clamp((V3(repeating: g)+(c-V3(repeating: g))*SAT)*LIFT,.zero,V3(repeating: 1)) }
// 采样：每格记下各色（15 位）面积
struct S { var id: Int32, c: UInt16, w: Float }
var smp: [S] = []; smp.reserveCapacity(24_000_000); var tot = [Float](repeating: 0,count: 32768)
for m in ms { for pr in m["primitives"] as? [[String: Any]] ?? [] { let at = pr["attributes"] as! [String: Int]; guard let pa = at["POSITION"], let ia = pr["indices"] as? Int else { continue }
  var ti = -1; if let mi = pr["material"] as? Int, let pbr = mats[mi]["pbrMetallicRoughness"] as? [String: Any], let bt = pbr["baseColorTexture"] as? [String: Any], let x = bt["index"] as? Int { ti = texs[x]["source"] as? Int ?? ((texs[x]["extensions"] as? [String: Any])?.values.compactMap { ($0 as? [String: Any])?["source"] as? Int }.first ?? -1) }
  let im = image(ti); let (po,ps,_,_) = view(pa), (io,is_,ic,ict) = view(ia); let uvv = at["TEXCOORD_0"].map { view($0) }
  d.withUnsafeBytes { r in let b = r.baseAddress!; im.px.withUnsafeBufferPointer { tex in
    func idx(_ i: Int) -> Int { ict == 5123 ? Int((b+io+i*is_).loadUnaligned(as: UInt16.self)) : Int((b+io+i*is_).loadUnaligned(as: UInt32.self)) }
    func P(_ i: Int) -> V3 { let f = (b+po+i*ps).loadUnaligned(as: (Float,Float,Float).self); return (rot(V3(f.0,f.1,f.2))-org)*k+off }
    func UV(_ i: Int) -> SIMD2<Float> { guard let u = uvv else { return .zero }; return (b+u.0+i*u.1).loadUnaligned(as: SIMD2<Float>.self) }
    for t in 0..<ic/3 { let i0 = idx(t*3), i1 = idx(t*3+1), i2 = idx(t*3+2); let a = P(i0), e1 = P(i1)-a, e2 = P(i2)-a; let c = cross(e1,e2), ar = length(c); if ar < 1e-10 { continue }; let ua = UV(i0), u1 = UV(i1)-ua, u2 = UV(i2)-ua
      let q = max(1,Int(ceil(max(length(e1),length(e2),length(e2-e1))/0.4))); let w = ar/Float(q*q), inn = c/ar*0.2
      for x in 0..<q { for y in 0..<(q-x) { for z in 0..<(x+y < q-1 ? 2 : 1) { let s = (Float(x)+(z == 0 ? 0.333 : 0.667))/Float(q), v = (Float(y)+(z == 0 ? 0.333 : 0.667))/Float(q); let p = a+e1*s+e2*v-inn
        let id = min(nx-1,max(0,Int(p.x)))+nx*(min(ny-1,max(0,Int(p.y)))+ny*min(nz-1,max(0,Int(p.z)))); let uv = ua+u1*s+u2*v; let o = (min(im.h-1,max(0,Int((uv.y-floor(uv.y))*Float(im.h))))*im.w+min(im.w-1,max(0,Int((uv.x-floor(uv.x))*Float(im.w)))))*4
        let kc = key(tone(V3(Float(tex[o]),Float(tex[o+1]),Float(tex[o+2]))/255)); tot[kc] += w; smp.append(S(id: Int32(id),c: UInt16(kc),w: w)) } } } } } } } }
print("采样 \(smp.count/1_000_000)M")
// 色板：按面积的 k-means（面积开方，免得大块底色吃掉小色）
let used = (0..<32768).filter { tot[$0] > 0 }; let wt = used.map { sqrt(tot[$0]) }; var cen: [V3] = [lut[used[wt.indices.max { wt[$0] < wt[$1] }!]]]
while cen.count < min(PAL,used.count) { var bi = 0, bd: Float = -1; for (i,u) in used.enumerated() { var m = Float.infinity; for c in cen { m = min(m,length_squared(lut[u]-c)) }; let s = m*wt[i]; if s > bd { bd = s; bi = i } }; cen.append(lut[used[bi]]) }
var own = [Int](repeating: 0,count: 32768); var rgb = [V3](repeating: .zero,count: cen.count); var gain = [Float](repeating: 1,count: cen.count); var mid = [Int](0..<max(cen.count,1))
for _ in 0..<24 { var sum = [V3](repeating: .zero,count: cen.count), sw = [Float](repeating: 0,count: cen.count); rgb = sum; for (i,u) in used.enumerated() { var m = Float.infinity, b = 0; for (j,c) in cen.enumerated() { let q = length_squared(lut[u]-c); if q < m { m = q; b = j } }; own[u] = b; sum[b] += lut[u]*wt[i]; sw[b] += wt[i]; rgb[b] += V3(Float(u & 31),Float(u >> 5 & 31),Float(u >> 10))/31*wt[i] }; for j in cen.indices where sw[j] > 0 { cen[j] = sum[j]/sw[j]; rgb[j] /= sw[j] } }
if let p = PF { rgb = []; gain = []; mid = []; for l in try! String(contentsOfFile: p,encoding: .utf8).split(separator: "\n") { let w = l.split(separator: "#",omittingEmptySubsequences: false)[0].split(separator: " ").compactMap { Float($0) }; if w.count >= 3 { rgb.append(V3(w[0],w[1],w[2])/255); gain.append(w.count > 3 ? w[3] : 1); mid.append(w.count > 4 ? Int(w[4]) : mid.count) } }; cen = rgb.map(lab); let W = V3(LW,1,1); for u in used { var m = Float.infinity, b = 0; for (j,c) in cen.enumerated() { let q = length_squared((lut[u]-c)*W); if q < m { m = q; b = j } }; own[u] = b } }
// 每格的主色
var grid = [Int16](repeating: 0,count: N) // 0 空，色号+1；负 = 外面
smp.sort { $0.id < $1.id }; var i = 0; var h = [Float](repeating: 0,count: cen.count)
let NM = (mid.max() ?? 0)+1; h = [Float](repeating: 0,count: NM); var hl = h; var Lm = [Float](repeating: 0,count: N)
while i < smp.count { let id = smp[i].id; for j in h.indices { h[j] = 0; hl[j] = 0 }; var W: Float = 0; while i < smp.count && smp[i].id == id { let c = Int(smp[i].c), r = own[c], w = smp[i].w*gain[r]; h[mid[r]] += w; hl[mid[r]] += w*lut[c].x; W += smp[i].w; i += 1 }; if W < 0.12 { continue }; let b = h.indices.max { h[$0] < h[$1] }!; grid[Int(id)] = Int16(b)+1; Lm[Int(id)] = hl[b]/h[b] }
smp = []; do { var q = [V3](repeating: .zero,count: NM); for (r,m) in mid.enumerated().reversed() { q[m] = rgb[r] }; rgb = q }
// 外面漫水；里面填实
var out = [Bool](repeating: false,count: N); var st = [0]; out[0] = true; let nb = [1,-1,nx,-nx,nx*ny,-nx*ny]
while let g = st.popLast() { let x = g%nx, y = g/nx%ny, z = g/(nx*ny); for (j,dn) in nb.enumerated() { if (j == 0 && x == nx-1) || (j == 1 && x == 0) || (j == 2 && y == ny-1) || (j == 3 && y == 0) || (j == 4 && z == nz-1) || (j == 5 && z == 0) { continue }; let q = g+dn; if !out[q] && grid[q] == 0 { out[q] = true; st.append(q) } } }
var skin = [Bool](repeating: false,count: N); var fr: [Int] = []
for g in 0..<N where !out[g] { for dn in nb where g+dn >= 0 && g+dn < N && out[g+dn] { skin[g] = true }; if skin[g] && grid[g] != 0 { fr.append(g) } }
// 外皮上的零星杂色：十八邻里没有同色就随大流
for _ in 0..<2 { var ch: [(Int,Int16)] = []; for g in fr { var cnt: [Int16: Int] = [:]; for dz in -1...1 { for dy in -1...1 { for dx in -1...1 where abs(dx)+abs(dy)+abs(dz) > 0 && abs(dx)+abs(dy)+abs(dz) < 3 { let q = g+dx+nx*(dy+ny*dz); if q >= 0 && q < N && skin[q] && grid[q] > 0 { cnt[grid[q],default: 0] += 1 } } } }; if cnt[grid[g],default: 0] <= 1, let b = cnt.max(by: { $0.value < $1.value }), b.value > 3 { ch.append((g,b.key)) } }; for (g,c) in ch { grid[g] = c } }
var filled = [Bool](repeating: false,count: N); for g in fr { filled[g] = true }; var layer = fr; while !layer.isEmpty { var nx2: [Int] = []; for g in layer { for dn in nb { let q = g+dn; if q >= 0 && q < N && !out[q] && !filled[q] { filled[q] = true; grid[q] = grid[g]; nx2.append(q) } } }; layer = nx2 }
// 细部明暗：减去周围同材质的平均
var sh8 = [UInt8](repeating: 128,count: N); for g in fr where Lm[g] > 0 { var a: Float = 0, n: Float = 0; let x = g%nx, y = g/nx%ny, z = g/(nx*ny); for dz in -5...5 { for dy in -5...5 { for dx in -5...5 { let X = x+dx, Y = y+dy, Z = z+dz; if X < 0 || Y < 0 || Z < 0 || X >= nx || Y >= ny || Z >= nz { continue }; let q = X+nx*(Y+ny*Z); if skin[q] && grid[q] == grid[g] && Lm[q] > 0 { a += Lm[q]; n += 1 } } } }; sh8[g] = UInt8(min(255,max(1,128+(Lm[g]-a/n)*900))) }
var o = Data(); var cells = 0; var body = Data()
for g in 0..<N where !out[g] && grid[g] > 0 { var q = [Int16(g%nx-nx/2),Int16(g/nx%ny-PD),Int16(g/(nx*ny)-nz/2)]; body.append(Data(bytes: &q,count: 6)); body.append(UInt8(grid[g]-1)); body.append(skin[g] ? sh8[g] : 0); cells += 1 }
var hd = [Int32(cells),Int32(rgb.count)]; o.append(Data(bytes: &hd,count: 8)); for c in rgb { var f = [c.x,c.y,c.z]; o.append(Data(bytes: &f,count: 12)) }; o.append(body); try! o.write(to: URL(fileURLWithPath: A[1]))
print("实心 \(cells) 格，外皮 \(fr.count) 格，材质 \(rgb.count)"); for (j,c) in rgb.enumerated() { let n = fr.reduce(0) { $0+(grid[$1] == Int16(j+1) ? 1 : 0) }; print(String(format: "%2d  %3d,%3d,%3d  %d",j,Int(c.x*255),Int(c.y*255),Int(c.z*255),n)) }
// 平面预览（材质原色加细部明暗）：正、左、背、右，格缝略暗
if let jp = jpg { let gw = max(nx,nz), W = gw*4*PX, H = ny*PX; var px = [UInt8](repeating: 236,count: W*H*4)
  for v in 0..<4 { let wide = v%2 == 0 ? nx : nz, deep = v%2 == 0 ? nz : nx; for y in 0..<ny { for u in 0..<wide { for dd in 0..<deep {
    let (x,z): (Int,Int) = v == 0 ? (u,nz-1-dd) : v == 1 ? (nx-1-dd,nz-1-u) : v == 2 ? (nx-1-u,dd) : (dd,u) // 左视：看她的右侧，脸朝画面左
    let g = x+nx*(y+ny*z); if out[g] || grid[g] <= 0 { continue }; let c = rgb[Int(grid[g])-1]; let sh = 1-0.42*Float(dd)/Float(deep)
    for b in 0..<PX { for a in 0..<PX { let e: Float = a == 0 || b == 0 ? 0.93 : 1; let q = ((ny-1-y)*PX+b)*W*4+((v*gw+(gw-wide)/2+u)*PX+a)*4; let f = simd_clamp(c*sh*e*(1+(Float(sh8[g])-128)/128*0.22),.zero,V3(repeating: 1))*255; px[q] = UInt8(f.x); px[q+1] = UInt8(f.y); px[q+2] = UInt8(f.z); px[q+3] = 255 } }; break } } } }
  let im = px.withUnsafeMutableBytes { CGContext(data: $0.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.makeImage()! }
  let ds = CGImageDestinationCreateWithURL(URL(fileURLWithPath: jp) as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(ds,im,nil); CGImageDestinationFinalize(ds) }
