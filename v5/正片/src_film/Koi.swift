import Foundation
import simd
// ── 鲤 ── 身长 1，头朝 +x；游动在 deform.metal 里按骨线弯
func koiMeshes(_ E: Eng) { func add(_ n: String,_ f: (MB) -> Void) { let b = MB(); f(b); E.mesh(n,b) }
  func hh(_ s: Float) -> Float { 0.122*pow(max(0,sin(PI*pow(s*0.93,0.60))),0.85)+0.026*ss(0.55,1,s) }
  func ww(_ s: Float) -> Float { 0.090*pow(max(0,sin(PI*pow(s*0.93,0.56))),0.88)+0.007*ss(0.1,1,s) }
  add("koiB") { b in b.surf(96,40) { u,w in let a = w*2*PI, y = sin(a); return V3(0.5-u,hh(u)*y*(y < 0 ? 1.06 : 0.94),ww(u)*cos(a)*(1+0.10*max(0,-y))) } }
  add("koiF") { b in
    b.surf(34,48) { u,w in let v = w*2-1; let l = 0.36*(0.52+0.48*pow(abs(v),1.5)); return V3(0.5-(0.965+l*u),v*(0.034+0.185*pow(u,0.80))+0.012*u*sin(w*17),0.016*u*sin(v*4.5+u*3.2)) }
    b.surf(44,10) { u,w in let s = 0.29+0.37*u; let h = 0.092*pow(max(0,sin(PI*pow(u*0.95+0.04,0.46))),0.75); return V3(0.5-(s+0.075*w),hh(s)*0.94-0.008+h*w,0.008*sin(u*8)*w) }
    b.surf(22,8) { u,w in let s = 0.73+0.10*u; let h = 0.080*pow(max(0,sin(PI*pow(u*0.95+0.04,0.55))),0.8); return V3(0.5-(s+0.060*w),-hh(s)*1.04+0.008-h*w,0.006*sin(u*6)*w) }
    for sd in [Float(-1),1] { for (s,y,z,r,a0,a1,dn) in [(Float(0.205),Float(-0.062),Float(0.058),Float(0.185),Float(0.10),Float(1.30),Float(0.42)),(0.475,-0.105,0.030,0.115,0.35,1.35,0.95)] { b.surf(18,26) { u,w in let an = mix(a0,a1,w), q = r*u*(0.66+0.34*sin(pow(w,0.8)*PI)); return V3(0.5-s-sin(an)*q,y-cos(an)*q*dn*0.62+0.010*u*sin(w*11),sd*(z+cos(an)*q*0.90)) } } } } }
let koiC: [(V3,Float)] = [(V3(0.80,0.090,0.030),0),(V3(0.86,0.46,0.080),1),(V3(0.78,0.075,0.030),2),(V3(0.88,0.17,0.040),0)]
/// 一圈一圈绕着月光往上游的鲤，让开中间的字
func koiAdd(_ f: inout Fr,_ t: Float,_ e: Float) { for i in 0..<15 { let g = Float(i); let h: Float = i == 0 ? 5.6 : 8.6+1.75*Float(i%5)+0.5*sin(t*0.5+g); let an: Float = i == 0 ? 0.66 : 0.69+0.080*Float((i*7)%4); let r = h*tan(an); let w: Float = i == 0 ? 0.30 : 0.17+0.03*Float(i%3); let a = g*2.39996+0.35+(t-116)*w; let y = min(21+2.4*e+h,43.2-0.4*Float(i%3)); let L: Float = i == 0 ? 3.9 : 3.7+0.55*Float((i*3)%4)
  let M = T4(V3(1+cos(a)*r,y,0.6+sin(a)*r))*R4(-a-PI/2,V3(0,1,0))*R4(0.16+0.05*sin(t*0.7+g),V3(0,0,1))*R4(0.22,V3(1,0,0))*S4(V3(repeating: L)); let c = koiC[i%4]; f.add("koiB",Ins(M,c.0,0,k: 61,y: c.1,z: g*1.7)); f.add("koiF",Ins(M,c.0,0,k: 61,y: 4+c.1,z: g*1.7)) } }
