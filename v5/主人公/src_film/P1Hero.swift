import Foundation
import simd
// ───────── 主人公：整个人用同一种小方块（六毫米多一点，十格合一格城里的砖），一块块骨头各自转 ─────────
/// 光滑的表：给几个点，中间用三次曲线连
struct HCv { let x: [Float], y: [Float], m: [Float]
  init(_ k: [(Float,Float)]) { let q = k.sorted { $0.0 < $1.0 }; x = q.map { $0.0 }; y = q.map { $0.1 }; let n = x.count; var m = [Float](repeating: 0,count: n); for i in 0..<n { if i > 0 && i < n-1 { let a = (y[i]-y[i-1])/(x[i]-x[i-1]), b = (y[i+1]-y[i])/(x[i+1]-x[i]); m[i] = a*b <= 0 ? 0 : 2*a*b/(a+b) } }; self.m = m }
  @inline(__always) func callAsFunction(_ q: Float) -> Float { let n = x.count; if q <= x[0] { return y[0] }; if q >= x[n-1] { return y[n-1] }; var i = 0; while x[i+1] < q { i += 1 }; let h = x[i+1]-x[i], u = (q-x[i])/h; let u2 = u*u, u3 = u2*u; return y[i]*(2*u3-3*u2+1)+m[i]*h*(u3-2*u2+u)+y[i+1]*(3*u2-2*u3)+m[i+1]*h*(u3-u2) } }
enum Hero {
  /// 一格多大
  static let S: Float = Float(ProcessInfo.processInfo.environment["HS"] ?? "") ?? 0.00625
  static func part(_ n: String,_ lo: V3,_ hi: V3,_ lamp: Float = 0,_ f: @escaping (V3) -> UInt32) { let V = VG(S,lo,hi); V.fill(lo,hi) { p,_ in f(p) }; voxLib["@h_"+n] = V.multi("@h_"+n,1,1,lamp: lamp) }
  /// 每格颜色差一点点，看得出是一格一格搭的
  @inline(__always) static func tn(_ c: V3,_ p: V3,_ k: Float = 0.05) -> UInt32 { let i = Int(floor(p.x/S)), j = Int(floor(p.y/S)), l = Int(floor(p.z/S)); return vx(c*(1+k*(hash3(i+301,j+77,l+149)-0.5)*2)) }
  // ── 骨头有多长（米）。站直一米五八，六头身 ──
  static let yHip: Float = 0.805, xHip: Float = 0.070, L1: Float = 0.360, L2: Float = 0.367, yAnk: Float = 0.078, yRoot: Float = 0.835, yWa: Float = 0.935, yNk: Float = 1.262, yHd: Float = 1.312, xSh: Float = 0.136, ySh: Float = 1.218, A1: Float = 0.232, A2: Float = 0.208
  static let zBall: Float = 0.098, yBall: Float = -0.052, zHeel: Float = -0.040
  static let skin = V3(0.965,0.800,0.715), skinS = V3(0.930,0.700,0.625)
  // ── 头 ──
  static let hW = HCv([(0.004,0.010),(0.018,0.030),(0.034,0.048),(0.055,0.064),(0.080,0.0755),(0.110,0.0825),(0.145,0.0865),(0.180,0.085),(0.210,0.076),(0.236,0.057),(0.254,0.032),(0.264,0.004)])
  static let hF = HCv([(0.004,0.080),(0.018,0.087),(0.034,0.0895),(0.055,0.0905),(0.080,0.092),(0.110,0.089),(0.145,0.0905),(0.180,0.086),(0.210,0.073),(0.236,0.050),(0.254,0.026),(0.264,0.0)])
  static let hB = HCv([(0.004,-0.040),(0.018,-0.010),(0.034,0.022),(0.055,0.060),(0.080,0.083),(0.110,0.097),(0.145,0.104),(0.180,0.101),(0.210,0.088),(0.236,0.064),(0.254,0.036),(0.264,0.004)])
  /// 头里头是负的，外头是正的（大约多少米）
  static func hd(_ p: V3) -> Float { let y = p.y; if y < 0.002 || y > 0.264 { return 1 }; let w = hW(y), f = hF(y), b = hB(y); let c = (f-b)*0.5-(f-b)*0.5; _ = c; let zc: Float = min(0.012,f-0.004); let dz = p.z > zc ? (p.z-zc)/max(0.004,f-zc) : (zc-p.z)/max(0.004,zc+b); let n: Float = p.z > zc ? 2.35 : 2.1; let q = pow(pow(abs(p.x)/w,n)+pow(dz,n),1/n); return (q-1)*min(w,0.06) }
  // 眼睛：画在脸上的位置，格子越细画得越细。kind 0 睁着 1 半合 2 合上
  static let eX: Float = 0.0385, eY: Float = 0.1135
  static func eye(_ x: Float,_ y: Float,_ kind: Int,_ iris: (V3,V3,V3),_ lash: V3) -> (V3,Float)? { let u = abs(x)-eX, v = y-eY; let o = u+0.0215 // 往外是正的
    let w: Float = 0.0225; let k = min(max(u/w,-1.25),1.35); let op: Float = kind == 0 ? 1 : kind == 1 ? 0.52 : 0; let top = 0.0245*op*(1-0.42*k*k)+(kind == 2 ? -0.008 : 0)+0.0030*k*op-0.0035*(1-op), bot = kind == 2 ? top : -0.0225*(1-0.50*k*k)+0.0022*k; _ = o
    // 上睫毛：中间粗、外头往上翘一撇
    let th: Float = 0.0072+0.0022*k; if u > -w*1.02 && u < w*1.32 && v > top-0.0008-(kind == 2 ? 0.001 : 0) && v < top+th*(u > w*0.95 ? 1-(u-w*0.95)/(w*0.45) : 1) { return (lash,0.5) }; if u > w*0.55 && u < w*1.28 && v > top-0.012*op-0.002 && v < top && u > w*(1.16-0.35*(top-v)/0.012) { return (lash,0.5) }
    if abs(v-(top+th+0.0072)) < 0.0017 && u > -w*0.55 && u < w*0.80 && kind < 2 { return (skinS*V3(0.90,0.80,0.78),0) }
    if kind == 2 { return nil }; if v > top || v < bot || abs(k) > 1.0 { if kind == 0 && u > w*0.10 && u < w*0.92 && v <= bot && v > bot-0.0038 { return (mix(lash,skinS,0.42),0) }; return nil }
    // 眼珠
    let ix = (x-(x > 0 ? eX : -eX)+(x > 0 ? 0.0012 : -0.0012))/0.0158, iy = (v+0.0005)/0.0232; let r = (ix*ix+iy*iy).squareRoot(); if r < 1 { let g = (iy+1)/2; var c = mix(iris.2,iris.1,ss(0.05,0.55,g)); c = mix(c,iris.0,ss(0.52,0.92,g)); if r > 0.86 { c = c*0.62 }; let pr = ((ix/0.40)*(ix/0.40)+((iy-0.05)/0.44)*((iy-0.05)/0.44)); if pr < 1 { c = iris.0*0.55 }; if v > top-0.0058 { c = c*0.55 }; let sx = x+0.0075-(x > 0 ? eX : -eX), sy = v-0.0100; if abs(sx) < 0.0050 && abs(sy) < 0.0052 && kind == 0 { return (V3(1,1,1),-1) }; let s2 = x-0.0070-(x > 0 ? eX : -eX); if abs(s2) < 0.0032 && abs(v+0.0125) < 0.0032 { return (V3(1,0.97,0.95),-1) }; return (c,-1) }
    return (v > top-0.0055 ? V3(0.80,0.80,0.86) : V3(0.97,0.965,0.975),-1) }
  static func brow(_ x: Float,_ y: Float) -> Bool { let u = abs(x)-eX; let yy: Float = 0.0520-6.5*(u-0.004)*(u-0.004); return u > -0.0200 && u < 0.0235 && abs(y-eY-yy) < (u > 0.012 ? 0.0020 : 0.0030) }
  // 嘴：0 抿着笑 1 微微张 2 张开唱 3 圆口
  static func mouth(_ x: Float,_ y: Float,_ k: Int) -> V3? { let v = y-0.0500; let li = V3(0.70,0.27,0.26); switch k { case 0: let c = 7.5*x*x; if abs(x) < 0.0165 && abs(v-c+0.001) < 0.0020 { return li }; if abs(x) < 0.0060 && v < -0.0065 && v > -0.0100 { return skinS*V3(0.98,0.88,0.86) }; return nil
    case 1: let c = 5*x*x; let q = (x/0.0140)*(x/0.0140)+((v+0.002)/0.0068)*((v+0.002)/0.0068); if q < 1 { return v > c+0.0014 ? V3(0.98,0.96,0.95) : V3(0.60,0.17,0.19) }; return nil
    case 2: let w: Float = 0.0205, tp = 0.0070+4*x*x, bt = -0.0205*pow(max(0,1-(x/w)*(x/w)),0.55)+0.004; if abs(x) > w || v > tp || v < bt { return nil }; if v > tp-0.0045 { return V3(0.99,0.975,0.965) }; return v < -0.0072+4*x*x ? V3(0.955,0.50,0.52) : V3(0.50,0.115,0.140)
    default: let q = (x/0.0098)*(x/0.0098)+(v/0.0118)*(v/0.0118); return q < 1 ? (v < -0.004 ? V3(0.93,0.46,0.48) : V3(0.50,0.115,0.140)) : nil } }
  struct Look { var iris = (V3(0.16,0.17,0.22),V3(0.36,0.42,0.52),V3(0.70,0.78,0.86)), lash = V3(0.15,0.12,0.15), brow = V3(0.34,0.30,0.32) }
  /// 脸：头是整块的，眼和嘴做成贴在脸上的几张薄片，换表情就换片
  static func headKit(_ L: Look) { let lo = V3(-0.115,-0.01,-0.13), hi = V3(0.115,0.275,0.115)
    func front(_ p: V3) -> Bool { p.z > 0.040 }
    func inEye(_ p: V3) -> Bool { guard front(p), let e = eye(p.x,p.y,0,L.iris,L.lash) else { return false }; return e.1 < 0 }
    part("head",lo,hi) { p in var d = hd(p); let ax = abs(p.x)
      // 鼻尖、耳朵
      d = min(d,length((p-V3(0,0.0835,hF(0.0835)-0.002))/V3(0.0062,0.0070,0.0082))*0.006-0.006); let e = V3(ax-0.0875,p.y-0.105,p.z+0.006); let er = V2(e.z*0.92-e.y*0.25,e.y); let ear = length(V2(er.x/0.0165,er.y/0.0265)); if ear < 1 && ax < 0.0975+0.004*ear && ax > 0.070 { d = min(d,ear < 0.62 && ax > 0.0915 ? 1 : -0.001) }
      if d > 0 { return 0 }; if front(p) && inEye(p) && hd(p+V3(0,0,S*1.01)) > 0 { return 0 }
      var c = skin; let bl = length(V2((ax-0.050)/0.0190,(p.y-0.0770)/0.0110)); if front(p) { c = mix(c,V3(0.965,0.610,0.575),0.46*ss(1.15,0.25,bl)); if p.y < 0.0790 && p.y > 0.0755 && ax < 0.0040 { c = skinS*V3(0.96,0.88,0.86) } }; if ear < 0.8 && ax > 0.084 { c = mix(c,V3(0.91,0.56,0.52),0.55) }; if p.y < 0.030 && p.z < 0.060 { c = mix(c,skinS,0.55) }; if front(p) && brow(p.x,p.y) { c = L.brow }; return tn(c,p,0.012) }
    // 眼：睫毛高出一格，眼白和眼珠凹进一格
    for k in 0..<3 { part("eye\(k)",V3(-0.085,0.07,0.03),V3(0.085,0.17,0.11)) { p in guard front(p), let e = eye(p.x,p.y,k,L.iris,L.lash) else { if k > 0 && front(p) && inEye(p) { let d = hd(p); return d <= 0 && d > -S*2.5 ? tn(skin*0.985,p,0.012) : 0 }; return 0 }; let d = hd(p); if e.1 > 0 { return d < S*1.0 && d > -S*2.2 ? tn(e.0,p,0.05) : 0 }; return d <= 0 && hd(p+V3(0,0,S*1.01)) <= 0 && d > -S*4 ? vx(e.0) : e.1 == 0 && d <= S*0.02 && d > -S*2 ? vx(e.0) : 0 } }
    for k in 0..<4 { part("mou\(k)",V3(-0.03,0.02,0.05),V3(0.03,0.07,0.11)) { p in guard let c = mouth(p.x,p.y,k) else { return 0 }; let d = hd(p-V3(0,0,S*0.55)); return d <= 0 && d > -S*2.5 ? vx(c) : 0 } } }
  // ── 身子 ──
  static let tW = HCv([(-0.03,0.098),(0,0.0965),(0.05,0.100),(0.12,0.1115),(0.20,0.1205),(0.255,0.1190),(0.285,0.098),(0.305,0.062),(0.325,0.038)]), tF = HCv([(-0.03,0.066),(0,0.065),(0.06,0.070),(0.13,0.083),(0.18,0.085),(0.24,0.070),(0.285,0.050),(0.325,0.034)]), tB = HCv([(-0.03,0.060),(0,0.058),(0.07,0.064),(0.16,0.078),(0.23,0.080),(0.285,0.062),(0.325,0.040)])
  static let pW = HCv([(-0.085,0.090),(-0.060,0.128),(-0.020,0.1365),(0.030,0.124),(0.075,0.104),(0.110,0.0970),(0.13,0.097)]), pF = HCv([(-0.085,0.050),(-0.04,0.070),(0.03,0.075),(0.11,0.066)]), pB = HCv([(-0.085,0.055),(-0.04,0.092),(0.01,0.096),(0.06,0.074),(0.11,0.059)])
  static func slab(_ p: V3,_ w: HCv,_ f: HCv,_ b: HCv,_ n: Float = 2.25) -> Float { let W = w(p.y), D = p.z > 0 ? f(p.y) : b(p.y); let q = pow(pow(abs(p.x)/W,n)+pow(abs(p.z)/D,n),1/n); return (q-1)*min(W,D) }
  static let rTh = HCv([(-0.03,0.060),(0,0.0745),(0.08,0.0735),(0.18,0.0640),(0.28,0.0520),(0.36,0.0465),(0.40,0.040)]), rSh = HCv([(-0.04,0.034),(0,0.0455),(0.05,0.0440),(0.11,0.0475),(0.17,0.0445),(0.25,0.0335),(0.32,0.0275),(0.367,0.0285),(0.39,0.026)]), rUa = HCv([(-0.035,0.018),(-0.02,0.034),(0,0.0405),(0.05,0.0370),(0.14,0.0330),(0.232,0.0285),(0.255,0.020)]), rFa = HCv([(-0.025,0.018),(0,0.0285),(0.05,0.0300),(0.12,0.0255),(0.19,0.0195),(0.215,0.0185)])
  static func cap(_ p: V3,_ a: V3,_ b: V3,_ ra: Float,_ rb: Float) -> Float { let d = b-a; let u = min(max(dot(p-a,d)/max(1e-9,dot(d,d)),0),1); return length(p-a-d*u)-mix(ra,rb,u) }
  /// 手：掌心朝里，y 往指尖是负的，z 正的那边是拇指。kind 0 放松 1 张开 2 剪刀手 3 握着
  static func hand(_ p: V3,_ kind: Int) -> Float { var d = max(length(V3(p.x/0.0135,max(0,abs(p.y+0.040)-0.026)/0.0135,max(0,abs(p.z)-0.0195)/0.0135))-1,-1)*0.0135; d = min(d,cap(p,V3(0,0.014,0),V3(0,-0.014,0),0.0175,0.0175)); let zf: [Float] = [0.0265,0.0090,-0.0085,-0.0255], ln: [Float] = [0.061,0.068,0.062,0.048]
    for i in 0..<4 { let out = kind == 0 || kind == 3 || (kind == 2 && i > 1); let sp: Float = kind == 1 ? (Float(1)-Float(i)*0.72)*0.16 : kind == 2 && i < 2 ? (i == 0 ? 0.20 : -0.14) : (0.4-Float(i)*0.28)*0.05; let c0: Float = !out ? 0.06 : kind == 0 ? 0.24+0.07*Float(i) : 1.35, c1: Float = !out ? 0.10 : kind == 0 ? 0.34+0.08*Float(i) : 1.55; var a = V3(0,-0.066+0.004*abs(Float(i)-1.2),zf[i]); var an: Float = 0; let L = ln[i]; for (q,l) in [(c0,L*0.44),(c1,L*0.32),(c1*0.7,L*0.24)] { an += q; let b = a+V3(-sin(an)*l,-cos(an)*cos(sp)*l,sin(sp)*l); d = min(d,cap(p,a,b,0.0074,0.0066)); a = b } }
    let th: [V3] = kind == 1 ? [V3(0,-0.018,0.020),V3(-0.006,-0.040,0.043),V3(-0.009,-0.062,0.060)] : kind == 3 || kind == 2 ? [V3(0,-0.018,0.020),V3(-0.020,-0.044,0.030),V3(-0.034,-0.064,0.010)] : [V3(0,-0.018,0.020),V3(-0.009,-0.044,0.034),V3(-0.016,-0.068,0.036)]; d = min(d,min(cap(p,th[0],th[1],0.0115,0.0090),cap(p,th[1],th[2],0.0085,0.0070))); return d }
  /// 素体穿的练习服：整身长袖长裤，等定了是谁再换
  static func bodyKit() { let cl = V3(0.215,0.225,0.275), cl2 = V3(0.150,0.158,0.200), ln = V3(0.86,0.86,0.90)
    func cloth(_ p: V3,_ e: Bool = false) -> UInt32 { tn(e ? cl2 : cl,p,0.07) }
    part("pel",V3(-0.16,-0.10,-0.12),V3(0.16,0.135,0.12)) { p in if slab(p,pW,pF,pB) > 0 { return 0 }; return cloth(p,p.y > 0.083) }
    part("che",V3(-0.15,-0.04,-0.10),V3(0.15,0.345,0.11)) { p in let d = slab(p,tW,tF,tB); let nk = cap(p,V3(0,0.27,-0.012),V3(0,0.36,-0.004),0.038,0.033); if min(d,nk) > 0 { return 0 }; if p.y > 0.296-0.10*max(0,p.z) && length(V2(p.x,p.z+0.01)) < 0.052 { return tn(skinS,p,0.012) }; if abs(p.x) < 0.004 && p.z > 0 { return vx(ln*0.62) }; return cloth(p,p.y > 0.283) }
    part("neck",V3(-0.05,-0.05,-0.06),V3(0.05,0.075,0.06)) { p in cap(p,V3(0,-0.04,-0.006),V3(0,0.066,0.004),0.0335,0.0315) < 0 ? tn(skinS,p,0.012) : 0 }
    part("tha",V3(-0.09,-0.41,-0.09),V3(0.09,0.04,0.09)) { p in let r = rTh(-p.y); let q = V2(p.x*1.02,(p.z-0.004)*0.97); return length(q) < r && p.y < 0.035 ? (abs(q.y) < 0.006 && p.x > 0 ? vx(ln*0.80) : cloth(p)) : 0 }
    part("shi",V3(-0.07,-0.40,-0.08),V3(0.07,0.045,0.07)) { p in let r = rSh(-p.y); let bk = 0.010*exp(-pow((-p.y-0.12)/0.08,2)); let q = V2(p.x*1.03,p.z+bk); if length(q) > r+(p.y < -0.27 && p.y > -0.335 ? 0.004 : 0) { return 0 }; if p.y < -0.335 { return tn(V3(0.90,0.90,0.93),p,0.03) }; return abs(q.y) < 0.006 && p.x > 0 ? vx(ln*0.80) : cloth(p,p.y < -0.318) }
    part("uar",V3(-0.06,-0.27,-0.06),V3(0.06,0.05,0.06)) { p in let r = rUa(-p.y); return length(V2(p.x,p.z)) < r+0.003 ? (abs(p.z) < 0.005 && p.x > 0 ? vx(ln*0.80) : cloth(p)) : 0 }
    part("far",V3(-0.05,-0.23,-0.05),V3(0.05,0.035,0.05)) { p in let r = rFa(-p.y); let c = p.y > -0.185; return length(V2(p.x*1.05,p.z*0.94)) < r+(c ? 0.004 : 0) ? (c ? (abs(p.z) < 0.005 && p.x > 0 ? vx(ln*0.80) : cloth(p,p.y < -0.170)) : tn(skin,p,0.012)) : 0 }
    for k in 0..<4 { part("han\(k)",V3(-0.075,-0.155,-0.06),V3(0.03,0.035,0.09)) { p in hand(p,k) < 0 ? tn(p.y < -0.085 ? mix(skin,V3(0.96,0.70,0.63),0.25) : skin,p,0.012) : 0 } }
    // 鞋：脚跟、脚掌一块，脚趾那一截单独能弯
    func shoe(_ p: V3,_ toe: Bool) -> UInt32 { let z = p.z, y = p.y; let L = (z+0.052)/0.225; if L < 0 || L > 1 { return 0 }; let w: Float = 0.0365*pow(max(0,sin(PI*min(1,0.10+0.80*L))),0.42)*(0.86+0.18*ss(0.2,0.7,L)); let x = p.x-0.004*sin(PI*L); let top: Float = L < 0.42 ? mix(0.012,-0.012,ss(0.12,0.42,L)) : mix(-0.012,-0.046,ss(0.42,0.92,L)); if y < -0.078 || y > top || abs(x) > w*(1-0.30*ss(-0.050,top,y)) { return 0 }; if y < -0.066 { return tn(V3(0.93,0.93,0.95),p,0.03) }; if L > 0.36 && L < 0.66 && abs(x) < 0.011 && y > top-0.008 { return tn(fr1(L*22) < 0.5 ? V3(0.95,0.95,0.97) : V3(0.35,0.38,0.48),p,0.03) }; return tn(L > 0.86 || L < 0.12 ? V3(0.30,0.34,0.46) : V3(0.60,0.64,0.74),p,0.04) }
    part("foo",V3(-0.05,-0.085,-0.06),V3(0.05,0.03,zBall+0.012)) { p in shoe(p,false) }
    part("toe",V3(-0.05,-0.035,-0.012),V3(0.05,0.03,0.09)) { p in shoe(p+V3(0,yBall,zBall),true) }
    // 占位的头发：先有个头形
    part("bob",V3(-0.13,0.02,-0.14),V3(0.13,0.30,0.13)) { p in let q = V3(p.x,p.y,p.z); let d = hd(V3(q.x*0.90,min(0.2635,(q.y-0.13)*0.945+0.13),q.z*0.90)); let ax = abs(p.x); if p.y > 0.13 { if d > 0 { return 0 } } else { let w = 0.100-0.10*pow(max(0,0.13-p.y),1.6); if ax > w || p.z < -0.118 || p.z > 0.052 || hd(p) < S*0.2 { return 0 }; if length(V2(ax/w,(p.z+0.012)/0.108)) > 1 { return 0 } }; if hd(p) < -S { return 0 }; let an = atan2(p.x,p.z); let st = hash2(Int(floor((an+4)*17)),5); let bang = 0.150+0.010*st-0.030*pow(ax/0.08,2)*0; if p.z > 0.052 && p.y < bang { return 0 }; if p.y < 0.042+0.014*st { return 0 }; return tn(V3(0.345,0.335,0.380)*(0.88+0.24*st),p,0.05) } }
  // ── 姿势 ──
  struct Foot { var a = V3.zero, pitch: Float = 0, yaw: Float = 0, toe: Float = 0 } // 脚踝在哪；脚跟抬多少；脚尖朝哪；脚趾弯多少
  struct Pose { var root = V3(0,yRoot,0), yaw: Float = 0; var pel = qI, che = qI, nk = qI, hd = qI; var sh = [qI,qI], el: [Float] = [0.2,0.2], wr = [qI,qI]; var ft = [Foot(),Foot()]; var kn: [Float] = [0.12,0.12]; var han = [0,0], eye = 0, mou = 0 }
  static let qI = simd_quatf(angle: 0,axis: V3(0,1,0)); static func Q(_ a: Float,_ x: V3) -> simd_quatf { simd_quatf(angle: a,axis: x) }; static let ex = V3(1,0,0), ey = V3(0,1,0), ez = V3(0,0,1)
  /// 下标 0 是她的左边（x 正），1 是右边
  static func sd(_ i: Int) -> Float { i == 0 ? 1 : -1 }
  struct Sk { var pel = M4(1), che = M4(1), nk = M4(1), hd = M4(1); var ua = [M4(1),M4(1)], fa = [M4(1),M4(1)], ha = [M4(1),M4(1)], th = [M4(1),M4(1)], sh = [M4(1),M4(1)], ft = [M4(1),M4(1)], to = [M4(1),M4(1)]; var stretch: Float = 0 }
  static func bone(_ a: V3,_ b: V3,_ fwd: V3) -> M4 { let y = normalize(a-b); var z = fwd-y*dot(fwd,y); z = normalize(z); let x = cross(y,z); return M4(V4(x,0),V4(y,0),V4(z,0),V4(a,1)) }
  static func fk(_ P: Pose) -> Sk { var K = Sk(); let R0 = T4(P.root)*R4(P.yaw,ey)*M4(P.pel); K.pel = R0; K.che = R0*T4(V3(0,yWa-yRoot,0))*M4(P.che); K.nk = K.che*T4(V3(0,yNk-yWa,-0.008))*M4(P.nk); K.hd = K.nk*T4(V3(0,yHd-yNk,0.004))*M4(P.hd)
    for i in 0..<2 { let s = sd(i); K.ua[i] = K.che*T4(V3(s*xSh,ySh-yWa,-0.008))*M4(P.sh[i]); K.fa[i] = K.ua[i]*T4(V3(0,-A1,0))*R4(-P.el[i],ex); K.ha[i] = K.fa[i]*T4(V3(0,-A2,0))*M4(P.wr[i])
      let h = (R0*V4(s*xHip,yHip-yRoot,0,1)).xyz3, a = P.ft[i].a; var d = a-h; let L = length(d); let mx = L1+L2-0.0015; if L > mx { K.stretch = max(K.stretch,L-mx); d *= mx/L }; let l = min(L,mx); let fw = V3(sin(P.yaw+P.ft[i].yaw*0.6+s*P.kn[i]),0,cos(P.yaw+P.ft[i].yaw*0.6+s*P.kn[i])); let u = d/l; let c = (L1*L1+l*l-L2*L2)/(2*l); let hh = max(0,L1*L1-c*c).squareRoot(); let n = normalize(fw-u*dot(fw,u)); let k = h+u*c+n*hh; let an = h+d; K.th[i] = bone(h,k,n); K.sh[i] = bone(k,an,n); K.ft[i] = T4(an)*R4(P.yaw+P.ft[i].yaw,ey)*R4(P.ft[i].pitch,ex); K.to[i] = K.ft[i]*T4(V3(0,yBall,zBall))*R4(-P.ft[i].toe,ex) }
    return K }
  /// 走路：一步踩在一拍上（每分钟 93 拍）。脚跟先着地，踩平，再从脚尖蹬出去；踩住的那只脚在地上不滑
  static let wT: Float = 2*60/93, wL: Float = 0.98
  static func rotX(_ v: V3,_ a: Float) -> V3 { V3(v.x,v.y*cos(a)-v.z*sin(a),v.y*sin(a)+v.z*cos(a)) }
  static func stepFoot(_ t: Float,_ i: Int) -> Foot { let s = sd(i); let u = t/wT+(i == 0 ? 0 : 0.5); let n = floor(u), p = u-n; let st: Float = 0.61, lead: Float = 0.205; func plant(_ k: Float) -> Float { (k-(i == 0 ? 0 : 0.5))*wL+lead }; let X = s*0.047
    let ba = V3(0,-yBall,-zBall), he = V3(0,yAnk,-zHeel) // 从脚掌、脚跟到脚踝
    func stance(_ q: Float,_ z: Float) -> Foot { var F = Foot(); F.yaw = s*0.07; if q < 0.09 { let a = -0.33*(1-ss(0,0.09,q)); F.pitch = a; F.a = V3(X,0,z+zHeel)+rotX(he,a) } else { let a = 0.92*pow(lin(0.30,st,q),1.7); F.pitch = a; F.toe = a; F.a = V3(X,yAnk+yBall,z+zBall)+rotX(ba,a) }; return F }
    if p < st { return stance(p,plant(n)) }; let A = stance(st,plant(n)), B = stance(0,plant(n+1)); let q = (p-st)/(1-st); let e = q*q*(3-2*q); var F = Foot(); let ez0 = mix(q,e,0.62); F.a = V3(X-s*0.006*sin(PI*q),mix(A.a.y,B.a.y,ss(0,0.85,q))+0.030*sin(PI*pow(q,0.85)),mix(A.a.z,B.a.z,ez0)); F.pitch = mix(A.pitch*(1-ss(0,0.62,q)),B.pitch,ss(0.45,1,q))+0.10*sin(PI*q)*(1-q); F.toe = A.toe*(1-ss(0,0.35,q))-0.10*ss(0.5,1,q); F.yaw = s*0.07; return F }
  static func walk(_ t: Float) -> Pose { var P = Pose(); let w = 2*PI*t/wT; let v = wL/wT; P.ft = [stepFoot(t,0),stepFoot(t,1)]
    // 左脚着地在 w = 0；身子在单脚撑着的时候最高、往那只脚偏
    let bob = -0.030-0.0150*cos(2*w-0.55); P.root = V3(0.020*sin(w-0.15),yRoot+bob,v*t+0.008*sin(2*w+0.6)); let py = -0.115*cos(w), pr = 0.055*sin(w-0.25); P.pel = Q(py,ey)*Q(-pr*0.8,ez)*Q(0.035,ex); P.che = Q(-py*1.75,ey)*Q(pr*1.0,ez)*Q(-0.030+0.012*cos(2*w),ex); P.nk = Q(py*0.5,ey)*Q(0.02,ex); P.hd = Q(py*0.25,ey)*Q(-0.02-0.014*cos(2*w-0.9),ex)*Q(-pr*0.25,ez)
    for i in 0..<2 { let s = sd(i); let a = -s*cos(w-0.22); let f = -0.05+0.36*a; P.sh[i] = Q(-f,ex)*Q(s*(0.150+0.02*sin(2*w)),ez)*Q(-s*0.18,ey); let la = -s*cos(w-0.55); P.el[i] = 0.30+0.17*la+0.05; P.wr[i] = Q(0.10*(-s*cos(w-0.95)),ex)*Q(-s*0.04,ez) }; P.kn = [0.05,0.05]; return P }
  /// 站着：呼吸，重心慢慢从一只脚换到另一只脚，头偶尔偏一下
  static func stand(_ t: Float) -> Pose { var P = Pose(); let br = sin(t*2*PI/3.4), sw = sin(t*2*PI/7.2)+0.25*sin(t*2*PI/3.1+1); P.root = V3(0.018*sw+0.012,yRoot-0.0095+0.0012*br,0.004*sin(t*0.9)); P.pel = Q(0.030*sw+0.03,ez)*Q(0.05*sw,ey)*Q(0.02,ex); P.che = Q(-0.036*sw-0.03,ez)*Q(-0.05*sw,ey)*Q(-0.022-0.012*br,ex); P.nk = Q(0.02,ex)*Q(0.05*sin(t*0.62),ey); P.hd = Q(0.05*sin(t*0.62+0.5),ey)*Q(0.035*sin(t*0.45+1),ez)*Q(0.012*br+0.02*sin(t*0.7),ex)
    for i in 0..<2 { let s = sd(i); P.ft[i] = Foot(a: V3(s*0.066,yAnk,i == 0 ? 0.012 : -0.010),pitch: 0,yaw: s*0.16,toe: 0); P.sh[i] = Q(0.03+0.02*sin(t*0.8-0.5+s),ex)*Q(s*(0.135+0.008*br),ez)*Q(-s*0.25,ey); P.el[i] = 0.26+0.03*sin(t*0.9-0.8+s); P.wr[i] = Q(-s*0.05,ez) }; return P }
  /// 眨眼：每隔几秒一次，合一下就开
  static func blink(_ t: Float) -> Int { let k = floor(t/3.1); let a = t-k*3.1-0.7-1.4*hash2(Int(k)+40,8); return a < 0 || a > 0.17 ? 0 : a < 0.035 || a > 0.115 ? 1 : 2 }
  /// 把这一帧的她放进画面：M 是她站的地方
  static func put(_ f: inout Fr,_ P: Pose,_ M: M4) { let K = fk(P); func A(_ n: String,_ m: M4) { f.add("@h_"+n,vin(M*m)) }; let mir = S4(V3(-1,1,1)); let far = (M*V4(0,-50,0,1)).xyz3
    A("pel",K.pel); A("che",K.che); A("neck",K.nk); A("head",K.hd); A("bob",K.hd); for k in 0..<3 { if k == P.eye { A("eye\(k)",K.hd) } else { hide(&f,"@h_eye\(k)",far) } }; for k in 0..<4 { if k == P.mou { A("mou\(k)",K.hd) } else { hide(&f,"@h_mou\(k)",far) } }
    for i in 0..<2 { let m = i == 0 ? M4(1) : mir; A("uar",K.ua[i]*m); A("far",K.fa[i]*m); for k in 0..<4 { if k == P.han[i] { A("han\(k)",K.ha[i]*m) } else { hide(&f,"@h_han\(k)",far) } }; A("tha",K.th[i]*m); A("shi",K.sh[i]*m); A("foo",K.ft[i]*m); A("toe",K.to[i]*m) } }
  static func kit() { headKit(Look()); bodyKit() } }
extension M4 { init(_ d: Float) { self.init(diagonal: V4(repeating: d)) } }
