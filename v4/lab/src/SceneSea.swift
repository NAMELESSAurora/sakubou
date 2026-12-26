import Foundation
import simd
// 画卷外面的海：《竹取物语》里剩下的部分。
// 蓬莱山与玉枝（五道难题之一），富士山与那缕烟（天皇烧掉的信，字一粒粒升上天），莳绘的金色水纹，河灯
let fujiAt = V3(-1990,0,-1620), fujiH: Float = 400, fujiR: Float = 860, horaiAt = V3(1560,0,-1540)
func hash1(_ x: Float) -> Float { let s = sin(x*127.1+3.7)*43758.547; return s-floor(s) }
/// 富士：指数形的缓坡，火口微陷，雪线顺着沟往下淌
func fujiMesh() -> Mesh { let m = Mesh(); let na = 220, nr = 90; let e0: Float = exp(-3.1), rim: Float = 0.045
  func prof(_ r: Float) -> Float { (exp(-3.1*r)-e0)/(1-e0) }
  func P(_ i: Int,_ j: Int) -> V3 { let a = Float(i%na)/Float(na)*2 * .pi; let r = pow(Float(j)/Float(nr),1.25)
    let g1: Float = (vn(cos(a)*7+9,sin(a)*7+9)-0.5)*0.09*ss(0.04,0.3,r)*(1-r); let g2: Float = (vn(a*19,r*3)-0.5)*0.022*ss(0.05,0.25,r)
    var y: Float = prof(r+g1+g2); if r < rim { y = min(y,prof(rim)-0.03*(1-r/rim)) }; let R = r*fujiR; return V3(cos(a)*R,max(-2,y*fujiH-1),sin(a)*R) }
  for i in 0..<na { let a = Float(i)/Float(na); for j in 0..<nr { let p = P(i,j), q = P(i+1,j), r = P(i+1,j+1), s = P(i,j+1); let l1: Float = 0.40*(vn(a*46,1.5)-0.5), l2: Float = 0.20*(vn(a*130,4)-0.5); let line: Float = 0.50+l1+l2; m.quad(p,q,r,s,(p.y+r.y)*0.5 > fujiH*line ? .plasterWhite : .moss) } }; return m }
/// 蓬莱：几根拔起来的石柱山，一层层台地，绿顶
func horaiMesh() -> Mesh { let m = Mesh(); let pk: [(V2,Float,Float)] = [(V2(0,0),360,150),(V2(-150,60),250,105),(V2(130,85),285,98),(V2(70,-130),210,95),(V2(-95,-120),190,100),(V2(-255,-10),120,80),(V2(240,-20),140,88),(V2(10,190),130,96)]; let N = 230; let ex: Float = 390
  func H(_ x: Float,_ z: Float) -> Float { var h: Float = -8; for (k,(c,hh,r)) in pk.enumerated() { let d = V2(x,z)-c; let a = atan2(d.y,d.x); let kf = Float(k); let w1: Float = 0.16*sin(a*3+kf*1.7), w2: Float = 0.10*sin(a*7+kf), w3: Float = 0.20*(vn(x*0.05+kf*9,z*0.05)-0.5); let rr: Float = r*(1+w1+w2+w3); let q = length(d)/rr; if q >= 1.25 { continue }; let e: Float = 1-pow(min(1,q),3.2); let body: Float = hh*pow(max(0,e),0.55); let skirt: Float = hh*0.26*max(0,1.25-q); h = max(h,body,skirt-3) }; let st: Float = 15; let f = h/st; let t = floor(f)+ss(0.62,1.0,f-floor(f)); return h < 0 ? h : mix(h,t*st,0.55)+3.5*(vn(x*0.11,z*0.11)-0.5) }
  var hs = [Float](repeating: 0, count: (N+1)*(N+1)); for j in 0...N { for i in 0...N { hs[j*(N+1)+i] = H((Float(i)/Float(N)*2-1)*ex,(Float(j)/Float(N)*2-1)*ex) } }
  func P(_ i: Int,_ j: Int) -> V3 { V3((Float(i)/Float(N)*2-1)*ex,hs[j*(N+1)+i],(Float(j)/Float(N)*2-1)*ex) }
  for j in 0..<N { for i in 0..<N { let p = P(i,j), q = P(i,j+1), r = P(i+1,j+1), s = P(i+1,j); if max(max(p.y,q.y),max(r.y,s.y)) < 0 { continue }; let n = normalize(cross(q-p,s-p)+V3(0,1e-6,0)); m.quad(p,q,r,s,n.y > 0.62 ? .moss : .bank) } }; return m }
extension Stage {
  /// 在展卷的场景里把海填上。放在锦鲤撒字之后调用（要用到字符的模型）
  func taketoriSea() { var g = RNG(907)
    voxSz["fuji"] = 2.6; reg("fujiS",put(proto("fuji", fujiMesh()), T4(fujiAt), -1, tint: V3(1.7,1.8,2.3), seed: 0.4))
    voxSz["horai"] = 1.7; reg("horaiS",put(proto("horai", horaiMesh()), T4(horaiAt), -1, tint: V3(0.8,0.95,0.95), seed: 0.2))
    // 玉枝：根银、茎金、实白玉
    let tr = growTree(29, h: 5, shape: 0); for i in 0..<tr.wood.mat.count { tr.wood.mat[i] = Mat.glow.rawValue }; let k: Float = 78; let B = T4(horaiAt+V3(4,345,2))*S4(V3(1,1,1)*k); voxSz["tamaW"] = 1.5/k; reg("horaiS",put(proto("tamaW", tr.wood), B, -1, tint: V3(1,0.50,0.10), seed: 0.7, on: 0.75, tag: -9))
    let jw = Mesh(); jw.ellip(.zero,V3(1,1,1),20,14,.glow); voxSz["tama"] = 0.17; let pj = proto("tama", jw); for (n,(p,_,_)) in tr.tips.enumerated() { for k in 0..<4 { let r = g.r(1.7,3.4)*(k == 0 ? 1.25 : 0.85); let o = V3(g.r(-6.5,6.5),g.r(-5,3),g.r(-6.5,6.5))*(k == 0 ? 0.2 : 1); reg("horaiS",put(pj, T4(xp(B,p)+o)*S4(V3(1,1,1)*r), -1, tint: [V3(1,0.86,0.70),V3(1,0.62,0.78),V3(0.74,0.84,1)][(n+k)%3], seed: g.f(), on: g.r(1.3,2.6), tag: -9)) } }
    // 山腰的楼阁与灯
    let pg = protos.firstIndex { $0.name == "pagF" }!; for (x,z,y,h) in [(Float(-150),Float(60),Float(246),Float(92)),(130,85,281,80),(70,-130,206,84),(-255,-10,116,74),(240,-20,136,70)] { reg("horaiS",put(pg, T4(horaiAt+V3(x,y-5,z))*R4(g.r(0,3),V3(0,1,0))*S4(V3(1,1,1)*h), -1, tint: V3(1,0.50,0.18), seed: g.f(), on: 1.9, tag: -9)) }
    // 河灯：散在海上，近卷处密，远处稀
    let tl = Mesh(); for k in 0..<9 { let a = Float(k)/9*2 * .pi; tl.ellip(V3(cos(a)*0.74,0.26,sin(a)*0.74),V3(0.27,0.36,0.27),12,8,.glow) }; for k in 0..<6 { let a = (Float(k)+0.5)/6*2 * .pi; tl.ellip(V3(cos(a)*0.42,0.50,sin(a)*0.42),V3(0.23,0.42,0.23),12,8,.glow) }; voxSz["toro"] = 0.085; let pt = proto("toro", tl)
    let tc = Mesh(); tc.ellip(V3(0,0.62,0),V3(0.30,0.50,0.30),12,10,.glow); voxSz["toroC"] = 0.085; let pc = proto("toroC", tc)
    var n = 0; while n < 230 { let a = g.r(0,6.2832), d = 60+pow(g.f(),1.7)*1500; let c = V2(cos(a),sin(a)); let qx: Float = c.x*1300*min(1,0.55/max(0.001,abs(c.y))+0.3); let p = V2(qx,c.y*770)+c*d; if abs(p.x) < 1500 && abs(p.y) < 800 { continue }; if length(p-V2(horaiAt.x,horaiAt.z)) < 420 || length(p-V2(fujiAt.x,fujiAt.z)) < 880 { continue }; n += 1; let M = T4(V3(p.x,-4.8,p.y))*R4(g.r(0,3),V3(0,1,0))*S4(V3(1,1,1)*g.r(4.2,6.4)); let pk = g.f() < 0.45, ph = g.f(); let i = put(pt, M, -1, tint: pk ? V3(1,0.30,0.52) : V3(1,0.46,0.16), seed: g.f(), on: g.r(0.55,0.95), tag: -9); let j = put(pc, M, -1, tint: V3(1,0.74,0.36), seed: g.f(), on: g.r(3.0,4.6), tag: -9); reg("toro",i,SIMD4(p.x,p.y,ph,0)); reg("toro",j,SIMD4(p.x,p.y,ph,0)) }
    // 烟：信上的字
    for q in 0..<1900 { let h = SIMD4<Float>(g.f(),g.f(),g.f(),g.f()); let i = put(glyphP[q%glyphP.count], matrix_identity_float4x4, 0, tint: V3(1,1,1), seed: h.x, on: 0.5, tag: -4); reg("kemuri",i,h) } }
  /// 每帧：烟往上走，河灯微微起伏；X 是卷轴的位置，海面的耙纹绕着已展开的纸走
  func seaFrame(_ f: inout FrameState,_ X: Float) { let t = f.t; f.haze = 0.00010; f.exposure *= 0.76; for i in ix["lakeSea"] ?? [] { f.insts[i].tint = V3(X,0,0) }
    let P = Spline(k: [(0,V3(0,fujiH*0.83,0)),(0.12,V3(10,fujiH+20,5)),(0.32,V3(70,fujiH+190,10)),(0.60,V3(120,fujiH+400,-20)),(1,V3(330,fujiH+760,-60))]); let mid = V3(1.0,0.62,0.26), top = V3(0.62,0.50,1.30), hot = V3(1.0,0.34,0.08)
    for (k,i) in (ix["kemuri"] ?? []).enumerated() { let h = fv["kemuri"]![k]; var s = h.x+t*(0.013+0.009*h.y); s -= floor(s); let u = pow(s,0.82); let w = 7+105*pow(u,1.25); let a = h.z*6.2832+u*5.5+t*0.10, r = w*sqrt(h.w); let of = V3(cos(a)*r,(h.y-0.5)*w*0.7,sin(a)*r); let p = fujiAt+P.at(u)+of; let q = simd_quatf(angle: (h.y-0.5)*2.2+0.5*sin(t*0.4+h.w*20), axis: normalize(V3(h.z-0.5,0.8,h.w-0.5))); let sz = (9+17*h.y*h.y)*(0.70+0.75*u); f.insts[i].xf = T4(p)*M4(q)*S4(V3(1,1,1)*sz); let c = u < 0.10 ? mix3(hot,mid,u/0.10) : mix3(mid,top,ss(0.10,0.75,u)); f.insts[i].tint = c; let br: Float = 0.30+pow(h.w,2.2), fd: Float = ss(0,0.03,u)*(1-ss(0.70,1,u)); f.insts[i].on = max(br,0.62)*1.20; f.insts[i].xf = f.insts[i].xf*S4(V3(repeating: 0.12+0.88*sqrt(fd)*(0.55+0.45*min(1,br)))) }
    for (k,i) in (ix["toro"] ?? []).enumerated() { let v = fv["toro"]![k]; f.insts[i].xf = T4(V3(4*sin(t*0.11+v.z*40),0.5*sin(t*0.8+v.z*60),4*cos(t*0.09+v.z*50)))*f.insts[i].xf } }
}
