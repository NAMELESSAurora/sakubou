import Foundation
import simd
// ───────── 第七稿 2:48–3:09：升天。十二块屏的环就是竹节，穿过去是一座一层层往上长的城；一路是她的样子，越来越快，直到撞进月亮 ─────────
let tbS = B(65), tbE = B(73)
/// 每拍过几节：前两小节一小节一节，然后两拍一节、一拍一节、一拍两节。拐点都在小节线上
func tbR(_ b: Float) -> Float { 0.25+0.25*ss(7,9,b)+0.5*ss(19,21,b)+1.0*ss(27,29,b) }
let tbTab: [Float] = { var o: [Float] = [-2], s: Float = 0; o = []; for i in 0...4800 { let b = -4+Float(i)*0.01; if i > 0 { s += tbR(b-0.005)*0.01 }; o.append(s) }; let z = o[400]; return o.map { $0-z } }()
func tbN(_ t: Float) -> Float { let x = min(max(((t-tbS)/0.64516+4)*100,0),4799); let i = Int(x); return mix(tbTab[i],tbTab[i+1],x-Float(i)) }
/// 镜头过第 k 节的时刻
func tbT(_ k: Float) -> Float { var a = tbS-4, b = tbE+1; for _ in 0..<26 { let m = (a+b)/2; if tbN(m) < k { a = m } else { b = m } }; return (a+b)/2 }
let tbU = V3(-sin(Float(3.0)),0,cos(Float(3.0)))
let tbP = ["kg","ir_rain","kg_yukata","ya","sac","ir_lantern","kg_sweater","ya_red","ir","kg_yukata","ya_moon","ir_jump","kg_sweater","ya_kagura","kg","kg_idol"]
nonisolated(unsafe) var tbH: [[(n: String,m: M4)]] = [], tbZ: [(k: Int,a: Float,r: Float,y: Float,h: Float)] = []
func tubeKit() { holoKit(["kg","ir","ya","sac","kg_idol","kg_yukata","kg_sweater","ir_rain","ir_lantern","ir_jump","ya_moon","ya_red","ya_kagura"]); glyKeys = glyP.keys.sorted()
  let y0 = wW+DL; let s = blk.filter { $0.y > y0+1 && $0.y < y0+DL-1 && $0.n != "@mtr" }; tbH = [s.map { ($0.n,T4(V3(0,-y0,0))*$0.m) },s.map { b in let r = b.y-y0; return (b.n,T4(V3(0,DL-2*r-y0,0))*b.m) }]; var g = RNG(303); tbZ = (0..<620).map { i in (i,g.r(0,6.283),g.r(2.4,7.2),g.r(0,150),g.f()) } }
func tubeCam(_ t: Float) -> Cam { let y: Float = 0; let b = (t-tbS)/0.64516; let sw = ss(0,3,b)*(1-ss(28,31,b)); let ax = cross(V3(0,1,0),tbU); func off(_ q: Float) -> V3 { (ax*(1.5*sin(q*0.62+0.4))+tbU*(0.9*cos(q*0.47)-0.6))*sw }
  let p = V3(0,y,0)+off(t); let l = V3(0,y+26,0)+off(t+0.9)*0.4; let f = normalize(l-p); let ro = 2*PI*ss(12,28,b)+0.10*sin(t*0.9)*sw; let u0 = normalize(tbU-f*dot(tbU,f)); let r = cross(f,u0); return Cam(p: p,f: f,u: u0*cos(ro)+r*sin(ro),fov: kf([(167.6,92),(170.2,74),(181,72),(186.5,84),(189.0,100)],t)) }
func glyC(_ f: inout Fr,_ i: Int,_ p: V3,_ z: Float,_ c: V3,_ g: Float) { let F = -f.cam.f, U = f.cam.u, R = cross(U,F); f.add("@g\(glyKeys[i%glyKeys.count])",vin(M4(V4(R*z,0),V4(U*z,0),V4(F*z,0),V4(p,1)),c,g)) }
func tubeAt(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); f.t = t; f.cam = camOv ?? held(tubeCam(t),t,0.002,51); let c = f.cam; (f.vs,f.vm) = ruler(60,CS,[]); let b = (t-tbS)/0.64516, N = tbN(t), oy = N*DL; let cold = ss(20,24,b); let calm = ss(25.0,27.8,b); let be = exp(-fr1(b+8)*3.2)*(1-calm) // 一拍两节以后环灯不再跟着闪，靠一盏随身的冷光托住暗处，免得一秒三次明暗刺眼
  if calm > 0 { f.lamps.append(lmp(c.p+c.f*16,4,V3(0.56,0.76,1.0),1500*calm)); f.lamps.append(lmp(c.p+c.f*40,4,V3(0.56,0.76,1.0),1800*calm)) }
  let k0 = Int(floor(N))-1; for s in 0..<10 { var k = s; while k < k0 { k += 10 }; while k >= k0+10 { k -= 10 }; let y = Float(k)*DL-oy; let par = ((k%2)+2)%2
    // 灯：从身后一层层灭过来，追过镜头，一直灭到月亮跟前
    let lit = 1-ss(-20,30,(b-22.5)*62-(y-c.p.y)); let wake = ss(0,0.7,t-(167.9+0.16*Float(k))); let gw = (0.10+1.0*lit)*mix(0.3,1,wake)
    for h in tbH[par] { f.add(h.n,vin(T4(V3(0,y,0))*h.m,mix(V3(1,1,1),V3(0.62,0.78,1.15),cold),gw)) }
    f.add("@lin",vin(T4(V3(0,y,0)),mix(V3(1,1,1),V3(0.55,0.68,1.0),cold))); let hit = exp(-max(0,t-tbT(Float(k)))*4)*(t > tbT(Float(k)) ? 1 : 0); let ap = Float(k)-N; let pre = exp(-abs(ap)*1.1); f.add("@rng",vin(T4(V3(0,y,0)),mix(V3(1,1,1),V3(0.66,0.84,1.25),cold),mix(0.9+1.4*pre+0.7*be+hit,0.42,calm)))
    let pal = [V3(1.0,0.52,0.36),V3(1.0,0.34,0.62),V3(0.46,0.56,1.0),V3(0.24,0.86,0.92),V3(1.0,0.66,0.30)]; for q in 0..<6 { let a = Float(q)*PI/3+Float(k); let yy = y+3+5.9*Float(q); f.lamps.append(lmp(V3(cos(a)*7.4,yy,sin(a)*7.4),0.5,mix(pal[((k+q/2)%5+5)%5],V3(0.52,0.72,1.0),cold),(230*lit+34)*mix(0.3,1,wake))) }; f.lamps.append(lmp(V3(0,y,0),2.2,mix(V3(1,0.70,0.44),V3(0.56,0.76,1.0),cold),mix(480+760*pre+300*be,240,calm)))
    // 她们：每一节立着一位，从脚边的路上掠过去；越往上越淡，最后只剩一层光
    if k >= 0 && k < tbP.count { let n = tbP[k]; let sd: Float = k%2 == 0 ? -1 : 1; let ax = cross(V3(0,1,0),tbU); let z = V3(0,-1,0), r = cross(tbU,z); let H: Float = n == "sac" ? 5.0 : 10.2; let yaw = -0.34*sd; let R = r*cos(yaw)+z*(-sin(yaw)), Z = cross(R,tbU); let P = V3(0,y+DL*0.52,0)-tbU*(n == "sac" ? 3.0 : 8.3)+ax*(-sd*3.5); let d = P.y-c.p.y; if d > 0.5 && d < 200 { let g = ss(200,110,d)*ss(0.5,5,d)*(1-0.45*cold)*mix(0.4,1,wake); f.holoAdd("h_"+n,M4(V4(R,0),V4(tbU,0),V4(Z,0),V4(P,1)),H,t,gain: 1.15*g,col: mix(V3(0.30,0.85,1.0),V3(0.62,0.80,1.0),cold),mixk: mix(0.22,0.60,cold),dot: 1.5,lift: 0.7*ss(24,30,b),hot: 0); f.lamps.append(lmp(P+tbU*4+z*2,0.8,V3(0.8,0.86,1.0),190*g)) } } }
  // 月亮堵在筒的尽头
  let D = kf([(167.6,13),(168.2,13.5),(170.4,110),(173,236),(183.5,236),(187.0,150),(188.3,58),(189.07,4)],t); let my = c.p.y+D; f.add("@far",vin(T4(V3(0,my,0))*S4(V3(kf([(168.0,1.02),(169.4,1.9)],t),1,kf([(168.0,1.02),(169.4,1.9)],t))),mix(V3(1,1,1),V3(0.95,0.98,1.08),cold),0.10+0.22*cold+0.20*be*cold)); f.lamps.append(lmp(V3(0,my-9,0),5,mix(V3(1,0.84,0.62),V3(0.80,0.88,1.0),cold),420*(1+6*cold))); var v: [Ins] = []; puf(&v,V3(0,my-3,0)*1,13,V3(1,0.92,0.76),0.16+0.10*be,3); f.tra.append(("puff+",v))
  // 迎面掠过的小字
  for m in tbZ { let yy = fr1((m.y-oy*1.15)/150)*150; let d = yy-6; if d < 1.4 || c.p.y+d > my-2 { hide(&f,"@g\(glyKeys[m.k%glyKeys.count])",c.p-c.f*4); continue }; let a = m.a+0.3*sin(t*0.4+m.h*9); glyC(&f,m.k,V3(cos(a)*m.r,c.p.y+d,sin(a)*m.r),(0.10+0.16*m.h*m.h)*ss(1.4,5,d)*ss(144,110,d),mix(mix(V3(1,0.80,0.50),V3(1.0,0.46,0.70),m.h),V3(0.66,0.84,1.0),cold),1.3) }
  f.near = 0.08; f.focus = mix(16,40,cold); f.ap = apPx(3.0,f.focus,c.fov); f.key = normalize(V3(0.12,1,0.08)); f.keyc = mix(V3(1.0,0.84,0.70),V3(0.72,0.84,1.0),cold); f.stars = 0; f.top = V3(0.0026,0.0058,0.026); f.hor = V3(0.020,0.026,0.078); f.fog = V4(mix(0.0045,0.0030,cold),0,160,-40); f.misc = V4(1.05,0.40,1,0)
  if !sbOn { castTube(&f,t,cold) }
  e.keyK = mix(0.5,1.6,cold); e.soft = 0.03; e.cast = 2.2; e.range = 60; e.bloom = 0.075; e.vig = 0.50; e.band = V4(0.24,0.070,0.120,0.060); e.bandA = 2.0; e.cell = 9; e.gN = 56; e.cine = 1; e.ray = V4(0.50,1.0,0.82,0.76); e.trl = 1.0; e.shut = mix(0.35,0.55,ss(20,30,b)); f.fade = V4(1.0,0.97,0.90,pow(ss(188.55,189.05,t),1.6)); return (f,e) }
