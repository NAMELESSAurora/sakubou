import Foundation
import simd
// ───────── 第 20 句：花绳绕柱（用户：“这些字符可以穿插在柱体之间，形成空间纵深感”）─────────
// 一条花绳真的绕着鸟居的六根柱子走：左近柱起，从左中柱前头过，绕到左远柱后面，横过她身后，再从右边绕回镜头跟前。七朵花挂在绳上，近的大、远的小；镜头一转，柱子真的从花前面扫过去。
// 光顺着绳子往前走，走到哪朵，哪朵的八片花瓣翻开，露出字。坐标全写死在石台上。
/// 七朵花挂在绳上的位置：相对石台中心的米数，x 朝远处，z 朝画面右边，y 从石台面算起
let hnFl: [V3] = [V3(-3.0,4.75,-7.4),V3(3.2,5.25,-7.80),V3(10.0,6.35,-6.78),V3(10.0,7.15,-1.9),V3(9.4,6.75,3.4),V3(1.0,5.10,6.0),V3(-9.26,6.62,9.2)]
/// 绳子真的系在柱子上（用户 2026-12-25：“绳子有断连”“绳子是不是有穿模？”）：左近柱绕两圈打结起头 → 贴着左近大柱里侧掠过 → 沿横枋里侧升到左远柱绕一整圈 → 横过她身后 → 绕右远柱一圈 → 绕过右近大柱 → 右近柱绕两圈 → 顺着横枋顶面走到枋头，第七朵花就挂在枋头上。
/// 高度都从石台面算（鸟居的零点就在石台面，不用再加减 0.62）：横枋在 5.40–6.55 米，半厚 0.38（枋头 0.44），伸到柱外 x ±9.1；要跨过横枋的绳子一律在 6.62 米以上。改位置以后用 tools/花绳检查 跑一遍
/// 绕柱那几段到柱心的距离 = 柱半径 + 柱身凸纹 0.065 + 绳半径 0.058。返回 (点, 路程)，路程 1…7 正好是七朵花
let hnPath: [(V3,Float)] = { let rr: Float = 0.058, yT: Float = 6.55+0.066
  func R(_ big: Bool,_ y: Float) -> Float { (big ? 1.00+0.26*pow((23-y)/27,3) : 0.74+0.16*pow((14-y)/18,3))+0.065+rr }
  /// 从 p 到柱子的切点角度。dir +1 逆着转、−1 顺着转；out 是离开柱子去 p
  func tan(_ c: V2,_ r: Float,_ p: V3,_ dir: Float,_ out: Bool) -> Float { let d = V2(p.x,p.z)-c; return atan2(d.y,d.x)+(out ? -1 : 1)*dir*acos(min(1,r/length(d))) }
  func fwd(_ a: Float,_ b: Float,_ dir: Float) -> Float { var x = b; if dir > 0 { while x < a { x += 2*PI }; while x > a+2*PI { x -= 2*PI } } else { while x > a { x -= 2*PI }; while x < a-2*PI { x += 2*PI } }; return x }
  func arc(_ c: V2,_ big: Bool,_ a0: Float,_ a1: Float,_ y0: Float,_ y1: Float) -> [V3] { let n = max(2,Int(abs(a1-a0)/0.16)); return (0...n).map { let v = Float($0)/Float(n); let a = mix(a0,a1,v), y = mix(y0,y1,v); let r = R(big,y)+0.012; return V3(c.x+cos(a)*r,y,c.y+sin(a)*r) } }
  let sL = V2(-7.2,-9.2), mL = V2(0,-9.2), fL = V2(7.2,-9.2), fR = V2(7.2,9.2), mR = V2(0,9.2), sR = V2(-7.2,9.2); let rs = R(false,6.7), rm = R(true,6.7); var sg: [[V3]] = [] // 每朵花之间一组
  // 起头：左近柱，横枋底下绕两圈多，从里侧朝第一朵花去
  do { let a1 = tan(sL,R(false,4.4),hnFl[0],-1,true); sg.append(arc(sL,false,a1+4.6*PI,a1,4.02,4.44)+[hnFl[0]]) }
  // 贴着左近大柱朝里的一面掠过
  do { let r = R(true,5.1); let a0 = tan(mL,r,hnFl[0],-1,false), a1 = fwd(a0,tan(mL,r,hnFl[1],-1,true),-1); sg.append([hnFl[0]]+arc(mL,true,a0,a1,5.02,5.10)+[hnFl[1]]) }
  // 一直走在横枋里侧（镜头看得见的一面），升到横枋顶上，绕左远柱一整圈再走
  do { let a0 = tan(fL,rs,hnFl[1],-1,false); var a1 = fwd(a0,tan(fL,rs,hnFl[2],-1,true),-1); if a0-a1 < PI { a1 -= 2*PI }; sg.append([hnFl[1]]+arc(fL,false,a0,a1,6.64,6.86)+[hnFl[2]]) }
  sg.append([hnFl[2],hnFl[3]]); sg.append([hnFl[3],hnFl[4]])
  do { let a0 = tan(fR,rs,hnFl[4],-1,false); var a1 = fwd(a0,tan(fR,rs,hnFl[5],-1,true),-1); if a0-a1 < PI { a1 -= 2*PI }; sg.append([hnFl[4]]+arc(fR,false,a0,a1,6.90,6.66)+[hnFl[5]]) }
  // 绕过右近大柱朝镜头的一面，到右近柱外侧，绕两圈，再顺着横枋顶面走到枋头
  do { let q = V3(sR.x,yT,sR.y+rs); let a0 = tan(mR,rm,hnFl[5],-1,false), a1 = fwd(a0,tan(mR,rm,q,-1,true),-1); let A = arc(mR,true,a0,a1,6.66,6.84); let b0 = tan(sR,rs,A.last!,1,false); let e = V3(-8.30,yT,9.20); let b1 = fwd(b0,tan(sR,rs,e,1,true),1)+2*PI; sg.append([hnFl[5]]+A+arc(sR,false,b0,b1,6.98,6.63)+[e,V3(-9.13,yT,9.20),hnFl[6]]) }
  // 绳头从枋头垂一小截
  sg.append([hnFl[6],hnFl[6]+V3(-0.02,-0.16,0.03),hnFl[6]+V3(-0.03,-0.46,0.04)])
  // 空着的那几截按自重垂一点；路程按长度分
  var o: [(V3,Float)] = []; for (i,g) in sg.enumerated() { var P: [V3] = [g[0]]; for k in 1..<g.count { let a = g[k-1], b = g[k]; let l = length(b-a); if l < 0.5 { P.append(b); continue }; let m = max(2,Int(l/0.30)); let sag = min(0.20,0.022*l*l*0.35); for j in 1...m { let v = Float(j)/Float(m); P.append(mix(a,b,v)-V3(0,sag*4*v*(1-v),0)) } }
    let q0 = Float(i), q1: Float = i == 7 ? 7.3 : q0+1; var tot: Float = 0; for k in 1..<P.count { tot += length(P[k]-P[k-1]) }; var s: Float = 0; for k in 0..<P.count { if k > 0 { s += length(P[k]-P[k-1]) } else if i > 0 { continue }; o.append((P[k],q0+(q1-q0)*s/tot)) } }; return o }()
func hnP(_ q: Float) -> V3 { q >= 1 && q <= 7 && q == q.rounded() ? hnFl[Int(q)-1] : (hnPath.first { $0.1 >= q } ?? hnPath.last!).0 }
/// 每一小段的两头：不动的，只算一次
let hnSeg: [(V3,V3,Float)] = (1..<hnPath.count).map { (hnPath[$0-1].0,hnPath[$0].0,hnPath[$0].1) }
/// 圆杆：从 a 到 b，粗 r（半径）
func rodI(_ a: V3,_ b: V3,_ r: Float,_ c: V3,_ e: Float,_ k: Float = 0) -> Ins { let d = b-a; let l = max(1e-5,length(d)); let y = d/l; let x = normalize(abs(y.y) > 0.9 ? cross(y,V3(1,0,0)) : cross(y,V3(0,1,0))); let z = cross(x,y); return Ins(M4(V4(x*r,0),V4(y*l*1.03,0),V4(z*r,0),V4((a+b)/2,1)),c,e,k: k) }
func fHana20(_ f: inout Fr,_ t: Float) { let L = lcF(20); if t < 122 || t > 131 { return }; let O = sbP; let n = min(7,L.count); let lit = kn("d_lit",0.90)
  let eye = O+V3(-32.7,16.4,9.6) // 花都朝着这一镜中段的镜头，写死
  func T(_ i: Int) -> Float { max(L[i].t-0.14,124.98+0.12*Float(i)) }
  // 光走到绳子的哪儿：一口气往前，不停不回头
  let hd = glide([124.40]+(0..<n).map { T($0)+0.04 }+[T(n-1)+0.60],[0]+(0..<n).map { Float($0+1) }+[7.3],t)
  var rp: [Ins] = []; for (a,b,q) in hnSeg { let g = ss(0,0.16,hd-q), h = exp(-pow((q-hd+0.05)/0.10,2))*(hd > 0.01 && hd < 7.29 ? 1 : 0); rp.append(rodI(O+a,O+b,kn("d_rr",0.058),mix(V3(0.55,0.34,0.10),V3(1.0,0.72,0.34),g),0.05+kn("d_rg",2.0)*g+kn("d_rh",5.0)*h)) }; f.dyn["lyrod#20"] = rp
  let sz: [Float] = [1.13,1.18,1.26,1.32,1.26,1.18,1.08]; var rim: [Ins] = [], cd: [Ins] = []
  for i in 0..<n { let x = t-T(i); let s = sz[i]*kn("d_sz",1.20); let H = O+hnP(Float(i+1)); let N0 = normalize(eye-(H-V3(0,1.4,0))); let R0 = normalize(cross(V3(0,1,0),N0))
    // 挂着，光到的时候轻轻荡一下就停；平时有一点风
    let sw = 0.020*sin(t*0.9+Float(i)*1.7)+(x > 0 ? 0.13*exp(-2.6*x)*sin(4.4*x)*(i%2 == 0 ? 1 : -1) : 0); let nod = 0.018*sin(t*0.7+Float(i)*2.3); let N = normalize(N0+V3(0,nod,0)); let U1 = normalize(cross(N,R0)); let U0 = rot(U1,N,sw), Rr = rot(R0,N,sw)
    let rC = 0.840*s, dn = U0*(-1); let P = H+dn*(rC*1.02+0.30); cd.append(rodI(H,P-dn*rC,0.028,V3(0.62,0.40,0.14),0.10))
        let op = shove(x-0.02,5); let hu = simd_clamp(x/4.2+0.10*Float(i),0,1); let c0 = V3(0.05,0.22,1.0), c1 = V3(0.36,0.10,1.0), c2 = V3(1.0,0.16,0.42); let bk = hu < 0.5 ? mix(c0,c1,s5(hu*2)) : mix(c1,c2,s5(hu*2-1))
    if op > 0.01 { f.lamps.append(lmp(P-N*(0.55*s),0.22,bk,kn("d_lp",300)*op)); f.lamps.append(lmp(P+N*(1.3*s)+U0*(0.5*s),0.25,V3(1.0,0.80,0.62),kn("d_lf",5)*op)) }
    let em: Float = 0.08+kn("d_em",0.13)*op
    // 花圈是一根弯成圆的灯管：没通电是金的，光到了从藍慢慢走到藤紫、薄桜，走一遍就停
    rim.append(Ins(M4(V4(Rr*rC*1.015,0),V4(U0*rC*1.015,0),V4(N*rC*1.3,0),V4(P,1)),mix(V3(0.80,0.52,0.16),bk,op),0.10+kn("d_ng",2.2)*op,k: 0))
    // 底板：正反两面，中间夹着圈
    fPl(&f,"f_hb",P,Rr,U0,2*s,lit,em: em); fPl(&f,"f_hq",P-N*(0.03*s),-Rr,U0,2*rC,lit*0.8,em: 0.10+0.5*op)
    // 套版：金黄、珊瑚、薄藍三块色版从三个方向滑进来，藍的主版压上去，留一丝没对齐
    do { let z = x-0.10; if z > 0 { let m = 1-shove(z,8.5); let ps: [(Float,V3)] = [(PI/2,V3(0.79,0.445,0.068)),(PI/2+2*PI/3,V3(0.72,0.17,0.10)),(PI/2+4*PI/3,V3(0.212,0.445,0.552))]; for (q,(a,k)) in ps.enumerated() { let d = 2*s*(kn("d_pr",0.013)+0.30*m); fPl(&f,"f_g\(i)",P+(Rr*cos(a)+U0*sin(a))*d+N*((0.010+0.006*Float(q))*s),Rr,U0,2*s,lit,k,on: ss(0,0.18,z),em: em) }; fPl(&f,"f_g\(i)",P+N*(0.032*s),Rr,U0,2*s,lit,V3(0.0137,0.0425,0.125),on: ss(0.05,0.30,z),em: em) } }
    // 八片花瓣：合着的时候盖在字上，光一到就一片接一片翻出去
    for k in 0..<8 { let a = Float(k)*PI/4+0.9*(1-shove(x,4.2)); let o = U0*cos(a)+Rr*sin(a); let q = spr(x-0.03-0.030*Float(k),8.0,0.74); let th = PI*min(1.04,max(0,q)); let M = normalize(cross(N,o)); let v = -o*cos(th)+N*sin(th); let ln = kn("d_ln",0.60)*s; let hg = P+o*(rC*0.99)+N*((0.045+0.007*Float(k)*(1-min(1,q)))*s); let odd = k%2 == 1; let front = dot(cross(M,v),normalize(f.cam.p-P)) > 0; let ti = mix(V3(1,1,1),bk+V3(repeating: 0.10),0.92*op); fPl(&f,front ? "f_hp" : (odd ? "f_hu" : "f_hq"),hg+v*(ln*0.415),(front ? M : -M)*kn("d_lw",1.5),v,ln,lit,front ? V3(1,1,1) : ti,em: front ? 0.14 : 0.16+kn("d_pe",0.75)*op) } }
  f.dyn["lyrng#20"] = rim; f.dyn["lyrod#20c"] = cd }
