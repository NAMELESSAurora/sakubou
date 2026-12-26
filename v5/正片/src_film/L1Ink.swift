import Foundation
import simd
// ───────── 第十三稿 · 画出来的字：版画 ─────────
// 凧（202 第 13、14 句）、绘卷（202 第 15 句）、短册（204 第 18 句）、河上的版木字（画卷 第 8 句后半）、幟（第 9 句）、浪里长出来的字（第 10 句）。
// 底子是一小节一小节接起来的纸带：两头各有自己的宽向和明暗，图取横里的一段（tra.metal 的 xform 里加了一行，m[3].w 是 2 的走那里）。

/// 环境里给了 OLDLYR 就还用旧的粒子字
let lyOld = ProcessInfo.processInfo.environment["OLDLYR"] != nil
/// 环境里给了 NOINK 就不出版画字（量景用）
let noInk = ProcessInfo.processInfo.environment["NOINK"] != nil
/// 从 a 到 b 的一小节纸。wa、wb 是两头的宽（整宽，朝图的上边），图取横里 u0…u1，la、lb 两头多亮
func inkS(_ n: String,_ a: V3,_ b: V3,_ wa: V3,_ wb: V3,_ u0: Float,_ u1: Float,_ la: Float,_ lb: Float,on: Float = 1,off: Float = 0,al: Float = 1,col: V3 = V3(1,1,1),md: Float = 0) -> Ins { var i = Ins(M4(V4(b-a,u0),V4(wa,u1),V4(wb,lb),V4(a,2)),col,1,k: 36,y: al,z: la,bend: 0); i.ext = V4(Float(lyTx.id(n)),on,md,off); return i }
extension Fr {
  /// 一串小节放进场景。tag 是这一串的名字：同一串里次序不变，每一节上一帧在哪就对得上（动态模糊靠它）。锦绘那几秒还贴在画面上
  mutating func inks(_ a: [Ins],_ em: Float = 0.16,_ tag: String = "") { if a.isEmpty { return }; if !lyRT || ukP.on { tra.append(("gly^",a)); return }; for (k,x) in a.enumerated() { var i = x; i.par.x = 71; i.col.w = em; if tag != "" { dyn["gly#\(tag)\(k)"] = [i]; lyc[tag] = 1; continue }; let n = "k\(Int(x.ext.x))"; let j = lyc[n,default: 0]; lyc[n] = j+1; dyn["gly#\(n)_\(j)"] = [i] } }
  /// 一根绳子：几个点依次连起来，每段往下坠 sag 米；圆的，粗 r（半径）
  mutating func cordL(_ tag: String,_ p: [V3],_ sag: [Float],_ r: Float,_ c: V3 = V3(0.60,0.47,0.27),_ m: Int = 14,_ em: Float = 0.10) { if p.count < 2 { return }; var o: [Ins] = []; for i in 0..<(p.count-1) { func q(_ v: Float) -> V3 { mix(p[i],p[i+1],v)-V3(0,sag[i]*4*v*(1-v),0) }; for k in 0..<m { o.append(rodI(q(Float(k)/Float(m)),q(Float(k+1)/Float(m)),r,c,em)) } }; dyn["lyrod#\(tag)"] = o } }
/// 镜头前的一套坐标：横 x、竖 y 以半个画面高为 1，D 离多远。lag 是朝向慢多少秒，转身的时候东西会甩开一点
struct InkF { let c: Cam; let R: V3, U: V3, F: V3, th: Float
  init(_ c: Cam) { self.c = c; R = right(c); U = upv(c); F = normalize(c.f); th = tan(c.fov*PI/360) }
  init(_ g: (Float) -> Cam,_ u: Float,_ lag: Float) { let a = g(u), b = g(u-lag); self.init(Cam(p: a.p,f: b.f,u: b.u,fov: a.fov)) }
  func h(_ D: Float) -> Float { th*D }
  func at(_ x: Float,_ y: Float,_ D: Float) -> V3 { c.p+F*D+(R*x+U*y)*(th*D) }
  /// 世界里的一点在画面哪里、多远
  func see(_ p: V3) -> V3 { let v = p-c.p; let D = max(0.01,dot(v,F)); return V3(dot(v,R)/(D*th),dot(v,U)/(D*th),D) } }
/// 光从左上前方来，纸面朝哪边就有多亮；背着光的时候透一点
func inkLit(_ N: V3,_ K: InkF,_ g: Float) -> Float { let L = normalize(-K.F*0.72+K.U*0.55-K.R*0.42); let d = dot(N,L); return g*(0.70+0.34*max(0,d)+0.10*max(0,-d)) }

// ───────── 凧 ─────────
/// 一只凧的样子：正面、背面、边长（画面单位）、尾巴系在哪儿（以边长为 1）、尾巴多长
struct Tako { var n: String, ur: String, s: Float, tl: [V2], len: Float, oa: String }
let tkSu = [V2(-0.36,-0.45),V2(0.36,-0.45)], tkKu = [V2(-0.30,-0.44),V2(0.30,-0.44)], tkTo = [V2(0,-0.47)]
/// 十只大凧，真的飞在城上：一根线拴在鸟居的笠木上，顺着河往来路放出去，镜头俯冲下来，贴着这一串飞过去。位置、朝向、大小全是世界里的米数，不跟镜头。
/// 第 13 句五只在河右边，从半空一直排到连鸟居上头，线拴在连鸟居的笠木；第 14 句五只在左边，一只在月环前面、两只插在环后面、两只排到大鸟居跟前，线从环里穿过去。
/// 每只先背朝镜头（竹骨露在外面），唱到就翻过来，翻过来就不再动位置，等镜头从旁边过去
let tkP13: [V3] = [V3(139.4,59.5,-10.9),V3(127.4,49.0,-2.6),V3(119.6,54.2,0.3),V3(100.0,32.6,-6.2),V3(79.6,29.1,-3.0)], tkA13 = V3(81.2,16.0,-10.4)
let tkP14: [V3] = [V3(43.2,23.2,18.5),V3(20.5,12.0,22.5),V3(4.0,26.5,22.5),V3(-11.7,11.5,15.5),V3(-28.3,22.1,14.9)], tkA14 = V3(-59.05,29.76,12.6) /* 拴在笠木顶面上；原来的点在木头里头 1 米 */
/// sc：一个“画面单位”折多少米；ta 是这一串的名字；pw：通了电的——翻面以后竹骨从中心往外亮起来，尾巴梢上各有一盏小灯，亮了就稳住
func takoRun(_ f: inout Fr,_ g: @escaping (Float) -> Cam,_ u: Float,_ t: Float,_ L: [Ch],_ T: [Tako],_ C: [V3],_ an: V3,_ sc: Float,_ seed: Float,_ ta: String,_ pw: Bool = false) {
  let n = T.count, u0 = u-t; let c = f.cam, F = normalize(c.f); let em = kn("k_em",0.30)
  /// 第 i 只朝着“唱到它的时候镜头在的地方”，写死
  func ax(_ i: Int) -> (V3,V3,V3) { let e = g(max(0,L[i].t+0.30+u0)).p; let N = normalize(e-C[i]); let R = normalize(cross(V3(0,1,0),N)); return (R,cross(N,R),N) }
  /// 风里的样子：在原地晃多少（以 sc 为 1）、翻到哪（0 正面、PI 背面）、歪多少
  func st(_ i: Int,_ tt: Float) -> (V3,Float,V3) { let k = Float(i), sd: Float = i%2 == 0 ? 1 : -1; let ph = seed+k*1.9; let q = tt-(L[i].t-0.20); let bk: Float = 1-spr(q,11.5,0.46); let kick: Float = q > 0 ? exp(-q*4.5)*sin(q*15) : 0
    return (V3(0.016*sin(tt*2.3+ph)+0.008*sin(tt*4.1+ph*2),0.020*sin(tt*1.9+ph*1.4),0.05*max(0,kick)),(PI-0.55)*bk*sd+0.13*sin(tt*2.6+ph)*(0.6+0.8*min(1,max(0,bk))),V3(-0.06+0.08*sin(tt*3.1+ph)+0.28*kick,0,0.09*sin(tt*1.7+ph)+0.13*kick)) }
  func rq(_ yaw: Float,_ tl: V3) -> simd_quatf { simd_quatf(angle: tl.z,axis: V3(0,0,1))*simd_quatf(angle: tl.x,axis: V3(1,0,0))*simd_quatf(angle: yaw,axis: V3(0,1,0)) }
  var knot: [V3] = []
  for i in 0..<n { let Z = T[i]; let (R0,U0,N0) = ax(i); let (P,yaw,tl) = st(i,t); func D(_ v: V3) -> V3 { R0*v.x+U0*v.y+N0*v.z }; func W(_ v: V3) -> V3 { C[i]+D(v)*sc }
    let Rq = rq(yaw,tl); knot.append(W(P+Rq.act(V3(0,0.02,0))*Z.s-V3(0,0,0.055)))
    let ds = dot(C[i]-c.p,F); if ds < -sc*0.55 { continue } // 已经落在镜头身后
    var out: [Ins] = [], lt: [Ins] = [], bead: [Ins] = []
    /// 第 i 只上的一点（以边长为 1 的平面坐标）在 tt 那一刻的位置（以 sc 为 1）
    func on(_ q: V3,_ tt: Float) -> V3 { let (P,yaw,tl) = st(i,tt); return P+rq(yaw,tl).act(q*Z.s) }
    let toC = normalize(c.p-C[i])
    // 尾巴：根上跟着凧，越往梢上越晚到，坠着，风一过就摆
    for (j,a) in Z.tl.enumerated() { let m = 12, fj = Float(j), fi = Float(i); var q: [V3] = []
      for k in 0...m { let v = Float(k)/Float(m); var p = on(V3(a.x,a.y,-0.02),t-v*0.34); let l = Z.len*v; let sx: Float = 0.05*l+0.075*v*sin(t*5.2-v*5.4+seed+fi*2.1+fj*1.3); let sy: Float = -l*(0.93+0.05*sin(t*2+fj)); let sz: Float = -0.10*l+0.06*v*cos(t*4.4-v*4.6+fj); p += V3(sx,sy,sz); q.append(W(p)) }
      func wd(_ k: Int) -> V3 { let d = normalize(q[min(m,k+1)]-q[max(0,k-1)]); let v = Float(k)/Float(m); let e = normalize(cross(d,N0)); let tw: Float = 0.55*sin(t*3.6-v*6+fi); return (e*cos(tw)+cross(e,d)*sin(tw))*(0.118*sc*(1-0.18*v)) }
      for k in 0..<m { out.append(inkS(Z.oa,q[k],q[k+1],wd(k),wd(k+1),Float(k)/Float(m),Float(k+1)/Float(m),0.96,0.96)) }
      if pw { let w = lin(0.36,0.66,t-L[i].t), z: Float = 0.036*sc; let k: V3 = (i+j)%2 == 0 ? V3(1.0,0.70,0.32) : V3(0.36,0.86,1.0); let e = normalize(cross(V3(0,1,0),toC)), v = cross(toC,e); let p = q[m]-V3(0,z*0.4,0); bead.append(inkS("i_lp",p-e*(z/2),p+e*(z/2),v*z,v*z,0,1,0.35+0.65*w,0.35+0.65*w,col: mix(V3(1,1,1),k,0.4),md: 1)); if w > 0 { f.lamps.append(lmp(p+toC*0.5,0.22,k,kn("k_lp",40)*w*w*(3-2*w))) } } }
    // 身子：竖着分十条，两边往后弯，像张着的弓；风里边角轻轻抖
    let m = 10; let fp = seed*1.3+Float(i)*2.4 // 纸面一鼓一鼓：弓的弯度在喘气，一道浪从迎风的角上走到背风的角，五只各走各的
    func bz(_ x: Float,_ y: Float) -> Float { let bw: Float = -0.45*(1+0.32*sin(t*2.9+fp)); let a: Float = 0.036*sin(x*5.6+y*4.0-t*6.6+fp); let r: Float = abs(x)+abs(y); let c: Float = 0.022*r*r*sin(t*9.4+x*4-y*3+fp*2); return bw*x*x-0.05*y*y+a+c }
    func pt(_ x: Float,_ y: Float) -> V3 { let ex: Float = x+0.011*sin(y*6.2-t*6.1+fp), ey: Float = y+0.015*sin(x*7-t*7.2+fp*1.6); return W(P+Rq.act(V3(ex,ey,bz(x,y))*Z.s)) }
    func nm(_ x: Float,_ y: Float) -> V3 { let e: Float = 0.05; let gx: Float = (bz(x+e,y)-bz(x-e,y))/(2*e), gy: Float = (bz(x,y+e)-bz(x,y-e))/(2*e); return D(Rq.act(normalize(V3(-gx,-gy,1)))) }
    let po: Float = pw && t > L[i].t-0.04 ? lin(0,0.52,t-L[i].t+0.04) : 0; let cy: [Float] = [-0.5,-0.17,0.17,0.5]; let ln = "i_l"+String(Z.n.dropFirst(3).prefix(1))
    for k in 0..<m { let x0 = Float(k)/Float(m)-0.5, x1 = Float(k+1)/Float(m)-0.5; for r in 0..<3 { let y0 = cy[r], y1 = cy[r+1], ym = (y0+y1)/2; let a0 = pt(x0,y0), a1 = pt(x0,y1), b0 = pt(x1,y0), b1 = pt(x1,y1); let mm = (a0+b1)/2; let nn = nm((x0+x1)/2,ym); let front = dot(nn,c.p-mm) > 0; let gl: Float = front ? mix(1.0,0.62,po*(2-po)) : 0.80 /* 通了电，外头的光让给里头的灯：纸面暗一档，只暗一次 */, ov: Float = 0.0006; let vb: Float = floor((y0+0.5)*100+0.5)+(y1+0.5)*0.4999
      func qd(_ n: String,_ l: Float,_ on: Float,_ md: Float,_ up: V3) -> Ins { var q = inkS(n,(a0+a1)/2+up,(b0+b1)/2+up,a1-a0,b1-b0,x0+0.5-ov,x1+0.5+ov,l,l,on: on,md: md); q.par.w = vb; return q }
      out.append(qd(front ? Z.n : Z.ur,gl,1,0,.zero)); if po > 0 { if front { lt.append(qd(ln,1,po*(2-po),1,nn*0.05)) } else { let p = (a0+a1)/2; lt.append(inkS(ln,p,p+(b0-a0)*1e-3,(a1-a0)*1e-3,(b1-b0)*1e-3,0,1,1,1,on: 0,md: 1)) } /* 背过去的也占着位子，片数不变，编号就不会错开 */ } } }
    f.inks(out,em,"\(ta)\(i)_"); f.inks(lt,kn("k_lt",2.6),"\(ta)\(i)l"); f.inks(bead,2.4,"\(ta)\(i)b") }
  // 那根线：从第一只串到第五只，再拴到鸟居的笠木上，绕两圈
  f.cordL(ta,knot+[an],[1.6,0.9,2.0,1.5,ta == "tb" ? 0.35 : 1.2],kn("k_rp",0.06)); if ta == "tb" { fRod(&f,"tbk",an+V3(0,-0.02,-0.30),an+V3(0,-0.02,0.30),0.13,V3(0.60,0.47,0.27)) } /* 绳结 */ }

// ───────── 绘卷 ─────────
// 一幅长卷绷在大鸟居的柱子中间：纸头从右边主柱里侧拉出来，绕过近前的副柱，往前鼓成一道弓，再往左后方收到左边主柱跟前，高过她头顶。卷轴沿着顶上那根绳子滚过去，滚到哪纸铺到哪，唱到哪个字墨就印到哪。全是世界里的米数
let mkCw: Float = 2.48, mkCn = 7, mkH: Float = 4.2, mkY: Float = 7.93 // 一格宽、几格、纸高、中线高
let mkPx: [V2] = [V2(-58.4,-14.75),V2(-55.4,-15.0),V2(-52.6,-15.05),V2(-50.6,-15.42),V2(-49.75,-15.0),V2(-50.49,-14.28),V2(-52.35,-12.45),V2(-54.28,-10.63),V2(-55.85,-8.8),V2(-57.06,-6.98),V2(-58.05,-5.15),V2(-58.83,-3.33),V2(-59.32,-1.5),V2(-59.59,0.32)]
/// 按弧长排好的路：(x, z)，每 0.1 米一个点
let mkTb: [V2] = { var o: [V2] = []; let n = mkPx.count; var d: [V2] = []; for i in 0..<(n-1) { let a = mkPx[max(0,i-1)], b = mkPx[i], c = mkPx[i+1], e = mkPx[min(n-1,i+2)]; for k in 0..<60 { let u = Float(k)/60; let m0 = (c-a)*0.5, m1 = (e-b)*0.5; let u2 = u*u, u3 = u2*u; d.append(b*(2*u3-3*u2+1)+m0*(u3-2*u2+u)+c*(3*u2-2*u3)+m1*(u3-u2)) } }; d.append(mkPx[n-1]); var acc: Float = 0; o.append(d[0]); for i in 1..<d.count { let l = length(d[i]-d[i-1]); while acc+l >= 0.1*Float(o.count) { let r = (0.1*Float(o.count)-acc)/max(l,1e-6); o.append(d[i-1]+(d[i]-d[i-1])*r) }; acc += l }; return o }()
let mkZ0: Float = { var b: Float = 0, m: Float = 1e9; for (i,q) in mkTb.enumerated() { let d = length(q-V2(-50.49,-14.28)); if d < m { m = d; b = Float(i)*0.1 } }; return b }() // 第一格的右边在路上哪里
func makiRun(_ f: inout Fr,_ t: Float,_ L: [Ch]) { let Ln = Float(mkTb.count-1)*0.1, sE = mkCw*Float(mkCn), s9 = Ln-mkZ0; let eP = f.cam.p
  // 卷轴滚到哪（从第一格的右边量，往左为正；负的是引首）
  var hk: [(Float,Float)] = [(100.0,-mkZ0+0.6),(100.62,-3.4)]; for k in 0..<mkCn { hk.append((L[2*k].t-0.13,mkCw*Float(k+1)+0.10)) }; hk.append((106.0,min(s9,sE+0.7))); let head = min(s9,spl(hk.map { ($0.0,V3($0.1,0,0)) },t).x)
  func P(_ s: Float) -> V3 { let x = min(max((s+mkZ0)*10,0),Float(mkTb.count)-1.001); let i = Int(x); let q = mkTb[i]+(mkTb[i+1]-mkTb[i])*(x-Float(i)); let a = min(1,max(0,min(s+mkZ0,s9-s)/3)); let d = q-V2(-60,-7); let n = d/max(0.1,length(d)); let w = a*(0.10*sin(s*0.75+t*1.7)+0.045*sin(s*1.7-t*2.9)); return V3(q.x+n.x*w,mkY-0.22*a+a*0.05*sin(s*0.6-t*2.1),q.y+n.y*w) }
  func T(_ s: Float) -> V3 { normalize(P(s+0.15)-P(s-0.15)) }
  /// 纸的竖向：上沿往后仰一点，一阵一阵地起伏
  func wd(_ s: Float) -> V3 { rot(V3(0,1,0),T(s),-0.05+0.05*sin(s*0.45-t*1.9)) }
  func nm(_ s: Float) -> V3 { cross(wd(s),T(s)) }
  var out: [Ins] = []
  /// 从 s0 到 s1 铺一段，只铺在卷轴滚过的地方。uf 给出图的横里
  func lay(_ n: (Bool) -> String,_ s0: Float,_ s1: Float,_ m: Int,_ uf: (Float) -> Float,row: Float = 0,ht: Float = 1,up: Float = 0,on: Float = 1,md: Float = 0) { for j in 0..<m { let a = min(mix(s0,s1,Float(j)/Float(m)),head); var b = min(mix(s0,s1,Float(j+1)/Float(m)),head); var hv: Float = 1; let c = (a+b)/2; let sg: Float = dot(nm(c),eP-P(c)) > 0 ? 1 : -1; if b-a < 1e-3 || (sg < 0 && up > 0) { b = a+1e-4; hv = 1e-3 } /* 还没铺到的收成一丝，不跳过：片数一变，后面每片的编号都错位，整幅拖一帧重影 */; func q(_ s: Float) -> V3 { P(s)+wd(s)*(row*mkH)+nm(s)*up }; func li(_ s: Float) -> Float { 1-0.30*exp(-max(0,head-s)/0.5) }
      out.append(inkS(n(sg > 0),q(b),q(a),wd(b)*(mkH*ht*hv),wd(a)*(mkH*ht*hv),uf(b),uf(a),li(b),li(a),on: on,col: md == 4 ? V3(0.86,0.81,0.72) : V3(kn("m_cr",0.47),kn("m_cg",0.415),kn("m_cb",0.335)),md: md)) } }
  let ov: Float = 40.0/860, cr: Float = 0.76 // 一格只用图右边的七成六，竹子刚好在格线上
  // 引首：右边主柱里侧到第一格，绕过来的那一段露的是纸背
  let nl = Int((mkZ0/mkCw).rounded(.up)); for i in 0..<nl { let b = -mkCw*Float(i), a = max(-mkZ0,b-mkCw); lay({ $0 ? "i_ml" : "i_mb" },a,b,8,{ s in ov+(1-2*ov)*(1-cr*(s-(b-mkCw))/mkCw) }) }
  // 每格的画从左边那棵竹子取起（笋一格一格长成竹），右边那截空纸收窄一点，金云在格线上才接得上；最后一格有月亮，不收
  for k in 0..<mkCn { let a = mkCw*Float(k); let uf: (Float) -> Float = { s in let x = 1-(s-a)/mkCw; let u = 0.025+0.70*x; return k == mkCn-1 || x < 0.6667 ? u : mix(0.4917,1-ov,(x-0.6667)/0.3333) }; lay({ $0 ? "i_m\(k)" : "i_mb" },a,a+mkCw,6,uf); lay({ _ in "i_mf" },a,a+mkCw,6,uf,up: 0.012,md: 4) }
  lay({ $0 ? "i_ml" : "i_mb" },sE,s9,3,{ s in ov+(1-2*ov)*(1-cr*(s-sE)/mkCw) })
  // 字：一格两个
  let cw: Float = mkH*0.455; for (i,c) in L.enumerated() { let s = mkCw*(Float(i/2)+(i > 11 ? 0.45 : 0.42)), r: Float = i%2 == 0 ? 0.228 : -0.232; let o = lin(0,0.36,t-c.t+0.07); lay({ _ in c.c == "す" ? "i_cs" : c.c == "く" ? "i_ck" : "i_ct" },s-cw/2,s+cw/2,5,{ v in 1-(v-(s-cw/2))/cw },row: r,ht: cw/mkH,up: 0.026,on: o*(2-o)) }
  f.inks(out,kn("m_em",0.03),"mk")
  // 最后那一格底下空着：啪地贴上一枚竹光
  do { let s = mkCw*6.40, x = t-105.36; if x > 0 { let k = stG(x); let q = P(s)+wd(s)*(-0.225*mkH)+nm(s)*0.05; let R = normalize(-T(s)), U = wd(s); let a = -0.10+0.20*exp(-x*7)*sin(x*12); let sz: Float = 0.50*mkH*k, r = (R*cos(a)+U*sin(a))*(sz/2), u = (U*cos(a)-R*sin(a))*sz; f.inks([inkS("st_take",q-r,q+r,u,u,0,1,1,1,on: 0,al: ss(0,0.05,x),col: V3(0.42,0.42,0.42),md: 2)],0.02,"mks") } } // 台上灯很亮，贴纸也压暗一档，不然糊成一块白
  // 卷轴：整圈的纸筒，纸背的花纹跟着滚；上下两个黑漆描金的轴头
  let left = 1-0.5*lin(-mkZ0,s9,head); let r = 0.46*left; let ax = wd(head), S = T(head), N = nm(head); let C = P(head)-N*(r*0.92); var rl: [Ins] = []; let spin = head/max(0.1,r)
  func tube(_ n: String,_ c: V3,_ r: Float,_ h: Float,_ m: Int,_ rep: Float) { for j in 0..<m { let a0 = 2*PI*Float(j)/Float(m), a1 = a0+2*PI/Float(m); func q(_ a: Float) -> V3 { c+(S*sin(a)+N*cos(a))*r }; var u0 = fract((a0+spin)/(2*PI)*rep); let du = rep/Float(m); if u0+du > 1 { u0 -= u0+du-1 }; rl.append(inkS(n,q(a0),q(a1),ax*h,ax*h,u0,u0+du,1,1)) } }
  for sg in [Float(1),-1] { tube("i_mj",C+ax*(sg*(mkH*0.5+0.24)),r*0.52,0.44,10,1) }; tube("i_mb",C,r,mkH,16,1); f.inks(rl,0.08,"mkr")
  // 顶上那根绳：从右边主柱绷到左边主柱，两头在柱身上绕两圈；纸每隔一格用红绳系在上面
  let up = V3(0,mkH*0.5+0.30,0); var pt: [V3] = [V3(-59.2,mkY+up.y+0.2,-15.35)]; var s = -mkZ0; while s < s9 { pt.append(P(s)+up); s += 0.9 }; pt.append(P(s9)+up); pt.append(V3(-60.2,mkY+up.y+0.25,0.95))
  f.cordL("mk",pt,[Float](repeating: 0.015,count: pt.count-1),0.055,V3(0.72,0.50,0.22),2)
  var tie: [Ins] = []; s = -mkZ0+0.5; while s < s9 { let on = s < head-0.1, q = min(s,head); tie.append(rodI(P(q)+wd(q)*(mkH*0.5),P(q)+(on ? up : wd(q)*(mkH*0.5)+V3(0,0.002,0)),on ? 0.030 : 0.0002,V3(0.72,0.16,0.09),0.12)); s += mkCw/2 }; f.dyn["lyrod#mkt"] = tie
  f.dyn["lyrng#mk"] = [V3(-60,0,-16.23),V3(-60,0,2.17)].flatMap { c -> [Ins] in [Float(0),0.20].map { d in Ins(M4(V4(1.30,0,0,0),V4(0,0,1.30,0),V4(0,1.30,0,0),V4(c.x,mkY+up.y+0.15+d,c.z,1)),V3(0.72,0.50,0.22),0.10,k: 0) } } }

// ───────── 画卷：河上的版木字 ─────────
/// 一块牌子：前面一张印好的，后头叠几层素木，侧着看有厚度
func banAt(_ out: inout [(Float,[Ins])],_ c: Cam,_ i: Int,_ P: V3,_ R: V3,_ U: V3,_ S: Float,_ on: Float,_ th: Float,_ g: Float,rim: Float = 0,col: V3 = V3(1,1,1)) { if on <= 0 { return }; let N = normalize(cross(R,U)); let see = dot(N,normalize(c.p-P)); let r = R*S, u = U*S; func q(_ n: String,_ d: Float,_ l: Float,_ rm: Float = 0) -> Ins { let a = P-r*0.5+N*(d*S); return inkS(n,a,a+r,u,u,0,1,l,l,on: on,off: rm,col: col,md: rm > 0 ? 5 : 0) }
  var v: [Ins] = []; let m = 9; if th > 0.002 { for j in stride(from: m,through: 1,by: -1) { let k = Float(j)/Float(m); v.append(q("i_hs\(i)",-th*k,g*mix(0.62,0.40,k))) } }; v.append(q("i_h\(i)",0,g*(0.90+0.12*max(0,see)),rim)); if see < 0 { v.reverse() }; out.append((length(P-c.p),v)) }
/// 第 8 句后半。前四个字先一个个印在画上的题签里，城立起来的时候离了纸、在镜头前排成一行；后三个字从河面上翻起来，立着往前走
/// 后三个字立在河上哪里：沿河多少米、离河心多少、往后仰多少、牌子多高（写死在画卷上）；rdO 是倒下去的时刻
let rdW: [V4] = [V4(84,-0.7,-0.34,7.7),V4(140.4,0.5,0.02,9.4),V4(156.9,0,-0.36,8.5)], rdO: [Float] = [61.90,62.56,62.95]
let bnX: [Float] = [-0.60,-0.20,0.20,0.60], bnT0: Float = 59.98
func inkRide(_ f: inout Fr,_ t: Float,_ S: Sht) { if noInk || t < 58.2 || t > 64.6 { return }; let c = f.cam; let K = InkF({ wfCam($0,Sht($0)) },t,0.012), K0 = InkF(c); var out: [(Float,[Ins])] = []
  for w in fR8 { let A = w.g == 0, o: Float = w.g == 0 ? 61.22 : 63.58, kf = Float(w.k), x = t-w.t; let i = A ? w.k : 4+w.k
    if A { let on = lin(-0.06,0.46,x), y = t-o-0.03*abs(kf-1.5); if on <= 0 || y > 0.8 { continue }
      // 印在题签上的那一刻：平躺在画里
      let lU = V3(sin(ukRo),0,cos(ukRo)), lR = normalize(cross(V3(0,-1,0),lU)); let c0 = ukLab(Float(w.k)); let z0: Float = 8.2*1.22
      let q = s5((t-bnT0-0.012*kf)/0.62); /* 题签底下的楼顶正好和字一样高，两个面会打架，字缺一角。整个字沿着视线往镜头挪，大小照样缩，看上去一点不变 */ let nk: Float = 1-0.10*(1-ss(0.25,0.75,q)); if q <= 0 { banAt(&out,c,i,c.p+(c0-c.p)*nk,lR,lU,z0*nk,on*(2-on),0,1.0); continue }
      // 离了纸：画面里的位子从题签那儿滑到自己的格子上，路上往镜头这边拱一下，落位过一点头
      let a = K0.see(c0); let D1: Float = 11.5; let oq = q+0.10*sin(min(1,q)*PI)*q // 四个字始终是一行：整行一边转一边往前送，中途不叠在一起
      let ac = K0.see(ukLab(1.5)), a0 = K0.see(ukLab(0)), a3 = K0.see(ukLab(3)); let th0 = atan2(a3.y-a0.y,a3.x-a0.x), l0 = length(V2(a3.x-a0.x,a3.y-a0.y))/3; let th = mix(th0,0,oq), ll = mix(l0,0.40,min(1,q*1.6)); var X = mix(ac.x,0,oq)+cos(th)*ll*(kf-1.5), Y = mix(ac.y,0.17,oq)+0.05*sin(q*PI)+sin(th)*ll*(kf-1.5)+q*0.010*sin(t*2.3-kf*1.0); let D = exp(mix(log(max(2,a.z)),log(D1),q)); let sz = mix(z0/K0.h(max(2,a.z)),0.385,q)
      var r = normalize(mix(lR,K.R,q)); var u = mix(lU,K.U,q); u = normalize(u-r*dot(u,r)); var D2 = D
      if y > 0 { // 走的时候像两扇门：左边两个往左、右边两个往右，侧过身，镜头从中间过去
        let sd: Float = kf < 1.5 ? -1 : 1; let e = pow(min(1.3,y/0.30),1.7); D2 = D*(1-0.45*min(1,e)); X = X*D/D2+sd*1.35*e; Y -= 0.06*e; r = rot(r,u,-sd*0.95*min(1,y/0.34)) }
      let wb = q*0.018*sin(t*2.2+kf*1.7); if D2 < 1 { continue }; let pp = mix(K0.at(X,Y,D2),K.at(X,Y,D2),q); banAt(&out,c,i,c.p+(pp-c.p)*nk,rot(r,u,wb),u,sz*K.h(D2)*nk,on*(2-on),0.10*q,1.0) }
    else { let q = x+0.34; if q <= 0 || t > rdO[w.k]+0.42 { continue }; let e = spr(q,9.6,0.78), dn = pow(min(1,max(0,t-rdO[w.k])/0.24),1.6) // 从水面上翻起来，立住；镜头快到跟前了就往河里倒下去，镜头从上头过
      let d = rdW[w.k]; let m = S.at(d.x,rvZ(d.x)+d.y,0.25); let T = V3(m[0].x,m[0].y,m[0].z), N = V3(m[1].x,m[1].y,m[1].z), R = V3(m[2].x,m[2].y,m[2].z); let ft = V3(m[3].x,m[3].y,m[3].z); let Z = d.w
      let an = mix(-PI/2-0.04,d.z,min(1.08,e))*(1-dn)+(-PI/2-0.05)*dn; let U1 = rot(N,R,an), r1 = rot(R,U1,0.03*sin(t*2.0+kf*1.7)); let on = min(1,q/0.16); let gk: Float = 1+0.80*ss(61.68,62.0,t)*(1-ss(62.4,62.9,t)) /* 画里天暗下来的那一下，字的亮度补回去 */; _ = T
      banAt(&out,c,i,ft+U1*(Z*0.47)-N*(0.9*(1-min(1,e))+1.2*dn),r1,U1,Z,on,0.07,gk,rim: ss(62.0,62.6,t),col: mix(V3(1,1,1),V3(0.98,0.88,0.82),ss(62.0,62.6,t)))
      // 最后一个字的右肩上贴一封信
      if w.k == 2 { let v = t-62.46; if v > 0 { let k = stG(v); let a: Float = -0.16+0.24*exp(-v*6.5)*sin(v*12); let n1 = cross(r1,U1); let sp = ft+U1*(Z*0.80)+r1*(Z*0.40)+n1*0.30-N*(1.2*dn); f.sticker(Cd(n: "st_fumi",p: sp,r: r1*cos(a)+U1*sin(a),u: U1*cos(a)-r1*sin(a),s: Z*0.46*k,on: 0,a: ss(0,0.02,v),lit: 0.96),hi: 0.03+0.25*exp(-v*13)) } } } }
  for (k,q) in out.enumerated() { f.inks(q.1,0.24,"bn\(k)_") } }

// ───────── 短册 ─────────
// 两根真竹子绑在台边那两排大柱上：一根从左柱横过台子上空搭到右边最远那根柱子，挂前五片；一根绑在右边最近那根柱子上、往台子里头伸，挂后四片。一片一字，没唱到的背朝外（素色洒金），唱到的时候从上往下拧过来，荡两下落稳。中间断句的地方吊一只折鹤。位置全写死在世界里
let tzP: [V3] = [V3(-320.1,12.8,-3.9),V3(-319.2,12.6,-1.5),V3(-318.3,12.4,1.0),V3(-317.4,12.2,3.4),V3(-316.5,12.0,5.8),V3(-319.3,11.1,6.2),V3(-321.87,11.37,6.78),V3(-324.43,11.63,7.37),V3(-327.0,11.9,7.95)]
let tzR = normalize(V3(-0.418,0,0.908)), tzH: Float = 4.05, tzW: Float = 4.05*0.36                     // 短册的横向、高、宽
func tanzaRun(_ f: inout Fr,_ u: Float,_ t: Float,_ L: [Ch],_ t0: Float) { let F = normalize(cross(V3(0,1,0),tzR)) // 往台里去的方向
  /// 一阵风从左往右走过去
  func gust(_ i: Float,_ tt: Float) -> Float { let q = tt-t0-0.075*i-0.35; let a: Float = 0.55*sin(q*1.55)+0.30*sin(q*2.7+1.1); let b: Float = 0.9*exp(-pow((q-1.1)/0.42,2))+0.8*exp(-pow((q-3.2)/0.45,2)); return a+b }
  /// 竹子上的一点：g 哪一根，v 沿竹子的位置（第几片），风来了微微地弹
  func br(_ i: Float,_ tt: Float) -> V3 { let g = i < 4.6; let a = g ? tzP[0] : tzP[5], b = g ? tzP[4] : tzP[8]; let v = g ? i/4 : (i-5)/3; return mix(a,b,v)+V3(0,0.07*gust(i,tt)*(g ? sin(min(1,max(0,(v+0.4)/1.8))*PI) : min(1.3,max(0,1.25-v))),0) }
  var rod: [Ins] = [], out: [Ins] = [], leaf: [Ins] = []; let gn = V3(0.30,0.40,0.16), nd = V3(0.52,0.58,0.30)
  // 竹竿：一节一节，节上一道浅色的箍，越往梢上越细
  for (i0,i1,r0,r1) in [(Float(-1.95),Float(5.25),Float(0.17),Float(0.10)),(Float(4.62),Float(9.2),Float(0.06),Float(0.15))] { let far = i0 < 0; let n = far ? 13 : 9
    func q(_ k: Int) -> V3 { let i = mix(i0,i1,Float(k)/Float(n)); return far ? br(min(4.59,i),t)+(i > 4.59 ? (tzP[4]-tzP[0])*((i-4.59)/4) : .zero) : br(max(4.61,i),t) }
    for k in 0..<n { let v = Float(k)/Float(n); let a = q(k), b = q(k+1), d = normalize(b-a); let r = mix(r0,r1,v); rod.append(rodI(a,b,r,gn,0.10)); rod.append(rodI(b-d*0.05,b+d*0.05,r*1.22,nd,0.10)) } }
  // 绑在柱子上的麻绳
  for (c,y,r) in [(V3(-323.2,0,-9.2),Float(13.55),Float(1.12)),(V3(-315.7,0,9.2),Float(11.55),Float(0.95)),(V3(-330.7,0,9.2),Float(12.1),Float(0.98))] { f.dyn["lyrng#tz\(Int(-c.x))"] = [Float(0),0.14,0.28,-0.55,-0.69].map { d in Ins(M4(V4(r,0,0,0),V4(0,0,r,0),V4(0,r,0,0),V4(c.x,y+d,c.z,1)),V3(0.66,0.50,0.28),0.10,k: 0) } }
  // 叶：几个节上各一簇，风来了一起扬
  let lf: [(Float,Float,Float,Int)] = [(-1.2,0.50,3.4,0),(-0.55,-0.55,2.4,1),(1.5,0.45,2.3,1),(3.5,0.35,2.6,0),(4.66,-0.55,2.0,1),(5.5,0.45,2.2,0),(6.55,0.40,2.3,1),(7.6,0.45,2.4,0),(8.7,0.35,2.6,1)]
  for (k,q) in lf.enumerated() { let P = br(q.0,t), fk = Float(k); let an: Float = q.1+0.10*gust(q.0,t-0.05)+0.05*sin(t*3.3+fk*1.7); let r = tzR*cos(an)+V3(0,1,0)*sin(an), up = V3(0,1,0)*cos(an)-tzR*sin(an); let z = q.2; let a = P-r*(0.07*z)-up*(0.047*z)+F*0.22; let up2 = (up*0.96-F*(0.10*sin(t*2.6+fk)))*z; leaf.append(inkS("i_zs\(q.3)",a,a+r*z,up*z,up2,0,1,0.94,0.84)) }
  // 短册
  let bk = [3,0,1,2,3,1,2,0,3]; var cd: [Ins] = []
  for (i,c) in L.enumerated() { let k = Float(i), ts = max(c.t,t0+0.62+0.10*k)-0.17; let sL: Float = 0.24+0.176*Float((i*5)%3)
    func yaw(_ tt: Float) -> Float { let q = tt-ts; return PI*(1-spr(q,8.6,0.44))+0.13*sin(tt*1.5+k*2.1)+0.10*gust(k,tt-0.1) }
    func sw(_ tt: Float) -> Float { let q = tt-ts; let w: Float = q > 0 ? 0.13*exp(-q*2.6)*sin(q*6.4) : 0; return 0.050*gust(k,tt)+0.028*sin(tt*2.1+k*1.3)+w }
    func fb(_ tt: Float) -> Float { 0.08*gust(k,tt-0.15)+0.05*sin(tt*1.7+k) } // 往前往后
    let B = br(k,t); let m = 12; var P: [V3] = [B-V3(0,sL,0)], Rr: [V3] = []
    for j in 0...m { let v = Float(j)/Float(m); let y = yaw(t-v*0.13), a = sw(t-v*0.20)*(0.7+0.5*v), b = fb(t-v*0.24)*(0.6+0.7*v); let dn = normalize(V3(0,-1,0)+tzR*a+F*b); let r0 = normalize(tzR-dn*dot(tzR,dn)); Rr.append(rot(r0,dn,-y)); if j < m { P.append(P[j]+dn*(tzH/Float(m))) } }
    cd.append(rodI(B,P[0]-V3(0,0.16,0),0.030,V3(0.74,0.20,0.10),0.12)) // 挂绳
    let nb = "i_zb\(bk[i%9])", nf = "i_z\(i)"; for j in 0..<m { let mm = (P[j]+P[j+1])/2, dn = normalize(P[j+1]-P[j]); let nn = cross(dn,normalize(Rr[j]+Rr[j+1])); let fr = dot(nn,f.cam.p-mm) > 0; out.append(inkS(fr ? nf : nb,P[j],P[j+1],Rr[j]*tzW,Rr[j+1]*tzW,Float(j)/Float(m),Float(j+1)/Float(m),1,1)) } }
  // 断句的地方吊一只折鹤
  do { let B = tzP[4]+(tzP[4]-tzP[0])*0.165; let a: Float = 0.10*gust(4.5,t-0.1)+0.06*sin(t*2.2); let e = spr(t-t0-0.30,8,0.5); let dn = normalize(V3(0,-1,0)+tzR*a); let q = B+dn*1.35; cd.append(rodI(B,q,0.030,V3(0.74,0.20,0.10),0.12)); let yw: Float = 0.50*sin(t*1.3+0.6)*(1+1.6*(1-min(1,e))); let r = tzR*cos(yw)+F*sin(yw), up = -dn; f.sticker(Cd(n: "st_tsuru",p: q+dn*0.55,r: normalize(r-up*dot(r,up)),u: up,s: 1.65,on: 0,lit: 0.98),hi: 0.02) }
  f.inks(out,kn("z_em",0.26),"tz"); f.inks(leaf,0.14,"tzl"); f.dyn["lyrod#tz"] = rod; f.dyn["lyrod#tzc"] = cd }

// ───────── 幟 ─────────
// 五面大のぼり真的插在城里：一面在三人舞台那只碗的外沿上、两面在圆山顶上相邻两栋楼的屋脊上、一面在海里的礁石木桩上、一面在圆池看台的石板上，竿子早就立着，布先卷在竿上；唱到哪个字，哪一面就啪地张开。镜头翻着跟头从旁边一面一面掠过去，竿子跟着各自脚下的城歪着，越往后越正。位置写死在世界里
/// 每一面：布的中心、竿脚踩在哪、布往哪边张、布高、落点的面朝哪、底座（0 屋顶和石边的石墩，1 碗沿的铜座，2 海里的礁石和木桩）、跟着画卷哪一处一起起伏
/// 落点都是从远近图里量出来的：三人舞台那只大碗的外沿、圆山顶上两栋楼的屋脊、海里、圆池舞台的石边
let nbW: [(q: V3,f: V3,b: V3,h: Float,n: V3,kd: Int,sz: V2?)] = [(V3(-47.5,67.0,-33.9),V3(-67.8,69.9,-20.5),V3(0.042,-0.999,0.005),15.6,V3(0.56,-0.03,-0.83),1,nil),
  (V3(-121.0,38.63,-86.2),V3(-129.3,18.2,-50.6),V3(0.378,-0.718,-0.584),34.3,V3(0,1,0),0,V2(-124,-41)),
  (V3(-121.1,59.52,-83.4),V3(-126.8,17.3,-51.4),V3(0.412,-0.484,-0.773),27.7,V3(0,1,0),0,V2(-124,-41)),
  (V3(-183.6,54.1,-107.5),V3(-190.4,-1.2,-88.8),V3(0.308,-0.171,-0.936),42.1,V3(0,1,0),2,nil),
  (V3(-259.1,49.4,-57.0),V3(-254.3,0.45,-45.7),V3(-0.15,-0.01,-0.99),35.0,V3(0,1,0),0,nil)]
let nbS0 = Sht(60); func S0nb(_ v: V2) -> V3 { let p = nbS0.pt(v.x,v.y,0); return V3(p.x,0,p.z) }
func nbWd(_ i: Int) -> Float { nbW[i].h*(i == 4 ? 0.62 : nbA0) } // 最后一个字横着的一笔长，布放宽些才认得出
/// 从竿脚和布心推出竿子的朝上、布的横向、布的下角
let nbG: [(a: V3,b: V3,p: V3,ex: Float)] = nbW.indices.map { i in let w = nbW[i], W = nbWd(i); var a = normalize(w.q-w.f), b = w.b, p = w.q; for _ in 0..<16 { b = normalize(w.b-a*dot(w.b,a)); p = w.q-b*(W/2)-a*(w.h/2); a = normalize(p-w.f) }; return (a,b,p,dot(p-w.f,a)) }
/// 底座的体素件：石墩、铜座、竹竿外头的套筒（缠着绳）、礁石和木桩。第一次用到时补装进显存
nonisolated(unsafe) var nbOK = false
func nbKit() { if nbOK { return }; nbOK = true; let st = V3(0.40,0.39,0.41), br = V3(0.23,0.14,0.09), gd = V3(0.62,0.44,0.20), rp = V3(0.60,0.45,0.25), wd = V3(0.30,0.19,0.12)
  func oc(_ x: Float,_ z: Float) -> Float { max(max(abs(x),abs(z)),(abs(x)+abs(z))*0.7071) }
  vP("@lynb0",V3(-1.9,-2.3,-1.9),V3(1.9,1.35,1.9)) { p in let r = oc(p.x,p.z); let R: Float = p.y < 0.48 ? 1.78 : p.y < 0.60 ? 1.62 : p.y < 1.05 ? 1.36 : p.y < 1.14 ? 1.24 : 1.06; if r > R || p.y > 1.30 { return 0 }; return vx(st*(0.72+0.50*vn3(p*2.3+V3(5,1,8)))) }
  vP("@lynb1",V3(-1.4,-0.6,-1.4),V3(1.4,0.55,1.4)) { p in let r = length(V2(p.x,p.z)); if p.y < 0.24 { return r < 1.28 ? vx(r > 1.10 ? gd : br,r > 1.10 ? 4 : 0) : 0 }; let a = atan2(p.z,p.x)/(PI/3); if length(V3(r-0.98,(p.y-0.24)*0.9,nr(a)*(PI/3)*0.98)) < 0.15 { return vx(gd,4) }; return r < 0.82 && p.y < 0.42 ? vx(br) : 0 }
  vP("@lynb2",V3(-1.0,-0.8,-1.0),V3(1.0,3.1,1.0)) { p in let r = length(V2(p.x,p.z)); if p.y > 2.70 { return r < 0.86 && p.y < 3.0 ? vx(gd,4) : 0 }; if p.y > 0.95 && p.y < 2.05 { let k = fr1(p.y/0.22+atan2(p.z,p.x)/(2*PI)); return r < 0.76+0.08*sin(k*PI) ? vx(rp*(k < 0.16 ? 0.45 : 0.85+0.3*k)) : 0 }; return r < 0.70 ? vx(br*(0.8+0.5*vn3(p*3))) : 0 }
  vP("@lynb3",V3(-5.0,-3.0,-5.0),V3(5.0,7.2,5.0),0,0.125) { p in let R = length(V2(p.x,p.z)); for (i,h) in [Float(6.4),5.1,5.8,4.5].enumerated() { let a = Float(i)*PI/2+0.5; let c = V2(cos(a),sin(a))*(1.42-0.03*p.y); let d = length(V2(p.x,p.z)-c); if d < 0.62 && p.y < h { return p.y > h-0.13 ? vx(V3(0.52,0.38,0.23)*(0.7+0.5*fr1(d*4))) : vx(wd*(0.70+0.6*vn3(V3(p.x*3.4,p.y*0.5,p.z*3.4)+V3(Float(i)*7,0,0)))*(p.y < 1.0 ? 0.6 : 1)) } }
    for (y,h) in [(Float(2.3),Float(0.42)),(3.7,0.55)] { let k = fr1((p.y-y)/0.275); if abs(p.y-y) < h && R < 1.98+0.10*sin(k*PI) && R > 1.45 { return vx(rp*(k < 0.2 ? 0.45 : 0.95)) } }
    let q = R/(3.3+1.5*vn3(V3(p.x*0.9,3,p.z*0.9)))+max(0,p.y+0.4)/(1.1+1.3*vn3(V3(p.x*1.1,9,p.z*1.1))); return q < 1 ? vx(V3(0.17,0.19,0.23)*(0.65+0.8*vn3(p*1.7))) : 0 }
  voxLate() }
let nbA0: Float = 0.46
func noboRun(_ f: inout Fr,_ t: Float) { let L = lcF(9).filter { $0.c != " " }; if noInk || t < 63.0 || t > kn("nb_t1",72.6) || f.ukP.on { return }; let pc = V3(0.52,0.60,0.50); var rod: [Ins] = []
  nbKit(); let S = Sht(t); for (i,c) in L.enumerated() where i < 5 { let k = Float(i), g = nbW[i], A = nbG[i].a, B = nbG[i].b, D = cross(A,B), H = g.h, W = nbWd(i); let lf = g.sz.map { S.pt($0.x,$0.y,0)-S0nb($0) } ?? .zero; let Q = g.q+lf, P0 = nbG[i].p+lf, F0 = g.f+lf // 布心、布的下角、竿脚；楼跟着画卷起伏，旗也跟着
    let x = t-c.t+0.20; let op = x > 0 ? spr(x,10.5,0.72) : 0; let R: Float = 0.0105*H+0.10
    rod.append(rodI(F0-A*1.3,P0+A*(H*1.10),R,pc,0.12)); rod.append(rodI(P0+A*(H*1.012)-B*(0.03*H),P0+A*(H*1.012)+B*(W*1.02),R*0.6,pc,0.12)); rod.append(rodI(P0+A*(H*1.10),P0+A*(H*1.10+R*3.2),R*2.0,V3(0.90,0.62,0.20),0.5)) // 竿（往落点里插进去一米多）、横竿、竿头的金珠
    func st(_ n: String,_ u: V3,_ k: Float) { let x = normalize(abs(u.y) > 0.9 ? cross(u,V3(0,0,1)) : cross(u,V3(0,1,0))), z = cross(x,u); f.add(n,vin(M4(V4(x*k,0),V4(u*k,0),V4(z*k,0),V4(F0,1)))) }; let kb = R/0.46
    if g.kd == 2 { st("@lynb3",V3(0,1,0),1) } else { st(g.kd == 1 ? "@lynb1" : "@lynb0",normalize(g.n),g.kd == 1 ? 1 : kb*(i == 4 ? 1.5 : 0.78)); st("@lynb2",A,kb*(g.kd == 1 ? 1.25 : i == 4 ? 1.35 : 1.0)) }
    do { let up = F0+normalize(g.n)*4+A*2, d = f.cam.p-up; f.lamps.append(lmp(up+d*(3.5/max(3.5,length(d))),0.4,V3(1.0,0.72,0.44),kn("n_lb",950)*(g.kd == 1 ? 0.5 : 1))) } // 底座旁一点灯光，落点才看得见
    // 布：没唱到的时候松松地裹在竿上，窄窄一条；一张开就鼓满了风
    let am: Float = H*(0.045+0.085*exp(-pow((x-0.42)/0.22,2))*(x > 0 ? 1 : 0)); let w0 = W*(0.13+0.87*op)
    func pt(_ u: Float,_ v: Float) -> V3 { let z = am*pow(u,0.75)*(sin(u*5.6-t*6.6+k*1.9+v*1.5)+0.35*sin(u*9.5-t*10.0+v*3))*(0.3+0.7*op); let sag = -0.026*H*u*(1+0.5*sin(t*5.0+k)); return P0+A*(v*H+sag*(1-v*0.6))+B*(w0*u+R)+D*(z+0.02) }
    let back = t > 66.75 && dot(D,f.cam.p-Q) > 0 // 镜头绕到旗背后（66.75 秒时五面都在画外）：换成背面那张，字读得正，绳扣仍在竿子这边
    let m = 11; var v: [Ins] = []; for j in 0..<m { let u0 = Float(j)/Float(m), u1 = Float(j+1)/Float(m); let a0 = pt(u0,0), a1 = pt(u0,1), b0 = pt(u1,0), b1 = pt(u1,1); v.append(inkS(back ? "i_nb\(i)" : "i_n\(i)",(a0+a1)/2,(b0+b1)/2,a1-a0,b1-b0,u0,u1,1,1)) }
    f.inks(v,kn("n_em",0.42),"nb\(i)_"); f.lamps.append(lmp(Q+(f.cam.p-Q)*(9/max(9,length(f.cam.p-Q))),0.5,V3(1.0,0.74,0.46),kn("n_lp",900)*min(1,op)*(H/20)))
    if i == 4 { let sx = t-65.86; if sx > 0 { let s: Float = stG(sx), a: Float = 0.20+0.26*exp(-sx*6)*sin(sx*12); let U = A*cos(a)-B*sin(a), Rr = B*cos(a)+A*sin(a); f.sticker(Cd(n: "st_hoshi",p: P0+A*(H*1.0)+D*0.8*(dot(D,f.cam.p-Q) > 0 ? 1 : -1),r: Rr,u: U,s: 0.34*H*s,on: 0,a: ss(0,0.02,sx),lit: 0.98),hi: 0.03+0.25*exp(-sx*13)) } } } // 最后一面的竿头上贴一颗胖星星
  f.dyn["lyrod#nb"] = rod }

// ───────── 浪里长出来的字 ─────────
// 画卷立起来，那条河就成了一道往下挂的瀑布；浪从河里一股一股漫出来，越过两岸的楼，浪头上各站着一个字。四个短句四道浪，一道比一道高，镜头往上升，一道一道地从楼缝里迎过来、落下去。位置写死在画卷上：沿河多少米、离中线多少米、离纸面多高、字多大
let nmC = ["ど","こ","か","ら","来","た","の","へ","行","く"]
let nmW: [V4] = [V4(188.7,-53.2,43.6,30.1),V4(194.5,-11.0,54.9,31.5),V4(193.8,59.5,47.3,33.0),V4(188.8,101.7,60.4,29.3),
  V4(282.5,-46.6,33.3,36.0),V4(279.0,-6.5,44.3,33.8),V4(288.0,52.1,61.9,28.4),V4(284.5,92.1,34.5,33.6),
  V4(324.9,-17.7,38.9,29.3),V4(325.2,37.9,57.4,23.9),V4(326.0,78.4,35.8,25.2),
  V4(366.4,-16.2,13.0,29.9),V4(365.6,16.2,16.4,31.8),V4(364.9,49.2,27.7,27.4),V4(365.3,91.5,39.8,24.1)]
func namiRun(_ f: inout Fr,_ t: Float) { if noInk { return }; let S = Sht(t); let L = lcF(10); var w: [Ins] = [], tg: [Ins] = []
  func at(_ s: Float,_ z: Float,_ h: Float) -> V3 { S.pt(s,z,h) }
  for (i,c) in L.enumerated() where i < nmW.count { let k = Float(i), q = nmW[i], x = t-c.t+0.26, y = max(0,t-76.20-0.025*Float(14-i)); if x <= 0 || y > 0.5 { continue }
    let e = spr(x,9.6,0.76)*(1-pow(min(1,y/0.40),2)); let s0 = q.x-13, z0 = rvZ(s0) // 从河里哪一处漫出来
    let sw: Float = 1.1*sin(t*2.3+k*1.7); let zz = mix(z0,q.y,min(1.05,e)*min(1.05,e)), hh = max(0.6,q.z*min(1.1,e)*(2-min(1,e))+0.8*sin(t*1.9+k)), ss0 = mix(s0,q.x,e)+sw
    let m = S.at(ss0,zz,hh); let T = V3(m[0].x,m[0].y,m[0].z), N = V3(m[1].x,m[1].y,m[1].z); var P = V3(m[3].x,m[3].y,m[3].z); let sd: Float = i%2 == 0 ? 1 : -1; let a: Float = 0.05*sd+0.035*sin(t*2.6+k)+0.22*(1-min(1,e))*sd
    let r = V3(0,0,1)*cos(a)+T*sin(a), u = T*cos(a)-V3(0,0,1)*sin(a); let Z = q.w*(0.25+0.75*min(1.08,e)); P += N*0.02
    let n = nmC.firstIndex(of: c.c) ?? 0; w.append(inkS("i_w\(n)",P-r*(Z/2),P+r*(Z/2),u*Z,u*Z,0,1,1,1))
    // 浪舌：青海波的一条水，从河面漫上来，托着浪头
    let nn = 10; let C = P-u*(Z*0.36)-N*1.2; let A0 = at(s0,z0,0.4), B0 = at(mix(s0,q.x,0.4),mix(z0,q.y,0.18),hh*0.92+2); func bz(_ v: Float) -> V3 { let g = 1-v; return A0*(g*g)+B0*(2*g*v)+C*(v*v) }
    for j in 0..<nn { let v0 = Float(j)/Float(nn), v1 = Float(j+1)/Float(nn); let a = bz(v0), b = bz(v1); let d = normalize(b-a); let wv = normalize(cross(N,d)); func wk(_ v: Float) -> V3 { wv*((q.y >= z0 ? 1 : -1)*Z*(0.10+0.16*v)*(1+0.10*sin(v*7-t*5+k))) }; var g = inkS("i_n0",a,b,wk(v0),wk(v1),0.07+0.86*v0,0.07+0.86*v1,1,1,col: V3(0.70,0.86,0.96)); g.par.w = 3+0.205*0.4999; tg.append(g) }
    if i == L.count-1 { let v = t-c.t-0.20; if v > 0 { let kk = stG(v); let a: Float = 0.12*sin(t*4.2)+0.2*exp(-v*6)*sin(v*12); f.sticker(Cd(n: "st_fune",p: P+r*(Z*0.52)-u*(Z*0.20)+N*0.6,r: r*cos(a)+u*sin(a),u: u*cos(a)-r*sin(a),s: 0.60*Z*kk,on: 0,a: ss(0,0.02,v),lit: 0.96),hi: 0.03+0.25*exp(-v*13)) } } } // 最后一个字的浪头上搁一只纸船
  f.inks(tg,kn("w_em",0.30),"nmt"); f.inks(w,kn("w_em",0.30),"nmw") }

func lyrInk() { if noInk { l13[202] = { _,_,_,_ in }; l13[204] = { _,_,_,_ in }; return }
  l13[202] = { f,e,u,t in let g = sb[202]!.cam; let A = lcF(13), B = lcF(14)
    func ta(_ v: Int) -> [Tako] { let w = 1-v; return [Tako(n: "i_kk\(v)",ur: "i_uk",s: 0.37,tl: tkSu,len: 0.34,oa: "i_oa"),Tako(n: "i_ky\(v)",ur: "i_uy",s: 0.49,tl: tkKu,len: 0.24,oa: "i_ob"),Tako(n: "i_kk\(w)",ur: "i_uk",s: 0.37,tl: tkSu,len: 0.34,oa: "i_ob"),Tako(n: "i_ky\(w)",ur: "i_uy",s: 0.49,tl: tkKu,len: 0.24,oa: "i_oa"),Tako(n: "i_kr\(v)",ur: "i_ur",s: 0.45,tl: tkTo,len: 0.44,oa: "i_oa")] }
    if t < 99.6 { takoRun(&f,g,u,t,A,ta(0),tkP13,tkA13,19,0.3,"ta") }; if t < 103 { takoRun(&f,g,u,t,B,ta(1),tkP14,tkA14,18,2.1,"tb",true) }
    // 对焦：俯冲那几秒把焦点放在凧上，光圈收小一点，城也还清楚；100.5 秒以后交还给原来的对焦
    let k = 1-ss(100.2,101.2,t); if k > 0 { let fd0 = f.focus, px0 = f.ap*1080/(2*tan(f.cam.fov*PI/360))/max(fd0,0.01); let fd = 1/mix(1/fd0,1/kn("k_fd",52),k), px = mix(px0,min(px0,kn("k_px",4.5)),k); f.focus = fd; f.ap = apPx(px,fd,f.cam.fov); }; f.tilt.w *= mix(1,0.6,1-ss(106.0,107.4,t)) // 移轴也收一点，唱完这两句再放回去
    if t > 100.3 { makiRun(&f,t,lcF(15)) } }
  l13[204] = { f,e,u,t in tanzaRun(&f,u,t,lcF(18),span9(204).0) } }
