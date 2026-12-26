import Foundation
import CoreGraphics
import CoreText
import simd
// 按体素排的构件：每根格子、每条竹篾都是整数个小方块，靠前后错开的层次说话
extension Mesh {
  /// 整数格坐标的长方体 [a,b)
  func vb(_ a: SIMD3<Int>, _ b: SIMD3<Int>, _ m: Mat) { let v = vxs; let lo = V3(Float(a.x),Float(a.y),Float(a.z))*v, hi = V3(Float(b.x),Float(b.y),Float(b.z))*v; box((lo+hi)/2,hi-lo,m) }
  func latticeV(_ x0: Float,_ x1: Float,_ y0: Float,_ y1: Float,_ z: Float,_ bar: Float,_ pitch: Float,_ dep: Float,_ rails: [Float],_ kiri: Int,_ kh: Float,_ m: Mat,_ frame: Float) { let v = vxs; func I(_ f: Float) -> Int { Int((f/v).rounded()) }
    let X0 = I(x0), X1 = I(x1), Y0 = I(y0), Y1 = I(y1), Z = I(z); let b = max(1,I(bar)), p = max(b+1,I(pitch)), d = max(1,I(dep)); let n = max(1,(X1-X0-b)/p); let off = (X1-X0-b-n*p)/2
    for i in 0...n { let x = X0+off+i*p; let par = kiri == 0 || i%(kiri+1) == 0; let top = par ? Y1 : Y0+Int(Float(Y1-Y0)*kh); vb([x,Y0,Z-d/2],[x+b,top,Z-d/2+d+(par && kiri > 0 ? 1 : 0)],m) }
    for r in rails { let y = Y0+Int(Float(Y1-Y0)*r), h = max(1,I(0.028)); vb([X0,y,Z-d/2-1],[X1,y+h,Z-d/2+max(1,d-1)],m) }
    if frame > 0 { let f = max(1,I(frame)); for (a,c) in [(Y0-f,Y0),(Y1,Y1+f)] { vb([X0-1,a,Z-d/2-1],[X1+1,c,Z-d/2+d+1],m) }; for (a,c) in [(X0-f,X0),(X1,X1+f)] { vb([a,Y0-f,Z-d/2-1],[c,Y1+f,Z-d/2+d],m) } } }
  /// 驹寄：屋脚的矮木栅。直棂三格宽、两格缝，方柱戴铜帽，上下两道横木，顶上一条斜压板
  func inuyaraiV(_ x0: Float,_ x1: Float,_ h: Float,_ out: Float) { let v = vxs; func I(_ f: Float) -> Int { Int((f/v).rounded()) }; let X0 = I(x0), X1 = I(x1), Z = I(out), H = I(h), b = max(1,I(0.030)), p = b+max(1,I(0.022)); var x = X0+b; var k = 0
    while x+b <= X1 { vb([x,I(0.05),Z],[x+b,H-(k%2 == 0 ? 0 : max(1,I(0.012))),Z+max(1,I(0.022))],.woodLight); x += p; k += 1 }
    for y in [Float(0.10),h*0.72] { vb([X0,I(y),Z-max(1,I(0.02))],[X1,I(y)+max(2,I(0.040)),Z],.woodDark); vb([X0,I(y)+1,Z+max(1,I(0.022))],[X1,I(y)+max(2,I(0.030)),Z+max(1,I(0.022))+1],.woodDark) }
    let n = max(2,Int((x1-x0)/0.95)); for i in 0...n { let c = X0+(X1-X0)*i/n, q = max(2,I(0.036)); vb([c-q,0,Z-q],[c+q,H+I(0.05),Z+q],.woodDark); vb([c-q-1,H+I(0.05),Z-q-1],[c+q+1,H+I(0.05)+max(1,I(0.022)),Z+q+1],.copper); vb([c-q-1,0,Z-q-1],[c+q+1,max(2,I(0.05)),Z+q+1],.bank) }
    for j in 0..<4 { let d = I(out*(1-Float(j)/4)); vb([X0,H+j*max(1,I(0.012)),max(1,d-I(out/4))],[X1,H+j*max(1,I(0.012))+max(1,I(0.014)),d],.woodDark) } }
  /// 竹帘：两格竹篾一格缝，缝后面垫深色；四道编绳、上下压条、两端垂红穗
  func sudareV(_ x0: Float,_ x1: Float,_ yTop: Float,_ len: Float,_ z: Float) { let v = vxs; func I(_ f: Float) -> Int { Int((f/v).rounded()) }
    let X0 = I(x0), X1 = I(x1), Y1 = I(yTop), Y0 = I(yTop-len), Z = I(z); let sl = max(1,I(0.018)), p = sl+1; vb([X0,Y0,Z-1],[X1,Y1,Z],.lacquerBlack); var y = Y1-sl; while y > Y0 { vb([X0,y,Z],[X1,y+sl,Z+1],.bamboo); y -= p }
    let w = X1-X0; for k in 0..<4 { let x = X0+w*(2*k+1)/8; vb([x,Y0,Z+1],[x+max(1,I(0.010)),Y1,Z+2],.woodDark) }; let t = max(1,I(0.030)); vb([X0-1,Y0-t,Z-1],[X1+1,Y0,Z+2],.woodDark); vb([X0-1,Y1,Z-1],[X1+1,Y1+t,Z+2],.woodDark)
    for x in [X0+w/8,X0+w*7/8] { let q = max(1,I(0.012)), h = I(0.16), hd = max(1,I(0.03)); vb([x,Y0-t-hd,Z+1],[x+q,Y0-t,Z+1+q],.gold); vb([x-q,Y0-t-hd-h/3,Z+1],[x+2*q,Y0-t-hd,Z+1+2*q],.vermilion); vb([x,Y0-t-h,Z+1],[x+q,Y0-t-hd-h/3,Z+1+q],.vermilion) } }
}
/// 每种材质自己的小起伏：返回要往外垒几格、换成什么材质。iu、iv 是面上的格坐标，nu、nv 是这块面的格数
@inline(__always) func hh(_ a: Int, _ b: Int, _ c: Int = 0) -> Float { var h = UInt64(bitPattern: Int64(a &* 73856093 ^ b &* 19349663 ^ c &* 83492791)) &* 0x9E3779B97F4A7C15; h ^= h >> 29; h = h &* 0xBF58476D1CE4E5B9; h ^= h >> 32; return Float(h & 0xFFFFFF)/16777216 }
func layer(_ mt: UInt32, _ iu: Int, _ iv: Int, _ nu: Int, _ nv: Int, _ s: Float, _ key: Int, _ up: Float, _ vv: Bool) -> (Int, UInt32) { func I(_ f: Float) -> Int { max(1,Int((f/s).rounded())) }; let W = Float(nu)*s, L = Float(nv)*s; let ev = min(iv,nv-1-iv), eu = min(iu,nu-1-iu)
  switch mt {
  case 1,2: if up > 0.5 { return (0,mt) }
    if W > 0.30 && L > 0.45 { // 板壁：竖板留缝，横撑压住，交点钉头
      let pw = max(5,I(0.115)); let c = iu/pw, j = iu%pw; if j == 0 { return (0,mt) }; let k = max(12,I(0.92)); let r = (iv+k/3)%k, bt = max(2,I(0.036)); if r < bt { let nail = abs(j*2-pw) <= 1 && abs(r*2-bt+1) <= 1; return nail ? (3,34) : (2,mt) }; return ((hh(c,key) > 0.80 ? 0 : 1)+(hh(iu,iv/9,key) > 0.985 ? 1 : 0),mt) }
    if W > 0.075 && L > 0.7 { // 柱、梁：两端铜包头，包头边再压一道
      let e = max(3,I(0.075)); if ev < e { return (ev == e-1 || ev == 0 ? 2 : 1, ev == e-1 ? 34 : 19) } }; return (0,mt)
  case 3,4: if abs(up) > 0.5 || min(W,L) < 0.55 || max(W,L) < 1.9 { return (0,mt) } // 真壁：灰泥墙露出木柱和横贯
    let a = vv ? iu : iv, b = vv ? iv : iu, nb = vv ? nv : nu; let k = I(0.96), pw = max(2,I(0.075)); if a%k < pw { return (2,1) }; let y = nb-1-b; if y%I(1.30) >= I(0.62) && y%I(1.30) < I(0.62)+max(2,I(0.060)) { return (2,1) }; let pf = vn(Float(a)*s*2.3+Float(key%97),Float(b)*s*2.3)*0.86+hh(a/3,b/3,key)*0.14; return (pf > 0.70 ? 0 : 1,mt)
  case 20: if min(W,L) > 0.40 { let e = min(ev,eu); let f = max(2,I(0.028)); if e < f { return (1,mt) }; let a = vv ? iv : iu, na = vv ? nv : nu; let q = Float(a)/Float(na); if q > 0.10 && q < 0.34 && min(e,eu) > f+3 { return (a%4 < 2 ? 1 : 0,mt) }; return (0,mt) } // 大面：压边、下段百叶
    if W > 0.05 && L > 0.45 { let e = max(3,I(0.070)); if ev < e { return (ev == e-1 || ev == 0 ? 2 : 1,30) }; let m2 = abs(iv*2-nv); if L > 1.2 && m2 < e { return (m2 < 2 ? 2 : 1,30) } }; return (0,mt)
  case 7: if W < 0.35 || L < 0.12 { return (0,mt) } // 石垣：错缝石块，边角磨圆，缝里长苔
    let a = up > 0.5 ? iu : vv ? iv : iu, b = up > 0.5 ? iv : vv ? iu : iv; let rh = max(6,I(0.27)), rw = max(10,I(0.50)); let r = a/rh, y = a%rh; let x0 = b+Int(hh(r,key)*Float(rw)); let c = x0/rw, x = x0%rw; let d = min(min(x,rw-x),min(y,rh-y)); let ms = hh(b/max(2,I(0.03)),a/max(2,I(0.03)),key+5), mz = hh((b+3)/max(4,I(0.16)),a/max(4,I(0.16)),key+9); if d == 0 || y == 0 || x == 0 { return ms > 0.72 && mz > 0.5 ? (2,24) : (0,mt) }; let bs = hh(r,c,key) > 0.55 ? 1 : 0; if d <= 2 && mz > 0.66 && ms > 0.45 { return (2+bs,24) }; if d == 1 { return (1,mt) }; return (2+bs,mt)
  case 6: let fine = s < 0.014; let rh = max(8,I(0.30)), rw = max(14,I(0.52)); let r = iv/rh, y = iv%rh; let rq = Int(Float(rw)*(0.72+0.85*hh(r,5))); let x0 = iu+Int(hh(r,3)*Float(rq)); let c = x0/rq, x = x0%rq; let mz = vn(Float(iu)*s*2.6,Float(iv)*s*2.6+7); let jm = hh(iu/3,iv/3,2); if x == 0 || y == 0 { return mz > 0.60 && jm > 0.35 ? (1,24) : (0,mt) }; let corner = min(x,rq-x)+min(y,rh-y); let chip = hh(r,c*2+(x > rq/2 ? 1 : 0),y > rh/2 ? 11 : 12) > 0.80 ? 8 : 2; if fine && corner <= chip { return (0,mt) }; return (fine && hh(r,c,4) > 0.80 ? 2 : 1,mt)
  case 24: if up < 0.5 { return (0,mt) }; let a = hh(iu/3,iv/3,key), b = hh(iu/9,iv/9,key+1); return ((a > 0.45 ? 1 : 0)+(a > 0.80 && b > 0.35 ? 1 : 0)+(hh(iu,iv,key) > 0.95 ? 1 : 0),mt) // 苔：一簇一簇
  case 19: if W > 0.35 && L > 0.35 { return (iu%max(6,I(0.24)) == 0 ? 2 : iv%max(8,I(0.60)) == 0 ? 1 : 0,mt) }; return (0,mt)
  case 30: if up > 0.5 { return (0,mt) }; if W > 0.5 && L > 0.5 { let k = max(8,I(0.42)); return (iu%k == 0 || iv%k == 0 ? 0 : 1,mt) }; return (0,mt)
  default: return (0,mt) } }

/// 看不见的部分不拆体素：正屋后半截、离檐口半米以外的瓦面去掉，另放一个粗的挡光盒
func trimHouse(_ m: Mesh, _ s: MSpec) -> (Mesh, Mesh) { let o = Mesh(); o.lights = m.lights; var top: Float = 0; for v in m.vtx { top = max(top,v.py) }; let zc: Float = -2.7
  for t in 0..<m.triCount { let i = [m.idx[t*3],m.idx[t*3+1],m.idx[t*3+2]]; let P = i.map { V3(m.vtx[Int($0)].px,m.vtx[Int($0)].py,m.vtx[Int($0)].pz) }; let c = (P[0]+P[1]+P[2])/3; let zm = max(P[0].z,max(P[1].z,P[2].z)); if zm < zc { continue }; let mt = m.mat[t]; if mt == 5 || mt == 37 { if c.y > 3.6 && c.z < 0.45 && abs(c.x) < s.w/2-0.35 { continue }; if c.y <= 3.6 && c.z < 0.55 && c.y > 2.95 { continue } }
    for q in i { o.idx.append(UInt32(o.vtx.count)); o.vtx.append(m.vtx[Int(q)]) }; o.mat.append(mt) }
  let b = Mesh(); let sv = vxs; vxs = 0; b.box(V3(0,top*0.42,(zc-s.d)/2),V3(s.w-0.02,top*0.84,s.d+zc),.woodDark); let ey = top-2.4; b.quad(V3(-s.w/2,ey+0.02,0.5),V3(s.w/2,ey+0.02,0.5),V3(s.w/2,ey+2.0,-4.2),V3(-s.w/2,ey+2.0,-4.2),.tile); vxs = sv; return (o,b) }
/// 石板路：每块石板高出缝两格，缺角、磨边、缝里有苔
func paveSlab(_ x0: Float,_ x1: Float,_ z0: Float,_ z1: Float) -> Mesh { let m = Mesh(); let v = vxs; if v <= 0 { m.quad(V3(x0,0,z0),V3(x1,0,z0),V3(x1,0,z1),V3(x0,0,z1),.pave,uv0: V2(x0,-z0)); return m }; func r(_ a: Float) -> Float { (a/v).rounded()*v }; let a = r(x0), b = r(x1), c = r(z0), d = r(z1); let y = -2*v; m.quad(V3(a,y,c),V3(b,y,c),V3(b,y,d),V3(a,y,d),.pave,uv0: .zero); return m }
/// 运河石垣：压顶石、一道凹槽、错缝石块；每隔一段一根系船桩
func canalWall(_ L: Float) -> Mesh { let m = Mesh(); m.box(V3(0,-0.72,-0.20),V3(L,1.16,0.40),.bank); m.box(V3(0,-0.07,-0.14),V3(L,0.14,0.54),.bank); m.box(V3(0,-0.16,0.02),V3(L,0.03,0.05),.woodDark)
  var x = -L/2+1.3; var k = 0; while x < L/2 { m.box(V3(x,0.16,0.02),V3(0.11,0.34,0.11),.woodDark); m.box(V3(x,0.345,0.02),V3(0.14,0.035,0.14),.copper); m.box(V3(x,0.24,0.02),V3(0.13,0.03,0.13),.copper); if k%2 == 0 { for q in 0..<18 { let a = Float(q)/18*2 * .pi; m.box(V3(x+0.62+cos(a)*0.075,-0.42+sin(a)*0.075,0.045),V3(0.020,0.020,0.022),.copper) }; m.box(V3(x+0.62,-0.335,0.035),V3(0.05,0.05,0.05),.copper) }; x += 2.6; k += 1 }; return m }
/// 注连绳：两股稻草拧成，中间粗两头细，沟里露出深色；挂四道纸垂
func shimenawa(_ w: Float,_ r0: Float) -> Mesh { if hq && vxs <= 0 { return ropeHQ(w,r0) }; let m = Mesh(); let v = vxs, n = Int(w/v), R = Int(r0/v)+1; for i in 0..<n { let u = (Float(i)+0.5)/Float(n), x = (u-0.5)*w, r = r0*(0.50+0.50*sin(.pi*u)), y = -0.07*sin(.pi*u)
    for a in -R...R { for b in -R...R { let d = hypot(Float(a),Float(b))*v; if d > r || d < r-3.2*v { continue }; var f = (atan2(Float(a),Float(b))/(2 * .pi)+x/0.105)*2; f -= floor(f); let outer = d > r-1.4*v; if outer && f < 0.24 { continue }; m.box(V3(x,y+Float(a)*v,Float(b)*v),V3(v,v,v),!outer ? .woodDark : f < 0.42 || f > 0.92 ? .woodLight : .plaster) } } }
  for x in [Float(-1.02),-0.34,0.34,1.02] { let y = -0.07*cos(x/w * .pi)-r0*0.8; for j in 0..<4 { m.box(V3(x+(j%2 == 0 ? -0.022 : 0.026)+Float(j)*0.007,y-0.045-Float(j)*0.060,r0*0.6+(j%2 == 0 ? 0 : 0.006)),V3(0.092,0.074,0.014),hq ? .plain : .brocade) }; m.box(V3(x,y-0.004,r0*0.6),V3(0.050,0.030,0.020),.vermilion) }; return m }
/// 门口小物：盛盐、木桶、伞立
func doorBits(_ sd: Int) -> Mesh { let m = Mesh(); for k in 0..<6 { let r = 0.052*(1-Float(k)/6); m.box(V3(-0.32,0.03+Float(k)*0.016,0),V3(r*2,0.018,r*2),.plasterWhite) }; m.box(V3(-0.32,0.012,0),V3(0.15,0.022,0.15),.woodDark)
  for (y,r) in [(Float(0),Float(0.13)),(0.24,0.12)] { m.cyl(V3(0.04,y,-0.02),r*0.92,r,0.22,.woodLight,seg: 20); for q in [Float(0.05),0.17] { m.cyl(V3(0.04,y+q,-0.02),r*1.04,r*1.05,0.022,.copper,seg: 20,caps: false) } }
  m.box(V3(0.40,0.16,0),V3(0.22,0.03,0.22),.woodDark); m.box(V3(0.40,0.42,0),V3(0.22,0.03,0.22),.woodDark); for x in [Float(0.30),0.50] { for z in [Float(-0.10),0.10] { m.box(V3(x,0.23,z),V3(0.022,0.46,0.022),.woodDark) } }
  for (i,(x,z,mt)) in [(Float(0.36),Float(-0.03),Mat.vermilion),(0.44,0.04,.garment)].enumerated() { let a = V3(x,0.04,z), b = V3(x+Float(i)*0.03-0.02,0.78,z+0.02); m.rod(a,b,0.034,mt == .garment ? .tile : mt,seg: 8,r1: 0.012); m.rod(b,b+V3(0,0.11,0),0.010,.bamboo,seg: 6) }; return m }

/// 把一个字栅格化成 n×n 的点阵
func dotChar(_ s: String,_ n: Int,_ font: String = "HiraMinProN-W6") -> [Bool] { var b = [UInt8](repeating: 0, count: n*n); let c = CGContext(data: &b, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!; let f = CTFontCreateWithName(font as CFString, CGFloat(n)*0.96, nil); let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): f, NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 1, alpha: 1)])); let r = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds); c.textPosition = CGPoint(x: (CGFloat(n)-r.width)/2-r.minX, y: (CGFloat(n)-r.height)/2-r.minY); CTLineDraw(l, c); return b.map { $0 > 132 } }
/// 柱身题字：竖排，黑漆点阵贴着圆柱面。原点在柱脚中心，朝 +z 方向的弧面上
func pillarText(_ s: String,_ r: Float,_ top: Float,_ cw: Float,_ face: Float) -> Mesh { let m = Mesh(); let sm = hq && vxs <= 0; let v = sm ? cw/56 : vxs; let n = max(10,Int((cw/v).rounded())); var y0 = top; for (k,ch) in s.enumerated() { let d = dotChar(String(ch),n,voxOn ? "HiraMinProN-W3" : "HiraMinProN-W6"); for j in 0..<n { for i in 0..<n where d[j*n+i] { let a = face+(Float(i)+0.5-Float(n)/2)*v/r; for q in 0..<(sm ? 1 : 3) { let rr = r+(sm ? 0.0005 : voxBase*0.10)+Float(q)*v; m.box(V3(sin(a)*rr,y0-(Float(j)+0.5)*v,cos(a)*rr),V3(v*1.15,v,v*1.15),hq ? .plain : .lacquerBlack) } } }; y0 -= cw*(k == 1 ? 1.45 : 1.10) }; return m }

/// 礁石：一簇簇平顶岩柱挤在一起，柱顶高低错开，边沿崩掉一两格，背光处长苔；柱子一直插进水里
struct RockV { var sd: Int, r: V3, C: Float, c: Float, v: Float, deep: Float
  func H(_ i: Int,_ j: Int,_ k: Int) -> Float { hh(i+90,j+90,sd*31+k) }
  func site(_ x: Float,_ z: Float) -> (Int,Int,V2,Float) { let gi = Int(floor(x/C)), gj = Int(floor(z/C)); var b0: Float = 1e9, b1: Float = 1e9; var o = (0,0,V2.zero); for i in gi-2...gi+2 { for j in gj-2...gj+2 { let s = V2((Float(i)+0.15+0.7*H(i,j,1))*C,(Float(j)+0.15+0.7*H(i,j,2))*C); let d = max(abs(x-s.x)*0.92+abs(z-s.y)*0.35,abs(z-s.y)*0.92+abs(x-s.x)*0.35); if d < b0 { b1 = b0; b0 = d; o = (i,j,s) } else if d < b1 { b1 = d } } }; return (o.0,o.1,o.2,b1-b0) }
  func top(_ x: Float,_ z: Float) -> Float? { let (i,j,s,_) = site(x,z); let e = length(V2(s.x/r.x,s.y/r.z)); if e > 1 { return nil }; let t = V2(H(i,j,4)-0.5,H(i,j,5)-0.5)*0.55; let h = r.y*(1-pow(e,2.2))*(0.70+0.50*H(i,j,3))+floor(dot(V2(x,z)-s,t)/(3*v))*3*v; return (h/v).rounded()*v }
  func mesh() -> Mesh { let m = Mesh(); let nx = Int(r.x*1.25/c)+1, nz = Int(r.z*1.25/c)+1, w = 2*nx+1; var G = [Float](repeating: -1e6, count: w*(2*nz+1)); for ix in -nx...nx { for iz in -nz...nz { let x = (Float(ix)+0.5)*c, z = (Float(iz)+0.5)*c; guard var h = top(x,z) else { continue }; let b = site(x,z).3; let q = hh(ix+900,iz+900,sd+7); if b < c*1.3 { h -= v*(1+floor(q*3)) } else if q > 0.94 { h -= v }; G[(iz+nz)*w+ix+nx] = h } }
    // 一层层断开：每层整体错开一两格，立面上就有横向的岩层和出檐
    let lt = v*Float(c > 0.15 ? 5 : 7), top0 = r.y*1.25; func g0(_ a: Int,_ e: Int) -> Float { abs(a) > nx || abs(e) > nz ? -1e6 : G[(e+nz)*w+a+nx] }
    var l = 0; while true { let y1 = (top0/v).rounded()*v-Float(l)*lt, thick = y1 < -min(deep,14) ? deep : lt, y0 = max(-deep,y1-thick); if y1 <= -deep { break }; let q = l < 2 ? 0 : 1; let ox = q*(Int(hh(l,sd,41)*3)-1), oz = q*(Int(hh(l,sd,42)*3)-1); func hh1(_ a: Int,_ e: Int) -> Float { let s2 = hh((a+500)/7,(e+500)/7,sd+l*3+77) > 0.72 ? 1 : 0; return min(y1,g0(a+ox*(1+s2),e+oz*(1+s2))) }
      for ix in -nx-2...nx+2 { for iz in -nz-2...nz+2 { let h = hh1(ix,iz); if h <= y0 { continue }; var lo = h; for (dx,dz) in [(1,0),(-1,0),(0,1),(0,-1)] { lo = min(lo,hh1(ix+dx,iz+dz)) }; let open = h < y1-1e-4; if lo >= h-1e-4 && !open && l < 3 { continue }; if lo >= h-1e-4 && !open { let a = g0(ix,iz); if a > y1+lt { continue } }
        let x = (Float(ix)+0.5)*c, z = (Float(iz)+0.5)*c; let bt = max(y0,min(lo,h)-2*v); m.box(V3(x,(h+bt)/2,z),V3(c*1.001,h-bt,c*1.001),.earth); let (i,j,_,b) = site(x,z); if (open || lo < h) && H(i,j,6) > 0.46 && b > c*0.6 && hh(ix/2+400,iz/2+400,sd+9) > 0.42 && (open || hh(ix/3,l,sd) > 0.55) { m.box(V3(x,h+v*0.5,z),V3(c*1.001,v,c*1.001),.moss) } } }
      l += 1 }
    return m } }

/// 高模注连绳：三股稻草真的拧在一起，带散出来的草须；四道纸垂、三束草穗
func ropeHQ(_ w: Float,_ r0: Float) -> Mesh { let m = Mesh(); var g = RNG(41); func C(_ u: Float) -> V3 { V3((u-0.5)*w,-0.10*sin(.pi*u),0) }; func R(_ u: Float) -> Float { r0*(0.42+0.58*sin(.pi*u)) }; let tw = w/0.34*2 * Float.pi
  for k in 0..<3 { let ph = Float(k)*2.0944; m.surf(18,320,.bamboo,uvS: V2(0.25,w*1.3)) { a, u in let t = u*tw+ph; let c = C(u), r = R(u); let o = c+V3(0,cos(t),sin(t))*r*0.52; let b = a*2 * .pi; let fr = 1+0.05*sin(b*9+u*260); return o+V3(0,cos(b),sin(b))*r*0.60*fr } }
  for _ in 0..<420 { let u = g.r(0.02,0.98), a = g.r(0,6.283), r = R(u)*1.05; let p = C(u)+V3(0,cos(a),sin(a))*r; m.rod(p,p+V3(g.r(-0.05,0.05),cos(a)*0.03-g.r(0,0.03),sin(a)*0.03),0.0012,.bamboo,seg: 3) }
  for x in [Float(-1.02),-0.34,0.34,1.02] { let u = x/w+0.5; let b = C(u)-V3(0,R(u)*0.9,0); var q = b; for j in 0..<4 { let sx: Float = j%2 == 0 ? 0.030 : -0.030; let z: Float = 0.012+Float(j)*0.010; let y0 = q.y, y1 = q.y-0.088; let cx = b.x+sx; m.quad(V3(cx-0.044,y1,z),V3(cx+0.044,y1-0.010,z+0.006),V3(cx+0.044,y0-0.010,z+0.002),V3(cx-0.044,y0,z),.plasterWhite,uv0: V2(512,0)); m.quad(V3(cx+0.044,y1-0.010,z+0.005),V3(cx-0.044,y1,z-0.001),V3(cx-0.044,y0,z-0.001),V3(cx+0.044,y0-0.010,z+0.001),.plasterWhite,uv0: V2(512,0)); q.y -= 0.074 } }
  for x in [Float(-0.68),0,0.68] { let u = x/w+0.5; let b = C(u)-V3(0,R(u)*0.8,0); m.rod(b+V3(0,0.02,0),b-V3(0,0.05,0),0.014,.vermilion,seg: 10); for _ in 0..<60 { let a = g.r(0,6.283), e = g.r(0.012,0.045); m.rod(b-V3(0,0.04,0),b+V3(cos(a)*e,-g.r(0.20,0.30),sin(a)*e),0.0022,.bamboo,seg: 3) } }
  return m }
