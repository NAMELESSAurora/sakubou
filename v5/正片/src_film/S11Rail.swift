import Foundation
import simd
// ───────── 第十一稿：1:26 以后重做 ─────────
// 用户（2026-12-24）：“1:28 之后的镜头设计以及运镜明显没有之前有设计感和张力，小人的演出可以全面设计移轴。”“要做出自然的镜头运动惯性。”
// 碎镜头并成长镜头，一镜一个主意。机位先走样条，再过一遍高斯平滑，速度和方向都没有折点；侧身由转弯的加速度算出来，也平滑过。
/// 一条有惯性的轨：点是（秒，机位，看哪，视角）
final class Glide { let a: Float, n: Int; var P: [V3] = [], L: [V3] = [], F: [Float] = [], B: [Float] = []; static let hz: Float = 120
  init(_ K: [(Float,V3,V3,Float)],_ sg: Float = 0.26,bank: Float = 0.05,cap: Float = 0.30,lead: Float = 0) { let t0 = K[0].0-1.6, t1 = K[K.count-1].0+1.6; a = t0; n = Int((t1-t0)*Glide.hz)+1; let kp = K.map { ($0.0,$0.1) }, kl = K.map { ($0.0,$0.2) }, kf = K.map { ($0.0,V3($0.3,0,0)) }
    /// 两头按原来的速度接着走，不会停
    func ext(_ k: [(Float,V3)],_ t: Float) -> V3 { let e = k[k.count-1].0, s = k[0].0, h: Float = 0.05; if t > e { let v = (spl(k,e)-spl(k,e-h))/h; return spl(k,e)+v*(t-e) }; if t < s { let v = (spl(k,s+h)-spl(k,s))/h; return spl(k,s)+v*(t-s) }; return spl(k,t) }
    func blur(_ v: [V3],_ s: Float) -> [V3] { let r = Int(s*3*Glide.hz); if r < 1 { return v }; var w: [Float] = []; for i in -r...r { let x = Float(i)/(s*Glide.hz); w.append(exp(-0.5*x*x)) }; let W = w.reduce(0,+); return v.indices.map { i in var o = V3.zero; for j in -r...r { let q = i+j; let p: V3 = q < 0 ? v[0]*2-v[min(v.count-1,-q)] : q >= v.count ? v[v.count-1]*2-v[max(0,2*(v.count-1)-q)] : v[q]; o += p*w[j+r] }; return o/W } }
    let ts = (0..<n).map { t0+Float($0)/Glide.hz }; P = blur(ts.map { ext(kp,$0) },sg); L = blur(ts.map { ext(kl,$0+lead) },sg*1.15); F = blur(ts.map { ext(kf,$0) },sg).map { $0.x }
    var b = [V3](repeating: .zero,count: n); for i in 6..<(n-6) { let ac = (P[i+6]-P[i]*2+P[i-6])*(Glide.hz*Glide.hz/36); let v = length(P[i+6]-P[i-6])*Glide.hz/12; let R = normalize(cross(L[i]-P[i],V3(0,1,0))+V3(1e-5,0,0)); b[i] = V3(cap*tanh(dot(ac,R)*bank/(4+0.25*v)/max(cap,1e-3)),0,0) }; for i in 0..<6 { b[i] = b[6]; b[n-1-i] = b[n-7] }; B = blur(b,0.34).map { $0.x } }
  func at(_ u: Float) -> (p: V3,l: V3,fov: Float,b: Float) { let x = min(max((u-a)*Glide.hz,0),Float(n)-1.001); let i = Int(x), w = x-Float(i); return (mix(P[i],P[i+1],w),mix(L[i],L[i+1],w),mix(F[i],F[i+1],w),mix(B[i],B[i+1],w)) }
  func cam(_ u: Float,_ ro: Float = 0) -> Cam { let q = at(u); return Cam(q.p,q.l,q.fov,q.b+ro) } }
/// 推一下、滑一段：k 越大起得越急，到了以后不回弹
func shove(_ x: Float,_ k: Float) -> Float { x <= 0 ? 0 : 1-(1+k*x)*exp(-k*x) }
// ───────── 海上的阶梯金字塔 ─────────
// 《Reply》里她身后是一座一层层收上去的台，每层檐边一道光；前面是两根往里收的大柱，一轮青白的圆，两侧各退一级矮鸟居。
// 这里把那块布景做成真的：六层台，四面都有台阶，圆立在顶上，整座放到城外的海里，水把它倒过来再画一遍。
func pyKit() { pyKitB()
  // 月人：撑一把圆伞，宽袖垂到膝，后头拖一片裙裾，另一只手提一盏小灯；脸是一团光，没有五官
  vP("@p_um",V3(-1.95,0,-1.95),V3(1.95,4.15,1.95),4) { p in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x), y = p.y; let W = V3(0.92,0.90,1.0), L = V3(0.62,0.56,0.90), D = V3(0.30,0.26,0.44), G = V3(0.86,0.60,0.25)
    // 伞：十六根骨，两根骨之间往里收一点，边上垂一圈短穗
    let q = nr(a/(PI/8))*PI/8, E = 1.80-0.10*(q/(PI/16)); let cy = 3.72-0.17*r-0.055*r*r
    if y > 2.9 { if r < E && abs(y-cy) < 0.062 { if r > E-0.10 { return vx(V3(0.84,0.78,1.0),2) }; if abs(r-1.18) < 0.045 || abs(r-1.05) < 0.030 { return vx(V3(0.76,0.68,1.0),2) }; if q*r < 0.042 { return vx(V3(0.40,0.36,0.62)) }; if r < 0.22 { return vx(G,4) }; return vx(mix(V3(0.84,0.82,0.97),V3(0.50,0.45,0.80),ss(0.3,1.6,r))) }
      if r > 1.60 && r < 1.70 && y < cy && y > cy-0.42 && q*r < 0.05 { return y < cy-0.32 ? vx(V3(1.0,0.86,0.62),2) : vx(L) }; if r < 0.05 && y > 3.6 { return vx(G,4) }; if length(V3(p.x,y-4.06,p.z)) < 0.085 { return vx(G,4) } }
    // 伞柄在身前，往右手靠
    if length(V2(p.x-0.34,p.z)) < 0.042 && y > 1.35 && y < 3.72 { return vx(D) }
    // 头：发冠和垂到腰的长发，脸朝前（+x）
    let hd = length(V3(p.x-0.02,(y-2.42)*0.94,p.z)); if hd < 0.27 { return p.x < 0.02 || y > 2.58 ? vx(D) : vx(W,2) }; if y > 2.62 && y < 3.0 && r < 0.10+0.05*sin((y-2.62)*8) { return vx(G,4) }
    if p.x < -0.08 && p.x > -0.34+0.06*sin(y*3) && abs(p.z) < 0.24+0.06*(2.4-y) && y < 2.45 && y > 1.15 { return vx(D*(0.8+0.4*hash2(fdv(p.z+4,0.09),3))) }
    if y > 2.22 { return 0 }
    // 身子：肩窄，腰里一道宽带，裙裾往后拖
    let az = abs(p.z); let v = y/2.2; let bx: Float = p.x < 0 ? 0.24+0.62*pow(1-v,2.6) : 0.22+0.20*pow(1-v,1.8), bz: Float = 0.25+0.24*pow(1-v,1.5); let el = pow(p.x/bx,2)+pow(p.z/bz,2)
    if el < 1 { if y > 1.36 && y < 1.62 { return abs(y-1.49) < 0.03 ? vx(G,4) : vx(V3(0.34,0.27,0.62)) }; if y < 0.12 { return vx(L*0.8) }; if y > 1.62 && p.x > 0 && abs(az-(y-1.62)*0.28) < 0.032 { return vx(L*0.7) }; return vx(mix(W,L,min(1,0.12+0.55*pow(1-v,1.6)+(fr1(a*1.9+0.3) < 0.14 ? 0.35 : 0)))) }
    // 宽袖：从肩往前抬，袖口垂下来
    if az > 0.18 && az < 0.40 { let f = p.x; if f > -0.16 && f < 0.52 { let t = 1.98-0.62*max(0,f)*0.9, b = 1.62-1.45*max(0,f+0.05); if y < t && y > b { return f > 0.45 || y < b+0.07 ? vx(V3(0.40,0.33,0.72)) : vx(mix(W,L,0.22)) } } }
    // 左手一盏小灯
    if length(V2(p.x-0.56,p.z+0.29)) < 0.02 && y > 0.98 && y < 1.45 { return vx(D) }; let ld = V3(p.x-0.56,(y-0.80)*0.8,p.z+0.29); if length(ld) < 0.165 { return abs(y-0.80) > 0.16 ? vx(D) : vx(V3(1.0,0.84,0.58),2) }
    return 0 }
  vP("@p_cb",V3(-0.5,-0.5,-0.5),V3(0.5,0.5,0.5),0,0.25) { _ in vx(V3(1,1,1),2) }
  // 划过画面的那根柱子
  /* 翻页的漆门：深红底上几道金云，像屏风从镜头前推过去。做成两倍大再缩一半，格子细一倍 */ let pc: [(Float,Float,Float,Float)] = [(-9,-1.30,-0.92,0.12),(-9,0.20,-1.16,0.15),(-9,-0.55,-1.42,0.15),(1.55,9,0.98,0.11),(0.10,9,1.22,0.15),(0.95,9,1.48,0.15)]; vP("@p_pl",V3(-3.7,-7,-1.0),V3(3.7,7,1.0),0) { p in if abs(p.x) > 3.60 || abs(p.z) > 0.88 { return 0 }; for c in pc { let q = V2(p.x-min(max(p.x,c.0),c.1),p.y-c.2); if length(q) < c.3 { return vx(V3(0.40,0.285,0.125)*(0.92+0.12*vn3(V3(p.x*0.9,p.y*2.5,3))),2) } }; return vx(V3(0.24,0.042,0.030)) } }
/// 整座塔。on(i) 第 i 层亮到几成（7 是顶上的地和鸟居）；lm 圆有多亮；wv 光浪：（离中心多远，颜色，多亮）
/// flat 0 圆立着，1 放平在她脚下（从月亮上往下看的时候），鸟居也收起来；gate 水里那座鸟居在不在
func pyAt(_ f: inout Fr,_ t: Float,_ on: (Int) -> Float,_ lm: Float,_ wv: [(Float,V3,Float)] = [],flat: Float = 0,gate: Bool = true) { let O = pyO
  func ins(_ n: String,_ m: M4,_ r: Float,_ g: Float,_ i: Int) { var c = i%2 == 0 ? V3(1.05,0.94,0.84) : V3(0.90,1.0,0.80), w = 0.006+0.30*g; for q in wv { let k = exp(-pow((r-q.0)/4.2,2))*q.2; c = mix(c,q.1*1.15,min(1,k)); w += 1.1*k }; f.add(n,vin(T4(O)*m,c,w)) }
  // 水边的码头，跟着最底下一层亮
  do { let n = 2*pyN+5, c = pyR(0)+pyM/2; for s in 0..<4 { let Y = YR(Float(s)*PI/2); ins("@p_qc",Y*T4(V3(c,0,c)),c*1.414,on(0),0); for j in 1..<(n-1) { let z = (Float(j)-Float(n-1)/2)*pyM; ins("@p_qy",Y*T4(V3(c,0,z)),length(V2(c,z)),on(0),0) } } }
  for i in 0..<pyN { let R = pyR(i), y = Float(i)*pyH, g = on(i); let n = 2*pyN+3-2*i, c = R-pyM/2
    for s in 0..<4 { let Y = YR(Float(s)*PI/2), fr = s == 2; ins("@p_co",Y*T4(V3(c,y,c)),c*1.414,g,i); for j in 1..<(n-1) { let d = abs(j-n/2); let z = (Float(j)-Float(n-1)/2)*pyM; if d == 0 { ins(fr ? "@p_st" : "@p_sn",Y*T4(V3(c,y,0)),c,g,i) } else if !(fr && d == 1) { ins((d+i)%2 == 0 ? "@p_sa" : "@p_sb",Y*T4(V3(c,y,z)),length(V2(c,z)),g,i) } }
      if i%2 == 0 { let q = R-4.35; ins("@p_tw",Y*T4(V3(q,y+pyH,q)),q*1.414,g,i) } }
    // 一层一层把周围和水面照亮
    if g > 0.02 { for s in 0..<4 { let a = Float(s)*PI/2; for q in [Float(-0.62),0,0.62] { let d = V3(cos(a),0,sin(a)), e = V3(-sin(a),0,cos(a)); f.lamps.append(lmp(O+d*(R+2.6)+e*(R*q)+V3(0,y+3.4,0),1.2,i%2 == 0 ? V3(1.0,0.72,0.40) : V3(1.0,0.84,0.50),84*g)) } }; for s in [Float(-1),1] { f.lamps.append(lmp(O+V3(-(R-3.0),y+7.5,s*5.2),0.8,V3(1.0,0.78,0.52),64*g)) } } }
  let g6 = on(pyN); ins("@p_fl",T4(V3(0,pyTop+0.02,0)),4,g6,0)
  // 圆和大鸟居朝着来的方向（-x）
  if flat < 0.01 { f.add("@p_to",vin(T4(O+V3(1.0,pyTop,0)),V3(1,1,1),0.04+0.55*g6)) }; let mc = mix(V3(3.6,pyTop+pyMoonY,0),V3(0,pyTop+0.16,0),flat); f.add("@p_mn",vin(T4(O+mc)*R4(flat*PI/2,V3(0,0,1))*S4(V3(repeating: mix(1,0.80,flat))),V3(repeating: 0.05+0.10*lm),0.02+mix(0.60,0.34,flat)*lm))
  if flat < 0.01 && gate { let G = O+V3(-158,-1.6,0); f.add("@p_tg",vin(T4(G),V3(1,1,1),0.10+0.45*on(0))); for s in [Float(-1),1] { f.lamps.append(lmp(G+V3(-6,7,s*4.5),0.8,V3(1.0,0.74,0.46),120*(0.35+0.65*on(0)))) } }
  if lm > 0.01 { for i in 0..<5 { let a = Float(i)*2*PI/5+0.3; f.lamps.append(lmp(O+V3(0.2,pyTop+pyMoonY+6.4*sin(a),6.4*cos(a)),2.6,V3(0.52,0.94,1.0),230*lm)) }; f.lamps.append(lmp(O+V3(-12,pyTop+13,0),4,V3(0.60,0.94,1.0),560*lm)) } }
/// 水上漂的灯：一片片散在来路两边，k 亮到几成
nonisolated(unsafe) var pyL: [(V3,Float,Float)] = { var g = RNG(3131); var o: [(V3,Float,Float)] = []; var n = 0; while o.count < 84 && n < 9000 { n += 1; let x = g.r(-262,-72), z = g.r(-88,88); if abs(z) < 9.5+0.05*max(0,-x-150) || abs(x+158) < 6 && abs(z) < 14 || o.contains(where: { length($0.0-V3(x,0,z)) < 11.5 }) { continue }; o.append((V3(x,0,z),g.r(1.2,1.7),g.f())) }; return o }()
func pyLan(_ f: inout Fr,_ t: Float,_ k: Float) { for (p,z,h) in pyL { let g = ss(0,0.25,k*1.25-h*0.5+(p.x+72)/380); let q = pyO+p+V3(0,-0.15+0.10*sin(t*0.9+h*20),0); f.add("@p_ln",vin(T4(q)*YR(h*6)*R4(0.05*sin(t*0.8+h*9),V3(1,0,0))*S4(V3(repeating: z)),V3(repeating: 0.2+0.2*g),0.05+0.75*g)); if g > 0.02 { f.lamps.append(lmp(q+V3(0,1.0*z,0),0.6,V3(1.0,0.86,0.64),46*g)) } } }
/// 月人的伞阵：第 k 圈，站在离中心 r 的方阵上，每边 n 把。up 掀起来的程度，0 站着，1 没了
func pyRing(_ f: inout Fr,_ t: Float,_ r: Float,_ n: Int,_ up: (Float) -> Float,_ sd: Int,_ fly: Float = 0,_ own: ((Float) -> Float)? = nil) { /* 走近的时候贴着一层层檐往上，不在台沿上突然跳 */ func yAt(_ q: Float,_ st: Bool) -> Float { if st { let e = pyR(0)-q; if e > 0 { let i = min(pyN-1,Int(e/pyM)); return Float(i)*pyH+min(e-Float(i)*pyM,pyH)+0.25 } }; var y: Float = -0.2+0.2*ss(pyR(0)+8,pyR(0)+5.5,q); for i in 0..<pyN { y += pyH*ss(pyR(i)+1.9,pyR(i)-0.3,q) }; return y }
  for s in 0..<4 { for j in 0..<n { let w = (Float(j)+0.5)/Float(n)*2-1; let h = hash2(sd*97+s*13,j+5); let v = up(h); if v >= 1 { continue }; let l = V3(r,0,w*r*0.93); let p = YR(Float(s)*PI/2).act(l); if let o = own, o(length(p)) >= 0 { continue }; let e = v*v*(3-2*v); let y0 = yAt(r,abs(l.z) < (s == 2 ? 8.4 : 2.0)); let y = y0+0.10*abs(sin(t*4.8+h*6))*(1-e)+e*7+fly; let k = (1-e)*1.0; f.add("@p_um",vin(T4(pyO+p*(1+0.10*e)+V3(0,y,0))*YR(t*(0.35+2.2*e)+h*6)*R4(0.5*e,V3(1,0,0))*S4(V3(repeating: 1.25*max(1e-3,k))),mix(V3(1,1,1),V3(1.2,1.0,0.7),e),0.42)); if e > 0.02 { for q in 0..<7 { let h2 = hash2(sd*31+j*7+s,q+60), h3 = hash2(sd*17+j*3+s,q+90); let d = V3(h2-0.5,0.55+0.6*h3,hash2(j+q,sd+s*3)-0.5)*(9*e); f.add("@p_cb",vin(T4(pyO+p+V3(0,y0+3.2,0)+d)*R4(t*2+h2*6,normalize(V3(h2,1,h3)))*S4(V3(repeating: max(1e-3,0.34*(1-e)*(0.4+h3)))),mix(V3(1,0.86,0.56),V3(0.82,0.76,1),h2),1.3)) } } } } }

/// 站在离中心 q 的地方，脚下多高；st 在台阶上
func pyStand(_ q: Float,_ st: Bool) -> Float { if st { let e = pyR(0)-q; if e > 0 { let i = min(pyN-1,Int(e/pyM)); return Float(i)*pyH+min(e-Float(i)*pyM,pyH)+0.25 } }; var y: Float = -0.2+0.2*ss(pyR(0)+8,pyR(0)+5.5,q); for i in 0..<pyN { y += pyH*ss(pyR(i)+1.9,pyR(i)-0.3,q) }; return y }
/// 伞阵被浪头掀飞：先底边一翘，再翻着跟头朝四面飞出去，飞出画面为止，一把都不缩小。x 浪头到了几秒
func pyBlow(_ f: inout Fr,_ t: Float,_ r: Float,_ n: Int,_ own: (Float) -> Float,_ sd: Int) { for s in 0..<4 { for j in 0..<n { let w = (Float(j)+0.5)/Float(n)*2-1; let h = hash2(sd*97+s*13,j+5), h2 = hash2(sd*53+s*7,j+31), h3 = hash2(sd*29+s*19,j+77); let l = V3(r,0,w*r*0.93); let p = YR(Float(s)*PI/2).act(l); let d = normalize(p); let x = own(length(p)); if x < 0 || x > 3.4 { continue }; let sdt = abs(l.z) < (s == 2 ? 8.4 : 2.0); let y1 = pyStand(r,sdt)
      let q = max(0,x-0.05*h); let go = 1-exp(-1.15*q); let D = (150-r)*(0.92+0.30*h2)*go*ss(0,0.10,q); let T = normalize(cross(V3(0,1,0),d)); let H = (17+15*h3)*(1-exp(-1.9*q))-3.4*max(0,q-0.5); let sw = (h-0.5)*16*go
      let tum = (2.1+2.4*h2)*(1-exp(-1.3*q))*(h3 > 0.5 ? 1 : 0.7), spn = (7+6*h)*(1-exp(-0.8*q))*(h > 0.5 ? 1 : -1)
      f.add("@p_um",vin(T4(pyO+p+d*D+T*sw+V3(0,y1+0.10*abs(sin(t*4.8+h*6))*exp(-q*20)+H,0))*R4(tum,-T)*YR(t*0.35+h*6+spn)*S4(V3(repeating: 1.25)),mix(V3(1,1,1),V3(1.12,1.0,0.86),ss(0,0.2,q)*(1-ss(0.4,1.2,q))),0.42))
      // 伞面抖落的光屑，跟着飞，落在后头
      for m in 0..<4 { let a = hash2(sd*31+j*7+s,m+60), b = hash2(sd*17+j*3+s,m+90), c = hash2(j*11+m,sd+s*3); let g = 1-exp(-(1.5+a)*q); let z = 0.30*(0.5+b)*ss(0,0.06,q)*(1-ss(0.7,1.5+0.5*c,q)); if z < 0.01 { continue }; f.add("@p_cb",vin(T4(pyO+p+d*((12+34*b)*g)+T*((a-0.5)*17*g)+V3(0,y1+3.4+(5+11*c)*g-2.2*q*q,0))*R4(t*2+a*6,normalize(V3(a,1,b)))*S4(V3(repeating: z)),mix(V3(1,0.86,0.56),V3(0.82,0.80,1),a),1.2)) } } } }
