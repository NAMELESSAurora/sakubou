import Foundation
import simd
// ───────── 歌词：一个大字由两三百粒实体小字排成。笔画厚的地方用密的字，边上用疏的字 ─────────
struct KC { var p: V2; var d: Float; var k: Int; var h: Float, h2: Float }
nonisolated(unsafe) var kanC: [String:[KC]] = [:]
/// 一格放一粒；fn 是字体，N 是一个字宽分多少格
func kan(_ c: String,_ fn: Int = 1,_ N: Int = 28) -> [KC] { let key = "\(c)\(fn)\(N)"; if let q = kanC[key] { return q }; let s = gSd[gid(c,fn)]; func sd(_ x: Float,_ y: Float) -> Float { let a = min(max((x/1.5+0.5)*Float(gN)-0.5,0),Float(gN)-1.001), b = min(max((0.5-y/1.5)*Float(gN)-0.5,0),Float(gN)-1.001); let i = Int(a), j = Int(b); return mix(mix(s[j*gN+i],s[j*gN+i+1],a-Float(i)),mix(s[(j+1)*gN+i],s[(j+1)*gN+i+1],a-Float(i)),b-Float(j)) }
  func ks(_ q: String) -> [Int] { q.compactMap { c in dustSet.firstIndex(of: c) }.filter { glyOK.isEmpty || glyOK.contains($0) } }; let den = ks("WMNHKR#8月竹光"), mid = ks("AGUYXZ0369空水"), thin = ks("1T7+=<>")
  var o: [KC] = []; let st = 1/Float(N); let M = Int(Float(N)*0.62); for j in -M...M { for i in -M...M { let x = Float(i)*st, y = Float(j)*st; var cv: Float = 0; for a in 0..<4 { for b in 0..<4 { if sd(x+(Float(a)-1.5)*st*0.25,y+(Float(b)-1.5)*st*0.25) > 0 { cv += 1/16 } } }; if cv < 0.34 { continue }; let h = hash2(i &+ 97,j &+ 31), h2 = hash2(i &+ 11,j &+ 201); let L = cv > 0.92 ? den : cv > 0.6 ? mid : thin; o.append(KC(p: V2(x,y),d: cv,k: L[Int(h*Float(L.count))%L.count],h: h,h2: h2)) } }; kanC[key] = o; return o }
/// 一个大字站在哪：中心、右、上、字宽；从哪来、什么时候到、什么时候散
struct Kj { var c: String; var p: V3; var r: V3, u: V3; var s: Float; var t: Float; var out: Float; var from: (Int,KC) -> (V3,V3); var col = V3(1,0.86,0.62), col2 = V3(1,0.60,0.24); var g: Float = 1; var wv = V3(1,0.4,0); var lead: Float = 0.62; var fade: Float = 1.5; var N = 28; var fn = 1; var w: Float = 8.5
  /// 每一粒自己的目标点；默认是一个平面，贴在竹子上的时候改成弧面
  var map: ((V2) -> (V3,V3,V3))? = nil
  /// 贴着竹身的字：离竹轴至少这么远，飞来和散开都不钻进竹子
  var rm: Float = 0
  /// 散的时候从字的中心往四面推开的力
  var rad: Float = 0
  /// 离镜头比这近的字尘先缩小再不见，免得糊在镜头上
  var nc: Float = 0, eye = V3.zero
  /// 每一粒放大多少：大于 1 就一粒压着一粒，笔画连成实的，远了也读得清
  var fat: Float = 1
  /// 第十一稿：站住以后换成一张整字（移轴之后、按成片分辨率画），碎字只在聚拢和散开的那一下出现。原来一直用碎字拼着，字小了笔画边上每帧都在变，看着就闪
  var ink = false
  /// 贴在竹皮上的墨字，不发光
  var flat = false
  /// 排字时的那一秒：字跟着机位走就从这一刻的画面算起（一镜里几句各有各的）
  var u0: Float? = nil }
/// 用户（2026-12-25）：“实体ascii粒子的光源效果可以加强一点，增加全息影像质感”。HOLOG=0 是原来的样子，对比用
let holoG = ProcessInfo.processInfo.environment["HOLOG"] != "0"
/// 字只比原来略强（用户：“字的光效不用增强，全息影像就可以，字可以略微相较于上一版进行增强”）
let holoT: Float = kn("ho_tx",0.34)
/// 全息的两头：青和品红，慢慢流过去
func holoC(_ x: Float) -> V3 { mix(V3(0.30,0.88,1.0),V3(1.0,0.42,0.80),0.5+0.5*sin(x*2*PI)) }
/// 摆这一帧的字。先被源头的势头带出来，再被自己的位子拉过去，越近越慢，不回弹；散的时候迎风的一边先走
func kanAdd(_ f: inout Fr,_ K: Kj,_ t: Float) { let C = kan(K.c,K.fn,K.N); let st = K.s/Float(K.N); let wn = length(K.wv) > 1e-4 ? normalize(K.wv) : V3(1,0,0); let nn = normalize(cross(K.r,K.u))
  if K.ink { inkAdd(&f,K,t); if t > K.t+0.75 && t < K.out-0.08 { return } }
  // 扫描光：成形的时候从下往上扫过一遍，站住以后每隔两秒左右再轻轻扫一次
  let sw0 = (t-K.t+0.12)/0.55*1.5-0.75, sw1 = fr1((t-K.t-0.9)/2.3)*2.2-0.75, swa: Float = t > K.t+0.9 ? 0.75 : 0
  // 字是光源：照亮身边的竹子、水面、云。光壳只有贴着字的一层
  if holoG && !K.flat && !K.ink { var a = ss(K.t-0.25,K.t+0.15,t)*(1-ss(K.out+0.05,K.out+0.8,t)), cp = K.p, n1 = nn; if let m = K.map { let (p0,r0,u0) = m(V2(0,0)); cp = p0; n1 = normalize(cross(r0,u0)) }; if wfOn { a *= ss(1.5,2.8,length(cp-f.cam.p)/K.s) }; if K.nc > 0 { a *= ss(K.nc,K.nc*1.8,length(cp-K.eye)) }
    if a > 0.01 { let bo = 1+0.7*exp(-max(0,t-K.t)*3.2), hc = holoC(t*0.10+K.t*0.37); f.hlp.append(lmp(cp+n1*(K.s*0.32),K.s*0.30,mix(mix(K.col,K.col2,0.35),hc,0.75*holoT),kn("ho_lm",5.0)*holoT*(K.map == nil ? 1 : 0.22)*K.s*K.s*a*bo))
      var rr = K.r, uu = K.u, cv: Float = 0; if let m = K.map { let (p0,r0,u0) = m(V2(0,0)); rr = r0; uu = u0; let d = m(V2(0.5,0)).0-p0; let dn = -dot(d,n1); if dn > 1e-5 { cv = K.s*1.5*dn/dot(d,d) } }
      let sw = abs(sw0) < 0.75 ? sw0 : swa > 0 ? sw1 : -0.9; let pr = ss(K.t-0.10,K.t+0.45,t), o1 = lin(0,K.fade*0.5,t-K.out); let L: [(Float,V3,Float)] = [(0.5/Float(K.N),mix(hc,mix(K.col,K.col2,0.35),0.45),0.80)] /* 只留贴着字的一层：前后错开的两层看着像鬼影（用户） */
      for (dz,co,w) in L { f.glyph(Gl(c: K.c,f: K.fn,p: cp+n1*(K.s*dz),r: rr,u: uu,s: K.s,m: .holo,col: co,a: kn("ho_sh",0.75)*holoT*w*a*bo,pr: pr,md: .focus,out: o1,om: .focus,sd: cv,cut: -min(1.4,max(0,sw*0.5+0.5)))) } } }
  for (i,q) in C.enumerated() { var tp = K.p+K.r*(q.p.x*K.s)+K.u*(q.p.y*K.s), R = K.r, U = K.u; if let m = K.map { (tp,R,U) = m(q.p) }; let N = normalize(cross(R,U)); let t0 = K.t-K.lead+0.30*K.lead*q.h2*0.9; let nm = "@g\(q.k)"; let e = t-t0; if e <= 0 { hide(&f,nm,K.from(i,q).0); continue }
    let (x0,v0) = K.from(i,q); let A = x0-tp, B = v0+A*K.w; let dc = exp(-K.w*e); var p = tp+(A+B*e)*dc; let far = min(1,length(p-tp)/(K.s*0.8)); let tb = V3(vn(V2(e*1.9+q.h*50,q.h2*31))-0.5,vn(V2(e*1.7+q.h2*50,q.h*31))-0.5,vn(V2(e*2.1+q.h*20,7+q.h2*17))-0.5); p += tb*(K.s*0.55*far*ss(0,0.25,e))
    // 站住以后几乎不动，只随风轻轻起伏
    let br = 0.05*sin(t*1.7+q.p.x*5+q.p.y*3); p += nn*(br*st*0.8)
    let xw = dot(K.r*(q.p.x)+K.u*(q.p.y),wn); let to = K.out+0.42*(xw+0.5)+0.16*q.h; let y = t-to; var on = ss(0,0.12,e), ro: Float = far*(2.2*(q.h-0.5)), bri: Float = 1
    if y > 0 { let kd: Float = 1.5; p += K.wv*(y-(1-exp(-kd*y))/kd)+(V3(vn(V2(y*0.9+q.h*60,q.h2*9))-0.5,vn(V2(y*0.8+q.h2*60,q.h*9))-0.38,vn(V2(y+q.h*31,q.h2*41))-0.5))*(K.s*0.85*y*ss(0,0.6,y)); if K.rad > 0 { let d = K.r*(q.p.x+0.1*(q.h-0.5))+K.u*(q.p.y+0.1*(q.h2-0.5)); p += normalize(d+K.r*1e-4)*(K.rad*(1-exp(-2.2*y))/2.2) }; on *= 1-ss(K.fade*0.45,K.fade*(0.75+0.45*q.h2),y); ro += y*2.4*(q.h2-0.5); bri = 1-0.4*ss(0,K.fade,y) }
    if K.rm > 0 { let r = length(V2(p.x,p.z)); if r < K.rm { let k = K.rm/max(r,0.01); p.x *= k; p.z *= k } }
    if wfOn { on *= ss(1.5,2.8,length(p-f.cam.p)/K.s) } // 字凑到镜头跟前就自己散掉，不然一个笔画糊满屏，像闪了一下
    if K.ink { on *= max(1-ss(0.05,0.55,t-K.t-0.12*q.h),ss(-0.04,0.10,y)*0.75) }
    if K.nc > 0 { on *= ss(K.nc,K.nc*1.8,length(p-K.eye)) }; if on < 0.01 { hide(&f,nm,p); continue }
    let ed = q.d > 0.92 ? Float(1) : 0.62; let z = st*(q.d > 0.92 ? 0.98 : 0.86)*mix(0.35,1,on)*mix(1,K.fat,on); if K.fat > 1 { p += nn*(st*0.9*(q.h-0.5)) }; let sh = K.ink ? 0.80 : 0.86+0.14*sin(t*2.3+q.h*40)+0.55*exp(-max(0,t-K.t)*3.2); let Q = rot(R,U,ro), W = rot(N,U,ro); var gk: Float = 1, c0 = mix(K.col,K.col2,min(1,max(0,(t-K.t)*0.55))*0.7+0.3*q.h); if holoG && !K.flat { let d0 = (q.p.y-sw0)/0.085, d1 = (q.p.y-sw1)/0.11; let sc = 1.9*exp(-d0*d0)+swa*exp(-d1*d1); let cap = kn("ho_c",0.32); gk = pow(1/(1+K.g/cap),holoT)*(1+0.6*sc*holoT)*(ed < 1 ? 1+0.35*holoT : 1)*kn("ho_up",1.25); let hc = holoC(q.p.x*0.42+q.p.y*0.30+t*0.10); c0 = mix(c0,hc,min(1,(ed < 1 ? 0.85 : 0.45)+0.30*min(1,sc))*holoT) }; let R2 = rot(Q,W,ro*0.7), U2 = cross(W,R2)
    f.add(nm,vin(M4(V4(R2*z,0),V4(U2*z,0),V4(W*z,0),V4(p,1)),c0,K.g*ed*sh*on*bri*gk)) } }
/// 字亮着的时候给周围一点光
func kanLamp(_ f: inout Fr,_ K: Kj,_ t: Float,_ w: Float) { let a = ss(K.t-0.25,K.t+0.15,t)*(1-ss(K.out+0.1,K.out+0.9,t)); if a > 0.01 { f.lamps.append(lmp(K.p+normalize(cross(K.r,K.u))*(K.s*0.25),K.s*0.30,mix(K.col,K.col2,0.4),w*a)) } }

/// 站住的整字：一层带软影的实心字，外面一圈很淡的光。亮度不随时间抖
func inkAdd(_ f: inout Fr,_ K: Kj,_ t: Float) { let a = ss(-0.10,0.42,t-K.t), x = lin(0,K.fade*0.85,t-K.out); if a <= 0.002 || x >= 1 { return }; let n = normalize(cross(K.r,K.u)); let d = length(K.p-f.cam.p); let near: Float = wfOn ? ss(1.5,2.8,d/K.s) : 1; if near < 0.01 { return }
  var g = Gl(c: K.c); g.f = K.fn; g.r = K.r; g.u = K.u; g.s = K.s; g.p = K.p+K.wv*(0.10*x*x)+n*(K.flat ? 0.10 : 0); g.md = .soak; g.pr = min(1,0.30+0.70*a); g.om = .soak; g.out = x; g.sd = K.p.x*0.7+K.p.y
  let c = mix(K.col,K.col2,0.55*min(1,max(0,(t-K.t)*0.55))); if K.flat { g.m = .solid; g.col = c; g.a = a*near; f.glyph(g); return }
  g.m = .solid; g.cut = 4; g.col = c; g.a = a*near*(1-0.3*x); f.glyph(g); g.m = .light; g.cut = 0; g.col = c; g.a = 0.16*a*near*(1-x)*(1+1.2*exp(-max(0,t-K.t)*3.0)); f.glyph(g) }
