import Foundation
import simd
// ───────── 第十三稿 · 排出来的字：平面、纸艺、动态图形 ─────────
// 用户（2026-12-25）：“能不能把歌词演出有机融入场景空间中，而不是置于顶层”“这些字符可以穿插在柱体之间，形成空间纵深感”。
// 所以这里的字全是搭在场景里的实物：坐标、大小、朝向写死在世界里，不跟镜头；都有撑着它、吊着它的东西；一句里的字前后错开，柱子和人真的会挡住它。
// 201 前半：一把纸扇绕着她脚边一瓣一瓣铺开，后一瓣比前一瓣抬得高一点，像花开；收的时候一口气合成一把，留在脚边
// 201 后半：两根竿灯，左边那根立在鸟居里头深处，右边那根绑在岛边的矮朱栏上，鸟居的柱子插在两根中间。每唱两个字，竿子从底下接一节
// 205：立版古，五块布景板原来脸朝下趴在台上，唱到就翻起来立住；两头的靠前、中间的靠后，她站在当中
// 206 尾巴：第 21 句前两字是右边副柱上的两块袖看板，唱到就绕着竖轴转过来
// 208：三条长幡，一条吊在副柱前头，一条在两根柱子之间，一条在柱子后头；拧着的那一下往下走，字就翻出来
// 图都是 lyr/f_*.png（tools 里的画具画的）。第 20 句在 L4Hana.swift。

/// 旋钮：调样子用，不给文件就是默认值
nonisolated(unsafe) var knT: [String:Float]? = nil
func kn(_ n: String,_ d: Float) -> Float { if knT == nil { var o: [String:Float] = [:]; if let p = ProcessInfo.processInfo.environment["KN"], let s = try? String(contentsOfFile: p,encoding: .utf8) { for l in s.split(whereSeparator: { $0 == "\n" || $0 == ";" }) { let q = l.split(separator: " "); if q.count >= 2, let v = Float(q[1]) { o[String(q[0])] = v } } }; knT = o }; return knT![n] ?? d }

/// 一张平的板。r、u 可以不是单位长，用来压扁、收窄；em 是自己发多少光
func fPl(_ f: inout Fr,_ n: String,_ p: V3,_ r: V3,_ u: V3,_ s: Float,_ lit: Float,_ col: V3 = V3(1,1,1),a: Float = 1,on: Float = 1,off: Float = 0,md: Float = 1,em: Float = 0.16) { f.card(Cd(n: n,p: p,r: r,u: u,s: s,md: md,on: on,off: off,a: a,lit: lit,col: col,em: em)) }
/// 贴一枚贴纸：k 是贴下去以后过了几秒。抛起来转大半圈，落下来按住
func fSt(_ f: inout Fr,_ n: String,_ p: V3,_ r: V3,_ u: V3,_ s: Float,_ k: Float,_ lit: Float) { if k <= 0 { return }; let z = spr(k,10.5,0.62), w = 1-min(1,z); let N = normalize(cross(r,u)); let a = -1.9*w; let R = r*cos(a)+u*sin(a), U = u*cos(a)-r*sin(a); f.sticker(Cd(n: n,p: p+N*(s*(0.02+0.75*w*(1-w)*2)),r: R,u: U,s: s*stG(k),md: 2,on: 0,a: ss(0,0.02,k),lit: lit),hi: 0.02+0.30*w) }
/// 贴纸怎么来：从很小一点转着长大，过头一点再收住。不许一下子整个冒出来（用户 2026-12-25：“歌词场景元素出现的稍微有一点缺少过渡衔接”）
func stG(_ k: Float) -> Float { max(0.05,spr(k,10.5,0.62)) }
/// 灯管：灭着的时候是一根灰白的玻璃管，g 从 0 到 1 是光从起笔流到收笔，走完就稳在那儿。off 给了就用画好的灭管子那张；亮的比灭的往外 gap 米
/// 霓虹的三种灯色：粉、青、金（用户 2026-12-25：“灯管要发光，且不要太刺眼，要有霓虹灯感”）。hue 给了就按灯管画：管芯近白、外圈是颜色；hw 是管子半径（占图边长几成）
let nePk = V3(1.0,0.13,0.44), neCy = V3(0.04,0.66,1.0), neAu = V3(1.0,0.50,0.10)
func fNeo(_ f: inout Fr,_ n: String,_ p: V3,_ r: V3,_ u: V3,_ s: Float,_ g: Float,_ lit: Float,off: String? = nil,em: Float = 2.4,gap: Float = 0.012,hue: V3? = nil,hw: Float = 0.02) { if let o = off { fPl(&f,o,p,r,u,s,0.62) } else { fPl(&f,n,p,r,u,s,0.46,V3(0.60,0.66,0.76)) }; if g > 0.002 { if let h = hue { f.card(Cd(n: n,p: p+normalize(cross(r,u))*gap,r: r,u: u,s: s,md: 8,on: min(1,g),off: hw,lit: lit,col: h,em: em)) } else { fPl(&f,n,p+normalize(cross(r,u))*gap,r,u,s,lit,on: min(1,g),em: em) } } }
/// 灯管照在后头那张纸上：把那张纸换成画法 7。tube 哪一根灯管，g 亮到几成，rt 纸的图比灯管的图大几倍，col 灯色乘亮度
func neoOn(_ i: inout Ins,_ tube: String,_ g: Float,_ rt: Float,_ col: V3) { if g < 0.002 { return }; i.ext = V4(i.ext.x,Float(lyTx.id(tube))+0.99*min(1,g),7,rt); i.col = V4(col,i.col.w) }
/// 光流过去的快慢：起得快，收得软
func flow(_ x: Float,_ d: Float) -> Float { let k = simd_clamp(x/d,0,1); return 1-(1-k)*(1-k)*(1+0.35*k) }
/// 一口气滑过去：时间点 a、位置 b，中间不停，不回头
func glide(_ a: [Float],_ b: [Float],_ t: Float) -> Float { let n = a.count; if t <= a[0] { return b[0] }; if t >= a[n-1] { return b[n-1] }; var d = [Float](repeating: 0,count: n-1), m = [Float](repeating: 0,count: n); for i in 0..<n-1 { d[i] = (b[i+1]-b[i])/max(1e-4,a[i+1]-a[i]) }; for i in 1..<n-1 { m[i] = d[i-1]*d[i] <= 0 ? 0 : 2*d[i-1]*d[i]/(d[i-1]+d[i]) }; var i = 0; while t > a[i+1] { i += 1 }; let h = a[i+1]-a[i], u = (t-a[i])/h, u2 = u*u, u3 = u2*u; return (2*u3-3*u2+1)*b[i]+(u3-2*u2+u)*h*m[i]+(3*u2-2*u3)*b[i+1]+(u3-u2)*h*m[i+1] }

// ── 实体件：竿、绳、木头、布 ──
let fBam = V3(0.40,0.36,0.11), fWood = V3(0.115,0.040,0.036), fRope = V3(0.60,0.39,0.15), fAi = V3(0.012,0.034,0.105)
func fRod(_ f: inout Fr,_ k: String,_ a: V3,_ b: V3,_ r: Float,_ c: V3,_ e: Float = 0.03) { f.add("lyrod#"+k,rodI(a,b,r,c,e)) }
/// 方木：x、y、z 是三条边（带长度）
func fBox(_ f: inout Fr,_ k: String,_ p: V3,_ x: V3,_ y: V3,_ z: V3,_ c: V3,_ e: Float = 0.02) { f.add("box#"+k,Ins(M4(V4(x,0),V4(y,0),V4(z,0),V4(p,1)),c,e)) }
/// 一片布：四个角给定，图横里取 u0…u1，竖里取 v0%…v1%（从下往上）。相邻两片共用一条边，接得上，没有缝
func fQuad(_ f: inout Fr,_ k: String,_ n: String,_ lb: V3,_ rb: V3,_ lt: V3,_ rt: V3,_ u0: Float,_ u1: Float,_ v0: Int,_ v1: Int,_ lit: Float,_ em: Float,_ col: V3 = V3(1,1,1)) { let a = (lb+lt)/2, b = (rb+rt)/2; var i = Ins(M4(V4(b-a,u0),V4(lt-lb,u1),V4(rt-rb,lit),V4(a,2)),col,em,k: 71,y: 1,z: lit,bend: Float(v0)+min(0.4995,Float(v1)/200)); i.ext = V4(Float(lyTx.id(n)),1,1,0); f.dyn["gly#"+k] = [i] }

// ───────── 201 第 11 句：纸扇 ─────────
func fKasa11(_ f: inout Fr,_ u: Float,_ t: Float) { let L = lcF(11); let n = L.count; let Y = V3(0,1,0), O = sbP; let st = 2*PI/Float(n), ph0 = kn("a_ph",-33)*PI/180; let lit = kn("a_lit",1.05), M = kn("a_M",1.03), ri: Float = 1.70, S = 1.896*M
  let cl = s5((t-90.08)/0.66), sw = Float(n-1)*cl // 合扇：一口气扫到最后一瓣
  let fo = s5((t-90.46)/0.44) // 再收成一把
  func T0(_ i: Int) -> Float { i == 0 ? 85.80 : L[i].t-kn("a_ld",0.19) }
  // 脚边的扇轴：一圈细竹
  f.add("lyrng#a",Ins(M4(V4(1.28,0,0,0),V4(0,0,1.28,0),V4(0,-1.28,0,0),V4(O+Y*0.045,1)),fBam,0.05))
  for i in 0..<n { let t0 = T0(i), x = t-t0; if x <= 0 { continue }; let k = spr(x,14,0.66); let a = max(Float(i),sw)-(i == 0 ? 0 : 1-k); let w = (i == 0 ? max(0.12,k) : 1)*mix(1,0.17,fo)
    // 每一瓣从扇轴往外抬。后一瓣压在前一瓣底下，从它下面抽出来，不会从唱过的字上扫过去
    let tl = mix(kn("a_t0",4.0)+kn("a_t1",0.25)*Float(n-1-i),1.2,cl)*PI/180, y0 = 0.050+0.030*Float(n-1-i)
    func pt(_ ph: Float,_ rho: Float,_ dy: Float) -> V3 { let d = V3(cos(ph),0,sin(ph)); return O+d*(ri+(rho-ri)*cos(tl))+Y*(y0+(rho-ri)*sin(tl)+dy) }
    let ph = ph0+a*st; let d = V3(cos(ph),0,sin(ph)); let v = d*cos(tl)+Y*sin(tl), r = cross(d,Y); let N = cross(r,v); let p = pt(ph,2.575*M,0); let c = L[i].c
    let fc = c == "と" ? "f_kt" : i%2 == 0 ? "f_ks" : "f_kk\((i/2)%3)", bk = c == "と" ? "f_kt_b" : i%2 == 0 ? "f_ks_b" : "f_kk_b"
    fPl(&f,bk,p-N*0.013,r*w,v,S,lit*0.92,em: 0.10); fPl(&f,fc,p,r*w,v,S,lit,em: 0.17)
    // 扇骨：底下一根竹，从扇轴一直撑到外沿；上面一圈细灯管，铺开就从扇柄往外流亮，合扇以前光先退回去
    let pe = ph-st*0.5*w*0.97; fRod(&f,"a\(i)",O+V3(cos(pe),0,sin(pe))*1.28+Y*0.045,pt(pe,3.36*M,-0.035),0.022,fBam)
    let g = flow(x-0.10,0.40)*(1-s5((t-89.98-0.012*Float(i))/0.22)); fNeo(&f,"f_rn_on",p+N*0.0125,r*w,v,S,g,kn("a_nl",0.62),em: kn("a_ne",2.2),gap: 0.010,hue: neCy,hw: 0.009) }
  // 整圈唱满的那一下，胖星星贴在圈外的石台上
  let k = t-89.90; if k > 0 { let ph = ph0+(Float(n)+kn("a_sa",0.45))*st; let d = V3(cos(ph),0,sin(ph)); let e = rot(d,Y,0.16); fSt(&f,"st_hoshi",O+Y*0.035+d*kn("a_sr",4.55),cross(e,Y),e,kn("a_ss",1.7),k,0.6) } }

// ───────── 201 第 12 句：竿灯 ─────────
func fKanto12(_ f: inout Fr,_ u: Float,_ t: Float) { if t < 89.0 { return }; let L = lcF(12); let Y = V3(0,1,0), O = sbP; let lit = kn("b_lit",0.74)
  let rows: [[Int]] = [[0,1],[2,3],[4,5],[6,7],[8,9],[10,11],[12]]; func T(_ k: Int) -> Float { k == 0 ? 90.62 : L[rows[k][0]].t-0.20 }
  let foot = [V3(kn("b_lx",5.0),0,kn("b_lz",-4.1)),V3(kn("b_rx",-9.7),0,kn("b_rz",9.55))], bhs = [kn("b_lh",3.5),kn("b_rh",3.9)], ybs = [kn("b_ly",4.9),kn("b_ry",3.7)], yws = [kn("b_lw",6),kn("b_rw",-8)]; let ends = 1-s5((t-95.72)/0.34)
  for g in 0..<2 { let ks = g == 0 ? [0,1,2] : [3,4,5,6]; let bh = bhs[g], bs = bh/0.66, F = O+foot[g]; let sway: Float = 0.006*sin(t*0.9+Float(g)*1.7); let yw = yws[g]*PI/180; let N = V3(-cos(yw),0,sin(yw)); let r = rot(normalize(cross(Y,N)),N,sway), up = rot(Y,N,sway); let step = bh*1.21
    // 底下接一节，上面整串就往上顶一节：新的一排从底下撑开，谁也不穿过谁
    let q = ks.map { spr(t-T($0),9.5,0.74) }; func yt(_ j: Int) -> Float { var y = ybs[g]+bh*0.56-step*(1-q[j]); for m in (j+1)..<max(j+1,ks.count) { y += (ks[m] == 6 ? 1.12 : 1)*step*q[m] }; return y }
    // 立起来：木座先从台面里升上来，竹竿再从座子里一节一节抽高，四根绳跟着放长、绷紧
    let t0: Float = g == 0 ? 89.02 : 89.30, gb = s5((t-t0)/0.50), gr = simd_clamp(spr(t-t0-0.34,6.2,0.80),0,1.06); if gb <= 0 { continue }
    let top = max(0.10,max(2.4,yt(0)+0.30)*gr); func at(_ x: Float,_ y: Float,_ z: Float = 0) -> V3 { F+r*x+up*y+N*z }
    // 竿子、竹节、木座、拉绳
    fRod(&f,"b\(g)p",at(0,0),at(0,top),0.115,fBam); for j in 0..<10 { let y = min(max(0.1,top-0.35-1.95*Float(j)),max(0.05,top-0.05)); fRod(&f,"b\(g)n\(j)",at(0,y-0.045),at(0,y+0.045),0.150,V3(0.56,0.50,0.20)) }
    if g == 0 { do { let by = mix(-0.60,0,gb); let gd = V3(0.86,0.62,0.24); fBox(&f,"b0",F+Y*(by+0.16),V3(1.62,0,0),V3(0,0.32,0),V3(0,0,1.62),fWood); fBox(&f,"b0u",F+Y*(by+0.42),V3(1.16,0,0),V3(0,0.24,0),V3(0,0,1.16),fWood*1.25)
      // 两层台子，边上包铜条，四角各一颗铜钉；中间一道箍把竿子卡住
      for (j,(h,y)) in [(Float(0.81),Float(0.32)),(0.58,0.54)].enumerated() { let c = [V3(-h,by+y,-h),V3(h,by+y,-h),V3(h,by+y,h),V3(-h,by+y,h)]; for m in 0..<4 { fRod(&f,"b0e\(j)_\(m)",F+c[m],F+c[(m+1)%4],0.030,gd); fRod(&f,"b0k\(j)_\(m)",F+c[m]-Y*0.05,F+c[m]+Y*0.05,0.062,gd) } }
      fRod(&f,"b0h",F+Y*(by+0.52),F+Y*(by+0.66),0.23,gd) }; for (j,a) in [V3(1.4,0.03,1.4),V3(-1.4,0.03,1.4),V3(1.4,0.03,-1.4),V3(-1.4,0.03,-1.4)].enumerated() { fRod(&f,"b0r\(j)",at(0,max(0.05,min(top-0.2,4.0))),F+mix(Y*0.1,a,min(1,gr*1.4)),0.026,fRope) } }
    else { for (j,y) in [Float(0.42),0.80].enumerated() { fRod(&f,"b1t\(j)",at(0,y-0.10),at(0,y+0.10),0.20,fRope) }; for (j,a) in [V3(-1.55,0.80,-1.75),V3(1.45,0.80,1.30)].enumerated() { fRod(&f,"b1r\(j)",at(0,max(0.05,min(top-0.2,3.0))),F+a,0.026,fRope) } }
    for (j,kr) in ks.enumerated() { let x0 = t-T(kr); if x0 <= 0 { continue }; let one = rows[kr].count == 1; let k = min(1,q[j]*1.05); let y = yt(j); let hw = bh*0.585; let sz: Float = one ? 1.10 : 1
      if !one { fRod(&f,"b\(kr)x",at(-hw*1.28*k,y,0.10),at(hw*1.28*k,y,0.10),0.062,fBam) }
      for (m,i) in rows[kr].enumerated() { let sy = max(0.04,q[j]); let sg: Float = m == 0 ? 1 : -1; let xx: Float = one ? 0 : (m == 0 ? -hw : hw)*k
        // 挂在横杆上：撑开时荡一下就停。灯箱是一圈纸，八片在前、五片在后
        let an: Float = sg*0.05*exp(-4.5*max(0,x0))*sin(6.0*x0)+0.006*sin(t*1.0+Float(i)*1.3); let a = rot(up,N,an), R = rot(r,N,an); let hk = at(xx,y,0.10); let H = bh*sz, B = bs*sz; let c = hk-a*(0.10*H+H*0.5*sy); let ax = 0.357*B, bz = 0.235*B
        let gl = flow(t-L[i].t+0.07,0.34)*ends; let em = 0.10+kn("b_pe",0.15)*gl
        fRod(&f,"b\(i)h",hk,hk-a*(0.10*H),0.028,fRope)
        let nm = L[i].c == "と" ? "f_nt" : i%2 == 0 ? "f_ns" : "f_nk", hue = L[i].c == "と" ? neAu : i%2 == 0 ? nePk : neCy
        func rim(_ th: Float) -> V3 { R*(-cos(th)*ax)+N*(sin(th)*bz) }; for q in 0..<13 { let fr = q < 8; let t0 = fr ? PI*Float(q)/8 : PI+PI*Float(q-8)/5, t1 = fr ? PI*Float(q+1)/8 : PI+PI*Float(q-7)/5; let h = a*(B*0.5*sy); let A = c+rim(t0), D = c+rim(t1); let ua = 0.5-cos(t0)*0.357, ub = 0.5-cos(t1)*0.357; fQuad(&f,"bl\(i)_\(q)","f_cl",A-h,D-h,A+h,D+h,ua,ub,0,99,lit,em); if fr { neoOn(&f.dyn["gly#bl\(i)_\(q)"]![0],nm+"_on",gl,1/kn("b_ns",0.98),hue*kn("b_gw",0.62)) } }
        for (e,s) in [Float(1),-1].enumerated() { f.add("cyl#b\(i)c\(e)",Ins(M4(V4(R*(0.60*B),0),V4(a*(0.060*B),0),V4(N*(0.42*B),0),V4(c+a*(s*(H*0.5*sy+0.020*B)),1)),fWood,0.03)) }
        // 灯管字：架在灯箱前头，唱到哪个字哪个字才通电
        fNeo(&f,nm+"_on",c+N*(bz+0.10),R,a*sy,B*kn("b_ns",0.98),gl,kn("b_nl",1.0),off: nm+"_off",em: kn("b_ne",1.7),hue: hue,hw: 0.028) } }
    // 月兔坐在右边竿头，竿子接一节，它就高一节
    if g == 1 { let s = kn("b_us",2.7); let tl = 0.03*sin(t*1.1); let R = rot(r,N,tl), a = rot(up,N,tl); f.card(Cd(n: "st_usagi",p: at(0,top+s*0.33,0.16),r: R,u: a,s: s,md: 2,on: 0,lit: lit)) } } }

// ───────── 205 第 19 句：立版古 ─────────
let zc13 = V3(uX,1.45,0)
func fBook19(_ f: inout Fr,_ u: Float,_ t: Float) { let L = lcF(19); let Y = V3(0,1,0); let lit = kn("c_lit",1.0); let eye = zc13+V3(-33.4,0,-4.0)
  // 板轴的位置（x 往远处、z 往右）、板边长。头一块和末一块挂在鸟居两侧的横枋底下，夹在近柱和主柱中间，从上往下翻；中间三块脚踩台面，从下往上翻，“徹”最靠后
  let pos: [V3] = [V3(kn("c_x0",-4.2),kn("c_y0",5.05),-kn("c_z0",7.75)),V3(kn("c_x1",2.2),0,kn("c_z1",-4.3)),V3(kn("c_x2",7.2),0,kn("c_z2",0.1)),V3(kn("c_x3",2.6),0,kn("c_z3",4.4)),V3(kn("c_x4",-4.2),kn("c_y0",5.05),kn("c_z0",7.75))]; let sz: [Float] = [3.0,3.1,3.4,3.1,3.0], leg: [Float] = [0.10,0.85,kn("c_l2",1.9),0.85,0.10]; let hang = [true,false,false,false,true]
  let show: [Float] = [kn("c_s0",121.60),121.70,121.82,L[3].t-0.16,L[4].t-0.36] // 开头等翻页柱让开；末一字唱完半秒翻页柱就扫过来，所以提前翻好
  /// 翻起来：th 是 90° 趴着（脸朝下），0 是立直
  func th(_ i: Int) -> Float { (PI/2-0.03)*(1-spr(t-show[i],7.5,0.76)) }
  func ax(_ i: Int) -> (V3,V3,V3) { let P = zc13+pos[i]; let e = eye-P; let N = normalize(mix(V3(-1,0,0),normalize(V3(e.x,0,e.z)),hang[i] ? 0.55 : 0.8)); return (P,N,normalize(cross(Y,N))) }
  for i in 0..<5 { let (P,N,R) = ax(i); let q = th(i); let U = Y*cos(q)+N*sin(q); let n = cross(R,U); let w = sz[i], h = leg[i]; let c = hang[i] ? P-U*(h+w/2) : P+Y*0.03+U*(h+w/2); let g = flow(t-show[i]-0.34,0.60)
    // 底板是实木，正面贴一张深藍的纸
    fBox(&f,"c\(i)",c-n*0.07,R*w,U*w,n*0.12,fAi,0.01); fPl(&f,"f_bn",c,R,U,w/0.84,lit,em: kn("c_be",0.05)); let hue = i%2 == 0 ? neCy : nePk; do { let j = (f.lyc["f_bn"] ?? 1)-1; if f.dyn["cdq#f_bn_\(j)"] != nil { neoOn(&f.dyn["cdq#f_bn_\(j)"]![0],"f_e\(i)_on",g,10+1/(0.84*kn("c_fs",1.10)),hue*kn("c_gw",0.55)) } }
    if hang[i] { // 横枋底下绑一根竹，竹上两圈麻绳吊着板；竹的里头那端再用绳子拉回横枋
      let s: Float = i == 0 ? 1 : -1; let bz = zc13.z-s*9.2; let A = V3(P.x,P.y+0.24,bz-s*0.75), B = P+R*(s*(w/2+0.30))+Y*0.24; fRod(&f,"c\(i)h",A,B,0.095,fBam); fRod(&f,"c\(i)r",B-R*(s*0.18),V3(P.x,zc13.y+6.50,bz+s*0.40),0.030,fRope); for k in [Float(-0.30),0.30] { let q0 = P+R*(k*w)+Y*0.24; fRod(&f,"c\(i)k",q0-Y*0.13,q0+Y*0.13,0.13,fRope); fRod(&f,"c\(i)k2",q0,P+R*(k*w)-U*0.12-n*0.07,0.035,fRope) }; fRod(&f,"c\(i)w",V3(P.x,P.y+0.10,bz),V3(P.x,P.y+0.38,bz),0.16,fRope) }
    else { for s in [Float(-1),1] { fBox(&f,"c\(i)l",P+Y*0.03+U*(h/2)+R*(s*w*0.36)-n*0.07,R*0.16,U*h,n*0.10,fWood); let k = max(0,cos(q)); fRod(&f,"c\(i)b",c+U*(w*0.22)+R*(s*w*0.36)-n*0.13,P+Y*0.03+R*(s*w*0.36)-N*(0.12+1.5*k),0.045,fWood) } }
    // 边框是一圈细灯管：字唱到，光从铰链那边往两头流，到对边合上，流一遍就稳住。青、淡粉交替；底下另放一盏灯，照亮台面和柱子
    let tc = i%2 == 0 ? V3(kn("c_ar",0.05),kn("c_ag",0.70),kn("c_ab",1.10)) : V3(1.0,kn("c_bg",0.18),kn("c_bb",0.45)); let hd = 1.18*flow(t-max(L[i].t,kn("c_t0",121.70))+0.04,kn("c_td",0.36)); let hs: Float = hang[i] ? 1 : -1, b = w/2-0.03, fc = c+n*0.055; let tp: [(Float,Float)] = [(0,1),(1,1),(1,0.5),(1,0),(1,-0.5),(1,-1),(0,-1)], tq: [Float] = [0.12,0.31,0.44,0.56,0.69,0.88]
    for sd in [Float(-1),1] { for j in 0..<6 { let g1 = 1-ss(-0.14,0.04,tq[j]-hd); func at(_ q: (Float,Float)) -> V3 { fc+R*(sd*q.0*b)+U*(hs*q.1*b) }; fRod(&f,"c\(i)n",at(tp[j]),at(tp[j+1]),w*kn("c_tr",0.0135),mix(V3(0.34,0.37,0.42),tc,g1),0.05+kn("c_te",4.4)*g1) } }
    let lp = min(1,hd/1.18); if lp > 0.01 { let Pl = hang[i] ? c-N*0.75-Y*(w*0.42) : P+N*0.75+Y*0.45; f.lamps.append(lmp(Pl,0.20,tc,kn(hang[i] ? "c_lh" : "c_lp",hang[i] ? 190 : 190)*lp)) }
    // 字：和纸，两张错开当厚度，离板二十厘米；中间一圈灯管，光打在藍板上
    let s = w*kn("c_fs",1.10); fNeo(&f,"f_e\(i)_on",c+n*0.09,R,U,s,g,kn("c_nl",1.0),em: kn("c_ne",1.5),hue: hue,hw: 0.013); let pt = mix(V3(1,1,1),i%2 == 0 ? V3(kn("c_pr",0.10),kn("c_pg",0.60),1.0) : V3(1.0,0.66,0.82),g) /* 和纸透着后头的灯色 */; let cy = i%2 == 0 ? g : 0 /* 青纸在暖灯底下会反成灰，通电后少反光、多透光 */; fPl(&f,"f_p\(i)",c+n*0.165,R,U,s,0.50*(1-0.7*cy),pt,em: 0.05); fPl(&f,"f_p\(i)",c+n*0.20,R,U,s,lit*mix(1,kn("c_pl",0.28),cy),pt,em: mix(kn("c_fe",0.42),kn("c_pe",2.6),cy)) }
  // 纸浪：两排，挡住板脚。一片正好两个浪，左右接得上；都收在台子的栏杆里头
  for row in 0..<2 { let half: Float = row == 0 ? kn("c_w0",3.3) : 6.6, X: Float = row == 0 ? kn("c_wx",5.6) : 9.6; let m = row == 0 ? 2 : 4; for i in 0..<m { let k = spr(t-(121.62+0.06*Float(i)+0.10*Float(row)),9,0.76); let q = (PI/2-0.03)*(1-k); let N = V3(-1,0,0), R = V3(0,0,1); let U = Y*cos(q)+N*sin(q); let w = 2*half/Float(m)/0.664*1.004; let z = (Float(i)-Float(m-1)/2)*2*half/Float(m); fPl(&f,"f_wa",zc13+V3(X,0.02,z)+U*(w*0.08),R,U,w,lit*(row == 0 ? 0.95 : 0.6),em: 0.10) } }
  // 胖星星贴在“目”的板子左下角，让开字
  let k = t-123.28; if k > 0 { let (P,N,R) = ax(4); let w = sz[4]; let a = rot(Y,N,-0.22); fSt(&f,"st_hoshi",P-Y*(leg[4]+w*0.97)-R*(w*0.47)+N*0.26,cross(a,N),a,kn("c_ss",1.25),k,lit) } }

// ───────── 第 21 句前两字：右边横枋外侧的两块袖看板。206 从头就挂着，条纹那面朝外；唱到就绕竖轴转过来。大幕扫过来，真的挡住它 ─────────
func fGando21(_ f: inout Fr,_ t: Float) { let L = lcF(21); let Y = V3(0,1,0); let lit = kn("e_lit",1.05); let zz = kn("e_z",10.88); let P = sbP+V3(kn("e_x",-3.6),0,zz); let y0 = kn("e_y",10.25), dy = kn("e_s",2.5)+0.15, w = kn("e_s",2.5); let e = sbP+V3(-30,0,16)-P; let N0 = normalize(V3(e.x,0,e.z))
  // 两根铁臂从上头那道横枋伸出来，夹着一根竖轴；底下一根拉条回到横枋
  do { let y = y0+dy*0.5+0.05, bz = -(zz-9.2); fRod(&f,"e0",P+V3(0,y,bz),P+V3(0,y,w*0.5+0.12),0.060,V3(0.05,0.045,0.06)); fRod(&f,"e1",P+V3(0,12.05,bz+0.3),P+V3(0,y,w*0.42),0.035,V3(0.05,0.045,0.06)); fRod(&f,"e2",P+V3(0,y0-dy*0.5,-w*0.5-0.05),P+V3(0,y0-dy*0.5,w*0.5+0.05),0.045,V3(0.05,0.045,0.06)) }; fRod(&f,"ev",P+Y*(y0+dy*0.5+0.10),P+Y*(y0-dy*1.5-0.10),0.045,V3(0.05,0.045,0.06))
  for i in 0..<2 { let x = t-(L[i].t-kn("e_ld",0.32)); let k = spr(x,9,0.76); let th = PI*(1-k)+0.010*sin(t*1.1+Float(i)); let N = rot(N0,Y,th), R = normalize(cross(Y,N)); let c = P+Y*(y0-dy*Float(i)); fBox(&f,"e\(i)",c,R*w,Y*w,N*0.16,V3(0.030,0.014,0.018)); let s = w/0.805
    fPl(&f,"f_mb",c-N*0.094,-R,Y,s,lit,em: 0.14); fPl(&f,"f_m\(i)",c+N*0.094,R,Y,s,lit,em: 0.30); fNeo(&f,"f_mn_on",c+N*0.13,R,Y,s,flow(x-0.26,0.40),kn("e_nl",0.8)) } }

// ───────── 208 第 22 句：长幡 ─────────
func fFuki22(_ f: inout Fr,_ u: Float,_ t: Float) { if u > 5.2 { return }; let L = lcF(22); let Y = V3(0,1,0); let lit = kn("g_lit",0.60); let tR: Float = 8248.0/60+4*60/93 // 松手
  let gs: [[Int]] = [[0,1,2],[3,4,5,6],[7,8,9,10]]; let eye = zc13+V3(-32,0,9)
  let top: [V3] = [V3(kn("g_x0",-5.8),kn("g_y0",12.35),kn("g_z0",14.6)),V3(kn("g_x1",-0.95),kn("g_y1",15.8),kn("g_z1",12.7)),V3(kn("g_x2",3.2),kn("g_y2",16.2),kn("g_z2",4.9))]; let hws: [Float] = [kn("g_w0",1.12),kn("g_w1",1.24),kn("g_w2",1.36)]
  for g in 0..<3 { let G = gs[g]; let P0 = zc13+top[g]; let e = eye-P0; let N0 = normalize(V3(e.x,0,e.z)), R0 = normalize(cross(Y,N0)); let hw = hws[g], cell = hw*2.13, hd = cell*0.28, tk = cell*0.72, len = hd+cell*Float(G.count)+tk
    // 拧的位置：在它上面是正面，下面还是反面。一口气往下走，不停
    let kt = [L[G[0]].t-0.30]+G.map { L[$0].t+0.02 }+[L[G.last!].t+0.46], kv = [-cell*0.7]+(0..<G.count).map { hd+cell*(Float($0)+1.36) }+[len+cell*0.7]; let z = glide(kt,kv,t); func S(_ s: Float) -> Float { 1-ss(z-cell*0.5,z+cell*0.5,s) }
    let gu = max(0,t-tR-0.04-0.05*Float(g)); let gust = gu > 0 ? (1-exp(-gu*5))*exp(-gu*1.1) : 0 // 箭一出去，风卷一下
    func P(_ s: Float) -> V3 { let v = s/len; let am = hw*(0.05+0.16*v); return P0-Y*(s*(1-0.03*gust*v))+R0*(am*sin(s*0.55-t*1.5+Float(g)*1.3)*v)+N0*(am*1.2*sin(s*0.8-t*1.9+Float(g)*2.1)*v)+V3(1,0,-0.25)*(2.6*gust*v*v) }
    func W(_ s: Float) -> V3 { let psi = PI*(1-S(s))+0.10*sin(s*0.6-t*1.4+Float(g))*(s/len); return (R0*cos(psi)+N0*sin(psi))*hw }
    // 切成一条条：头三条、每字十二条、尾巴六条。正面、反面各一张，隔一厘米半
    var sl: [(Float,Float,String,Int,Int)] = []; for k in 0..<3 { sl.append((hd*Float(k)/3,hd*Float(k+1)/3,"f_yp\(g)",92-8*(k+1),92-8*k)) }; for (m,i) in G.enumerated() { for k in 0..<12 { let a = hd+cell*(Float(m)+Float(k)/12); sl.append((a,a+cell/12,"f_y\(i)",92-7*(k+1),92-7*k)) } }; for k in 0..<6 { let a = hd+cell*Float(G.count)+tk*Float(k)/6; sl.append((a,a+tk/6,"f_yt\(g)",92-14*(k+1),92-14*k)) }
    let sp = -cell+(len+2*cell)*flow(t-tR-0.02-0.05*Float(g),0.60), kc = g == 1 ? V3(1.0,0.34,0.56) : V3(0.22,0.78,1.0); let u0: Float = 0.5-0.3945, u1: Float = 0.5+0.3945; let em = [kn("g_em",0.09),0.06,kn("g_e2",0.52)][g]; let ti = [V3(kn("g_tr",0.66),0.82,1.0),V3(0.94,0.92,0.90),V3(kn("g_tq",0.50),0.88,1.0)][g] // 场景灯偏橙，藍布先往冷里压一点；第三条背着光，自己多亮一些
    func ed(_ s: Float) -> (V3,V3,V3) { let p = P(s), w = W(s); let n = normalize(cross(w,P(max(0,s-0.05))-P(s+0.05))); return (p-w,p+w,n) }; var A = ed(0); for (q,(a,b,n,v0,v1)) in sl.enumerated() { let B = ed(b); let o0 = A.2*0.0075, o1 = B.2*0.0075; fQuad(&f,"g\(g)f\(q)",n,B.0+o1,B.1+o1,A.0+o0,A.1+o0,u0,u1,v0,v1,lit,em,ti); fQuad(&f,"g\(g)b\(q)",n.hasPrefix("f_yt") ? n : "f_yb\(g)",B.0-o1,B.1-o1,A.0-o0,A.1-o0,u0,u1,v0,v1,lit*0.92,em*0.7,ti)
      // 两条边是光纤：拧过来到哪儿亮到哪儿；箭一出去，一道光从带头跑到带尾
      let m = (a+b)/2, lt = 1-ss(z-cell*0.4,z+cell*0.5,m), pu = exp(-pow((m-sp)/(cell*0.5),2)); let eg = kn("g_fl",0.9)*(0.12+0.88*lt)+kn("g_pu",3.0)*pu; if q < sl.count-1 { for (sd,X0,X1) in [(Float(-1),A.0,B.0),(1,A.1,B.1)] { _ = sd; fRod(&f,"g\(g)e",X0,X1,0.034,mix(kc,V3(1,1,1),0.15+0.4*pu),eg) } }; A = B }
    // 幡头的横竹和吊绳
    let T = ed(0); fRod(&f,"g\(g)t",T.0-R0*0.28,T.1+R0*0.28,0.060,fBam); fHang22(&f,g,P0,R0,hw)
    // 羽箭当坠子，挂在头一条的尾巴上
    if g == 0 { let s = kn("g_as",2.0); let q = P(len-tk*0.36); let sw = 0.07*sin(t*1.3)+0.45*gust; let D = rot(-Y,N0,sw); let c = q+D*(0.30+s*0.44)+N0*0.05; fRod(&f,"g0s",q,q+D*0.42,0.016,fRope); let a = rot(-D,N0,PI/4); f.card(Cd(n: "st_ya",p: c,r: normalize(cross(a,N0)),u: a,s: s,md: 2,on: 0,lit: 1,col: V3(0.50,0.52,0.56)*kn("g_yc",1),em: 0.04)) } } }
/// 三条幡各吊在哪儿：头一条吊在近处那根副柱上斜伸出去的一根竹；第二条吊在大贯挑出来的那头底下；第三条吊在从大贯背后伸出去的两根竹上
func fHang22(_ f: inout Fr,_ g: Int,_ P: V3,_ R: V3,_ hw: Float) { let Y = V3(0,1,0); let O = zc13
  if g == 0 { let a = O+V3(-7.35,13.42,9.75), b = V3(P.x+0.10,O.y+13.42,P.z+hw+0.5); fRod(&f,"g0h",a,b,0.10,fBam); fRod(&f,"g0s1",mix(a,b,0.86),O+V3(-7.2,15.0,11.1),0.026,fRope); for y in [Float(13.25),13.58] { fRod(&f,"g0w",O+V3(-7.2,y-0.07,9.2),O+V3(-7.2,y+0.07,9.2),0.86,fRope) }; for s in [Float(-1),1] { let q = P+R*(s*hw*0.9); fRod(&f,"g0r",q,mix(a,b,(q.z-a.z)/(b.z-a.z)),0.028,fRope) } }
  else if g == 1 { for s in [Float(-1),1] { let q = P+R*(s*hw*0.9); fRod(&f,"g1r",q,V3(O.x-0.70,O.y+16.97,q.z),0.028,fRope); fRod(&f,"g1w",V3(O.x-0.80,O.y+16.93,q.z),V3(O.x+0.80,O.y+16.93,q.z),0.045,fRope) } }
  else { for s in [Float(-1),1] { let q = P+R*(s*hw*0.9); fRod(&f,"g2h",V3(O.x-0.9,O.y+16.84,q.z),V3(P.x+0.5,O.y+16.84,q.z),0.085,fBam); fRod(&f,"g2r",q,V3(q.x,O.y+16.84,q.z),0.028,fRope) } } }

func lyrFlat() {
  l13[201] = { f,e,u,t in fKasa11(&f,u,t); fKanto12(&f,u,t) }
  l13[205] = { f,e,u,t in fBook19(&f,u,t) }
  l13[206] = { f,e,u,t in fHana20(&f,t); fGando21(&f,t) }
  l13[208] = { f,e,u,t in fFuki22(&f,u,t) }
}
