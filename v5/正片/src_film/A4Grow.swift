import Foundation
import simd
// ───────── 镜四：拔节。跟镜三是同一个长镜头 ─────────
let HL: Float = 0.42, HR: Float = 0.074, HN = 20
/// 十一节以前一拍一节；最后一拍越窜越快，一直钻进云里
func hT(_ j: Int) -> Float { j <= 11 ? B(10)+Float(j)*bt : B(10)+11*bt+Float(j-11)*0.092 }
func hS(_ j: Int,_ t: Float) -> Float { let x = (t-hT(j)+0.03)/0.088; return x <= 0 ? 0 : 1-(1+x+x*x*0.5)*exp(-x) }
/// 第 j 节的底在多高（相对刚破土时笋的底）
func hP(_ j: Int,_ t: Float) -> Float { var y: Float = 0; for k in 0..<min(j+1,HN) { y += HL*hS(k,t) }; return y }
let hB0: Float = tipY(26.49)-SH
func hTop(_ t: Float) -> Float { tipY(t)-SH+hP(HN-1,t) }
struct Twig { var j: Int; var a: Float; var t0: Float; var len: Float; var k: Int; var op: Float }
nonisolated(unsafe) var twigs: [Twig] = [], shF: [(Int,Fly)] = [], ffl: [(k: Int,p: V3,z: Float,h: Float,h2: Float)] = [], ly4: [Kj] = [], camY = Trk(t0: 0,p: []), hBend = Trk(t0: 0,p: [])
func hAng(_ j: Int) -> Float { 0.9+Float(j)*(PI+0.22) }
/// 整根新竹：根扎在土里，越高越跟着风走
func heroM(_ y: Float,_ t: Float) -> M4 { let b = hBend.at(t)*0.030; let u = max(0,y); let x = b*(u*u*0.5)*0.42; let sl = b*u*0.42; let ax = V3(sl.z,0,-sl.x); let l = length(ax); return T4(V3(x.x,y,x.z))*(l > 1e-6 ? R4(l,ax/l) : matrix_identity_float4x4) }
/// 箨叶松开的角度：先是一点点，风一来就张大，到时候根上断开
func shPeel(_ j: Int,_ t: Float) -> Float { let q = t-(hT(j)+0.60); return q <= 0 ? 0 : 0.55*ss(0,0.75,q)+0.05*sin(q*9)*ss(0,0.3,q) }
func shOff(_ j: Int) -> Float { hT(j)+1.30+0.16*hash2(j,5) }
func shM(_ j: Int,_ t: Float) -> M4 { let y = tipY(t)-SH+hP(j,t); let a = hAng(j); return heroM(y,t)*R4(-a,V3(0,1,0))*T4(V3(HR*0.98,0.012,0))*R4(-shPeel(j,t),V3(0,0,1))*T4(V3(-HR*0.98,0,0)) }
func growBuild() { hBend = bendy(20.8,34.6,4.2,0.14) { t in gvW.v(V3(0,2,0),t) }; let s = BS
  // 一节新竹：节下一道白粉，节上一圈暗，节环微微鼓
  for k in 0..<2 { let V = VG(s,V3(-HR-0.02,-0.01,-HR-0.02),V3(HR+0.02,HL+0.01,HR+0.02)); V.fill(V3(-HR-0.02,0,-HR-0.02),V3(HR+0.02,HL-s*0.5,HR+0.02)) { p,i in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x); let up = HL-p.y; let gv = 0.004*ss(0.80,0.97,cos(a-(k == 0 ? 0.4 : 3.5)))*ss(0.03,0.08,p.y); let R = HR+(up < 0.008 ? 0.006 : up < 0.012 ? 0.010 : up < 0.020 ? 0.002 : 0)+(p.y < 0.010 ? 0.003 : 0)-gv; if r > R || r < R-0.020 { return 0 }; let st = hash2(Int((a+4)*HR/0.0085),k), st2 = hash2(Int((a+4)*HR/0.022),k+4); var c = pick([V3(0.180,0.360,0.135),V3(0.270,0.470,0.165),V3(0.400,0.580,0.220)],0.25*st+0.35*st2+0.35*p.y/HL); if up < 0.012 { c = V3(0.50,0.49,0.28) } else if up < 0.075 { c = mix(V3(0.74,0.80,0.74),c,ss(0.018,0.075,up+0.012*st)) } else if p.y < 0.014 { c = V3(0.17,0.21,0.12) }; return vx(c) }; voxLib["@hc\(k)"] = V.multi("@hc\(k)",2,3) }
  // 箨叶：半圈包着竹身，往上收尖，尖上一片小叶
  for k in 0..<3 { let L: Float = [0.27,0.25,0.29][k]; let R0 = HR+0.007; let V = VG(s,V3(-0.12,-0.01,-0.12),V3(0.13,L+0.09,0.12)); V.fill(V3(-0.12,0,-0.12),V3(0.12,L,0.12)) { p,i in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x); let v = p.y/L; let half = 1.95*pow(max(0,1-pow(v,2.6)),0.8); if abs(a) > half { return 0 }; let R = R0+0.010*v*v*(1-abs(a)/2); if abs(r-R) > s*0.72 { return 0 }; let st = hash2(Int(floor((a+4)*R0/0.006)),k+3); var c = mix(V3(0.300,0.170,0.110),V3(0.470,0.300,0.175),st); if hash3(i.x/2,i.y/3,i.z/2) > 0.86 && v < 0.8 { c = V3(0.165,0.090,0.070) }; if half-abs(a) < 0.07 || v > 0.965 { c = V3(0.72,0.58,0.36) }; return vx(mix(c,V3(0.46,0.52,0.24),0.55*ss(0.60,1,v))) }; V.tube({ u in V3(R0+0.010+0.026*u*u,L-0.006+0.075*u,0) },{ u in 0.0085*(1-0.75*u) },40) { u,_ in vx(mix(V3(0.36,0.48,0.18),V3(0.58,0.66,0.28),u)) }; voxLib["@hs\(k)"] = V.multi("@hs\(k)",2,2) }
  // 细枝和叶：枝是一根，叶是一片一片单独的，好一片一片张开
  for k in 0..<2 { let L: Float = [0.52,0.42][k]; let V = VG(s,V3(-0.02,-0.03,-0.03),V3(L+0.02,0.05,0.03)); V.tube({ u in V3(L*u,0.020*sin(u*PI),0) },{ u in 0.0075*(1-0.5*u)+0.004*exp(-pow((fract(u*4)-0.5)/0.08,2)) },90) { u,_ in vx(abs(fract(u*4)-0.5) < 0.06 ? V3(0.52,0.50,0.26) : V3(0.32,0.46,0.18)) }; voxLib["@tw\(k)"] = V.multi("@tw\(k)",2,2) }
  for k in 0..<3 { let L: Float = [0.20,0.165,0.23][k], W: Float = [0.0165,0.014,0.0175][k]; let V = VG(s,V3(-0.01,-0.08,-0.03),V3(L+0.01,0.02,0.03)); let n = Int(L/0.003); for i in 0...n { let u = Float(i)/Float(n); let w = W*pow(sin(PI*pow(u*0.96+0.03,0.60)),0.88); let y = -0.24*L*u*u; var x = -w; while x <= w { V.put(V3(L*u,y-abs(x)*0.32,x),vx((abs(x) < 0.003 ? V3(0.46,0.62,0.26) : mix(V3(0.20,0.40,0.14),V3(0.34,0.54,0.18),u)*(0.9+0.2*hash2(Int(x*400)+9,k))),5)); x += 0.003 } }; voxLib["@tl\(k)"] = V.multi("@tl\(k)",2,2) }
  // 箨叶掉下去的路
  for j in 0..<HN-1 { let t0 = shOff(j); if t0 > 34.4 { continue }; let M = shM(j,t0), M1 = shM(j,t0-0.03); let p = V3(M[3].x,M[3].y,M[3].z); let R = simd_float3x3(V3(M[0].x,M[0].y,M[0].z),V3(M[1].x,M[1].y,M[1].z),V3(M[2].x,M[2].y,M[2].z)); let q = simd_quatf(R); let out = R*V3(1,0,0); let v = (p-V3(M1[3].x,M1[3].y,M1[3].z))/0.03; shF.append((j,flutter(t0,35,p,v+out*0.35+V3(0,-0.1,0),q,R*V3(0,0,-2.4)+V3(0,0.8*(hash2(j,2)-0.5),0),vt: 1.75,L: 0.27,nl: V3(1,0,0),{ p,t in gvW.v(p,t)*0.75+out*0.1 },{ p in (gH(p.x,p.z)+0.03,gN(p.x,p.z)) }))) }
  var g = RNG(414); for j in 1..<HN-1 { for m in 0..<2 { twigs.append(Twig(j: j,a: hAng(j)+(m == 0 ? 0.35 : -0.5)+g.r(-0.2,0.2),t0: shOff(j)-0.05+0.20*Float(m),len: m == 0 ? 0.52 : 0.42,k: m,op: g.r(0.75,1.05))) } }
  // 机位的高度：跟着笋尖走，慢半拍，不跟着一顿一顿
  camY = sim(26.0,35,V3(0.34,0.235,0),.zero) { t,x,v in let y = max(0,hTop(min(t,34.3)+0.16)-hB0); let w: Float = 2.7; let a = 0.34+y*0.985, b = 0.255+y; return V3((a-x.x)*w*w-2*w*v.x,(b-x.y)*3.3*3.3-2*3.3*v.y,0) }
  let ok = glyP.keys.sorted(); var tr = 0; while ffl.count < 190 && tr < 4000 { tr += 1; let a = g.r(0,6.28), r = g.r(0.55,2.6); let p = V3(cos(a)*r,g.r(0.2,5.8),sin(a)*r); if cs3.contains(where: { length(V2($0.0-p.x,$0.1-p.z)) < 0.45 }) { continue }; var near: Float = 9; var t: Float = 26.4; while t < 34.3 { near = min(near,length(growCam(t).p-p)); t += 0.2 }; if near < 1.05 { continue }; ffl.append((ok[Int(g.f()*Float(ok.count))%ok.count],p,g.r(0.010,0.019),g.f(),g.f())) }
  // 歌词：一节一个字，字站在新冒出来的那一节旁边
  for (l,sd,sz) in [(1,Float(1),Float(0.215)),(2,Float(1),Float(0.275))] { for (i,c) in lcF(l).enumerated() { let cm = growCam(c.t+0.55); let R = normalize(V3(right(cm).x,0,right(cm).z)); let y = camY.at(c.t+0.55).y+(l == 1 ? 0.12 : 0.05)-0.05*Float(i%2); let p = V3(0,y,0)+R*(sd*(l == 1 ? 0.43 : 0.50)); var K = Kj(c: c.c,p: p,r: R,u: V3(0,1,0),s: sz,t: c.t,out: c.t+(l == 1 ? 1.75 : 1.9)+0.0*Float(i)) { j,q in let a = q.h*6.28, e = (q.h2-0.5)*2.2; let o = V3(cos(a)*cos(e),sin(e),sin(a)*cos(e))*(0.22+0.42*hash2(j,i+7)); let st = p+o+V3(0,-0.10,0); return (st,V3(-o.z,0.3,o.x)*1.4) }; K.lead = 0.60; K.w = 7.5; K.N = 28; K.g = 2.3; K.wv = V3(0.60,0.22,0.12); K.fade = 1.3; ly4.append(K) } }
  print("  节 \(HN)，枝 \(twigs.count)，箨 \(shF.count)，萤 \(ffl.count)") }
/// 和前一段的机位在接头处差一点点，把这点差慢慢消掉，镜头才是一条线
nonisolated(unsafe) var gwGap: (V3,V3,V3) = { let a = brRail.at(26.49), b = growRaw(26.49); return (a.p-b.p,a.f-b.f,a.u-b.u) }()
func growCam(_ t: Float) -> Cam { if t < 26.49 { return brCam(t) }; var c = growRaw(t); let w = 1-ss(0,1.8,t-26.49); c.p += gwGap.0*w; c.f = normalize(c.f+gwGap.1*w); c.u = normalize(c.u+gwGap.2*w-c.f*dot(c.u+gwGap.2*w,c.f)); return held(c,t,0.0035,11) }
func growRaw(_ t: Float) -> Cam { let u = t-26.49; let yy = camY.at(t); let fi = 0.234-0.52*ss(0.2,5.0,u)+0.30*ss(4.2,9.0,u); let r = 1.315+0.98*ss(0,3.6,u)+0.12*ss(4,8,u); let hi: Float = 0.75*pow(ss(33.45,34.55,t),1.25); let e = V3(sin(fi)*r,yy.x+hi*0.82+0.10*sin(u*0.5)*ss(0,1,u),cos(fi)*r); let rt = V3(cos(fi),0,-sin(fi)); let l = V3(0.125,0,-0.06)*(1-ss(0,1.6,u))+rt*(0.20*ss(0,2.2,u))+V3(0,yy.y+hi-0.10*ss(0.6,3.2,u),0); return Cam(e,l,40,0.02*sin(u*0.55)) }
func growAdd(_ f: inout Fr,_ t: Float) { let y0 = tipY(t)-SH
  for j in 0..<HN { let nm = "@hc\(j%2)"; if hS(j,t) < 0.004 { hide(&f,nm,V3(0,y0,0)); continue }; let y = y0+hP(j,t)-HL; let q = t-hT(j); let sc = 0.85+0.15*ss(0.34,0.62,q); f.add(nm,vin(heroM(y,t)*R4(Float(j)*2.4,V3(0,1,0))*S4(V3(sc,1,sc)),V3(0.80,0.95,1.02))); slotAt(&f,heroM(y,t),HL,HR,t,y,(0.35+1.1*exp(-max(0,q)*2.2))*ss(0.02,0.40,q)*0.8) }; do { var v: [Ins] = []; armAt(&f,&v,t,y0); if !v.isEmpty { f.tra.append(("puff+",v)) } }
  for j in 0..<HN-1 { let nm = "@hs\(j%3)"; if hS(j,t) < 0.10 { hide(&f,nm,V3(0,y0,0)); continue }; if let q = shF.first(where: { $0.0 == j }), t >= q.1.t0 { f.add(nm,vin(q.1.at(t))) } else { f.add(nm,vin(shM(j,t))) } }
  // 枝：沿着自己的方向从节里抽出来，边抽边往外倒；叶子一片接一片张开，张过头一点点再回来
  for w in twigs { let q = t-w.t0; let nm = "@tw\(w.k)"; if q <= 0 { hide(&f,nm,V3(0,y0,0)); for i in 0..<5 { hide(&f,"@tl\(i%3)",V3(0,y0,0)) }; continue }
    let y = y0+hP(w.j,t)-HL+HL; let g1 = push(t,[(w.t0,1,0.17)]); let el = 1.38-w.op*0.78*push(t,[(w.t0+0.12,1,0.24)]); let k = gvW.k(V3(0,y,0),t-0.1); let B0 = heroM(y,t)*R4(-w.a,V3(0,1,0))*T4(V3(HR*0.60,0.02,0))*R4(el-0.10*k+0.04*k*sin(t*5+w.a),V3(0,0,1))*R4(0.08*k*sin(t*3.7+w.a*2),V3(1,0,0)); let B1 = B0*T4(V3(-w.len*(1-g1),0,0)); f.add(nm,vin(B1))
    for i in 0..<5 { let u = 0.42+0.145*Float(i); let td = w.t0+0.16+0.10*Float(i); let e = max(0,t-td); let op = e <= 0 ? 0 : 1-exp(-e*5.2)*(cos(e*7.5)+0.5*sin(e*7.5)); let sg: Float = i == 4 ? 0.15 : i%2 == 0 ? 1 : -1; let fl = 0.10*k*sin(t*7.3+Float(i)*2+w.a); f.add("@tl\(i%3)",vin(B1*T4(V3(w.len*min(u,1),0.020*sin(min(u,1)*PI),0))*R4(sg*(0.05+0.80*op)+fl*0.5,V3(0,1,0))*R4(-0.42*op+fl,V3(0,0,1))*R4(sg*0.4*op,V3(1,0,0)))) } }
  // 萤：慢慢游的小字，越靠近新竹越往上飘
  let on0 = ss(25.6,27.6,t); for m in ffl { let a = t*(0.25+0.3*m.h)+m.h2*50; let p = m.p+V3(vn(V2(a,m.h*30))-0.5,vn(V2(a+9,m.h*30+7))-0.5,vn(V2(a+21,m.h*30+3))-0.5)*0.75+V3(0,0.10*(t-30),0); let bl = 0.35+0.65*pow(0.5+0.5*sin(t*(1.3+m.h*1.7)+m.h2*40),2); if on0 < 0.01 || length(V2(p.x,p.z)) < 0.16 { hide(&f,"@g\(m.k)",p); continue }; f.add("@g\(m.k)",vin(T4(p)*R4(a*1.4+m.h*6,V3(0,1,0))*R4(0.4*sin(a*2),V3(0,0,1))*S4(V3(repeating: m.z*on0)),mix(V3(0.80,1.0,0.45),V3(1,0.78,0.36),m.h),1.6*bl*on0)) }
  for K in ly4 { kanAdd(&f,K,t) }
  // 每顶一下，节缝里亮一下；光跟着笋尖往上走
  let y = hTop(t); var fl: Float = 0; for j in 0..<HN { let q = t-hT(j)+0.03; if q > 0 { fl += (q/0.09)*exp(1-q/0.09)*(q < 1.2 ? 1 : 0) } }; let up = ss(26.3,27.3,t); let cm = f.cam; let R = right(cm), F = normalize(cm.f); let c = V3(0,y+0.18,0); f.lamps.append(lmp(c-F*0.55-R*0.45+V3(0,0.35,0),0.16,V3(0.55,0.72,1.0),0.95*up)); f.lamps.append(lmp(c+F*0.40+R*0.42+V3(0,0.10,0),0.12,V3(1,0.52,0.28),1.05*up)); f.lamps.append(lmp(V3(0,y-0.015,0)+(-F)*0.105+R*0.02,0.02,V3(1,0.62,0.24),0.16*fl*up)); for K in ly4 { kanLamp(&f,K,t,0.20) } }
