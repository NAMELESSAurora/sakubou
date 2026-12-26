import Foundation
import simd
// ───────── 第 20 句：花绳绕柱（用户：“这些字符可以穿插在柱体之间，形成空间纵深感”）─────────
// 一条花绳真的绕着鸟居的六根柱子走：左近柱起，从左中柱前头过，绕到左远柱后面，横过她身后，再从右边绕回镜头跟前。七朵花挂在绳上，近的大、远的小；镜头一转，柱子真的从花前面扫过去。
// 光顺着绳子往前走，走到哪朵，哪朵的八片花瓣翻开，露出字。坐标全写死在石台上。
/// 绳子的走法：(路程, 位置)。位置是相对石台中心的米数，x 朝远处，z 朝画面右边
let hnRope: [(Float,V3)] = [
  (0.0,V3(-6.70,4.5,-8.20)),(0.5,V3(-4.9,4.55,-7.75)),(1.0,V3(-3.0,4.75,-7.4)),(1.45,V3(-0.4,5.4,-7.80)),(2.0,V3(3.2,5.30,-8.60)),(2.35,V3(5.5,5.7,-9.8)),(2.6,V3(7.2,6.0,-10.30)),(2.8,V3(8.5,6.05,-9.6)),
  (3.0,V3(9.6,6.05,-8.2)),(4.0,V3(10.0,7.15,-1.9)),(5.0,V3(9.4,6.75,3.4)),(5.25,V3(8.6,6.6,7.6)),(5.42,V3(7.4,6.5,10.25)),(5.6,V3(5.2,5.9,9.3)),
  (6.0,V3(1.0,5.10,6.3)),(6.25,V3(-1.35,5.5,8.3)),(6.45,V3(-3.4,5.6,10.0)),(6.65,V3(-6.0,5.8,10.4)),(6.8,V3(-7.8,6.0,10.2)),(7.0,V3(-9.0,6.05,8.4)),(7.3,V3(-7.35,6.0,8.05))]
func hnP(_ q: Float) -> V3 { spl(hnRope,q) }
/// 绳子切成多少段、每段的两头：不动的，只算一次
let hnSeg: [(V3,V3,Float)] = { var o: [(V3,V3,Float)] = []; let n = 220; var a = hnP(0); for i in 1...n { let q = 7.3*Float(i)/Float(n); let b = hnP(q); o.append((a,b,q)); a = b }; return o }()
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
