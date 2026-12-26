import Foundation
import simd
import CoreText
import CoreGraphics
struct Scene { var vox: [Vox]; var look: Look; var at: (Float) -> ([Placed],[FreeLight]); var cam: (Float) -> Cam; var tune: (Float,inout Look) -> Void = { _,_ in } }
var rn = RNG(3)
extension Vox { /// 某一块范围里朝 +X 的最前面在哪（给招牌、灯找靠的地方）
  func front(_ y0: Float,_ y1: Float,_ z0: Float,_ z1: Float) -> Float { var m: Float = -99; for a in q where a.f == 0 { let y = Float(a.y)*s, z = Float(a.z)*s; if y > y0 && y < y1 && z > z0 && z < z1 { m = max(m,Float(a.x+1)*s) } }; return m } }

// 石板：每块由 5 厘米的格子拼成，块面有凹凸、缝里低一格
func paving(_ nx: Int,_ nz: Int) -> Vox { let g = Vox(); g.s = 0.05; var x = 0; while x < nx { let w = 11+Int(rn.f()*9); var z = -Int(rn.f()*8); while z < nz { let d = 14+Int(rn.f()*16); let k = 0.23+0.12*rn.f(), h = Int(rn.f()*1.5); let z0 = max(0,z), z1 = min(nz,z+d-1); let x1 = min(nx,x+w-1); if z1 > z0 && x1 > x { let c = V3(k*0.97,k*0.98,k*1.05); g.box(x,-4,z0,x1-x,4+h,z1-z0,c) }; z += d }; x += w }; g.box(0,-6,0,nx,3,nz,V3(0.07,0.075,0.09)); g.bounds(); return g }
// 灯笼：上下黑箍、竹骨一圈圈、纸面发光；中间鼓两头收
func lantern(_ c: V3,_ r: Int,_ h: Int,_ cord: Int = 9) -> Vox { let g = Vox(); g.s = 0.025; for y in 0..<h { let t = (Float(y)+0.5)/Float(h)*2-1; let R = Float(r)*(0.72+0.28*sqrt(max(0,1-t*t))); let cap = y < 2 || y >= h-2; let rr = cap ? R*0.62 : R; let rib = y % 4 == 0; for z in -r-1...r+1 { var a: Int? = nil; for x in -r-1...r+2 { let inn = Float(x*x+z*z) <= rr*rr && x <= r+1; if inn && a == nil { a = x }; if !inn, let s = a { let col = cap ? V3(0.06,0.05,0.05) : (rib ? c*0.62 : c); g.box(s,y,z,x-s,1,1,col,cap ? 0 : 2,0); a = nil } } } }
  g.box(0,h,0,1,cord,1,V3(0.05,0.05,0.05)); g.box(0,-7,0,1,7,1,V3(0.55,0.10,0.08)); let rr = Float(r)*g.s; g.lights = [VLight(p: V3(0,Float(h)*g.s/2,0),f: 0,h: V3(rr,rr,rr)*0.8,area: rr*rr*36,c: V3(pow(c.x,2.2),pow(c.y,2.2),pow(c.z,2.2)),m: 2,k: 0,omni: true)]; g.bounds(); return g }
// 霓虹字：把字栅成格子，只留笔画，背后托一层暗架
func neon(_ ch: String,_ n: Int,_ c: V3,_ s: Float,_ font: String = "HiraginoSans-W2") -> Vox { let g = Vox(); g.s = s; var px = [UInt8](repeating: 0,count: n*n); let cx = CGContext(data: &px,width: n,height: n,bitsPerComponent: 8,bytesPerRow: n,space: CGColorSpaceCreateDeviceGray(),bitmapInfo: 0)!; let f = CTFontCreateWithName(font as CFString,CGFloat(n)*0.92,nil); let l = CTLineCreateWithAttributedString(NSAttributedString(string: ch,attributes: [NSAttributedString.Key(kCTFontAttributeName as String): f,NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 1,alpha: 1)])); let b = CTLineGetBoundsWithOptions(l,.useGlyphPathBounds); cx.textPosition = CGPoint(x: CGFloat(n)/2-b.midX,y: CGFloat(n)/2-b.midY); CTLineDraw(l,cx)
  for r in 0..<n { let y = n-1-r; var x = 0; while x < n { if px[r*n+x] > 110 { var e = x; while e < n && px[r*n+e] > 110 { e += 1 }; g.box(0,y,-(e-n/2),2,1,e-x,c,2); g.box(-2,y,-(e-n/2),2,1,e-x,V3(0.05,0.05,0.06)); x = e } else { x += 1 } } }
  let L = Float(n)*s; g.lights = [VLight(p: V3(2.6*s,L/2,0),f: 0,h: V3(0,L*0.36,L*0.36),area: L*L*0.30,c: V3(pow(c.x,2.2),pow(c.y,2.2),pow(c.z,2.2))*2.2,m: 2,k: 0,omni: true)]; g.bounds(); return g }
/// 袖看板：垂直墙面的竖招牌，两面都有字，四边一圈细管
func signV(_ txt: String,_ c: V3,_ c2: V3,_ n: Int = 24,_ s: Float = 0.03) -> Vox { let g = Vox(); g.s = s; let ch = Array(txt), W = n+8, H = (n+3)*ch.count+7; g.box(-3,0,-W/2,5,H,W,V3(0.035,0.035,0.05)); for sd in [2,-4] { g.box(sd,1,-W/2+1,1,1,W-2,c2,2); g.box(sd,H-2,-W/2+1,1,1,W-2,c2,2); g.box(sd,1,-W/2+1,1,H-2,1,c2,2); g.box(sd,1,W/2-2,1,H-2,1,c2,2) }
  for (k,x) in ch.enumerated() { let q = neon(String(x),n,c,s,"HiraginoSans-W3"); let y0 = H-4-(k+1)*(n+3)+2; for a in q.q where a.m == 2 && a.f == 0 { let z = Int(a.z), w = Int(a.h), y = Int(a.y); g.box(2,y+y0,z,1,1,w,c,2); g.box(-4,y+y0,-z-w,1,1,w,c,2) } }
  let L = Float(H)*s; func pw(_ c: V3) -> V3 { V3(pow(c.x,2.2),pow(c.y,2.2),pow(c.z,2.2)) }; g.lights = [VLight(p: V3(0,L/2,0),f: 0,h: V3(0.1,L*0.4,0.25),area: L*Float(W)*s*0.8,c: pw(c)*0.8+pw(c2)*0.3,m: 2,k: 0,omni: true)]; g.bounds(); return g }
/// 镜头轨：几个关键点之间用向心样条过，位置、目标、焦距一起走
struct Key { var t: Float, eye: V3, at: V3, fov: Float, focus: Float, ap: Float, roll: Float = 0 }
func track(_ k: [Key],_ t: Float) -> Cam { if t <= k[0].t { let a = k[0]; return Cam(eye: a.eye,at: a.at,fov: a.fov,roll: a.roll,focus: a.focus,ap: a.ap) }; var i = 0; while i < k.count-2 && t > k[i+1].t { i += 1 }; let p1 = k[i], p2 = k[i+1], p0 = i > 0 ? k[i-1] : p1, p3 = i+2 < k.count ? k[i+2] : p2; let u = min(1,(t-p1.t)/(p2.t-p1.t)), h = p2.t-p1.t
  func H(_ a: Float,_ b: Float,_ m0: Float,_ m1: Float) -> Float { let u2 = u*u, u3 = u2*u; return (2*u3-3*u2+1)*a+(u3-2*u2+u)*h*m0+(3*u2-2*u3)*b+(u3-u2)*h*m1 }
  func V(_ f: (Key) -> Float) -> Float { let d1 = i > 0 ? (f(p2)-f(p0))/(p2.t-p0.t) : 0, d2 = i+2 < k.count ? (f(p3)-f(p1))/(p3.t-p1.t) : 0; return H(f(p1),f(p2),d1,d2) }
  return Cam(eye: V3(V { $0.eye.x },V { $0.eye.y },V { $0.eye.z }),at: V3(V { $0.at.x },V { $0.at.y },V { $0.at.z }),fov: V { $0.fov },roll: V { $0.roll },focus: max(0.3,V { $0.focus }),ap: max(0,V { $0.ap })) }
/// 汤町：两排木楼隔着温泉小河对望
func sceneYu(_ wave: Bool = false) -> Scene { var vox: [Vox] = []; func add(_ v: Vox) -> Int { vox.append(v); return vox.count-1 }
  func have(_ n: String) -> Int? { FileManager.default.fileExists(atPath: VX+n+".vx") ? add(Vox(VX+n+".vx")) : nil }
  let pave = paving(400,900), quay = Vox(); quay.s = 0.05
  // 石岸：一层层错缝的条石
  do { for row in 0..<9 { var z = -Int(rn.f()*20); while z < 900 { let d = 16+Int(rn.f()*18); let k = 0.19+0.10*rn.f(); let a = max(0,z), b = min(900,z+d-1); if b > a { let o = Int(rn.f()*2); let mos = row < 3 ? V3(0.72,0.95,0.70) : V3(0.98,0.98,1.04); quay.box(-8-o,-4-row*7-6,a,8+o,6,b-a,V3(k,k,k)*mos) }; z += d } }; quay.box(-6,-70,0,6,66,900,V3(0.04,0.045,0.05)); quay.bounds() }
  // 河床：大小卵石挨着铺，颜色一颗一样
  // 细沙底：长长的沙纹，每隔几米才有一块大石
  let rocks: [(Float,Float,Float,Float)] = [(-52,-60,17,0.4),(38,-34,23,1.9),(-20,12,12,2.6),(58,52,19,0.9),(-62,66,14,1.4)]
  func sand(_ x: Int,_ z: Int) -> (Float,Int) { let X = Float(x), Z = Float(z); let w = fb(SIMD2(X,Z)*0.021+3,3); var h = 1.5*sin(X*0.035+Z*0.17+w*7)+w*5-2, k = -1; for (i,r) in rocks.enumerated() { let a = r.3; let dx = (X-r.0)*cos(a)+(Z-r.1)*sin(a), dz = -(X-r.0)*sin(a)+(Z-r.1)*cos(a); let e = 1-(dx*dx+dz*dz*1.7)/(r.2*r.2)+(fb(SIMD2(X,Z)*0.07+Float(i)*9,3)-0.45)*0.7; if e > 0 { let y = min(sqrt(e)*r.2*0.50,r.2*0.36)+1; if y > h { h = y; k = i } } }; return (h,k) }
  let bed = heightVox(184,0.05,-8,{ x,z in Int(sand(x,z).0.rounded()) },{ x,y,z in let q = sand(x,z); let n = hash2(x,z), f = fb(SIMD2(Float(x),Float(z))*0.05,3); if q.1 < 0 { return V3(0.90,0.80,0.66)*(0.62+0.10*n+0.22*f) }; return V3(0.40,0.45,0.46)*(0.75+0.45*f+0.12*n) })
  let lr = lantern(V3(1.0,0.30,0.13),9,22), lw = lantern(V3(1.0,0.62,0.30),7,18)
  let nYu = neon("湯",58,V3(1.0,0.14,0.40),0.04), nBar = Vox(); nBar.s = 0.05; nBar.box(0,0,0,1,90,1,V3(0.10,0.75,1.0),2); nBar.box(-2,-1,-1,2,92,3,V3(0.05,0.05,0.06)); nBar.lights = [VLight(p: V3(0.1,2.25,0),f: 0,h: V3(0,2.2,0.03),area: 0.5,c: V3(0.01,0.53,1.0),m: 2,k: 0)]; nBar.bounds()
  let post = Vox(); post.s = 0.05; do { let w = V3(0.20,0.12,0.085); post.box(-2,0,-2,4,72,4,w); post.box(-3,0,-3,6,7,6,V3(0.17,0.17,0.18)); post.box(-1,62,2,2,3,18,w*0.9); post.box(-2,65,-3,4,2,25,w*0.7); post.box(-3,67,-4,6,1,27,V3(0.12,0.13,0.15)); post.box(-1,52,2,2,2,4,w*0.8); post.box(-1,54,5,2,2,4,w*0.8); post.box(-1,56,8,2,2,4,w*0.8); post.box(-1,58,11,2,2,4,w*0.8); post.box(-1,60,14,2,2,3,w*0.8); post.bounds() }
  let bracket = Vox(); bracket.s = 0.04; bracket.box(0,0,0,60,2,2,V3(0.06,0.06,0.07)); bracket.bounds()
  let iP = add(pave), iQ = add(quay), iR = add(lr), iW = add(lw), iN = add(nYu), iB = add(nBar), iL = add(post), iK = add(bracket), iBd = add(bed), iG = add(toro())
  let hs = ["yu_1","yu_2","yu_3","yu_4"].compactMap(have); let tns = ["yu_1","yu_2","yu_3","yu_4"].filter { FileManager.default.fileExists(atPath: VX+$0+".vx") }.map { add(Vox(toon: VX+$0+".tn")) }; let mid = hs.map { add(vox[$0].coarse(4,0.16,1.25)) }, big = hs.map { add(vox[$0].coarse(12,0.07,1.9)) }; var base: [Placed] = []; var z: Float = 27
  // 左岸朝 +X，右岸转过来；每栋按自己的宽度挨着排，不叠也不留大空
  func row(_ ord: [Int],_ x0: Float,_ flip: Bool,_ z0: Float) { z = z0; for (n,k) in ord.enumerated() { let v = vox[hs[k % hs.count]]; let w = v.hi.z-v.lo.z, mz = (v.hi.z+v.lo.z)/2; let back: Float = [0,0.8,0.3,1.2][n%4]; let c = z-w/2; let xf = flip ? tr(V3(x0+v.hi.x+back,-v.lo.y,c+mz))*ry(.pi) : tr(V3(x0-v.hi.x-back,-v.lo.y,c-mz)); let j = k % hs.count; base.append(Placed(v: hs[j],xf: xf,lod: 2)); if wave { base.append(Placed(v: mid[j],xf: xf,glow: 0,lod: 1)); base.append(Placed(v: big[j],xf: xf,glow: 0,lod: 0)); base.append(Placed(v: tns[j],xf: xf,lod: 3)) }; z -= w+1.2 } }
  row([0,1,2,3,0,1],7.6,false,27); row([2,3,0,1,2,3],26.4,true,20)
  for k in -3...0 { let zz = Float(k)*45+30; base.append(Placed(v: iP,xf: tr(V3(-8,0,zz-45+0)),tag: 2)); base.append(Placed(v: iQ,xf: tr(V3(12.4,0,zz-45)))); base.append(Placed(v: iP,xf: tr(V3(21.6,0,zz-45)),tag: 2)); base.append(Placed(v: iQ,xf: tr(V3(22,0,zz))*ry(.pi))) }
  for k in 0..<18 { base.append(Placed(v: iBd,xf: tr(V3(17,-3.22,30-Float(k)*9.2)))) }
  let yv = vox[hs[min(1,hs.count-1)]], yp = base.filter { $0.lod == 2 }[min(1,hs.count-1)].xf.columns.3; let sx = yv.front(5.2,7.6,1.9,4.4)+yp.x+0.55
  base.append(Placed(v: iN,xf: tr(V3(sx,5.2,yp.z+3.2)))); for (a,b) in [(Float(5.7),Float(2.6)),(5.7,3.8),(7.1,2.6),(7.1,3.8)] { base.append(Placed(v: iK,xf: tr(V3(sx-2.45,a,yp.z+b)))) }
  let pink = V3(1.0,0.14,0.42), cyan = V3(0.08,0.80,1.0), amber = V3(1.0,0.55,0.12), vio = V3(0.55,0.25,1.0), mint = V3(0.20,1.0,0.62)
  let sg = [signV("朔望",cyan,pink),signV("月見",amber,vio),signV("湯宿",pink,cyan),signV("竹屋",mint,cyan),signV("温泉",vio,pink)].map(add), arm = Vox(); arm.s = 0.04; arm.box(0,0,-1,34,2,2,V3(0.07,0.07,0.08)); arm.bounds(); let iA = add(arm)
  for i in 0..<9 { let z = 16.5-Float(i)*9.3, y: Float = 3.7+[0,0.7,0.3][i%3]; base.append(Placed(v: sg[i%5],xf: tr(V3(9.0,y,z))*ry(.pi/2),glow: 0.62)); for h in [Float(0.25),1.4] { base.append(Placed(v: iA,xf: tr(V3(7.5,y+h,z)))) }
    base.append(Placed(v: sg[(i+3)%5],xf: tr(V3(25.0,y+0.3,z-4.2))*ry(.pi/2),glow: 0.62)); for h in [Float(0.25),1.4] { base.append(Placed(v: iA,xf: tr(V3(25.1,y+0.3+h,z-4.2)))) } }
  for i in 0..<14 { base.append(Placed(v: iL,xf: tr(V3(11.7,0,22-Float(i)*6)))); base.append(Placed(v: iL,xf: tr(V3(22.3,0,19-Float(i)*6))*ry(.pi))) }
  for i in 0..<7 { base.append(Placed(v: iB,xf: tr(V3(26.2,0.5,12-Float(i)*13))*ry(.pi),tint: i%2 == 0 ? V3(1,1,1) : V3(60,0.10,0.55),glow: 0.9)) }
  var lk = Look(); lk.win = 1.5; lk.expo = 1.5; lk.fog = 0.006; lk.fogK = 0.16; lk.water = -1.9; lk.fogY = -1.9; lk.keyI = 1.0; lk.moonDir = normalize(V3(0.45,0.62,-0.75)); lk.steam = 0.10; lk.wave = 0.075; lk.wscl = 0.34; lk.wspd = 3.2; lk.swell = 0.022; lk.wlen = 0.42; lk.caus = 1.3; let W0 = lk
  // 漂在河上的河灯：跟着浪浮沉，身边推开一圈圈细纹
  let toroP: [(Float,Float,Float)] = [(15.3,14.6,0.3),(18.9,11.2,1.1),(16.6,6.8,2.0),(19.9,3.1,0.7),(14.4,-0.6,2.6),(17.8,-5.5,1.6),(15.6,-11.8,0.2),(19.3,-17,2.9),(16.4,-24,1.3),(18.5,-33,0.5),(15.2,-41,2.2)]
  func toroAt(_ i: Int,_ t: Float) -> V3 { let p = toroP[i]; let x = p.0+0.12*sin(t*0.31+p.2*3), z = p.1-0.16*t; return V3(x,-1.9+swellH(x,z,t,W0),z) }
  let keys = [Key(t: 0,eye: V3(17.5,-1.95,19.6),at: V3(16.6,-1.70,8),fov: 58,focus: 5,ap: 0.5),Key(t: 1.5,eye: V3(17.4,-1.86,17.0),at: V3(16.3,-1.45,5),fov: 58,focus: 6,ap: 0.6),Key(t: 3.8,eye: V3(17.0,-0.95,10.6),at: V3(12.2,1.9,-5),fov: 54,focus: 9,ap: 1.0),Key(t: 7,eye: V3(15.4,1.6,2),at: V3(8.0,5.6,-9),fov: 50,focus: 11,ap: 2.6),Key(t: 10,eye: V3(14.6,4.6,-6),at: V3(13.6,5.4,-30),fov: 56,focus: 18,ap: 2)]
  return Scene(vox: vox,look: lk,at: { t in var p = base; for i in 0..<14 { let sw = 0.05*sin(t*1.1+Float(i)*1.7); p.append(Placed(v: iR,xf: tr(V3(11.7,3.12,22-Float(i)*6+0.85))*rx(sw)*tr(V3(0,-0.78,0)),glow: 0.55)); p.append(Placed(v: i%3 == 0 ? iR : iW,xf: tr(V3(22.3,3.12,19-Float(i)*6-0.85))*rx(sw*0.8)*tr(V3(0,-0.72,0)),glow: 0.55)) }; for i in toroP.indices { let q = toroAt(i,t), e: Float = 0.3; let sx = (swellH(q.x+e,q.z,t,W0)-swellH(q.x-e,q.z,t,W0))/(2*e), sz = (swellH(q.x,q.z+e,t,W0)-swellH(q.x,q.z-e,t,W0))/(2*e); p.append(Placed(v: iG,xf: tr(q)*rz(sx)*rx(-sz)*ry(toroP[i].2+0.1*sin(t*0.4+Float(i))),glow: 0.55,id: 7000+i)) }; return (p,[]) },cam: { track(keys,$0) },tune: { t,l in l.rings = toroP.indices.map { let q = toroAt($0,t); return V4(q.x,q.z,toroP[$0].2,0.0032) }; if wave { l.waveOn = true; l.front = V3(-34+13*t,-62+13*t,-94+13*t) } }) }
