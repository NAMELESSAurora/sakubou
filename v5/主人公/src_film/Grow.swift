import Foundation
import simd
// ───────── 屋外的植物和土石：竹笋、竹秆、竹叶、石头、土壁、小判 ─────────
func buildPlants(_ E: Eng) {
  craftMeshes(E); machiMeshes(E); stallMeshes(E); koiMeshes(E)
  func add(_ n: String,_ f: (MB) -> Void) { let b = MB(); f(b); E.mesh(n,b) }
  func sheet(_ b: MB,_ nu: Int,_ nv: Int,_ id: Float,_ f: (Float,Float) -> V3) { let o = b.v.count; b.surf(nu,nv,f); for k in o..<b.v.count { b.v[k].u = id+0.001+b.v[k].u*0.998 } }
  // 竹笋：一片片笋壳左右互抱，下面的先松开，尖上带一点小叶
  add("shoot") { b in func R(_ y: Float) -> Float { let q = min(1,max(0,y)); return 0.5*pow(1-q,0.58)*(1-0.10*exp(-q*14)) }
    b.surf(28,30) { u,v in let a = u*2*PI; let r = R(v)*0.97; return V3(cos(a)*r,v*0.985,sin(a)*r) }; for k in b.v.indices { b.v[k].u = 12.001+b.v[k].u*0.9 }
    do { let o = b.v.count; lathe(b,28,[V2(0.395,-0.20),V2(0.425,-0.10),V2(R(0)*0.97,0.0)]); for k in o..<b.v.count { b.v[k].u = 12.001+b.v[k].u*0.9; b.v[k].v = 0.02 } }; for j in 0..<12 { let q = Float(j); let y0 = -0.06+q*0.066, len = 0.46-0.012*q, ph = q*(PI+0.42); let lift = 0.085*(1-q/13); let nx = q*1.7
      sheet(b,22,26,q) { u,v in let x = (u-0.5)*2; let A = 1.95*pow(max(0,1-pow(v,1.55)),0.72)+0.012*(1-v); let a = ph+x*A+0.10*v*sin(nx); let y = y0+len*v; let e = ss(0.62,1,v); let r = R(y)+0.012+0.016*x*x*(1-v)+lift*e*e+0.010*(1-q/12); let w = y+0.02*e; return V3(cos(a)*r,w-0.05*lift*e*8*e*0.2,sin(a)*r) } } }
  // 一节竹：两头有双环，腰略收
  func culm(_ n: Int,_ tp: Float) -> [V2] { var p: [V2] = []; for i in 0..<n { let y0 = Float(i)/Float(n), h = 1/Float(n); func k(_ y: Float) -> Float { 1-(1-tp)*y }; let u: [(Float,Float)] = [(0,0.505),(0.010,0.560),(0.024,0.520),(0.034,0.500),(0.045,0.530),(0.060,0.494),(0.20,0.480),(0.55,0.474),(0.86,0.482),(0.975,0.492),(1,0.505)]; for (q,r) in u { if i > 0 && q == 0 { continue }; let y = y0+q*h; p.append(V2(r*k(y),y)) } }; return p }
  add("internode") { b in lathe(b,72,culm(1,1)) }
  add("culm") { b in lathe(b,28,culm(11,0.62)) }
  // 一枝竹叶：细枝略弯，叶子三五片一簇
  add("spray") { b in var g = RNG(909); func P(_ u: Float) -> V3 { V3(0.10*u*u,u*(1-0.10*u),0.03*sin(u*5)) }; tube(b,10,5,P,{ 0.0075*(1-0.7*$0)+0.0012 }); for k in b.v.indices { b.v[k].u = 30.5 }
    for i in 0..<19 { let u = 0.22+0.78*Float(i)/18; let p = P(u); let az = Float(i)*2.3+g.r(-0.5,0.5), op = g.r(0.55,1.15)*(i == 18 ? 0.1 : 1), ln = g.r(0.24,0.40), wd = ln*g.r(0.085,0.12), dr = g.r(0.25,0.7); let d = normalize(V3(cos(az)*sin(op),cos(op),sin(az)*sin(op))); let s = normalize(cross(d,V3(0.13,1,0.21))), nn = normalize(cross(s,d)); sheet(b,2,9,Float(i)) { x,v in let q = (x-0.5)*2; let w = wd*pow(max(0,sin(PI*pow(v,0.62))),0.85); let c = d*(ln*v)-nn*(dr*ln*0.55*v*v); return p+c+s*(q*w)+nn*(abs(q)*w*0.35) } } }
  add("stone") { b in b.surf(46,30) { u,v in let a = u*2*PI, c = (v-0.5)*PI; let d = V3(cos(a)*cos(c),sin(c),sin(a)*cos(c)); func w(_ s: Float,_ o: Float) -> Float { gvn3(d*s+V3(o,o*1.7,o*0.6))-0.5 }; var q = d*(1+0.55*w(1.6,9)+0.22*w(3.7,4)+0.09*w(8.5,2)); for (n,h) in [(V3(0.5,0.75,0.4),Float(0.80)),(V3(-0.8,0.3,0.5),0.86),(V3(0.2,-0.4,-0.9),0.88),(V3(-0.3,0.6,-0.75),0.84)] { let m = normalize(n); let e = dot(q,m)-h; if e > 0 { q -= m*(e*0.80) } }; return q*0.5 } }
  // 草丛：每一片都是弯的、收尖的
  add("tuft") { b in var g = RNG(31); for i in 0..<16 { let a = g.r(0,6.283), ln = g.r(0.45,1.0), wd = g.r(0.010,0.018), le = g.r(0.10,0.75), r0 = g.r(0,0.07); let d = V3(cos(a),0,sin(a)), s = V3(-sin(a),0,cos(a)); sheet(b,2,9,Float(i)) { x,v in let q = (x-0.5)*2; let c = d*(r0+le*ln*v*v)+V3(0,ln*v*(1-0.34*le*v),0); return c+s*(q*wd*pow(1-v,0.7))+d*(-abs(q)*wd*0.5) } } }
  // 竹鞭：一节一节，节上鼓一圈
  add("rhizome") { b in tube(b,260,22,{ u in let x = (u-0.5)*3.4; return V3(x,-0.10*x*x*0.5+0.020*sin(x*5),0.10*sin(x*2.1)+0.04*sin(x*5+1)) },{ u in let q = u*42; let f = q-floor(q); let n = exp(-pow((f-0.5)/0.10,2)); return 0.0225*(1+0.30*n-0.10*exp(-pow((f-0.36)/0.06,2)))*(0.94+0.08*sin(q*1.7)) }) }
  // 须根：从笋脚往四面扎下去
  add("roots3") { b in var g = RNG(5); for k in 0..<22 { let a = Float(k)*0.618*6.283, ln = g.r(0.10,0.26), w = g.r(0.0012,0.0034), ph = g.r(0,6), dv = g.r(0.05,0.12); let d = V3(cos(a),0,sin(a)), s = V3(-sin(a),0,cos(a)); tube(b,36,8,{ u in d*(0.012+ln*u)+V3(0,0.022*sin(min(1,u*2.2)*PI)*(1-u)-dv*u*u-0.004*sin(u*17+ph),0)+s*(0.020*sin(u*7+ph)*u+0.006*sin(u*21+ph)) },{ u in w*(1-0.75*u)*(1+0.12*sin(u*37+ph)) }) } }
  // 笋根那一段：从竹鞭上弯过来，越来越粗，环节挤在一起
  add("neck") { b in tube(b,120,30,{ u in let a = u*1.35; return V3(-0.82*(1-sin(a))/(1-0)+0.82*0.0243,-0.95+0.98*(1-cos(a))/(1-cos(1.35)),0) },{ u in let q = u*9; let f = q-floor(q); return mix(0.13,0.50,pow(u,0.75))*(1+0.075*exp(-pow((f-0.5)/0.16,2))) }) }
  add("koban") { b in lathe(b,40,[V2(0,-0.5),V2(0.47,-0.5),V2(0.5,-0.2),V2(0.5,0.2),V2(0.47,0.5),V2(0,0.5)]) } }
/// 一棵笋：底半径 r，全高 h，glow 是里面的光
func gh31(_ a: V3) -> Float { var p = V3(gfr(a.x*0.1031+0.11),gfr(a.y*0.1030+0.11),gfr(a.z*0.0973+0.11)); let d = p.x*(p.y+33.33)+p.y*(p.x+33.33)+p.z*(p.z+33.33); p += V3(d,d,d); return gfr((p.x+p.y)*p.z) }
func gvn3(_ p: V3) -> Float { let i = V3(floor(p.x),floor(p.y),floor(p.z)); var f = p-i; f = f*f*(V3(3,3,3)-f*2); func h(_ x: Float,_ y: Float,_ z: Float) -> Float { gh31(i+V3(x,y,z)) }; return mix(mix(mix(h(0,0,0),h(1,0,0),f.x),mix(h(0,1,0),h(1,1,0),f.x),f.y),mix(mix(h(0,0,1),h(1,0,1),f.x),mix(h(0,1,1),h(1,1,1),f.x),f.y),f.z) }
func smnC(_ a: Float,_ b: Float,_ k: Float) -> Float { let h = max(k-abs(a-b),0)/k; return min(a,b)-h*h*k*0.25 }
/// 和着色器里同一个土腔：正的是空气，负的是土
func soilBase(_ p: V3,_ Ro: Float = 0,_ yF: Float = -1.10) -> Float { let r = length(V2(p.x,p.z)), y = p.y; let q = p*1.7+V3(3,3,3); let n = 0.5*gvn3(q)+0.25*gvn3(q*2.03+V3(7.1,3.7,5.3))-0.37, n2 = gvn3(p*4.3+V3(9,9,9))-0.5; let R = mix(0.40,1.95,ss(-1.15,-0.42,y)); let c1 = (R-r)*0.62+n*0.40+n2*0.08, c2 = y-yF-0.16*ss(0.10,1.3,r)+n*0.16+n2*0.05, c3 = -0.075-y+n*0.10; var a = smnC(smnC(c1,c2,0.16),c3,0.10); let g = y-0.10*(gfbm(V2(p.x,p.z)*0.8+V2(4,4))-0.47)*ss(0.4,3,r)-0.035*exp(-r*r*7)-0.03*n2; if Ro > 0.01 { a = -smnC(-a,-min((Ro-r)*0.7+n*0.55+n2*0.16,y+0.5),0.05) }; return -smnC(-a,-g,0.05) }
/// 从轴心往外走到土壁
func wallR(_ a: Float,_ y: Float) -> Float { var r: Float = 0.02; for _ in 0..<60 { let d = soilBase(V3(cos(a)*r,y,sin(a)*r)); if d < 0.004 { break }; r += max(0.006,d) }; return r }
func shootAdd(_ f: inout Fr,_ p: V3,_ r: Float,_ h: Float,_ a: Float,_ glow: Float,_ green: Float = 0) { f.add("shoot",Ins(T4(p)*R4(a,V3(0,1,0))*S4(V3(2*r,h,2*r)),V3(1,1,1),glow,k: 15,y: green)) }
