import Foundation
import Metal
import simd
// ───────── 第十三稿 · 搭出来的字：体素 ─────────
// 203 河灯和天灯，207 吊着的大字招牌，32 竹身上刻穿的字，35 千社札。
/// 查看用：LYDBG=1 时把虚化关掉，并报出每件摆在哪
let lyDbg = ProcessInfo.processInfo.environment["LYDBG"] != nil
func lyrVox() { let early = voxLib["@sb_fl"] != nil   // 布景还没装进显存：件跟着一起装；已经装过了就自己补装
  if demo == "cw" || demo == "h2w" { lvKit(); l13[203] = { f,e,u,t in lv203(&f,&e,u,t) }; lxKit(); let was = l13[207]; l13[207] = { f,e,u,t in was?(&f,&e,u,t); lv207(&f,&e,u,t) }; lsKit(); lsMoon(); l13[35] = { f,e,u,t in lv35(&f,&e,u,t) } }
  if demo == "ca" || demo == "h2a", early { lwKit(); for k in [31,80] { l13[k] = { f,e,u,t in lwPlug(&f) } }; l13[32] = { f,e,u,t in lv32(&f,&e,u,t) } }
  if !early { voxLate() } }
/// 渲染器装完以后才造的件，补进去：格面接在总表后头，各自建加速结构
func voxLate() { let ns = voxLib.keys.sorted(); if ns.isEmpty { return }; let n0 = R.qb.length/16; var add: [Quad] = []; for n in ns { let v = voxLib[n]!; v.merge(); var m = Mdl(); m.name = n; m.c = (v.lo+v.hi)/2; m.r = length(v.hi-v.lo)/2; m.li = v.lights; m.ag = v.lights.count > 8 ? v.agg(8) : v.lights; m.ag2 = v.agg(2); m.lods = [Lod(b: R.blas.count,off: n0+add.count,s: v.s,n: v.q.count)]; add += v.q; R.blas.append(R.quadBlas(v)); R.mix[n] = R.mdl.count; R.mdl.append(m); voxLib[n] = nil }
  let nb = R.dev.makeBuffer(length: (n0+add.count)*16,options: .storageModeShared)!; memcpy(nb.contents(),R.qb.contents(),n0*16); add.withUnsafeBytes { _ = memcpy(nb.contents()+n0*16,$0.baseAddress!,$0.count) }; R.qb = nb; print("歌词体素 \(ns.count) 件 \(add.count/1000) 千面") }

// ───────── 小工具 ─────────
/// 画面和世界互换：x 右、y 上都以半个画面高为 1，d 是沿镜头方向多远
struct Vw { let c: Cam, F: V3, Rt: V3, U: V3, H: Float
  init(_ c: Cam) { self.c = c; F = normalize(c.f); Rt = right(c); U = upv(c); H = tan(c.fov*PI/360) }
  func at(_ x: Float,_ y: Float,_ d: Float) -> V3 { c.p+F*d+Rt*(x*H*d)+U*(y*H*d) }
  /// 画面横 x、远 d 的地方落在水面 y0 上的那一点
  func on(_ x: Float,_ d: Float,_ y0: Float) -> V3 { let b = c.p+F*d+Rt*(x*H*d); return b+U*((y0-b.y)/U.y) } }
/// 这件自带光的东西要多亮：k 是到画面上的亮度，把曝光除掉
func own13(_ f: Fr,_ e: Env,_ k: Float) -> Float { k/(6*max(0.05,f.ex*e.ex)) }
let lvCoral = V3(0.62,0.150,0.062), lvAi = V3(0.045,0.135,0.33), lvFuji = V3(0.25,0.155,0.46), lvWood = V3(0.215,0.125,0.085), lvGold = V3(0.86,0.60,0.25)

// ───────── 203 河灯：一个字一盏，漂在她的船边；第二句一盏盏离开水面，成了天灯 ─────────
// 件都按“字宽 1 米”造，原点在灯底正中（水面上）。四面：前面、背面各一个字，两侧是圆窗里的月兔
let lvS: Float = 0.02, lvCy: Float = 0.76
func washi(_ x: Float,_ y: Float,_ k: Float) -> Float { 1+0.05*k*(Float(Int(hash2(fdv(x+7,0.06),fdv(y+3,0.06))*3))-1) }
/// 一面色纸板：板厚三格，字是镂空的；切口的侧壁被里头的光照亮
func lvPanel(_ n: String,_ hole: @escaping (V2) -> Float) { if voxLib[n] != nil { return }; vP(n,V3(-0.55,-0.60,0),V3(0.55,0.60,0.06),0,lvS) { p in let e = hole(V2(p.x,p.y)); if e > 0 { return 0 }; let d = min(0.55-abs(p.x),0.60-abs(p.y)); let g = exp(-1.5*(p.x*p.x+(p.y+0.18)*(p.y+0.18))); var k = (0.50+0.34*g)*washi(p.x,p.y,1); if e > -0.022 { k = p.z < 0.041 ? 1.0 : 0.86 } else if d < 0.045 { k *= 0.62 }; return vx(V3(repeating: Float(Int(k*24))/24),2) } }
func lvName(_ c: String) -> String { "@lv_c\(gid(c,2))" }
func lvKit() { for c in lcF(16)+lcF(17) { lvPanel(lvName(c.c)) { gAt(c.c,2,$0/1.10)*1.10+0.032 } }
  // 圆窗里一只兔子：等着唱到的时候朝外的是这一面
  lvPanel("@lv_us") { q in let r = length(q); if r > 0.43 { return -(r-0.43) }; return usagi(q/0.92) ? -0.03 : min(0.43-r,0.05) }
  // 灯身：里头一圈透亮的和纸，四根柱、上下横档、朱漆檐口、四颗金顶
  vP("@lv_b",V3(-0.72,0,-0.72),V3(0.72,1.62,0.72),0,lvS) { p in let ax = abs(p.x), az = abs(p.z), m = max(ax,az), y = p.y; let wd = lvWood*(0.86+0.26*vn3(V3(p.x*4,p.y*3,p.z*4)))
    for s in 0..<1 { _ = s; let q = V3(ax-0.60,y-1.545,az-0.60); if length(q) < 0.062 { return vx(lvGold,4) } }
    if y < 0.10 { let w: Float = y < 0.04 ? 0.66 : 0.69; return m < w && ax+az < 2*w-0.07 ? (y > 0.06 ? vx(V3(0.60,0.200,0.105)) : vx(wd)) : 0 }
    if y > 1.42 { if y > 1.50 { return 0 }; let w: Float = y > 1.46 ? 0.70 : 0.665; return m < w && ax+az < 2*w-0.07 && m > 0.47 ? (y > 1.46 ? vx(V3(0.60,0.200,0.105)) : vx(wd)) : 0 }
    if ax > 0.55 && az > 0.55 { return m < 0.63 && ax+az < 1.23 ? vx(wd) : 0 }
    if y < 0.16 || y > 1.36 { return m < 0.62 && m > 0.53 ? vx(wd) : 0 }
    if y > 1.31 && y < 1.33 && m < 0.51 { return vx(V3(0.98,0.80,0.52),2) }
    if m > 0.50 && m < 0.52 { let n = min(ax,az); let g = exp(-1.7*(n*n+(y-0.56)*(y-0.56))); return vx(mix(V3(0.97,0.74,0.42),V3(1.0,0.90,0.66),Float(Int(g*8))/8)*washi(ax > az ? p.z : p.x,y,0.7),2) }; return 0 }
  // 升天灯时底框亮起来的一圈细青线
  vP("@lv_nl",V3(-0.74,-0.03,-0.74),V3(0.74,0.03,0.74),0,0.0125) { p in let a = V2(abs(p.x),abs(p.z)); let q = V2(max(0,a.x-0.52),max(0,a.y-0.52)); let d = max(a.x,a.y) < 0.52 ? 1 : length(q)-0.115; return d*d+p.y*p.y < 0.0145*0.0145 ? vx(nAo,2) : 0 }
  // 竹筏：六根竹、两道绳
  vP("@lv_rf",V3(-0.76,-0.20,-0.68),V3(0.76,0.02,0.68),0,lvS) { p in let k = (p.z/0.21-0.5).rounded()+0.5; if abs(k) > 2.6 { return 0 }; let r = length(V2(p.y+0.095,p.z-k*0.21)); let rope = abs(abs(p.x)-0.50) < 0.035; let L = 0.70+0.05*hash2(Int(k+9),5); if rope && r < 0.112 { return vx(V3(0.60,0.200,0.105)) }; if abs(p.x) > L || r > 0.096 { return 0 }; if abs(p.x) > L-0.02 && r < 0.05 { return vx(V3(0.30,0.24,0.12)) }; let nd = nr((p.x+k*0.17)/0.52)*0.52 < 0.015; return vx(V3(0.66,0.60,0.30)*(nd ? 0.62 : 0.90+0.16*hash2(Int(k+9),8))) }
  // 灯底下的穗子：离开水面才垂下来。原点在绳头
  vP("@lv_ts",V3(-0.10,-0.66,-0.10),V3(0.10,0,0.10),0,lvS) { p in let r = length(V2(p.x,p.z)), y = -p.y; if y < 0.18 { return r < 0.018 ? vx(V3(0.80,0.62,0.34)) : 0 }; if y < 0.30 { return length(V3(p.x,y-0.24,p.z)) < 0.062 ? vx(lvGold,4) : 0 }; if y < 0.62 { return r < 0.045+0.05*(y-0.30)/0.32 && hash2(Int(p.x*50+90),Int(p.z*50+90)) > 0.12 ? vx(V3(0.88,0.36,0.24)*(0.85+0.3*hash2(Int(p.x*50+40),Int(p.z*50+40)))) : 0 }; return 0 }
  vP("@lv_dr",V3(-0.5,-0.5,-0.5),V3(0.5,0.5,0.5),0,0.25) { p in length(p) < 0.52 ? vx(V3(0.80,0.92,1.0),2) : 0 } }
/// 水上七盏加船后头藏着的一盏：（零秒时沿河在哪、离河心多远、4.4 秒时离河心多远）。全写死在世界里：水每秒往城里流 1.4 米，灯一样大，近的看着就大；船过来的时候，船边那几盏被水推开一点
let lvW: [(Float,Float,Float)] = [(102.27,-3.02,-2.10),(103.95,-1.72,-2.82),(104.50,-0.47,-1.62),(102.82,0.85,1.29),(105.87,2.49,1.30),(103.54,2.81,2.53),(108.93,3.00,3.03),(106.60,-2.30,-2.40)]
let lvS0: Float = 0.72
/// 第二句九个字的航线，世界坐标：（秒，V3(沿河, 离水面多高, 离河心多远)）。最后一点以后匀速往上飘，越飘越远。
/// 远近是错开的：近的离镜头十米，远的二十五米；鸟居的柱子、河边的高杆、船都会从它们前头扫过去
let lvK: [[(Float,V3)]] = [
  [(3,V3(98.21,5.18,-5.77)),(3.6,V3(98.23,3.84,-4.44)),(4.3,V3(97.31,2.47,-3.52)),(5,V3(94.97,1.39,-3.12)),(5.8,V3(91.77,0.56,-2.54)),(6.6,V3(88.90,1.95,-2.75)),(7.4,V3(87.16,4.36,-4.97)),(8.2,V3(86.49,6.21,-7.22))], // 唱第 1 字：从左岸屋檐那边飘过来
  [(4.9,V3(96.35,1.49,-1.72)),(5.6,V3(95.28,1.45,-1.48)),(6.5,V3(92.80,2.13,-1.84)),(7.4,V3(91.53,3.67,-4.19)),(8.2,V3(91.06,5.06,-5.70))], // 第 2 字：从船后面升起来
  [(5.1,V3(97.39,0.89,-2.53)),(5.8,V3(95.89,1.30,-2.40)),(6.6,V3(92.83,2.44,-3.95)),(7.4,V3(89.83,3.12,-7.02)),(8.2,V3(88.20,4.13,-9.11))], // 第 3 字：从船后面升起来
  [(4.9,V3(99.93,0.33,-2.72)),(5.5,V3(98.55,0.49,-2.91)),(6.1,V3(96.51,0.77,-2.98)),(6.8,V3(94.58,1.71,-2.95)),(7.5,V3(93.91,2.74,-3.58)),(8.2,V3(93.24,3.73,-5.08))], // 第 4 字：一直躲在船后头，跟着升
  [(5.4,V3(89.99,0.02,0.15)),(5.9,V3(90.28,0.96,1.32)),(6.4,V3(90.49,2.21,2.78)),(7,V3(90.81,3.94,4.55)),(7.6,V3(90.82,6.05,5.86)),(8.2,V3(90.78,7.47,6.79))], // 第 5 字：船前头的河面上升起来
  [(5.6,V3(85.64,1.82,-0.84)),(6.1,V3(86.07,2.14,0.40)),(6.7,V3(86.35,3.05,2.09)),(7.4,V3(86.80,4.57,4.56)),(8.2,V3(87.26,6.46,6.37))], // 第 6 字：更前头的河面上升起来，最远
  [(5.7,V3(91.31,2.68,4.27)),(6.2,V3(92.12,2.51,4.67)),(6.8,V3(92.69,2.57,5.47)),(7.5,V3(93.25,3.58,6.69)),(8.2,V3(92.81,4.96,7.86))], // 第 7 字：左岸栏杆边飘过来，最近
  [(5.7,V3(85.11,3.90,4.35)),(6.3,V3(86.52,2.84,5.08)),(6.9,V3(87.98,2.44,5.63)),(7.5,V3(89.19,3.05,6.00)),(8.2,V3(89.79,4.85,6.25))], // 第 8 字：从左岸进来，停在鸟居柱子外头
  [(5.9,V3(84.50,3.60,12.50)),(6.5,V3(82.40,3.10,10.60)),(7.1,V3(81.25,2.90,7.60)),(7.7,V3(81.10,3.00,4.30)),(8.3,V3(80.70,3.70,2.90))], // 第 9 字：从左岸进来，穿过鸟居头两根柱子中间，停在柱子里头
]
let lvEnd = V3(-0.9,1.55,0)
/// 第 j 个字用哪盏灯；升空的时候热气把灯鼓大：（从几秒起, 起先多大, 8 秒时多大）
let lvUse = [8,0,1,7,11,12,13,9,10], lvSz: [(Float,Float,Float)] = [(3.4,0.80,1.65),(4.3,0.72,1.32),(4.5,0.72,1.60),(4.3,0.72,1.32),(5.4,1.10,1.30),(5.6,1.25,1.55),(5.7,1.15,1.40),(5.7,1.20,1.48),(5.9,1.95,1.95)]
func lvWat(_ i: Int,_ u: Float) -> V3 { let w = lvW[i], x = w.0-1.4*u; let k: Float = i == 2 ? -0.45 : i > 2 && i < 6 ? 0.45 : 0; return V3(x,0.13,rvC(x)+mix(w.1,w.2,ss(0,4.4,u))+k*ss(4.2,5.6,u)) }
/// 把航线补齐：水上的先接上漂着的那一段，末尾接上匀速往上飘
let lvPath: [[(Float,V3)]] = (0..<9).map { j in let i = lvUse[j]; var k = lvK[j]; if i < 8 { let t1 = k[0].0, t0 = [Float(0),4.3,4.5,4.2,4.45,4.6,4.5,0,0][j]; _ = t1; func q(_ t: Float) -> V3 { let p = lvWat(i,t); return V3(p.x,p.y,p.z-rvC(p.x)) }; k = [(t0-0.3,q(t0-0.3)),(t0,q(t0))]+k }; let e = k.last!; return k+[(e.0+0.6,e.1+lvEnd*0.6)] }
func lvFly(_ j: Int,_ u: Float) -> V3 { let k = lvPath[j]; let e = k.last!; var p = spl(k,u); if u > e.0 { p = e.1+lvEnd*(u-e.0) }; return V3(p.x,p.y,p.z+rvC(p.x)) }
func lv203(_ f: inout Fr,_ e: inout Env,_ u: Float,_ t: Float) { let A = lcF(16), B = lcF(17); let a0 = t-u; let y0: Float = 0.13; let g0 = own13(f,e,1.25); let cam = sb[203]!.cam
  /// 从灯看出去，某一刻镜头站在哪个方位。朝向只认这几个固定时刻的方位，不是每帧追着镜头转
  func az(_ p: V3,_ u: Float) -> Float { let d = cam(u).p-p; return atan2(d.x,d.z) }; func wr(_ a: Float) -> Float { a-(a/(2*PI)).rounded()*2*PI }
  for i in 0..<14 { let jj = lvUse.firstIndex(of: i); let j = jj ?? 0; let ph = Float(i)*2.4; let tB = jj == nil ? 99 : B[j].t-a0; let hue = [lvCoral,lvAi,lvFuji,lvCoral,lvAi,lvFuji,lvCoral,lvFuji,lvAi,lvFuji,lvAi,lvCoral,lvFuji,lvCoral][i]
    let lift: Float = jj == nil ? 99 : i < 8 ? lvPath[j][1].0 : lvPath[j][0].0; if i > 7 && u < lift { continue }
    func at(_ u: Float) -> V3 { i > 7 || u > lift-0.3 && jj != nil ? lvFly(j,u) : lvWat(i,u) }
    let tA = i < 7 ? max(A[i].t-a0,-0.42+0.13*Float(i)) : i == 7 ? 4.35 : -9; let op = i < 8 ? spr(u-tA+0.10,12.5,0.74) : 1; let up = i > 7 ? 1 : ss(0,1.0,(u-lift)/1.45)
    // 漂在水上：一道浪从左往右推过去，相邻的灯一前一后跟着起伏；离水之前先沉一下
    let wv = u*2.1-0.85*Float(i); let k = i > 7 ? 0 : 1-ss(0,0.5,(u-lift)/0.5); let kick = i < 8 ? 0.06*exp(-7*max(0,u-tA))*sin(9*max(0,u-tA)) : 0; let dip = i < 8 ? -0.15*exp(-pow((u-lift+0.02)/0.14,2)) : 0; let bob = (0.050*sin(wv)+0.016*sin(u*3.3-1.5*Float(i))-kick)*k+dip+(i < 8 ? kn("lv_fl",0.085)*k : 0) /* 筏面原来正好跟水面一样高，一露一没，成了一把断开的梳子；抬出水面一截 */
    let P = at(u); let z = lvSz[j]; let s = jj == nil ? lvS0 : mix(z.1,z.2,ss(z.0,8,u))
    // 朝向：头一句正面对着 2.6 秒那一刻的镜头；唱完侧过去，圆窗里的月兔朝外；第二句唱到时再转，亮出背面的字，然后很慢地跟着转开
    let q1 = i < 7 ? az(lvWat(i,2.6),2.6) : 0, qm = az(at(4.6),4.6), q2 = jj == nil ? qm : az(at(tB+0.35),tB+0.35), q3 = jj == nil ? qm : az(at(8.4),8.4)
    let y1 = i < 7 ? q1+wr(qm-PI/2-q1) : q2-PI/2; let y2 = y1+wr(q2-PI-y1), y3 = y2+wr(q3-q2); let t1 = i < 7 ? spr(u-4.12-0.03*Float(i),8.5,0.80) : 1, t2 = jj == nil ? 0 : spr(u-tB+0.16,8.5,0.80), t3 = jj == nil ? 0 : ss(tB+0.45,8.3,u)
    let yaw = (i < 7 ? mix(q1,y1,t1) : y1)+(y2-y1)*t2+(y3-y2)*t3+0.10*sin(ph*1.9+0.6)
    let fa = q1+(i < 7 ? wr(qm-q1) : qm-q1)*ss(4.0,4.7,u)+(jj == nil ? 0 : wr(q2-qm)*ss(4.7,tB+0.35,u)+wr(q3-q2)*t3); let fd = V3(sin(fa),0,cos(fa))
    // 有惯性：往哪边加速，灯身就往哪边倾一点
    let h: Float = 0.10; let ac = up > 0 ? (at(u+h)-2*P+at(u-h))/(h*h)*up : .zero; let lean = min(0.14,length(V2(ac.x,ac.z))*0.020); let la = lean > 0.002 ? normalize(V3(ac.z,0,-ac.x)) : V3(1,0,0); let rl = (0.055*cos(wv)+0.02*sin(u*2.7+ph))*k+0.012*sin(u*1.1+ph)*up
    let sy = 0.13+0.87*op; let B0 = T4(P+V3(0,bob*s,0))*R4(lean,la)*R4(rl,fd)*R4(0.03*sin(u*1.4+ph)*k,V3(fd.z,0,-fd.x))*YR(yaw)*S4(V3(repeating: s)); let M = B0*S4(V3(1-0.10*(sy-1),sy,1-0.10*(sy-1))); let g = g0*mix(0.35,1,min(1,op))
    f.add("@lv_b",vin(M,V3(1,1,1),g)); if up > 0.01 { f.add("@lv_nl",vin(M*T4(V3(0,-0.012,0)),V3(1,1,1),g0*0.46*ss(0.10,0.70,up))) }; for h in 0..<4 { let n = h == 0 ? (i < 7 ? lvName(A[i].c) : "@lv_us") : h == 2 && jj != nil ? lvName(B[j].c) : "@lv_us"; f.add(n,vin(M*YR(-PI/2*Float(h))*T4(V3(0,lvCy,0.545)),hue,g)) }
    let W = i < 8 ? lvWat(i,u) : .zero; if i < 8 { let kk = u > lift ? 0.05*exp(-2.2*(u-lift))*sin(7*(u-lift)) : 0; f.add("@lv_rf",vin(T4(W+V3(0,(mix(0.05*sin(wv)+kk+dip+kn("lv_fl",0.085),bob,k))*lvS0,0))*R4(0.05*sin(u*1.6+ph),V3(1,0,0))*YR(q1+0.11*sin(ph*1.9+0.6)+0.10*max(0,u-4.4)*sin(ph))*S4(V3(repeating: lvS0)))) }
    if up > 0.02 { f.add("@lv_ts",vin(T4(P)*R4(-1.6*lean,la)*R4(0.08*sin(u*2.0+ph),fd)*S4(V3(1,0.62,1)*(s*ss(0.02,0.35,up))))) }
    if i < 8, u > lift+0.1, u < lift+0.95 { for z in 0..<8 { let h = hash2(i*7+z,77), h2 = hash2(i*7+z,78); let w = u-lift-0.10-0.075*Float(z); if w < 0 { continue }; let p0 = mix(W,P,0.85)+V3((h-0.5)*s,0.02,(h2-0.5)*s); let y = p0.y-4.9*w*w; if y < y0 { continue }; f.add("@lv_dr",vin(T4(V3(p0.x,y,p0.z))*S4(V3(1,1.5,1)*(0.045*s*(0.7+h))),V3(1,1,1),g0*0.5)) } }
    // 灯光洒到水面和船身上；升到天上以后灯放到底下，免得把旁边那盏的纸面照白
    let w = min(1,op)*s*s; let L = P+fd*(mix(1.20,0.45,up)*s)+V3(0,mix(0.50,-0.55,up)*s,0); f.lamps.append(lmp(L,0.16*s,V3(1.0,0.72,0.42),mix(9,kn("lv_lu",1.8),up)*w))
    if lyDbg { let V = Vw(f.cam); let v = P-V.c.p; let z = dot(v,V.F); print(String(format: "灯%d %@ u%.2f 位(%.2f %.2f 河心%+.2f) 画面(%.2f %.2f) 远%.1f 对焦%.1f 大%.2f 字高%.3f 转%.0f",i,jj == nil ? "·" : B[j].c,u,P.x,P.y,P.z-rvC(P.x),dot(v,V.Rt)/(z*V.H),dot(v,V.U)/(z*V.H),z,f.focus,s,s/(2*z*V.H),wr(yaw-PI-az(P,u))*180/PI)) } }
  if lyDbg { f.ap = 0; f.tilt = .zero } }

// ───────── 灯管：细玻璃管，管芯近白，外圈才是颜色。沿着字形的等距线走，拐角自然是圆的 ─────────
let nAo = V3(0.50,0.89,0.94), nKin = V3(1.0,0.82,0.48), nGo = V3(0.47,0.47,0.52)
/// 一格灯管：dn 离管心多远（沿字面），dz 离管心多高，r 管径；返回 0 是管外
func nTube(_ dn: Float,_ dz: Float,_ r: Float,_ c: V3) -> UInt32 { let l = (dn*dn+dz*dz).squareRoot(); if l > r { return 0 }; return vx(mix(c,V3(1,1,1),0.34*ss(0.74,1.0,dz/r)),2) } // 芯只留窄窄一线，颜色才站得住

// ───────── 207 吊着的五块字牌：朱漆描金的板，贴金的立体字，字边的金槽里嵌一圈青灯管 ─────────
// 台顶的横杆圈上放下四根钢索，吊着一副长方的桁架；字牌挂在前后两根桁架上，前后错开。人在前，字牌在中间，全息在后头
/// 五块牌子的正中（舞台坐标，y 是台面以上几米）和字的大小（米）。机位再变只动这两个
let lxC = V3(0.07,3.95,-0.58), lxS: Float = 1.20
/// 每块：往旁边挪几米、比正中高几米、往后错开几米；两块之间隔几米；桁架比正中高几米
let lxAt: [V3] = [V3(-0.35,0.20,1.25),V3(0,0,-1.25),V3(0,-0.10,1.25),V3(0,0.05,-1.25),V3(0,0.50,1.25)], lxDx: Float = 2.02, lxTy: Float = 1.72, lxTz: Float = 1.25, lxTw: Float = 5.75
/// 三位全息站在后面那根桁架上：（哪一位，往旁边几米）；多高
let lxHo: [(String,Float)] = [("h_ya_live",-4.5),("h_kg_live",0),("h_ir_live",4.6)], lxHh: Float = 3.4
let lxSt: Float = 1/56, lxFat: Float = 0.006, lxK = 8, lxF = 8, lxFn = 2   // 格子、笔画撑粗、一个字分几段通电、板边分几段、圆体
let lxW: Float = 0.75, lxH: Float = 0.75                                    // 板的半宽、半高（字宽的倍数）
/// 板的外形：四角往里凹的长方（入隅）
func lxBd(_ q: V2,_ W: Float,_ H: Float,_ r: Float) -> Float { let a = V2(abs(q.x),abs(q.y)); return min(min(W-a.x,H-a.y),length(a-V2(W,H))-r) }
/// 把字形里窄于 2R 的缝合拢以后的外形（离边多远，里面为正）。灯管沿它走：缝里不挤灯管，字的笔画就清楚，拐角也圆
struct Hull { let N = 300; var d: [Float]; let w: Float = 1.5
  init(_ c: String,_ f: Int,_ R: Float) { let n = 300, h: Float = 1.5/300; var g = [Float](repeating: 0,count: n*n)
    for j in 0..<n { for i in 0..<n { let q = V2((Float(i)+0.5)*h-0.75,(Float(j)+0.5)*h-0.75); g[j*n+i] = gAt(c,f,q) > -R ? 1e9 : 0 } }
    func dt(_ s: [Float]) -> [Float] { let n = s.count; var o = s, v = [Int](repeating: 0,count: n), z = [Float](repeating: 0,count: n+1); var k = 0; z[0] = -1e20; z[1] = 1e20; for q in 1..<n { var x = ((s[q]+Float(q*q))-(s[v[k]]+Float(v[k]*v[k])))/Float(2*q-2*v[k]); while x <= z[k] { k -= 1; x = ((s[q]+Float(q*q))-(s[v[k]]+Float(v[k]*v[k])))/Float(2*q-2*v[k]) }; k += 1; v[k] = q; z[k] = x; z[k+1] = 1e20 }; k = 0; for q in 0..<n { while z[k+1] < Float(q) { k += 1 }; o[q] = Float((q-v[k])*(q-v[k]))+s[v[k]] }; return o }
    func edt(_ m: [Float]) -> [Float] { var m = m; for i in 0..<n { let c = dt((0..<n).map { m[$0*n+i] }); for j in 0..<n { m[j*n+i] = c[j] } }; for j in 0..<n { let c = dt(Array(m[j*n..<(j+1)*n])); for i in 0..<n { m[j*n+i] = c[i] } }; return m.map { $0.squareRoot() } }
    let a = edt(g), b = edt(g.map { $0 > 0 ? 0 : 1e9 }); var o = (0..<n*n).map { (a[$0] > 0 ? a[$0]-0.5 : 0.5-b[$0])*h-R }
    for _ in 0..<2 { let s = o; for j in 1..<n-1 { for i in 1..<n-1 { var t: Float = 0; for y in -1...1 { for x in -1...1 { t += s[(j+y)*n+i+x] } }; o[j*n+i] = t/9 } } }; d = o }
  func at(_ q: V2) -> Float { let x = (q.x/1.5+0.5)*300-0.5, y = (q.y/1.5+0.5)*300-0.5; if x < 0 || y < 0 || x >= 299 || y >= 299 { return -1 }; let i = Int(x), j = Int(y), a = x-Float(i), b = y-Float(j); return mix(mix(d[j*300+i],d[j*300+i+1],a),mix(d[(j+1)*300+i],d[(j+1)*300+i+1],a),b) } }
/// 灯管，连同它晕在漆面上的一圈青光：光是漆面自己亮，不另叠一层
let lxCy = V3(0.010,0.44,1.0)
func lxNe(_ h: Float,_ z: Float) -> UInt32 { let t = nTube(h+0.026,z-0.066,0.0245,lxCy); if t != 0 { return t }; if z > 0.0083 || h > -0.070 || h < -0.21 { return 0 }; let d = -0.070-h; let a = 0.60*exp(-d/0.050)*(1-ss(0.05,0.135,d)); return a < 0.010 ? 0 : vx(lxCy*a,7) }
func lxKit() { let L = lcF(21); let s = lxSt, W = lxW, H = lxH, fs: Float = 1/120
  for i in 0..<L.count { let c = L[i].c; let hu = Hull(c,lxFn,0.040); func ed(_ p: V3) -> Float { gAt(c,lxFn,V2(p.x,p.y))+lxFat }; func hd(_ p: V3) -> Float { hu.at(V2(p.x,p.y)) }; let sl: Float = 1/112
    vP("@lx_c\(i)",V3(-0.62,-0.62,0),V3(0.62,0.62,0.14),0,sl) { p in let h = hd(p); if h < -0.070 { return 0 }; if h < -0.050 { return p.z < 0.074 ? vx(V3(0.93,0.68,0.32),4) : 0 } /* 槽的外沿 */; let e = ed(p); if e <= 0 { return p.z < 0.030 ? vx(V3(0.030,0.040,0.105)) : 0 } /* 槽底，也是笔画中间透出来的底 */
      let cz = 0.108-p.z; if cz < 0 || e < 0.020-cz { return 0 } /* 倒角 */; if e < 0.022 && cz < 0.022 { return vx(V3(0.97,0.80,0.47)) }; let y = simd_clamp(p.y+0.5,0,1); return p.z > 0.080 ? vx(mix(V3(0.70,0.42,0.15),V3(0.90,0.68,0.33),y)*(0.96+0.07*vn(V2(p.x*7,p.y*7)))) : vx(V3(0.72,0.44,0.17)) }
    // 灯管：灭着的时候是浅灰的玻璃，通了电换成发光的那一份，分几段从左往右接过去
    vP("@lx_o\(i)",V3(-0.66,-0.66,0.02),V3(0.66,0.66,0.12),0,fs) { p in let d = hd(p)+0.026, z = p.z-0.064; return d*d+z*z < 0.0185*0.0185 ? vx(nGo) : 0 }
    for b in 0..<lxK { let x0 = -0.66+1.32*Float(b)/Float(lxK), x1 = -0.66+1.32*Float(b+1)/Float(lxK); vP("@lx_n\(i)_\(b)",V3(x0-0.02,-0.66,0),V3(x1+0.02,0.66,0.12),0,fs) { p in p.x < x0 || p.x >= x1 ? 0 : lxNe(hd(p),p.z) } } }
  vP("@lx_bd",V3(-W-0.02,-H-0.02,-0.14),V3(W+0.02,H+0.16,0.05),0,s) { p in let q = V2(p.x,p.y); for sx in [Float(-1),1] { let r = length(V2(length(V2(p.x-sx*0.44,p.y-H-0.055))-0.055,p.z+0.06)); if r < 0.020 { return vx(lvGold,4) } }; let d = lxBd(q,W,H,0.17); if d < 0 || p.z > 0.045 || p.z < -0.13 { return 0 }; let f = p.z > 0 || p.z < -0.11
    if d < 0.040 || (d > 0.098 && d < 0.118 && p.z < 0.020) { return vx(f ? V3(0.93,0.66,0.29) : V3(0.70,0.46,0.18),4) }; if p.z > 0 { return 0 }; if d < 0.098 { return p.z < -0.012 ? vx(V3(0.060,0.050,0.080)) : 0 }
    // 朱漆的面：大片的青海波，描得很淡的金
    let sx: Float = 0.36, sy: Float = 0.13; let row = Int(floor(p.y/sy)); var dm: Float = 9; for j in 0..<3 { let R = row-1+j; let ox: Float = R%2 == 0 ? 0 : sx/2; let dx = p.x-ox-((p.x-ox)/sx).rounded()*sx; let l = length(V2(dx,p.y-Float(R)*sy)); if l < sx*0.55 { dm = l } }; let w = dm < 8 && fr1(dm/(sx*0.275)) < 0.16; return vx(w ? V3(0.155,0.130,0.150) : V3(0.022,0.030,0.092)) }
  vP("@lx_fo",V3(-W,-H,-0.02),V3(W,H,0.05),0,0.0125) { p in let d = lxBd(V2(p.x,p.y),W,H,0.17)-0.069, z = p.z-0.012; return d*d+z*z < 0.0175*0.0175 ? vx(nGo) : 0 }
  for b in 0..<lxF { let x0 = -W+2*W*Float(b)/Float(lxF), x1 = -W+2*W*Float(b+1)/Float(lxF); vP("@lx_f\(b)",V3(x0-0.02,-H,-0.02),V3(x1+0.02,H,0.05),0,0.0125) { p in p.x < x0 || p.x >= x1 ? 0 : nTube(lxBd(V2(p.x,p.y),W,H,0.17)-0.069,p.z-0.012,0.020,nKin) } }
  // 红白两股拧成的绳，一根一米；钢索也是一米一根
  vP("@lx_rp",V3(-0.045,0,-0.045),V3(0.045,1,0.045),0,0.0125) { p in let r = length(V2(p.x,p.z)); if r > 0.034 { return 0 }; let a = atan2(p.z,p.x)/(2*PI)+p.y*4; return vx(fr1(a) < 0.5 ? V3(0.90,0.42,0.30) : V3(0.95,0.90,0.80)) }
  vP("@lx_cb",V3(-0.03,0,-0.03),V3(0.03,1,0.03),0,0.010) { p in length(V2(p.x,p.z)) < 0.020 ? vx(V3(0.42,0.42,0.46)) : 0 }
  // 桁架：四根管、一道道斜撑，黑漆，接头包金。长的一根两米一节地接，短的一根连前后
  func truss(_ n: String,_ L: Float,_ N: Int) { let w: Float = 0.15, r: Float = 0.030; vP(n,V3(-L-0.06,-0.21,-0.21),V3(L+0.06,0.21,0.21),0,0.020) { p in let q = V2(abs(p.y),abs(p.z)); let st = 2*L/Float(N); let u = (p.x+L)/st; let c = length(q-V2(w,w)); let kn = abs(u-u.rounded())*st
      if kn < 0.050 && c < 0.050 { return vx(lvGold,4) }; if abs(p.x) > L { return 0 }; if c < r { return vx(V3(0.105,0.080,0.085)) }
      let f1 = u-floor(u), a = Int(floor(u))%2 == 0 ? f1 : 1-f1; let y = -w+2*w*a, sl: Float = 1/(1+pow(2*w/st,2)).squareRoot(); let d1 = length(V2((p.y-y)*sl,q.y-w)), d2 = length(V2((p.z-y)*sl,q.x-w)); return min(d1,d2) < 0.017 ? vx(V3(0.135,0.100,0.095)) : 0 } }
  truss("@lx_ta",lxTw,18); truss("@lx_tb",lxTz-0.21,4)
  // 牌子顶上探出来的一盏小铜灯，照着牌面
  vP("@lx_lp",V3(-0.13,-0.10,-0.08),V3(0.13,0.16,0.58),0,0.0125) { p in let d = p-V3(0,0.03,0.46); if d.y < 0.075 && d.y > -0.045 { let r = length(V2(d.x,d.z)), R = 0.108-0.95*max(0,d.y-0.0)*0.9; if r < R { return d.y < -0.020 && r < R-0.020 ? vx(V3(1.0,0.84,0.58),2) : r > R-0.020 || d.y > 0.050 ? vx(lvGold,4) : 0 } }
      let k = simd_clamp((p.z+0.05)/0.50,0,1); let y = 0.02+0.10*sin(k*PI*0.92); return length(V2(p.x,p.y-y)) < 0.016 && p.z < 0.46 ? vx(lvGold,4) : 0 } }
func lv207(_ f: inout Fr,_ e: inout Env,_ u: Float,_ t: Float) { let b1: Float = 60/93; let L = lcF(21); let up0: Float = 6*b1-0.84; if u > 9*b1 { return }
  // 台顶正中那盏大灯是个半径一米半的光球，离台面九米，牌子升走时会扎进去，一下照白。这一镜把它抬到十三米半，亮度补到将近两倍，人和台面受的光跟原来差不多；镜头飞起来以后慢慢放回去
  do { let c = soW(0,0,0), k = 1-ss(6*b1+0.3,6*b1+1.7,u); if k > 0.001 { f.lamps = f.lamps.map { q in let h = q.0.y-c.y; if q.1 < 1.3 || q.1 > 1.8 || h < 7 || h > 11 || length(V2(q.0.x-c.x,q.0.z-c.z)) > 3 { return q }; let h1 = mix(h,13.5,k), m = h1/h; return (V3(q.0.x,c.y+h1,q.0.z),q.1*mix(1,1.25,k),q.2*pow(m,1.63)) } } }
  let S = lxS, F = V3(0.902,0,0.431), n = -F, Rr = normalize(cross(F,V3(0,1,0))); let g = own13(f,e,1.0)
  // 幕拉开的时候五块牌子都已经在了。镜头推远之前桁架往下一沉，再被绞盘提到台顶的横杆底下，停在那儿
  let q0 = max(0,u-up0); let y = 20.5*(1-(1+3.4*q0)*exp(-3.4*q0))-0.14*exp(-pow((u-up0-0.02)/0.13,2)); let O = soW(lxC.x,lxC.y+lxTy+y,lxC.z); let TB = M4(V4(Rr,0),V4(0,1,0,0),V4(n,0),V4(O,1)); let hang = 1-ss(0.05,0.55,q0)
  for z in [Float(-1),1] { f.add("@lx_ta",vin(TB*T4(V3(0,0,z*lxTz)))); f.add("@lx_tb",vin(TB*T4(V3(z*lxTw,0,0))*YR(PI/2))) }
  // 四根钢索：从桁架四角一直接到台顶那圈横杆（半径八米半）
  for a in [Float(-1),1] { for z in [Float(-1),1] { let p = (TB*V4(a*lxTw,0.17,z*lxTz,1)).xyz3; let c = soW(0,31.2,0); var h = V3(p.x-c.x,0,p.z-c.z); h = normalize(h)*8.3; let q = V3(c.x+h.x,c.y,c.z+h.z); let d = q-p, l = length(d); if l < 0.1 { continue }; let Y = d/l, X = normalize(cross(Y,F)), Z = cross(X,Y); f.add("@lx_cb",vin(M4(V4(X,0),V4(Y*l,0),V4(Z,0),V4(p,1)))) } }
  // 桁架升出画以后，全息也跟着上去了，别让正片那三位又在原地冒出来
  if u > up0+0.6 { f.holo.removeAll { q in lxHo.contains { $0.0 == q.0 } }; if hang < 0.01 { return } }
  // 三位全息的脚踩在后一根桁架的上沿，桁架动她们跟着动
  f.holo = f.holo.map { q in guard let k = lxHo.first(where: { $0.0 == q.0 }) else { return q }; var h = q.1; let p = (TB*V4(k.1,0.17,-lxTz,1)).xyz3; h.m = standM(f,p,0.04,0.2,lxHh); h.a.w = lxHh; if lyDbg { let V = Vw(f.cam); let a = p-V.c.p, b = p+V3(0,lxHh,0)-V.c.p; print(String(format: "全息%@ u%.2f 脚(%.2f %.2f) 顶%.2f",q.0,u,dot(a,V.Rt)/(dot(a,V.F)*V.H),dot(a,V.U)/(dot(a,V.F)*V.H),dot(b,V.U)/(dot(b,V.F)*V.H))) }; return (q.0,h) }
  // 升上去的时候要从台顶正中那盏大灯跟前过（只隔一米）：照到牌面的光比原位多几倍，漆色就压下去几倍，看着亮度不变
  let lamps = f.lamps; func ex(_ p: V3) -> Float { lamps.reduce(Float(0)) { let v = $1.0-p, q = length_squared(v); return $0+($1.2.x+$1.2.y+$1.2.z)*max(0.03,dot(v,n)/max(0.1,q.squareRoot()))/(q+$1.1*$1.1) } }
  // 通电：前两个字一开场就亮着；后三个等幕拉开、一个接一个，光从左到右流一遍，流完稳稳亮着。收的时候从右往左退回去，管子还在
  let t0 = t-u
  for i in 0..<L.count { let q = lxAt[i], x = (Float(i)-2)*lxDx+q.x; let ly = lxTy-0.15-q.y-(lxH+0.055)*S; let sg = Float(i%2 == 0 ? 1 : -1); let sw = sg*0.030*(1-shove(u+0.45,2.6))+0.004*sin(u*1.2+Float(i)*1.7); let tw = sg*0.05*(1-shove(u+0.45,2.4))+Float(2-i)*0.030
    let H0 = TB*T4(V3(x,-0.15,-q.z))*R4(sw,V3(0,0,1)); let M = H0*T4(V3(0,-ly-(lxH+0.055)*S,0))*YR(tw)*S4(V3(repeating: S))
    let ta: Float = i < 2 ? -9 : max(L[i].t-t0-0.08,0.46+0.15*Float(i-2)); let xs = mix(-1.1,1.4,ss(0,0.50,u-ta)), tb = 2.95+0.11*Float(L.count-1-i), xb = mix(1.4,-1.4,ss(0,0.42,u-tb)); func on(_ x: Float) -> Float { ss(0,0.42,xs-x)*(1-ss(0,0.42,x-xb)) }
    let C0 = M[3].xyz3-F*0.1, up = V3(0,0.6,0), k1 = q0 > 0 ? min(1,ex(C0-V3(0,y,0))/max(1e-4,max(ex(C0),max(ex(C0+up),ex(C0-up))))) : 1, tn = V3(repeating: k1)
    f.add("@lx_bd",vin(M,tn)); f.add("@lx_lp",vin(M*T4(V3(0,lxH,0.0)),V3(1,1,1),g*0.9)); for sx in [Float(-1),1] { f.add("@lx_rp",vin(H0*T4(V3(sx*0.44*S,-ly,-0.06*S))*S4(V3(0.72,ly+0.12,0.72)))) }; f.add("@lv_ts",vin(M*T4(V3(0,-lxH-0.01,-0.05))*S4(V3(repeating: 0.42))))
    f.add("@lx_fo",vin(M,tn)); for b in 0..<lxF { let k = on(-lxW+2*lxW*(Float(b)+0.5)/Float(lxF)); if k > 0.004 { f.add("@lx_f\(b)",vin(M,V3(1,1,1),g*0.62*k)) } }
    var kk: Float = 0; for b in 0..<lxK { let k = on(-0.66+1.32*(Float(b)+0.5)/Float(lxK)); kk += k/Float(lxK); if k > 0.004 { f.add("@lx_n\(i)_\(b)",vin(M,V3(1,1,1),g*kn("x_ne",2.4)*k)) } }; f.add("@lx_c\(i)",vin(M,tn*mix(1,kn("x_cd",0.42),kk))); f.add("@lx_o\(i)",vin(M,tn*mix(1,0.42,kk)))
    let p = M*V4(0,lxH-0.02,0.50,1), p2 = M*V4(0,0,0.70,1); f.lamps.append(lmp(p.xyz3,0.10,V3(1.0,0.80,0.54),2.6)); if kk > 0.02 { f.lamps.append(lmp(p2.xyz3,0.28,V3(0.45,0.88,1.0),1.2*kk)); for (sx,sy) in [(Float(-0.52),Float(0.30)),(0.52,0.30),(-0.52,-0.36),(0.52,-0.36)] { f.lamps.append(lmp((M*V4(sx,sy,0.13,1)).xyz3,0.05,V3(0.04,0.62,1.0),kn("x_ng",0.12)*kk)) } } // 灯管的光落在朱漆板上，字的四周泛一圈青
    if lyDbg { let V = Vw(f.cam); func pj(_ q: V4) -> V3 { let v = (M*q).xyz3-V.c.p; let z = dot(v,V.F); return V3(dot(v,V.Rt)/(z*V.H),dot(v,V.U)/(z*V.H),z) }; let a = pj(V4(-lxW,-lxH,0,1)), b = pj(V4(lxW,lxH,0,1)), c = pj(V4(0,0.46,0,1)), d = pj(V4(0,-0.46,0,1)); print(String(format: "牌%d u%.2f 唱%.2f 框(%.2f…%.2f, %.2f…%.2f) 远%.1f 对焦%.1f 字高%.3f 亮%.2f",i,u,ta+0.08,a.x,b.x,a.y,b.y,a.z,f.focus,(c.y-d.y)/2,kk)) } }
  if lyDbg { f.ap = 0; f.tilt = .zero } }

// ───────── 32 竹身上刻穿的字：真的从竹壁里剜掉格子，里头的金光一笔笔透出来 ─────────
// @wal 是主竹中间那一节（高 36，竹壁半径 8.9–10，格子 1/16）。字挖到 lwR 深；没唱到的时候原样的竹皮塞子补着，看不出来
// 竖排两列：右列两个字、左列三个字，刚好占满 135 和 180 度两根流光条之间；右列空出来的一格贴胖星星
let lwS: Float = 3.10, lwR: Float = 9.52, lwY0: Float = 25.0, lwDY: Float = 3.30, lwX: Float = 1.64, lwB = 5
func lwPos(_ i: Int) -> V2 { i < 2 ? V2(lwX,lwY0-lwDY*Float(i)) : V2(-lwX,lwY0-lwDY*Float(i-2)) }
nonisolated(unsafe) var lwN = V3(-1,0,0), lwT = V3(0,0,1), lwC: [V3] = []
/// 这一点在哪个字、离笔画边多远、是第几笔（从上往下，从左往右）
func lwAt(_ p: V3,_ L: [Ch]) -> (Int,Float,Int)? { let r = length(V2(p.x,p.z)); if dot(p,lwN) < 0.93*r { return nil }; let ax = asin(simd_clamp(dot(p,lwT)/r,-1,1))*10; let row = Int(((lwY0-p.y)/lwDY).rounded()); if row < 0 || row > 2 || (ax > 0 && row > 1) { return nil }; let i = ax > 0 ? row : row+2; if i >= L.count { return nil }; let c = lwPos(i); let x = (ax-c.x)/lwS, y = (p.y-c.y)/lwS; let e = gAt(L[i].c,1,V2(x,y))+0.030; return (i,e,min(lwB-1,max(0,Int(((0.5-y)*0.78+(x+0.5)*0.22)*Float(lwB))))) }
func lwKit() { guard let v = voxLib["@wal"] else { return }; let L = lcF(23), s = v.s; /* 流光条固定在每 45 度一根，字刻在 135 和 180 两根的正中间 */ let an: Float = 157.5*PI/180; lwN = V3(cos(an),0,sin(an)); lwT = normalize(cross(-lwN,V3(0,1,0)))
  func ctr(_ x: Int,_ y: Int,_ z: Int) -> V3 { V3(Float(x)+0.5,Float(y)+0.5,Float(z)+0.5)*s }; func cut(_ p: V3) -> Bool { if length(V2(p.x,p.z)) < lwR { return false }; if let q = lwAt(p,L) { return q.1 > 0 }; return false }
  let yl = lwY0-lwDY*2-lwS*0.7, yh = lwY0+lwS*0.7; v.q.removeAll { a in let p = ctr(Int(a.x),Int(a.y),Int(a.z)); return p.y > yl && p.y < yh && dot(p,lwN) > 8.4 && cut(p) }
  // 切口的壁和底：竹肉，越往里越白
  let A = lwN*10, w: Float = 3.7; let lo = I3(Int(((A.x-w)/s).rounded(.down)),Int((yl/s).rounded(.down)),Int(((A.z-w)/s).rounded(.down))), hi = I3(Int(((A.x+w)/s).rounded(.up)),Int((yh/s).rounded(.up)),Int(((A.z+w)/s).rounded(.up))); let dn = [I3(1,0,0),I3(-1,0,0),I3(0,1,0),I3(0,-1,0),I3(0,0,1),I3(0,0,-1)]
  var sum = [V3](repeating: .zero,count: L.count*lwB), cnt = [Float](repeating: 0,count: L.count*lwB); for z in lo.z...hi.z { for y in lo.y...hi.y { for x in lo.x...hi.x { let p = ctr(x,y,z); if !cut(p) || stkC(0,p,0.125,true) == 0 { continue }; let q = lwAt(p,L)!; sum[q.0*lwB+q.2] += p; cnt[q.0*lwB+q.2] += 1
    for d in 0..<6 { let m = I3(x,y,z)&-dn[d]; let pm = ctr(m.x,m.y,m.z); if cut(pm) || stkC(0,pm,0.125,true) == 0 { continue }; let r = length(V2(pm.x,pm.z)); let c = rgb8(mix(V3(0.95,0.90,0.62),V3(0.74,0.80,0.44),ss(9.55,9.98,r))*(0.94+0.10*hash3(m.x,m.y,m.z))); v.q.append(Quad(x: Int16(m.x),y: Int16(m.y),z: Int16(m.z),f: UInt8(d),m: 0,r: UInt8(c&255),g: UInt8((c>>8)&255),b: UInt8((c>>16)&255),e: 0,w: 1,h: 1,p: 32768)) } } } }
  v.bounds(); lwC = (0..<sum.count).map { cnt[$0] > 0 ? sum[$0]/cnt[$0] : .zero }
  for i in 0..<L.count { for b in 0..<lwB where cnt[i*lwB+b] > 0 { let pc = lwPos(i), y0 = pc.y; let A2 = lwN*(9.9*cos(pc.x/10))+lwT*(9.9*sin(pc.x/10)); let a = V3(A2.x-2.0,y0-lwS*0.62,A2.z-2.0), h = V3(A2.x+2.0,y0+lwS*0.62,A2.z+2.0)
    vP("@lw_k\(i)_\(b)",a,h,0,s) { p in guard length(V2(p.x,p.z)) >= lwR, let q = lwAt(p,L), q.0 == i, q.1 > 0, q.2 == b else { return 0 }; return stkC(0,p,0.125,true) }
    // 切口外头一圈深色的漆边，高出竹皮一格，托住里头的金光
    vP("@lw_r\(i)_\(b)",a,h,0,0.026) { p in let r = length(V2(p.x,p.z)); guard r > lwR, r < 10.075, let q = lwAt(p,L), q.0 == i, q.1 <= 0.017, q.1 > -0.052, q.2 == b else { return 0 }
      if q.1 > -0.010 { return r > 10.05 || r < 9.96 ? 0 : vx(V3(0.88,0.62,0.29),4) } /* 切口上沿一道细金口 */
      if r < 9.90 { return 0 }; return r > 10.05 && (q.1 > -0.013 || q.1 < -0.047) ? 0 : vx(V3(0.17,0.105,0.080)) }
    // 漆边上卧一圈细灯管。颜色在摆的时候跟着这根竹子的灯条走，这里只分芯和外圈
    vP("@lw_t\(i)_\(b)",a,h,0,0.026) { p in let r = length(V2(p.x,p.z)); guard r > 10.03, r < 10.18, let q = lwAt(p,L), q.0 == i, abs(q.1+0.031) < 0.017, q.2 == b else { return 0 }; let dn = (q.1+0.031)*lwS, dz = r-10.10; let l = (dn*dn+dz*dz).squareRoot(); return l > 0.046 ? 0 : vx(V3(repeating: mix(0.62,1.0,ss(0.2,0.9,dz/0.046))),2) }
    vP("@lw_g\(i)_\(b)",a,h,0,0.026) { p in let r = length(V2(p.x,p.z)); guard r >= lwR, r < 9.96, let q = lwAt(p,L), q.0 == i, q.1 > -0.010, q.2 == b else { return 0 }
      if q.1 <= 0.017 { return vx(mix(V3(0.98,0.66,0.27),V3(0.72,0.36,0.10),ss(lwR,9.90,r)),2) } /* 切口的壁：平滑，盖住竹壁的粗格子，往外一路暗下去 */; if r > lwR+0.07 { return 0 }; return vx(mix(V3(1.0,0.68,0.28),V3(1.0,0.90,0.58),ss(0.005,0.075,q.1)),2) } } } }
/// 塞子原样补着（这一镜之前）
func lwPlug(_ f: inout Fr) { for i in 0..<lwC.count where lwC[i] != .zero { f.add("@lw_k\(i/lwB)_\(i%lwB)",vin(T4(V3(0,wW,0)))) } }
/// 这一高度上，主竹那几根灯条此刻是什么颜色：直接从摆好的灯条里取，前后两段之间匀着过
func lwHue(_ f: Fr,_ y: Float) -> V3 { var c = V3.zero, w: Float = 0; for x in f.dyn["@pls"] ?? [] where abs(x.m[3].x) < 0.5 && abs(x.m[3].z) < 0.5 { let d = abs(x.m[3].y-y); if d < 6 { let k = exp(-d*d/4); c += V3(x.col.x,x.col.y,x.col.z)*k; w += k } }; if w < 1e-4 { return V3(1,0.8,0.5) }; c /= w; let m = (c.x+c.y+c.z)/3; return simd_clamp(V3(repeating: m)+(c-V3(repeating: m))*1.25,V3(repeating: 0.02),V3(repeating: 1.2)) }
func lv32(_ f: inout Fr,_ e: inout Env,_ u: Float,_ t: Float) { let L = lcF(23); let g = own13(f,e,1.7); let O = T4(V3(0,wW,0))
  for i in 0..<L.count { let d = min(0.095,max(0.05,(L[i].e-L[i].t)/Float(lwB+1))); for b in 0..<lwB { let k = i*lwB+b; let c = lwC[k]; if c == .zero { continue }; let q = t-(L[i].t-0.18+d*Float(b))
    if q < 0.60 { if q <= 0 { f.add("@lw_k\(i)_\(b)",vin(O)) } else { let h = hash2(k,31)-0.5, h2 = hash2(k,37)-0.5; let P = c+lwN*(0.75*shove(q,13)+1.5*q)+lwT*(1.3*h*q)-V3(0,8.5*q*q-0.5*q,0); let z = 1-ss(0.24,0.60,q); f.add("@lw_k\(i)_\(b)",vin(O*T4(P)*R4(-3.0*q*(0.6+h2),lwT)*R4(4*h*q,lwN)*S4(V3(repeating: z))*T4(-c))) } }
    if q > 0 { let on = ss(0,0.22,q); let rn = normalize(V3(c.x,0,c.z)); f.add("@lw_r\(i)_\(b)",vin(O*T4(-rn*0.10*(1-shove(q,26))),V3(1,1,1),1)); let tc = lwHue(f,c.y+wW); f.add("@lw_t\(i)_\(b)",vin(O*T4(-rn*0.10*(1-shove(q,26))),tc,g*0.62*ss(0.03,0.28,q))); f.add("@lw_g\(i)_\(b)",vin(O,V3(1,1,1),g*on)); let n = normalize(V3(c.x,0,c.z)); f.lamps.append(lmp(n*9.86+V3(0,c.y+wW,0),0.05,V3(1.0,0.72,0.34),9*on)); if b%2 == 0 { f.lamps.append(lmp(n*11.5+V3(0,c.y+wW,0),0.2,V3(1.0,0.74,0.38),7*on)) }
    } } }
  if FileManager.default.fileExists(atPath: root+"/lyr/st_hoshi.png") { let q = t-(L[1].e-0.10); if q > 0 { let y = lwY0-lwDY*2+0.10+wW, a: Float = 0.158; let n = lwN*cos(a)+lwT*sin(a); let w = 0.16+0.5*(1-spr(q,11,0.76)); let Y = V3(0,1,0); f.sticker(Cd(n: "st_hoshi",p: n*10.16+n*0.5*(1-shove(q,12))+Y*y,r: -cross(n,Y)*cos(w)+Y*sin(w),u: Y*cos(w)+cross(n,Y)*sin(w),s: 2.45*spr(q,13,0.76),on: max(0.002,1-ss(0.02,0.34,q)),lit: 1.9,em: 0.45)) } } }

// ───────── 35 千社札：一张张小木牌绕着伞贴成一圈，上半圈八张、下半圈七张，像一枚印章 ─────────
let lsS: Float = 0.024, lsW: Float = 0.53, lsH: Float = 0.66, lsT: Float = 0.21   // 格子、半宽、半高、厚（米）
let lsR: Float = 4.25, lsSt: Float = 17.6*PI/180, lsA0: Float = 79*PI/180, lsA1: Float = -110*PI/180 // 圈的半径、每张隔几度、上下两段的正中（右边 17 到 -57 度空着，蓝伞从那里进来、在那里转）
let lsO = V3(0,0.05,0)                                                              // 圈心，相对 cP：压着地上那圈光
func lsKit() { let L = lcF(24); let cs = [V3(0.90,0.68,0.29),V3(0.50,0.71,0.79),V3(0.72,0.64,0.88)]
  for i in 0..<L.count { let c = L[i].c, k = cs[i%3]; vP("@ls_p\(i)",V3(-lsW-0.03,-lsH-0.03,0),V3(lsW+0.03,lsH+0.03,lsT+0.07),0,lsS) { p in let a = V2(abs(p.x),abs(p.y)); let r: Float = 0.10; let q = V2(max(0,a.x-lsW+r),max(0,a.y-lsH+r)); let d = min(min(lsW-a.x,lsH-a.y),r-length(q)); if d < 0 { return 0 }
      if p.z < lsT { if p.z > lsT-lsS && d < lsS*0.9 { return 0 } /* 上口倒角 */; if p.z < lsT-lsS*1.6 { let g = vn(V2(p.y*2.2+Float(i),p.z*30+p.x*0.6)); return vx(V3(0.80,0.61,0.39)*(0.88+0.20*g)) } /* 木头的侧面 */; if abs(d-0.072) < 0.014 { return vx(V3(0.95,0.90,0.79)) }; return vx(k*(0.97+0.05*vn(V2(p.x*3+Float(i)*7,p.y*9)))) }
      // 墨字凸出来两格，边上收一圈（右上角底下垫一块镭射箔的月亮，另外做成五条，好让虹光滑过去）
      let e = gAt(c,1,V2(p.x+0.030,p.y+0.055)/0.86)+0.034; return e > (p.z > lsT+lsS ? 0.012 : 0) && p.z < lsT+lsS*2 ? vx(V3(0.060,0.060,0.080)) : 0 } } }
let lsM = 5, lsMc = V2(0.385,0.515), lsMr: Float = 0.118
func lsMoon() { for k in 0..<lsM { let x0 = -lsMr+2*lsMr*Float(k)/Float(lsM), x1 = x0+2*lsMr/Float(lsM); vP("@ls_m\(k)",V3(lsMc.x+x0-0.03,lsMc.y-lsMr-0.03,lsT-lsS),V3(lsMc.x+x1+0.03,lsMc.y+lsMr+0.03,lsT+lsS*2),0,0.0125) { p in let q = V2(p.x,p.y)-lsMc; if p.z < lsT || p.z > lsT+0.03 || q.x < x0 || q.x >= x1 { return 0 }; return length(q) < lsMr && length(q-V2(-0.058,0.030)) > lsMr*0.80 ? vx(V3(1,1,1),2) : 0 } } }
/// 镭射箔的颜色：薄藍 → 藤紫 → 薄桜
func lsFoil(_ x: Float) -> V3 { let c = [V3(0.36,0.72,0.86),V3(0.52,0.40,0.92),V3(0.96,0.52,0.66),V3(0.98,0.80,0.52)]; let k = simd_clamp(x,0,0.999)*3; let i = Int(k); return mix(c[i],c[i+1],ss(0,1,k-Float(i))) }
func lv35(_ f: inout Fr,_ e: inout Env,_ u: Float,_ t: Float) { let L = lcF(24); let U = normalize(V3(sin(Float(-0.04)),0,cos(Float(-0.04)))), X = V3(-U.z,0,U.x); let O = sbP+lsO; let t0: Float = t-u
  // 第 i 张在圈上的角度：上半圈从左到右，下半圈也从左到右
  func ang(_ i: Int) -> Float { i < 8 ? lsA0+(3.5-Float(i))*lsSt : lsA1+(Float(i-8)-3)*lsSt }
  for i in 0..<L.count { let a = ang(i); let E = X*cos(a)+U*sin(a); let h = hash2(i,241)-0.5, h2 = hash2(i,243)-0.5; let q = u-(L[i].t-t0-0.24); if q <= 0 { continue }
    let k = 1-shove(q,11), z = ss(0,0.11,q); let R = lsR+0.05*h; let w1 = (q-0.32)/0.18; let hop: Float = w1 <= 0 || w1 >= 1 ? 0 : 0.09*sin(PI*w1) /* 只弹这一小下 */; let P = O+E*R+V3(0,2.5*k+hop,0); let tl = (i < 8 ? a-PI/2 : a+PI/2)*0.80; let y = U*cos(tl)-X*sin(tl), x = normalize(cross(y,V3(0,1,0))); /* 只跟着圈歪八成，好认 */ let N = V3(0,1,0)
    // 落下来时一头先着地，再整张放平
    let B0 = M4(V4(x,0),V4(y,0),V4(N,0),V4(P,1))*R4(0.075*h2*2+(0.9*h)*k,V3(0,0,1))*R4(0.95*k,V3(1,0,0))*S4(V3(repeating: z)); f.add("@ls_p\(i)",vin(B0))
    // 虹光只跟着牌子的倾角走：放平的过程里从一头滑到另一头，放平了就停在那里
    let tilt = 0.95*k, w = Float(i)*0.07-0.5*Float(i/8)
    for m in 0..<lsM { let xm = (Float(m)+0.5)/Float(lsM); let hl = exp(-pow((xm-1.25+tilt*2.1)/0.22,2)); f.add("@ls_m\(m)",vin(B0,mix(lsFoil(xm*0.75+0.15+0.10*w-0.35*tilt),V3(1,1,1),0.55*hl),own13(f,e,0.36+0.85*hl))) } }
  // 左边的空当：两把伞碰到一起的那一下，贴一枚伞
  for (n,a,ta,s) in [("st_kasa",169*PI/180,Float(2.35),Float(1.8))] where FileManager.default.fileExists(atPath: root+"/lyr/\(n).png") { let q = u-ta+0.18; if q <= 0 { continue }; let E = X*cos(a)+U*sin(a); let w: Float = (a > 1 ? 0.10 : -0.08); let r = X*cos(w)+U*sin(w), y = U*cos(w)-X*sin(w); let g = s*stG(q), w2: Float = -1.5*(1-min(1,spr(q,10.5,0.62))); let r2 = r*cos(w2)+y*sin(w2), y2 = y*cos(w2)-r*sin(w2); f.sticker(Cd(n: n,p: O+E*lsR+V3(0,0.05+0.8*(1-shove(q,12)),0),r: r2,u: y2,s: g,on: 0,a: ss(0,0.02,q),lit: 0.9)) } }
