import Foundation
import simd
import ImageIO
import CoreGraphics
import UniformTypeIdentifiers
// 人物底模 → 体素体，颜色直接取自贴图：chibatex 模型.glb 输出.cv --n 全高格数 [--pal 色数] [--jpg 预览.png] [--yaw 度] [--sat 饱和] [--lift 提亮]
// 每格的颜色是落在这一格里的贴图采样按面积平均（线性空间），再做一遍很轻的邻里平滑去脏点；--palf 的材质号只拿来拆件，不改颜色。
// .cvt：Int32 格数、Int32 版本 −2、Float 全高格数，再逐格 Int16 x y z、UInt8 材质号、UInt8 离外皮几层（0 是外皮）、UInt8 r g b。坐标同 .cv
typealias V3 = SIMD3<Float>
setvbuf(stdout,nil,_IONBF,0)
var A = Array(CommandLine.arguments.dropFirst())
func opt(_ k: String) -> String? { guard let i = A.firstIndex(of: k), i+1 < A.count else { return nil }; let v = A[i+1]; A.removeSubrange(i...i+1); return v }
let DX = Int(opt("--dx") ?? "0")!, DZ = Int(opt("--dz") ?? "0")! // 整体挪几格：尾巴把包围盒的中心带偏时，用它把左右对称的中线挪回 x = 0
let PF = opt("--palf"), LW = Float(opt("--lw") ?? "0.55")!, CRV = Float(opt("--crease") ?? "1")!; let NH = Int(opt("--n") ?? "100")!, PAL = Int(opt("--pal") ?? "28")!, jpg = opt("--jpg"), YAW = Float(opt("--yaw") ?? "0")!, SAT = Float(opt("--sat") ?? "1")!, LIFT = Float(opt("--lift") ?? "1")!, PX = Int(opt("--px") ?? "8")!
let d = try! Data(contentsOf: URL(fileURLWithPath: A[0]),options: .mappedIfSafe); func u32(_ o: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o,as: UInt32.self) }) }
guard d.count > 20, u32(0) == 0x46546C67 else { print("不是 GLB"); exit(1) }
let jl = u32(12), J = try! JSONSerialization.jsonObject(with: d.subdata(in: 20..<(20+jl))) as! [String: Any], BO = 20+jl+8
func arr(_ k: String) -> [[String: Any]] { J[k] as? [[String: Any]] ?? [] }
let acc = arr("accessors"), bv = arr("bufferViews"), ms = arr("meshes"), mats = arr("materials"), texs = arr("textures"), imgs = arr("images")
func view(_ a: Int) -> (Int,Int,Int,Int) { let q = acc[a], v = bv[q["bufferView"] as! Int]; let ct = q["componentType"] as! Int; let nc = ["SCALAR": 1,"VEC2": 2,"VEC3": 3,"VEC4": 4][q["type"] as! String]!; let cs = [5121: 1,5123: 2,5125: 4,5126: 4][ct]!; return (BO+(v["byteOffset"] as? Int ?? 0)+(q["byteOffset"] as? Int ?? 0),v["byteStride"] as? Int ?? nc*cs,q["count"] as! Int,ct) }
struct Img { var w = 1, h = 1; var px: [UInt8] = [150,150,150,255] }
func image(_ i: Int) -> Img { guard i >= 0, let b = imgs[i]["bufferView"] as? Int else { return Img() }; let v = bv[b]; let o = BO+(v["byteOffset"] as? Int ?? 0); let data = d.subdata(in: o..<(o+(v["byteLength"] as! Int)))
  guard let s = CGImageSourceCreateWithData(data as CFData,nil), let c = CGImageSourceCreateThumbnailAtIndex(s,0,[kCGImageSourceCreateThumbnailFromImageAlways: true,kCGImageSourceThumbnailMaxPixelSize: 8192,kCGImageSourceCreateThumbnailWithTransform: false] as CFDictionary) else { return Img() }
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
struct S { var id: Int32, c: UInt32, w: Float }
@inline(__always) func un(_ c: UInt32) -> V3 { V3(Float(c & 255),Float(c >> 8 & 255),Float(c >> 16 & 255))/255 }
var nrm = [V3](repeating: .zero,count: N); var smp: [S] = []; smp.reserveCapacity(24_000_000); var tot = [Float](repeating: 0,count: 32768)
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
        nrm[id] += c/ar*w; let tc = tone(V3(Float(tex[o]),Float(tex[o+1]),Float(tex[o+2]))/255); let kc = key(tc); tot[kc] += w; smp.append(S(id: Int32(id),c: UInt32(tc.x*255+0.5)|UInt32(tc.y*255+0.5)<<8|UInt32(tc.z*255+0.5)<<16,w: w)) } } } } } } } }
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
let NM = (mid.max() ?? 0)+1; h = [Float](repeating: 0,count: NM); var hl = h; var Lm = [Float](repeating: 0,count: N); var RGB = [V3](repeating: .zero,count: N)
var ln = [Float](repeating: 0,count: 256); for i in 0..<256 { ln[i] = lin(Float(i)/255) }; func gam(_ x: Float) -> Float { x <= 0.0031308 ? x*12.92 : 1.055*pow(x,1/2.4)-0.055 }
while i < smp.count { let id = smp[i].id; for j in h.indices { h[j] = 0; hl[j] = 0 }; var W: Float = 0; let i0 = i; var A3 = V3.zero; while i < smp.count && smp[i].id == id { let rc = smp[i].c; A3 += V3(ln[Int(rc & 255)],ln[Int(rc >> 8 & 255)],ln[Int(rc >> 16 & 255)])*smp[i].w; let c = key(un(rc)), r = own[c], w = smp[i].w*gain[r]; h[mid[r]] += w; hl[mid[r]] += w*lut[c].x; W += smp[i].w; i += 1 }; if W < 0.12 { continue }; RGB[Int(id)] = V3(gam(A3.x/W),gam(A3.y/W),gam(A3.z/W)); let b = h.indices.max { h[$0] < h[$1] }!; grid[Int(id)] = Int16(b)+1; do { // 格里深浅分明（细线穿过）：深的占三成以上就取深的那边，不然取浅的那边，线不发糊
    var mn: Float = 9, mx: Float = -9; for j in i0..<i { let l = lut[key(un(smp[j].c))].x; mn = min(mn,l); mx = max(mx,l) }; if mx-mn > 0.16 { let th = (mn+mx)/2; var D = V3.zero, B = D, wd: Float = 0, wb: Float = 0; for j in i0..<i { let rc = smp[j].c, w = smp[j].w; let v = V3(ln[Int(rc & 255)],ln[Int(rc >> 8 & 255)],ln[Int(rc >> 16 & 255)])*w; if lut[key(un(rc))].x < th { D += v; wd += w } else { B += v; wb += w } }; let v = wd >= 0.30*(wd+wb) ? D/wd : B/wb; RGB[Int(id)] = V3(gam(v.x),gam(v.y),gam(v.z)) } }; Lm[Int(id)] = hl[b]/h[b] }
smp = []; do { var q = [V3](repeating: .zero,count: NM); for (r,m) in mid.enumerated().reversed() { q[m] = rgb[r] }; rgb = q }
// 外面漫水；里面填实
var out = [Bool](repeating: false,count: N); var st = [0]; out[0] = true; let nb = [1,-1,nx,-nx,nx*ny,-nx*ny]
while let g = st.popLast() { let x = g%nx, y = g/nx%ny, z = g/(nx*ny); for (j,dn) in nb.enumerated() { if (j == 0 && x == nx-1) || (j == 1 && x == 0) || (j == 2 && y == ny-1) || (j == 3 && y == 0) || (j == 4 && z == nz-1) || (j == 5 && z == 0) { continue }; let q = g+dn; if !out[q] && grid[q] == 0 { out[q] = true; st.append(q) } } }
// 一格深的小坑填平（六面里四面以上是实的），颜色取邻格平均
for _ in 0..<3 { var ch: [Int] = []; for g in nx*ny..<(N-nx*ny) where out[g] { var c = 0; for dn in nb where !out[g+dn] { c += 1 }; if c >= 4 { ch.append(g) } }; for g in ch { out[g] = false; var a = V3.zero, w: Float = 0, b: Int16 = 0; for dn in nb where grid[g+dn] > 0 { a += RGB[g+dn]; w += 1; b = grid[g+dn]; nrm[g] += nrm[g+dn] }; if w > 0 { RGB[g] = a/w; grid[g] = b } } }
var skin = [Bool](repeating: false,count: N); var fr: [Int] = []
for g in 0..<N where !out[g] { for dn in nb where g+dn >= 0 && g+dn < N && out[g+dn] { skin[g] = true }; if skin[g] && grid[g] != 0 { fr.append(g) } }
// 外皮上的零星杂色：十八邻里没有同色就随大流
for _ in 0..<2 { var ch: [(Int,Int16)] = []; for g in fr { var cnt: [Int16: Int] = [:]; for dz in -1...1 { for dy in -1...1 { for dx in -1...1 where abs(dx)+abs(dy)+abs(dz) > 0 && abs(dx)+abs(dy)+abs(dz) < 3 { let q = g+dx+nx*(dy+ny*dz); if q >= 0 && q < N && skin[q] && grid[q] > 0 { cnt[grid[q],default: 0] += 1 } } } }; if cnt[grid[g],default: 0] <= 1, let b = cnt.max(by: { $0.value < $1.value }), b.value > 3 { ch.append((g,b.key)) } }; for (g,c) in ch { grid[g] = c } }
var filled = [Bool](repeating: false,count: N); for g in fr { filled[g] = true }; var dep = [UInt8](repeating: 255,count: N); for g in fr { dep[g] = 0 }
// 很轻的平滑：只和颜色相近的邻格平均；四周没有一格相近的算脏点，换成邻里的中间色
do { var nw = RGB; for g in fr { let c = lab(RGB[g]); var a = RGB[g]*2, w: Float = 2, near = 0; var L: [(Float,V3)] = []; for dz in -1...1 { for dy in -1...1 { for dx in -1...1 where dx != 0 || dy != 0 || dz != 0 { let q = g+dx+nx*(dy+ny*dz); if q >= 0 && q < N && skin[q] && grid[q] > 0 { let e = lab(RGB[q]); L.append((e.x,RGB[q])); let m = length(e-c); if m < 0.055 { near += 1; let k: Float = abs(dx)+abs(dy)+abs(dz) == 1 ? 0.7 : 0.35; a += RGB[q]*k; w += k } } } } }; if near == 0 && L.count > 4 { L.sort { $0.0 < $1.0 }; nw[g] = L[L.count/2].1 } else { nw[g] = a/w } }; RGB = nw }
// 底模上的褶、缝、发丝沟：看邻格的平均法线是收拢还是散开，收拢（凹）的压深一点，散开（凸棱）的略提亮。只动深浅，不动颜色归属
if CRV > 0 { var nw = RGB; for g in fr { let l = length(nrm[g]); nrm[g] = l > 0 ? nrm[g]/l : .zero }; for g in fr { let a = nrm[g]; var k: Float = 0, w: Float = 0; for dz in -2...2 { for dy in -2...2 { for dx in -2...2 where dx*dx+dy*dy+dz*dz <= 6 && (dx != 0 || dy != 0 || dz != 0) { let q = g+dx+nx*(dy+ny*dz); if q >= 0 && q < N && skin[q] && grid[q] > 0 { let e = V3(Float(dx),Float(dy),Float(dz)), l = length(e); k += dot(nrm[q]-a,e/l)/l; w += 1/l } } } }; if w < 1 { continue }; k /= w; func st(_ a: Float,_ b: Float,_ x: Float) -> Float { let t = max(0,min(1,(x-a)/(b-a))); return t*t*(3-2*t) }
    let dk = st(0.035,0.32,-k)*CRV, up = st(0.16,0.55,k)*CRV; let c = simd_clamp(RGB[g],V3(repeating: 0.002),V3(repeating: 1)); let e = 1+0.85*dk-0.14*up; nw[g] = V3(pow(c.x,e),pow(c.y,e),pow(c.z,e))*(1-0.26*dk) }; RGB = nw }
var layer = fr; var lv = 0; while !layer.isEmpty { lv += 1; var nx2: [Int] = []; for g in layer { for dn in nb { let q = g+dn; if q >= 0 && q < N && !out[q] && !filled[q] { filled[q] = true; grid[q] = grid[g]; RGB[q] = RGB[g]; dep[q] = UInt8(min(254,lv)); nx2.append(q) } } }; layer = nx2 }
let LAY = Int(opt("--layers") ?? "10")!; var o = Data(); var cells = 0; var body = Data(); func b8(_ x: Float) -> UInt8 { UInt8(max(0,min(255,x*255+0.5))) }
for g in 0..<N where !out[g] && grid[g] > 0 && Int(dep[g]) <= LAY { var q = [Int16(g%nx-nx/2+DX),Int16(g/nx%ny-PD),Int16(g/(nx*ny)-nz/2+DZ)]; body.append(Data(bytes: &q,count: 6)); body.append(contentsOf: [UInt8(grid[g]-1),dep[g],b8(RGB[g].x),b8(RGB[g].y),b8(RGB[g].z)]); cells += 1 }
var hd = [Int32(cells),Int32(-2)]; o.append(Data(bytes: &hd,count: 8)); var fh = Float(NH); o.append(Data(bytes: &fh,count: 4)); o.append(body); try! o.write(to: URL(fileURLWithPath: A[1]))
print("存 \(cells) 格，外皮 \(fr.count) 格")
// 平面预览（贴图原色）：正、左、背、右，格缝略暗
if let jp = jpg { let gw = max(nx,nz), W = gw*4*PX, H = ny*PX; var px = [UInt8](repeating: 236,count: W*H*4)
  for v in 0..<4 { let wide = v%2 == 0 ? nx : nz, deep = v%2 == 0 ? nz : nx; for y in 0..<ny { for u in 0..<wide { for dd in 0..<deep {
    let (x,z): (Int,Int) = v == 0 ? (u,nz-1-dd) : v == 1 ? (nx-1-dd,nz-1-u) : v == 2 ? (nx-1-u,dd) : (dd,u) // 左视：看她的右侧，脸朝画面左
    let g = x+nx*(y+ny*z); if out[g] || grid[g] <= 0 { continue }; let c = RGB[g]; let sh = 1-0.25*Float(dd)/Float(deep)
    for b in 0..<PX { for a in 0..<PX { let e: Float = PX > 3 && (a == 0 || b == 0) ? 0.93 : 1; let q = ((ny-1-y)*PX+b)*W*4+((v*gw+(gw-wide)/2+u)*PX+a)*4; let f = simd_clamp(c*sh*e,.zero,V3(repeating: 1))*255; px[q] = UInt8(f.x); px[q+1] = UInt8(f.y); px[q+2] = UInt8(f.z); px[q+3] = 255 } }; break } } } }
  let im = px.withUnsafeMutableBytes { CGContext(data: $0.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.makeImage()! }
  let ds = CGImageDestinationCreateWithURL(URL(fileURLWithPath: jp) as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(ds,im,nil); CGImageDestinationFinalize(ds) }
