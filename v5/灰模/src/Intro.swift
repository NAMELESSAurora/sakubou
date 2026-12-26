import Foundation
import simd
/// 开场：从月面醒来，两大步，在坑沿起跳，低头看着地面坠远、弯成一颗月亮，再往前翻过去冲向地球，撞进大气，
/// 云下面是一张纸，一笔画完，顺着画里的竹子坠到根上，落地成笋。
/// 九下重低音：0.69 睁眼 2.94 地球 5.85 蹬地 8.10 落脚 11.01 起跳 13.27 开冲 16.17 撞进大气 18.43 富士落墨 21.33 着陆
let hit8: [Float] = [B(0),B(0,3.5),B(2),B(2,3.5),B(4),B(4,3.5),B(6),B(6,3.5)]
let swA: Float = 11.50, swB: Float = 16.70, gMoon: Float = 1.62
let dirE = normalize(V3(-0.10,0.21,-1)), sunE = normalize(V3(-0.35,0.21,0.61)), rE: Float = 1300, rM: Float = 720
// 着色器里的噪声，搬到这边算脚下的高度
func gfr(_ x: Float) -> Float { x-floor(x) }
func gh21(_ a: V2) -> Float { var p = V2(gfr(a.x*123.34),gfr(a.y*456.21)); let d = p.x*(p.x+45.32)+p.y*(p.y+45.32); p += V2(d,d); return gfr(p.x*p.y) }
func gvn(_ p: V2) -> Float { let i = V2(floor(p.x),floor(p.y)); var f = p-i; f = f*f*(V2(3,3)-f*2); let a = gh21(i), b = gh21(i+V2(1,0)), c = gh21(i+V2(0,1)), d = gh21(i+V2(1,1)); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y) }
func gfbm(_ q: V2) -> Float { var p = q, a: Float = 0, w: Float = 0.5; for _ in 0..<5 { a += w*gvn(p); p = p*2.03+V2(7.1,7.1); w *= 0.5 }; return a }
func moonH(_ x: Float,_ z: Float) -> Float { let g = V2(x,z); var hh: Float = 0; for k in 0..<4 { let sc: Float = 26/pow(2.1,Float(k)); let q = g/sc; let c = V2(floor(q.x),floor(q.y)); let kk = Float(k); let f = q-c-V2(0.5,0.5)-(V2(gh21(c+V2(kk*7,kk*7)),gh21(c+V2(kk*13+3,kk*13+3)))-V2(0.5,0.5))*0.4; let r = length(f)/(0.16+0.2*gh21(c+V2(kk*3,kk*3))); let bq = max(abs(q.x-c.x-0.5),abs(q.y-c.y-0.5)); hh += sc*0.10*(r < 1 ? r*r-0.75 : 0.25*exp(-(r-1)*4))*ss(0.5,0.36,bq)*(k == 0 ? 1 : gh21(c+V2(kk*23+5,kk*23+5)) >= (k == 1 ? 0.66 : 0.80) ? 1 : 0) }; var hz = hh+gfbm(g*0.6)*0.8
  let cr = length(g-V2(-0.9,-8.8))/6.4; let cw = ss(2.2,1.05,cr); hz = mix(hz,(cr < 1 ? 1.0-6.2*(1-cr*cr) : 1.0*exp(-(cr-1)*3.2))+gfbm(g*0.6)*0.5,cw); let pd = (g-V2(2.35,6.1))/V2(2.4,3.4); hz = mix(hz,0.52+0.03*gvn(g*3),ss(1.35,0.55,length(pd))); return hz-1.6 }
/// 三个落脚点：醒来的地方；大坑这边的沿；大坑那边的沿
let foot: [V3] = { let a = V2(3.05,9.35), b = V2(0.10,-1.7), c = V2(-1.75,-16.2); return [a,b,c].map { V3($0.x,moonH($0.x,$0.y),$0.y) } }()
let t1: Float = hit8[2], t2: Float = hit8[3], t3: Float = hit8[4]
func hop(_ a: V3,_ b: V3,_ T: Float,_ e: Float) -> V3 { let v0 = (b.y-a.y)/T+0.5*gMoon*T; return V3(mix(a.x,b.x,e/T),a.y+v0*e-0.5*gMoon*e*e,mix(a.z,b.z,e/T)) }
let rightE = normalize(cross(dirE,V3(0,1,0))), upE = cross(rightE,dirE)
func k1(_ k: [(Float,Float)],_ t: Float) -> Float { spl(k.map { ($0.0,V3($0.1,0,0)) },t).x }
/// 往前翻一圈：低头看着地面坠远，看它弯成一颗月亮，再翻过去，13.27 地球正好摆到正前方
let flipK: [(Float,Float)] = [(11.01,-0.33),(11.16,-0.72),(11.42,-1.36),(11.72,-1.52),(12.15,-1.92),(12.52,-2.55),(12.72,-3.15),(12.95,-4.65),(13.20,-6.12),(13.34,-6.283),(14.2,-6.283)]
func flipCam(_ p: V3,_ t: Float,_ fov: Float,_ roll: Float = 0) -> Cam { let a = t > 13.34 ? 0 : k1(flipK,t); let f = dirE*cos(a)+upE*sin(a); var u = upE*cos(a)-dirE*sin(a); let r = cross(f,u); u = u*cos(roll)+r*sin(roll); return Cam(p: p,f: f,u: u,fov: fov) }
func introFov(_ t: Float) -> Float { k1([(0,46),(2.6,46),(3.6,44),(5.6,50),(6.6,60),(8.1,60),(9.3,64),(10.9,62),(11.2,70),(11.6,78),(12.4,62),(13.1,58),(13.7,66),(15.0,74),(16.1,84),(16.4,94),(17.0,84)],t) }
/// 地球在画面里有多大（半径占半个画高的比例）：只会越来越大
func sizeE(_ t: Float) -> Float { exp(k1([(0,-1.16),(5.8,-1.13),(8.1,-1.02),(11.0,-0.92),(13.2,-0.90),(13.9,-0.70),(14.8,-0.24),(15.5,0.32),(16.17,0.98),(16.6,1.7),(17.2,2.8)],t)) }
func angE(_ t: Float) -> Float { atan(sizeE(t)*tan(introFov(t)*PI/360)) }
func altE(_ t: Float) -> Float { rE/sin(angE(t))-rE }
func cWake(_ t: Float) -> Cam { let eye: Float = 1.60; var p: V3
  if t < t1 { p = foot[0] } else if t < t2 { p = hop(foot[0],foot[1],t2-t1,t-t1) } else if t < t3 { p = hop(foot[1],foot[2],t3-t2,t-t2) } else { let e = t-t3; let v = (foot[2]-foot[1])/(t3-t2); p = foot[2]+V3(v.x,0,v.z)*e+V3(0,3.5*e+18*e*e+260*e*e*e,0) }
  func dip(_ c: Float,_ w0: Float,_ w1: Float,_ d: Float) -> Float { let q = (t-c)/(t < c ? w0 : w1); return d*exp(-q*q) }
  let br = (1-ss(5.2,5.8,t))*0.018*sin(t*2.1); p.y += eye+br-dip(t1-0.12,0.24,0.13,0.42)-dip(t2+0.05,0.07,0.20,0.62)-dip(t3-0.04,0.13,0.09,0.72)
  if t > t3 { return flipCam(p,t,introFov(t)) }
  // 看哪里：地球始终整颗留在画面里，落脚时只低一点头
  let pit = k1([(0.5,-33),(1.9,-31),(2.55,-22),(3.10,4),(3.8,8.5),(5.0,8),(5.66,-4),(6.15,2),(6.95,7),(7.70,-3),(8.14,-7),(8.55,-2),(9.3,-1),(10.0,3),(10.55,-3),(11.01,-7)],t)*PI/180
  let yaw = k1([(0.5,6),(2.3,8),(3.2,3),(4.4,5.0),(5.6,6),(7.0,3),(8.1,7),(9.4,10),(10.4,6),(11.01,5.7)],t)*PI/180
  let ro = k1([(0.5,0.10),(2.6,0.02),(4.5,-0.02),(5.85,0.05),(6.9,-0.08),(8.1,0.03),(9.4,0.19),(10.5,0.02),(11.01,0)],t)
  let f = V3(-sin(yaw)*cos(pit),sin(pit),-cos(yaw)*cos(pit)); let r = normalize(cross(f,V3(0,1,0))), u0 = cross(r,f); return Cam(p: p,f: f,u: u0*cos(ro)+r*sin(ro),fov: introFov(t)) }
func cDash(_ t: Float) -> Cam { let e = max(0,t-13.45); return flipCam(-dirE*(rE+altE(t)),t,introFov(t),1.45*ss(0,2.6,e)-0.30*ss(2.2,3.5,e)) }
/// 扬尘：真空里没有烟，尘幕贴着地往外泼，走抛物线；几块碎石大小悬殊
func regolith(_ f: inout Fr,_ t: Float,_ t0: Float,_ c: V3,_ fw: V3,_ v: Float,_ sd: UInt64) { let e = t-t0; if e < 0 || e > 2.6 { return }; var g = RNG(sd); let side = normalize(cross(fw,V3(0,1,0))), sc: Float = v < 0.5 ? 0.20 : 1; var P: [Ins] = []
  for i in 0..<64 { let a = g.r(-1.9,1.9), q = pow(g.f(),0.7); let d = (fw*cos(a)+side*sin(a))*(v*(0.8+2.6*q))+V3(0,v*g.r(0.15,0.85),0); let p = c+(fw*cos(a)+side*sin(a))*0.25*sc+d*e+V3(0,-0.5*gMoon*e*e,0); let s = g.r(0.16,0.55)*(1+2.2*e)*(0.8+0.3*v)*sc; if p.y < c.y-0.5 { continue }; P.append(Ins(T4(p)*S4(V3(s,s*0.55,1)),V3(0.42,0.395,0.36)*g.r(0.45,1.25),0.26*ss(0,0.10,e)*ss(1.6,0.25,e),k: 21,y: Float(i)*0.73)) }; f.tra.append(("puff",P))
  for i in 0..<8 { let a = g.r(-0.9,0.9), s: Float = [0.17,0.05,0.11,0.035,0.08,0.05,0.13,0.04][i]*sc; let d = (fw*cos(a)+side*sin(a))*(v*g.r(1.6,3.8))+V3(0,v*g.r(0.7,1.7),0); let p = c+(fw*cos(a)+side*sin(a))*0.3*sc+d*e+V3(0,-0.5*gMoon*e*e,0); if p.y < c.y-0.3 { continue }; f.add("box",Ins(T4(p)*R4(e*g.r(1,4)+g.r(0,6),normalize(V3(g.r(-1,1),1,g.r(-1,1))))*S4(V3(s,s*g.r(0.5,0.8),s*g.r(0.6,1.1))),V3(0.46,0.44,0.41))) } }
/// 我：镜头里看不见，只有影子。长袖、长发、一条羽衣，起落都跟着
func meShade(_ f: inout Fr,_ t: Float,_ eye: V3) { let air = t < t1 ? 0 : t < t2 ? sin((t-t1)/(t2-t1)*PI) : t < t3 ? sin((t-t2)/(t3-t2)*PI) : 1; let lift = 0.12+0.95*air+0.05*sin(t*1.7); let hd = normalize(V3(dirE.x,0,dirE.z)), sd = normalize(cross(hd,V3(0,1,0))); let M = M4(V4(sd,0),V4(0,1,0,0),V4(-hd,0),V4(eye.x,eye.y-1.60,eye.z,1))*R4(-0.16*air,V3(1,0,0))
  func p(_ n: String,_ m: M4) { f.add("shade_"+n,Ins(M*m,V3(0,0,0))) }
  p("cone",S4(V3(0.86,2.3,0.70))); p("sph",T4(V3(0,1.50,0))*S4(V3(0.20,0.25,0.21))); p("sph",T4(V3(0,1.40,0.16+0.10*air))*R4(0.25+0.7*air,V3(1,0,0))*T4(V3(0,-0.42,0))*S4(V3(0.30,1.05,0.10)))
  for s in [Float(-1),1] { let A = T4(V3(s*0.17,1.24,0))*R4(s*(lift-1.15),V3(0,0,1)); p("box",A*T4(V3(s*0.31,0,0))*S4(V3(0.62,0.09,0.09))); p("box",A*T4(V3(s*0.42,-0.27,0.05))*R4(-s*lift*0.45,V3(0,0,1))*S4(V3(0.40,0.56,0.05))) }
  f.add("shade_ribbon",Ins(M*T4(V3(0.2,1.30,0.1))*R4(-1.25-0.25*air,V3(0,1,0))*S4(V3(1.9,0.16,0.5)),V3(0,0,0),0,k: 22,y: 0.35,z: 1)) }
func spaceSky(_ f: inout Fr) { f.hor = V3(0.004,0.004,0.008); f.top = V3(0.002,0.002,0.005); f.stars = 2; f.key = sunE; f.keyc = V3(1.05,0.98,0.90)*1.25; f.fog = V4(0,0,0,0); f.misc = V4(0,0,0.5,0) }
func globe(_ f: inout Fr,_ c: V3,_ r: Float,_ t: Float) { f.add("globe",Ins(T4(c)*S4(V3(repeating: 2*r)),V3(1,1,1),0,k: 40,y: t)); f.tra.append(("globe+",[Ins(T4(c)*S4(V3(repeating: 2*r*1.045)),V3(0.22,0.50,1.0),0.95,k: 28,y: 0.29)])) }
func eyeOpen(_ t: Float) -> Float { t < 0.55 ? 0 : t > 2.3 ? 1 : k1([(0.55,0),(0.72,0.16),(1.05,0.36),(1.28,0.30),(1.42,0.02),(1.50,0.02),(1.85,0.80),(2.2,1),(3,1)],t) }
func sWake(_ t: Float,_ f: inout Fr) { spaceSky(&f); f.near = 0.05; let p = cWake(t).p; f.shR = 12+max(0,p.y)*2.2; let ca: Float = 44/620, cb: Float = 360/620; func sn(_ x: Float,_ c: Float) -> Float { (x/c).rounded()*c }; let up = max(0,min(1,(t-t3)*2.5))
  f.add("gridL",Ins(T4(V3(sn(p.x,ca),-1.6,sn(p.z-10*(1-up),ca)))*S4(V3(44,1,44)),V3(0.50,0.48,0.47),0,k: 11)); f.add("gridL",Ins(T4(V3(sn(p.x,cb),-1.95+0.33*up,sn(p.z-100*(1-up),cb)))*S4(V3(360,1,360)),V3(0.50,0.48,0.47),0,k: 11))
  let D: Float = 1400; f.dim = V4(dirE*(-1),1); globe(&f,p+dirE*D,D*sin(angE(t)),t); meShade(&f,t,p)
  let fw = V3(dirE.x,0,dirE.z); regolith(&f,t,t2,foot[1]+fw*1.7,fw,1.15,12); regolith(&f,t,t3,foot[2]+fw*1.3,fw,1.7,13)
  f.ap = 0.035*(1-ss(0.8,2.2,t)); f.focus = 1.6+2.2*ss(0.8,2.2,t) }
func sDash(_ t: Float,_ f: inout Fr) { spaceSky(&f); f.near = 0.3; let c = cDash(t); f.dim = V4(dirE*(-1),1-ss(16.12,16.45,t)); globe(&f,.zero,rE,t); f.shR = 100; f.keyc = V3(1.05,0.98,0.90)
  // 刚离开的地面弯成一颗月亮，先在脚下，再落到身后
  if t < 13.4 { let al = exp(k1([(11.44,3.95),(11.50,4.15),(11.78,5.35),(12.05,6.35),(12.3,7.05),(12.6,7.75),(13.0,8.3),(13.4,8.7)],t)); let m = k1([(11.6,-1.52),(11.72,-1.53),(12.15,-1.98),(12.5,-2.55),(12.9,-2.86),(13.4,-3.0)],t); f.add("globe",Ins(T4(c.p+(dirE*cos(m)+upE*sin(m))*(rM+al))*S4(V3(repeating: 2*rM)),V3(0.66,0.63,0.60),0,k: 41)) }
  // 冲刺：掠过的光尘。根数少，每一根都活得够久，从中间往外划
  let sp = ss(13.30,13.55,t)*(1-ss(16.3,16.8,t)); if sp > 0 { var g = RNG(21); let e = max(0,t-13.0), tr = 95*pow(e,1.55), v = 95*1.55*pow(e,0.55); let hot = ss(15.8,16.2,t); for i in 0..<120 { let a = g.r(0,6.283), r = 7+46*pow(g.f(),1.2); let L: Float = 420; var z = g.r(0,L)-tr*(0.85+0.3*g.f()); z -= floor(z/L)*L; let ln = min(46,6+v*0.11); let p = c.p+dirE*(z-20)+(rightE*cos(a)+upE*sin(a))*r; let w = max(0.010,0.00095*z); f.add("box",Ins(T4(p)*M4(V4(rightE*w,0),V4(upE*w,0),V4(dirE*ln,0),V4(0,0,0,1)),mix(i%5 == 0 ? V3(1,0.78,0.44) : V3(0.62,0.78,1.0),V3(1,0.50,0.18),hot),(0.9+1.6*hot)*sp*ss(0,40,z)*(1-ss(150,L-60,z)),k: 5)) } }
  // 16.17 撞进大气：一圈火光往外甩，云立刻扑上来
  let en = t-hit8[6]; if en > -0.10 { var v: [Ins] = []; var g = RNG(33); let e = max(0,en), tr = 150*e+260*e*e; for i in 0..<120 { let a = g.r(0,6.283), r = 5+30*sqrt(g.f()); var z = g.r(10,190)-tr; if z < -6 { z += 190*ceil((-6-z)/190) }; let s = g.r(14,30); v.append(Ins(T4(c.p+dirE*z+(rightE*cos(a)+upE*sin(a))*r)*S4(V3(s,s*0.8,1)),mix(V3(0.78,0.84,1.0),V3(1.10,0.98,0.82),ss(0.15,0.7,en))*(0.45+0.75*g.f()),0.44*ss(-0.04,0.16,en)*ss(-6,14,z)*ss(200,120,z),k: 21,y: Float(i)*0.7)) }; f.tra.append(("puff",v))
    let sh = ss(-0.10,0.02,en)*exp(-max(0,en)*5.5); if sh > 0.01 { let R = 0.10+0.95*(1-exp(-max(0,en+0.10)*4.0)); f.tra.append(("cloth+",[Ins(T4(c.p+dirE*30)*M4(V4(rightE*150,0),V4(upE*150,0),V4(dirE,0),V4(0,0,0,1)),V3(1,1,1),1.5*sh,k: 29,y: R,z: 0)])) }
    f.ex = 1+0.35*sh; f.fade = V4(0.90,0.83,0.70,0.42*ss(0.30,0.53,en)) } }
/// 云下面的世界是一张纸。笔的快慢：浪带着人进来，富士顶正好压在重音上，月亮和竹子留足时间
func rawU(_ t: Float) -> Float { let m = inkMk; let f0 = m["富士"]!, f1 = m["松"]!; let k: [(Float,Float)] = [(17.44,0),(18.06,f0),(18.43,mix(f0,f1,0.44)),(18.74,f1),(18.92,m["町"]!),(19.16,m["鸟居"]!),(19.28,m["塔"]!),(19.43,m["狐"]!),(19.60,m["月"]!),(20.26,m["竹"]!),(20.67,1)]; if t <= k[0].0 { return 0 }; for i in 1..<k.count where t < k[i].0 { return mix(k[i-1].1,k[i].1,(t-k[i-1].0)/(k[i].0-k[i-1].0)) }; return 1 }
func drawU(_ t: Float) -> Float { t < 17.44 ? 0 : (rawU(t-0.05)+rawU(t-0.025)+rawU(t)*2+rawU(t+0.025)+rawU(min(20.7,t+0.05)))/6 }
func sPaper(_ t: Float,_ f: inout Fr) { let u = min(1,drawU(t)); let tip = inkAt(u), end = inkMain.last!; f.add("box",Ins(T4(V3(-50,0,-0.1))*S4(V3(1700,1300,0.16)),V3(0.80,0.72,0.58),0,k: 7)); let dk = V3(0.02,0.02,0.035)
  // 18.43 富士落墨：山体从峰顶往下洇开
  let e2 = t-18.38; if e2 > 0 { let q = inkAt(inkMk["富士"]!); let pk = V3(q.x-11.55,q.y+6.6,0); f.tra.append(("cloth",[Ins(T4(V3(pk.x,q.y+4,0.012))*S4(V3(18,8,1)),dk,0.96,k: 29,y: 1-exp(-e2*4.5),z: 3)])); var v: [Ins] = []; var g = RNG(52)
    for i in 0..<26 { let a = g.r(0.2,2.9), r = (1+pow(g.f(),1.3)*8)*(1-exp(-e2*12)); let s = g.r(0.25,1.5)/(1+r*0.2); v.append(Ins(T4(pk+V3(cos(a)*r,0.6+sin(a)*r*0.8,0.03))*S4(V3(s,s,1)),dk,0.85,k: 21,y: Float(i)+200)) }; f.tra.append(("puff",v)) }
  if u > 0 { for (i,s) in ink.enumerated() { let p = i == 0 ? u : (u+0.09*ss(20.44,20.80,t)-s.t0)/max(0.0001,(s.t1-s.t0)*2.5); if p <= 0 { continue }; f.tra.append(("ink\(i)",[Ins(T4(V3(0,0,0.03+0.0001*Float(i%7))),V3(0,0,fmod(Float(i)*0.377,1)),s.a,k: 20,y: min(1.05,p),z: s.len,bend: fmod(Float(i)*0.137,0.49))])) } }
  if u > 0 && u < 1 { f.tra.append(("puff",[Ins(T4(tip+V3(0,0,0.05))*S4(V3(1.0,1.0,1)),dk,0.9,k: 21,y: 3)])) }
  // 第一滴墨
  let e = t-17.06; if e > 0 { var v: [Ins] = []; var g = RNG(41); let o = 1-exp(-e*11); f.tra.append(("cloth",[Ins(T4(V3(1.5,0,0.02))*S4(V3(40,40,1)),dk,0.96,k: 29,y: 8.5*o,z: 2)])); for i in 0..<44 { let a = g.r(0,6.283), r = (6+pow(g.f(),1.5)*20)*o; let s = g.r(0.4,2.8)/(1+r*0.08); v.append(Ins(T4(V3(1.5+cos(a)*r,sin(a)*r*0.75,0.03))*S4(V3(s,s,1)),dk,0.85,k: 21,y: Float(i))) }; f.tra.append(("puff",v)) }
  // 竹子画到底，墨从根上洇出一片地
  let e3 = t-20.62; if e3 > 0 { f.tra.append(("cloth",[Ins(T4(V3(end.x+0.2,end.y+0.10,0.045))*S4(V3(110,60,1)),V3(0.022,0.018,0.016),0.97,k: 29,y: 40*(1-exp(-e3*3.6)),z: 1)])) }
  // 还在云里：从中心往四周掠过
  if t < 18.6 { let cz = cPaper(t).p; var v: [Ins] = []; var g = RNG(35); for i in 0..<150 { let a = g.r(0,6.283), r = 7+52*sqrt(g.f()), z = g.r(42,205); let s = g.r(12,30); let nr = ss(2,22,cz.z-z); if nr <= 0 { continue }; let ax = mix(cz.x-6,cz.x,0.5); v.append(Ins(T4(V3(ax+cos(a)*r*1.4,3+(cz.y-3)*z/cz.z+sin(a)*r,z))*S4(V3(s,s*0.65,1)),mix(V3(0.70,0.66,0.62),V3(1.25,1.15,0.98),g.f()),0.62*nr,k: 21,y: Float(i)*0.7)) }; f.tra.append(("puff",v)) }
  f.key = normalize(V3(0.55,0.45,0.62)); f.keyc = V3(0.80,0.70,0.56); f.top = V3(0.30,0.26,0.24); f.hor = V3(0.22,0.18,0.15); f.fog = V4(0,0,0,0); f.shR = 16; f.near = 0.02; f.bloom = 0.15; f.misc = V4(0,0,0.55,0); f.fade = V4(0.90,0.83,0.70,0.42*(1-ss(swB,16.92,t))); let d = B(8)-t; if d < 0.13 { f.fade = V4(1.0,0.86,0.56,0.92*pow(1-d/0.13,2)) } }
func cPaper(_ t: Float) -> Cam { let end = inkMain.last!, bx = end.x; let fov = k1([(16.6,86),(17.4,70),(18.43,60),(20.2,56),(20.7,62),(21.4,74)],t); // 先直直地掉下来，跟着笔尖走（笔尖在左三分之一），再顺着竹子一头坠到根上
  let z = 21+176*exp(-max(0,t-swB)/0.30); let hw = z*tan(fov*PI/360)*1.778; var tx: Float = 0, ty: Float = 0; for i in 0..<12 { let q = inkAt(min(1,drawU(t-0.12+Float(i)*0.045))); tx += q.x/12; ty += q.y/12 }
  let fol = V3(tx+hw*0.30*ss(17.6,18.3,t)+4*(1-ss(17.0,18.0,t)),3.4+ty*0.25+26*exp(-max(0,t-swB)/0.30),z); let fl = V3(fol.x-1.2,3.0+ty*0.32,0)
  let q = ss(20.16,20.62,t); let dv = spl([(20.0,V3(bx+9,8,25)),(20.35,V3(bx+5.5,6.6,18)),(20.69,V3(bx+2.0,3.6,10.5)),(21.0,V3(bx+0.8,-0.2,5.6)),(21.2,V3(bx+0.25,end.y+1.6,2.6)),(21.345,V3(bx+0.05,end.y-0.9,0.55)),(21.6,V3(bx+0.05,end.y-1.0,0.5))],t); let dl = V3(bx+0.25,mix(2.6,end.y-0.4,ss(20.25,20.95,t)),0)
  let ro = k1([(16.6,1.10),(17.3,0.55),(18.1,0.14),(18.43,-0.06),(19.4,0.05),(20.1,-0.07),(20.6,0.05),(21.3,0)],t); return Cam(mix(fol,dv,q),mix(fl,dl,q),fov,ro) }
