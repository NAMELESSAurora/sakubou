import Foundation
import simd
// ───────── 第 10 句：从河里蹦出来的大浪 ─────────
// 用户（2026-12-25）：“浪可以参考鬼灭之刃的水之呼吸的那种浮世绘大气的设计和动效”、“蓝色更深，白色更白，对比度提高一点”、“感觉midjourney更有质感”、
// “浪涛的衔接要合理且自然”、“这些浪要从河里蹦出来而不是平面浮空”。
// 四个短句，河心炸开四次。每次先涌起一圈水冠，水从冠里拔起来，往左往右各拱出一股，像张开的翅膀；浪头跑到哪儿，哪儿就跳出一个字，字骑在拱背上。
// 两股水的末端都越过画卷的边，落进底下的海里；根一直连着河。退场时水从河里抽空，顺着拱背奔出去，跟着落海。
// 画都是 Midjourney 的：浪头带浪颈 i_nd（四张）、水带 i_nma / i_nmb（漩涡沿圆周展开，首尾相接）、水冠前后两层 i_nkf / i_nkb、水柱 i_nkc、飞沫 i_nks。
// 走线写死在画卷上（沿河 s、离中线 z、离纸面 h，米）；穿不穿楼用 demonami 逐帧查。
struct NmP { var q: [V3] = []; var A: [Float] = []; var L: Float { Float(q.count-1) }
  func at(_ x: Float) -> V3 { if x >= L { let n = q.count; return q[n-1]+(q[n-1]-q[n-2])*(x-L) }; let y = max(x,0); let i = min(Int(y),q.count-2); return mix(q[i],q[i+1],y-Float(i)) } }
/// 一股水：走线、哪几个点上有字、字的时刻、朝哪边（1 右 −1 左）、水宽、浪头高、用哪张浪头、花纹、相位、哪一句
struct NmArc { var P = NmP(); var ct: [Int] = []; var sg: Float = 1; var w: Float = 25; var hh: Float = 60; var img = 0; var row = 0; var ph: Float = 0 }
let nmRow: [(Int,Int)] = [(0,4),(4,8),(8,11),(11,15)], nmHC: [Float] = [0.61,0.66,0.70,0.66], nmHA: [Float] = [1.507,1.608,1.608,1.608]
/// 十五个字骑在拱背上：靠河的高，两边低
let nmQ: [V4] = [V4(192,-56,53,31),V4(198,-12,62,32),V4(197,56,62,33),V4(190,101,55,30),V4(284,-52,52,34),V4(284,-8,63,33),V4(290,50,65,30),V4(286,92,56,32),
  V4(330,-22,54,29),V4(330,36,62,26),V4(328,80,56,27),V4(372,-28,45,29),V4(374,12,57,30),V4(372,52,60,28),V4(368,94,55,26)]
/// 四个破水口在河上的位置、每句什么时候退、水宽、水冠多大
let nmRoot: [Float] = [166,240,288,330], nmTX: [Float] = [76.02,76.08,76.14,76.20], nmWD: [Float] = [25,25,20,20], nmKR: [Float] = [104,104,86,86]
func nmPathOf(_ p: [V3],_ wi: [Int]) -> NmP { let N = p.count // 按弧长排：一米一个点
  func cr(_ d: [Float],_ x: Float) -> V3 { var i = 0; while i < N-2 && d[i+1] <= x { i += 1 }; let h = d[i+1]-d[i], u = min(max((x-d[i])/h,0),1); func m(_ k: Int) -> V3 { k == 0 ? (p[1]-p[0])/(d[1]-d[0]) : k == N-1 ? (p[N-1]-p[N-2])/(d[N-1]-d[N-2]) : (p[k+1]-p[k-1])/(d[k+1]-d[k-1]) }; let u2 = u*u, u3 = u2*u; let A = p[i]*(2*u3-3*u2+1)+m(i)*(h*(u3-2*u2+u)); return A+p[i+1]*(3*u2-2*u3)+m(i+1)*(h*(u3-u2)) }
  var d: [Float] = [0]; for i in 1..<N { d.append(d[i-1]+length(p[i]-p[i-1])) }
  for _ in 0..<3 { let M = 900; var l: [Float] = [0]; var o = cr(d,0); for k in 1...M { let c = cr(d,d.last!*Float(k)/Float(M)); l.append(l[k-1]+length(c-o)); o = c }; d = d.map { x in let y = x/d.last!*Float(M); let i = min(Int(y),M-1); return l[i]+(l[i+1]-l[i])*(y-Float(i)) } }
  var R = NmP(); for k in 0...Int(d.last!) { R.q.append(cr(d,Float(k))) }; R.A = wi.map { d[$0] }; return R }
/// 磨平一条走线：两头钉住（点对称延长），中间按 σ 米高斯平均。用户（2026-12-25）：“浪的转折折角弧度要丝滑，现在的折角有些过大且稍微显得锐利”
func nmSmooth(_ P: NmP,_ sg: Float) -> NmP { let q = P.q, N = q.count, n = min(N-1,Int(4*sg)); func at(_ i: Int) -> V3 { i < 0 ? 2*q[0]-q[-i] : i >= N ? 2*q[N-1]-q[2*N-2-i] : q[i] }; let k = (-n...n).map { exp(-0.5*pow(Float($0)/sg,2)) }, w = k.reduce(0,+); var R = NmP(); for i in 0..<N { var v = V3.zero; for j in -n...n { v += at(i+j)*k[j+n] }; R.q.append(v/w) }; return R }
/// 一股水像喷泉那样翻开：从河里直直蹿起，走四分之一个大弧，再平着往外送，越过画卷的边落海。左右两股在河里是同一个方向，没有尖角；转弯半径都在四十米以上，比水面半宽大得多，不会折
let nmArcs: [NmArc] = { var O: [NmArc] = []; for r in 0..<4 { let (a,b) = nmRow[r], s0 = nmRoot[r], z0 = rvZ(s0), W = nmWD[r]; func f(_ i: Int) -> V3 { let q = nmQ[i]; return V3(q.x-0.30*q.w-W*0.5,q.y,q.z+1.5) }
    let hh: [Float] = [64,62,50,50], hl: [Float] = [52,50,42,42]; let top = (a..<b).map { f($0).z }.max()!
    for sd in [Float(1),-1] { let ct = sd > 0 ? Array((r < 2 ? a+1 : a)..<b) : (r < 2 ? [a] : []); let se: Float, ze: Float, he: Float
      if sd > 0 { let l = f(b-1); ze = l.y; he = l.z+(r == 1 ? 9 : 1); se = ((a+1)..<b).map { f($0).x }.reduce(0,+)/Float(b-a-1) } else { let G = r < 2 ? f(a) : V3(nmQ[a].x-22,z0-46,54); se = G.x; ze = G.y; he = G.z+(r < 2 ? 9 : 1) }
      let D = abs(ze-z0), tp = sd > 0 ? top : he+1, M = max(46,min(62,D*0.62)), Rx = max(D*0.92,M); let sb = s0+sd*2.3, zb = rvZ(sb); func S(_ x: Float) -> Float { let k = min(1,x/Rx); return sb+(se-sb)*k*k*(3-2*k) }; func pt(_ x: Float,_ h: Float) -> V3 { V3(S(x),zb+(z0-zb)*min(1,x/M)+sd*x,h) }
      var p: [V3] = (0..<8).map { let q = Float($0)/7*PI/2; return pt(M*(1-cos(q)),-3+(tp+3)*sin(q)) }; if D > M+16 { p.append(pt((D+M)/2,(tp+he)/2+1.5)) }
      let zq = max(D,M+8); p += [V3(se,z0+sd*zq,he),V3(se-1,z0+sd*(zq+30),he-3),V3(se-4,z0+sd*(zq+58),he-23),V3(se-7,z0+sd*(zq+86),he-92)]
      var P = nmSmooth(nmPathOf(p,[]),14); let mx = Int(Float(P.q.count)*0.72); var last: Float = 0
      for i in ct { let z = nmQ[i].y; let e: Float = sd*(z-z0) < 26 ? 40 : Float((0..<mx).min { abs(P.q[$0].y-z) < abs(P.q[$1].y-z) }!); last = max(e,last > 0 ? last+18 : 40); P.A.append(last) }; if ct.isEmpty { P.A = [Float((0..<mx).min { abs(P.q[$0].y-ze) < abs(P.q[$1].y-ze) }!)] }
      O.append(NmArc(P: P,ct: ct,sg: sd,w: sd > 0 ? W : W*0.86,hh: sd > 0 ? hh[r] : hl[r],img: sd > 0 ? r : (r+2)%4,row: r,ph: Float(r)*1.3+(sd > 0 ? 0 : 2))) } }; return O }()
/// 检查用：把这一帧水带、浪头、字的取样点记下来（平时是空的，不占时间）
var nmDbgOn = false, nmDbg: [(String,V3)] = []
func nmMono(_ T: [Float],_ V: [Float],_ t: Float) -> Float { let n = T.count; if t <= T[0] { return V[0] }; if t >= T[n-1] { return V[n-1] }; var i = 0; while T[i+1] < t { i += 1 }; func s(_ k: Int) -> Float { (V[k+1]-V[k])/(T[k+1]-T[k]) }; func m(_ k: Int) -> Float { if k == 0 { return s(0) }; if k == n-1 { return 0 }; let a = s(k-1), b = s(k); return a*b <= 0 ? 0 : 2*a*b/(a+b) }; let h = T[i+1]-T[i], u = (t-T[i])/h, u2 = u*u, u3 = u2*u; return V[i]*(2*u3-3*u2+1)+V[i+1]*(3*u2-2*u3)+h*(m(i)*(u3-2*u2+u)+m(i+1)*(u3-u2)) }
func nmCard(_ f: inout Fr,_ k: String,_ n: String,_ p: V3,_ r: V3,_ u: V3,_ em: Float,_ lit: Float = 1) { let N = normalize(cross(r,u))*length(r); var i = Ins(M4(V4(r,0),V4(u,0),V4(N,0),V4(p,1)),V3(1,1,1),em,k: 71,y: 1,z: lit); i.ext = V4(Float(lyTx.id(n)),1,0,0); f.dyn["cdq#\(k)"] = [i]; f.lyc[k] = 1 }
/// 浪用的图：一组一组连着装，着色的时候才能从这张走到下一张
let nmGrp: [String:[String]] = ["a": (0..<4).map { "i_nma\($0)" },"b": (0..<5).map { "i_nmb\($0)" },"d0": ["i_nd00","i_nd01"],"d1": ["i_nd10","i_nd11"],"d2": ["i_nd20","i_nd21"],"d3": ["i_nd30","i_nd31"],"mr": ["i_nmr"],"kc": ["i_nkc"],"kb": ["i_nkb"],"kf": ["i_nkf"],"s0": ["i_nks0"],"s1": ["i_nks1"],"s2": ["i_nks2"]]
func nmTint(_ g: String) -> V3 { let G = nmGrp[g]!; let i = G.map { lyTx.id($0) }; for k in 1..<max(1,i.count) where i[k] != i[0]+k { die("浪的图没有连着装 \(g)") }; return V3(Float(i[0]),Float(i.count),g == "a" || g == "b" ? 1 : 0) }
/// 朝向换成一个角度（绕着水宽那根轴），和 deform 里的算法一致
func nmAng(_ w: V3,_ n: V3) -> Float { let e = normalize(w), r = normalize(cross(e,V3(0.577,0.211,0.789))), s = cross(e,r); return atan2(dot(n,s),dot(n,r)) }
/// 一节弧面：截面鼓起 B（水宽的几成），负的是背面
func nmTape(_ f: inout Fr,_ id: String,_ g: String,_ im: Int,_ a: V3,_ b: V3,_ wa: V3,_ wb: V3,_ na: V3,_ nb: V3,_ u0: Float,_ u1: Float,_ B: Float,_ em: Float,_ lit: Float) { let T = nmTint(g); var i = Ins(M4(V4(b-a,u0),V4(wa,u1),V4(wb,lit),V4(a,2)),T,em,k: 71,y: 1,z: lit,bend: 0); i.par.w = B; i.ext = V4(T.x+Float(im),nmAng(wa,na),6,nmAng(wb,nb)); f.dyn["gly#\(id)"] = [i]; f.lyc[id] = 1 }
/// 一张立着的浪花（水冠、水柱、飞沫），也按高低走
func nmCard6(_ f: inout Fr,_ k: String,_ g: String,_ p: V3,_ r: V3,_ u: V3,_ em: Float,_ lit: Float) { let T = nmTint(g); let N = normalize(cross(r,u))*length(r); var i = Ins(M4(V4(r,0),V4(u,0),V4(N,0),V4(p,1)),T,em,k: 71,y: 1,z: lit); i.ext = V4(T.x,0,6,0); f.dyn["cdq#\(k)"] = [i]; f.lyc[k] = 1 }
/// 一圈水：绕着源头一整圈，下沿半径 R0 高 h0，上沿半径 R1 高 h1（图的浪尖朝上沿），tw 是上沿比下沿多转多少，水纹就斜着往上旋。wb 不为 0 时边沿一高一低地晃
func nmRing(_ f: inout Fr,_ id: String,_ g: String,_ pt: (Float,Float,Float) -> V3,_ R0: Float,_ h0: Float,_ R1: Float,_ h1: Float,_ rot: Float,_ tw: Float,_ B: Float,_ em: Float,_ lit: Float,_ wb: Float) { let N = g == "a" ? 16 : 20; let o = pt(0,0,(h0+h1)/2), flat = abs(h1-h0) < 0.6*abs(R1-R0)
  func c(_ k: Int) -> (V3,V3,V3) { let a = Float(k%N)/Float(N)*2*PI, q = a+rot, m: Float = wb == 0 ? 0 : 0.11*sin(2*a+wb*4.1)+0.08*sin(3*a-wb*5.3), n: Float = wb == 0 ? 0 : 0.16*sin(3*a+wb*4.7+1)+0.12*sin(5*a-wb*3.9)
    let b = pt(R0*cos(q),R0*sin(q),h0), R = R1*(1+m), p = pt(R*cos(q+tw),R*sin(q+tw),h0+(h1-h0)*(1+n)), w = p-b, tn = pt(R0*cos(q+0.1),R0*sin(q+0.1),h0)-pt(R0*cos(q-0.1),R0*sin(q-0.1),h0); var v = normalize(cross(w,tn)); let ref = flat ? pt(0,0,1)-pt(0,0,0) : (b+p)*0.5-o; if dot(v,ref) < 0 { v = -v }; return ((b+p)*0.5,w,v) }
  for j in 0..<N { let (a,wa,na) = c(j), (b,wb2,nb) = c(j+1); nmTape(&f,"\(id)_\(j)",g,j/4,a,b,wa,wb2,na,nb,Float(j%4)/4,Float(j%4+1)/4,B,em,lit) } }
func nmRun(_ f: inout Fr,_ t: Float) { if t < 72.0 || t > 77.2 || f.ukP.on { return }; let S = Sht(t), L = lcF(10); if L.count < 15 { return }; let em = kn("nm_em",0.34), lit = kn("nm_lit",1.0), cp = f.cam.p
  for (ai,A) in nmArcs.enumerated() { let r = A.row, (a,_) = nmRow[r], P = A.P, E = P.L; let t0 = L[a].t-0.42, g = t-t0; if g <= 0 { continue }
    let cs = A.ct.isEmpty ? [L[a].t+0.05] : A.ct.map { L[$0].t }; let ls = cs.last!, HE = P.A.last!+10
    let td = max(0,t-nmTX[r]), H = nmMono([t0]+cs.map { $0-0.07 }+[ls+0.40],[0]+P.A+[HE],t)+9*max(0,min(t,nmTX[r])-ls-0.4)+330*pow(td/0.66,1.8), tail = (E+120)*pow(min(1.3,td/0.66),1.6)
    let hh = A.hh*min(1,0.30+H/80), Lh = hh*nmHA[A.img], hl = H-Lh*nmHC[A.img], hi = H+4
    func ofs(_ e: Float) -> V3 { let v = P.at(e), k = min(1,max(0,e)/50); return V3(v.x+2.6*sin(e*0.06-t*5+A.ph)*k,v.y,v.z+2.2*sin(e*0.05-t*4)*k) }
    func wp(_ e: Float) -> V3 { let v = ofs(e); return S.pt(v.x,v.y,v.z) }
    func dr(_ e: Float) -> V3 { let e1 = max(e,5); return normalize(wp(e1+5)-wp(e1-5)) }
    // 水宽的朝向按前后三十来米平均，浪面缓缓地转过去，不会突然拧一下
    func fr(_ e: Float) -> (V3,V3,V3) { let d = dr(e); var u = V3.zero; for k in -3...3 { let x = max(0,e+Float(k)*10), dk = dr(x), m = S.at(ofs(x).x,0,0); let c = cross(V3(m[1].x,m[1].y,m[1].z)*0.45+normalize(cp-wp(x))*0.55,dk)*A.sg; u += c*exp(-0.5*pow(Float(k)*10/14,2)) }; u = normalize(u-d*dot(u,d)); return (d,u,cross(d,u)*A.sg) } // 往前、朝浪尖、朝镜头
    let hw = A.w*1.34, rt = kn("nk_w0",4.6); func wd(_ e: Float) -> Float { (rt+(hw-rt)*ss(0,128,e-tail))*(0.12+0.88*ss(0,110,hi-e))*(1+0.07*sin(e*0.05-t*3.1+A.ph)) } // 根细、越往前越宽，收在浪心底下
    if tail < E+60 {
      // 拱背：花纹跟着水往前奔。底下再垂一面暗的侧壁，浪才有厚度
      let ev = ai%2 == 0, nt = ev ? 4 : 5, nm = ev ? "a" : "b", tl = hw*(ev ? 1.34 : 1.21), st = tl/4, fl = 0.72*H+26*g; let k0 = Int(floor((tail-fl)/st)), k1 = Int(ceil((hi-fl)/st))
      if k1 > k0 { var pe: Float = 0, pp = V3.zero, pw = V3.zero, pn = V3.zero; for j in k0...k1 { let e = min(hi,max(tail,Float(j)*st+fl)); let (_,u,n) = fr(e), sk = ss(hl+Lh*0.10,hl+Lh*0.34,e), p = wp(e)-n*(sk*(4+wd(e)*0.30)); let w = u*wd(e); if nmDbgOn { for v in [Float(-0.4),0,0.4] { nmDbg.append(("水\(ai+1)",p+w*v)) } }
          if j > k0 && e-pe > 0.05 { let q = j-1; let im = ((q%(4*nt))+4*nt)%(4*nt); let o = Float(q)*st+fl; let u0 = (Float(im%4)+(pe-o)/st)/4, u1 = (Float(im%4)+(e-o)/st)/4, id = "nm\(ai)_\(((q%64)+64)%64)"
            nmTape(&f,id,nm,im/4,pp,p,pw,w,pn,n,u0,u1,kn("nm_B",0.27),em,lit)
            // 背面那层：另一段花纹，往下错开一点，从前面这层的底边露出来，像后面还有一道水
            let q0 = pp-pw*0.13-pn*1.5, q1 = p-w*0.13-n*1.5; if nmDbgOn { nmDbg.append(("侧壁\(ai+1)",q1-w*0.3-n*(length(w)*0.13))) }
            nmTape(&f,"w"+id,nm,(im/4+1)%nt,q0,q1,pw,w,pn,n,u0,u1,-0.24,em*0.45,lit*0.62) }
          pe = e; pp = p; pw = w; pn = n } }
      // 浪颈带浪头：一整张画，颈子顺着水路弯，卷起来的那一半是整块的
      do { let ec = max(4,H-Lh*0.13), (dc,uc,nc) = fr(ec), pc = wp(ec); func at(_ u: Float) -> (V3,V3) { let e = hl+u*Lh; if e <= ec { let e2 = max(0,e); let (_,w,n) = fr(e2); return (wp(e2)-n*4,w) }; return (pc+dc*(e-ec)-nc*4,uc) }
        let u0 = max(0,(max(0,tail)-hl)/Lh); let br: Float = 1+0.020*sin(t*3.3+A.ph)
        for j in 0..<10 { let a = max(u0,Float(j)/10), z = Float(j+1)/10; if z-a < 0.004 { continue }; let (p0,w0) = at(a), (p1,w1) = at(z); let s = j/5; let h2 = hh*br; if nmDbgOn { for v in (j < 3 ? [Float(0.15),0.3] : [Float(0.12),0.3,0.5,0.7]) { nmDbg.append(("浪头\(ai+1)",p1+w1*(v*h2))) } }
          let id = "nd\(ai)_\(j)"; let n0 = a*Lh+hl <= ec ? fr(max(0,hl+a*Lh)).2 : nc, n1 = z*Lh+hl <= ec ? fr(max(0,hl+z*Lh)).2 : nc; nmTape(&f,id,"d\(A.img)",s,p0+w0*(0.28*h2),p1+w1*(0.28*h2),w0*h2,w1*h2,n0,n1,a*2-Float(s),z*2-Float(s),kn("nm_Bh",0.13),em,lit); nmTape(&f,"b"+id,"d\(A.img)",s,p0+w0*(0.28*h2)-n0*2.5,p1+w1*(0.28*h2)-n1*2.5,w0*h2,w1*h2,n0,n1,a*2-Float(s),z*2-Float(s),-0.09,em*0.4,lit*0.55) } } }
    // 浪源。用户（2026-12-25）：“浪源的透视要合理”“浪源应该是在河里，现在的浪源太大了”。全都收在河道里（河面半宽 3.7 米），贴着河面：
    // 河水从上下游往一处赶、微微隆起，正中一圈小水冠，两股水就从冠里起身
    if A.sg > 0 { let s0 = nmRoot[r], z0 = rvZ(s0); func pt(_ x: Float,_ z: Float,_ h: Float) -> V3 { S.pt(s0+x,z0+z,h) }; func rp(_ x: Float,_ z: Float,_ h: Float) -> V3 { S.pt(s0+x,rvZ(s0+x)+z,h) }
      let gr = 1-exp(-g*9)*cos(g*12), fd = 1-ss(0,0.42,td), up = max(0.02,gr*fd), sp = (0.5+0.5*min(1,gr))*(0.6+0.4*fd), ph = A.ph
      if fd > 0.01 { let Rl = kn("nk_len",26)*min(1,g*5), st: Float = 3, fl = 15*t, hw2 = kn("nk_hw",3.2), sw = kn("nk_sw",2.4)
        if Rl > 1 { for sd in [Float(1),-1] { func c(_ e: Float) -> (V3,V3,V3) { let x = -sd*e, h = 0.7+0.12*Float(r)+sw*up*exp(-pow(e/7,2)), k = max(0.02,ss(0,14,e+Rl)*fd); let a = rp(x,hw2*k,h), b = rp(x,-hw2*k,h); return ((a+b)*0.5,(a-b)*sd,normalize(rp(x,0,h+1)-rp(x,0,h))) }
          let k0 = Int(floor((-Rl-fl)/st)), k1 = Int(ceil(-fl/st)); var pe: Float = 0; for j in k0...k1 { let e = min(0,max(-Rl,Float(j)*st+fl)); if j > k0 && e-pe > 0.05 { let q = j-1, im = ((q%16)+16)%16, o = Float(q)*st+fl; let (a,wa,na) = c(pe), (b,wb,nb) = c(e); nmTape(&f,"nkv\(r)\(sd > 0 ? "a" : "b")_\(((q%32)+32)%32)","a",im/4,a,b,wa,wb,na,nb,(Float(im%4)+(pe-o)/st)/4,(Float(im%4)+(e-o)/st)/4,0.16,em,lit) }; pe = e } } }
        nmRing(&f,"nkc\(r)","a",pt,2.0*sp,-1,kn("nk_R1",3.5)*sp,kn("nk_h1",4.2)*(1+0.8*exp(-g*4.5))*up,-0.9*t+ph,0.22,0.14,em,lit,t) }
      for i in 0..<16 { let h = hash2(i,r*37+5), h2 = hash2(i+50,r*37+9), h3 = hash2(i+90,r*37+2); let x = g-0.03-0.10*h3; if x <= 0 || x > 1.15 { continue }; let sd: Float = i%2 == 0 ? 1 : -1, vz = sd*(7+20*h), vn = 40+36*h2, vs = -12+24*h3; let gv: Float = 95; let nh = vn*x-0.5*gv*x*x; if nh < -2 { continue }; let q = S.pt(s0+vs*x,z0+vz*x,nh+2), q1 = S.pt(s0+vs*(x+0.02),z0+vz*(x+0.02),vn*(x+0.02)-0.5*gv*(x+0.02)*(x+0.02)+2)
        var d = q1-q; let v2 = normalize(cp-q); d = normalize(d-v2*dot(d,v2)); let sz = (3.6+4.4*h3)*(1-ss(0.75,1.15,x))+0.05; nmCard6(&f,"nks\(r)_\(i)","s\(i%3)",q,normalize(cross(d,v2))*(sz*sd),d*sz,em,lit) } } }
  // 字：浪头一过就从浪花里弹出来，跟着浪一起一伏；退场跟着各自那股水奔出去
  for A in nmArcs { for (j,i) in A.ct.enumerated() { let c = L[i], x = t-c.t+0.13, y = max(0,t-nmTX[A.row]-0.04-0.02*Float(A.ct.count-1-j)); if x <= 0 || y > 0.5 { continue }; let q = nmQ[i], n = Float(i), e = A.P.A[j]; let b = spr(x,9.6,0.72), o = V3(2.6*sin(e*0.06-t*5+A.ph),0,2.2*sin(e*0.05-t*4))
      let m = S.at(q.x+o.x-(1-min(1.1,b))*q.w*0.75,q.y+A.sg*190*pow(y/0.45,1.8),q.z+o.z); let T = V3(m[0].x,m[0].y,m[0].z), p0 = V3(m[3].x,m[3].y,m[3].z), vw = normalize(cp-p0), fz = kn("nm_wz",29), p = p0+vw*fz, ks = 1-fz/max(60,length(cp-p0)); var U0 = T-vw*dot(T,vw)*0.6; U0 = normalize(U0); let R0 = normalize(cross(U0,vw)); let N = normalize(cross(R0,U0))
      let sd: Float = i%2 == 0 ? 1 : -1, an: Float = 0.05*sd+0.04*sin(t*2.6+n)+0.25*(1-min(1,b))*sd-1.1*y*A.sg; let R = R0*cos(an)+U0*sin(an), U = U0*cos(an)-R0*sin(an), Z = q.w*ks*(0.25+0.75*max(0,min(1.10,b)))*(1-ss(0.18,0.50,y))+0.01 // 沿视线提到浪爪前面，画面上大小不变
      let id = nmC.firstIndex(of: c.c) ?? 0; if nmDbgOn { for u in [Float(-0.32),0,0.32] { for v in [Float(-0.2),0.1,0.36] { nmDbg.append(("字\(i+1)\(c.c)",p+R*(Z*u)+U*(Z*v))) } } }; nmCard(&f,"nmw\(i)","i_v\(id)",p,R*Z,U*Z,kn("nm_we",0.40),lit)
      if i == 14 { let v = t-c.t-0.20; if v > 0 { let kk = 1+1.0*exp(-v*13)*cos(v*17); let a2: Float = 0.12*sin(t*4.2)+0.2*exp(-v*6)*sin(v*12); f.sticker(Cd(n: "st_fune",p: p+R*(Z*0.50)-U*(Z*0.12)+N*4.2,r: R*cos(a2)+U*sin(a2),u: U*cos(a2)-R*sin(a2),s: 0.56*q.w*ks*(1-ss(0.18,0.50,y))*kk*min(1,max(0.05,b)),on: 0,a: ss(0,0.05,v),lit: 0.96),hi: 0.03+0.25*exp(-v*13)) } } } } }
/// 逐帧查第 10 句：每一样东西有几成插在楼里、几成被楼挡住
func nmCheck(_ t0: Float,_ t1: Float,_ st: Float) { let Hs = his.enumerated().map { (i,h) in (tower(h.q,h.n,h.tp,i*3+1).last!.1+2.4) }; nmDbgOn = true; var inn: [String: [Int]] = [:]; var t = t0
  for (k,h) in his.enumerated() where h.s > 60 && h.s < 460 { print("楼\(k) s\(Int(h.s)) z\(Int(h.z)) 高\(Int(Hs[k])) 半宽\(String(format: "%.0f/%.0f",hsF[h.q].0*TS,hsF[h.q].1*TS))") }
  while t < t1 { let S = Sht(t); var f = Fr(); f.cam = wfCam(t,S); nmDbg = []; nmRun(&f,t); let T = his.enumerated().filter { $0.element.s > 60 && $0.element.s < 460 }.map { (k,h) in (k,S.at(h.s,h.z,0,h.w).inverse,V3(hsF[h.q].0*TS,Hs[k],hsF[h.q].1*TS)) }
    var A: [String: (Int,Int,Int,Set<Int>,Set<Int>)] = [:]
    for (n,p) in nmDbg { var a = A[n] ?? (0,0,0,[],[]); a.0 += 1; var hid = false
      for (k,I,b) in T { let q4 = I*V4(p,1), c4 = I*V4(f.cam.p,1); let q = V3(q4.x,q4.y,q4.z), c = V3(c4.x,c4.y,c4.z); if abs(q.x) < b.x && abs(q.z) < b.z && q.y > 0 && q.y < b.y { a.1 += 1; a.3.insert(k); inn[n+"×楼\(k)",default: []].append(Int((t*100).rounded())) }
        let d = q-c; var u0: Float = 0, u1: Float = 0.999; for x in 0..<3 { let lo: Float = x == 1 ? 0 : -b[x], hi = b[x]; if abs(d[x]) < 1e-5 { if c[x] < lo || c[x] > hi { u0 = 2 }; continue }; let m = (lo-c[x])/d[x], n = (hi-c[x])/d[x]; u0 = max(u0,min(m,n)); u1 = min(u1,max(m,n)) }; if u0 < u1 { hid = true; a.4.insert(k) } }
      if hid { a.2 += 1 }; A[n] = a }
    print(String(format: "%.2f ",t)+A.keys.sorted().compactMap { n in let a = A[n]!; let x = a.1*100/a.0, y = a.2*100/a.0; return x > 0 || y > 25 ? "\(n) 插\(x)% 挡\(y)% 楼\(a.4.sorted().map(String.init).joined(separator: ","))" : nil }.joined(separator: " | ")); t += st }
  print("插进楼里的："); for (k,v) in inn.sorted(by: { $0.key < $1.key }) { print("  \(k)：\(v.count) 点，\(Float(v.min()!)/100)–\(Float(v.max()!)/100)") } }
