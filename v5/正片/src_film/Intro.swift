import Foundation
import simd
/// 开场，一镜到底：在月面醒来，先看见自己的影子；抬头，地球正停在夜与昼的边上，日本朝着这边；
/// 一步比一步大，跑上大坑的沿，起跳；地面坠下去，地平线弯起来，地球始终在前面，越来越近，直到只剩列岛、本州、富士；
/// 穿过云，底下是一张纸，纸上正是同一张日本地图；笔从富士起，一笔画完，顺着画里的竹子坠到根上，落地成笋。
/// 九下重低音：0.69 睁眼 2.94 地球 5.85 蹬地 8.10 落脚 11.01 起跳 13.27 开冲 16.17 撞进大气 18.43 富士落墨 21.33 着陆
let hit8: [Float] = [B(0),B(0,3.5),B(2),B(2,3.5),B(4),B(4,3.5),B(6),B(6,3.5)]
let swB: Float = 16.70, gMoon: Float = 1.62
/// 地球的方向；太阳从左边很低地照过来：脚下影子拉得很长，地球正好是半个，列岛在黄昏里
let dirE = normalize(V3(-0.02,1,-0.045)), sunE = normalize(V3(-0.93,0.235,0.30)), rE: Float = 1300
// 着色器里的噪声和月面高度，搬到这边算脚下
func gfr(_ x: Float) -> Float { x-floor(x) }
func gh21(_ a: V2) -> Float { var p = V2(gfr(a.x*123.34),gfr(a.y*456.21)); let d = p.x*(p.x+45.32)+p.y*(p.y+45.32); p += V2(d,d); return gfr(p.x*p.y) }
func gvn(_ p: V2) -> Float { let i = V2(floor(p.x),floor(p.y)); var f = p-i; f = f*f*(V2(3,3)-f*2); let a = gh21(i), b = gh21(i+V2(1,0)), c = gh21(i+V2(0,1)), d = gh21(i+V2(1,1)); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y) }
func gfbm(_ q: V2) -> Float { var p = q, a: Float = 0, w: Float = 0.5; for _ in 0..<5 { a += w*gvn(p); p = p*2.03+V2(7.1,7.1); w *= 0.5 }; return a }
func crtC(_ g: V2,_ sc: Float,_ k: Int) -> Float { let kf = Float(k); let ca = cos(kf*1.13), sa = sin(kf*1.13); let q = V2(g.x*ca-g.y*sa,g.x*sa+g.y*ca)/sc+V2(kf*0.37,kf*0.71); let c = V2(floor(q.x),floor(q.y)), f = q-c-V2(0.5,0.5); func h(_ o: Float) -> Float { gh21(c+V2(o,o)) }; if h(kf*17+1.5) > (sc < 14 ? 0.36 : 0.60) { return 0 }; let a = h(kf*7+0.5), b = h(kf*13+3.5), d = h(kf*3+9.5), e = h(kf*23+5.5); let rc = mix(0.08,0.27,d*d*d); let v = f-(V2(a,b)-V2(0.5,0.5))*2*(0.5-1.8*rc); let l = length(v); if l > 1.8*rc { return 0 }; let th = atan2(v.y,v.x); let r = l/rc*(1+0.06*sin(3*th+a*6.28)+0.035*sin(7*th+b*6.28)); let D = 2*rc*sc, fr = e*e, dep = D*0.17*mix(0.22,1,fr), rm = D*0.045*mix(0.35,1,fr); let fre = r < 1 ? -dep+(dep+rm)*pow(r,2.4) : rm*pow(r,-3.2); let old = rm*1.2*exp(-(r-1)*(r-1)*7)-dep*exp(-r*r*2); return mix(old,fre,ss(0.2,0.6,fr))*ss(1.62,1.10,r) }
func moonH(_ x: Float,_ z: Float) -> Float { let g = V2(x,z), fp: Float = 0.004; let L = length(g); let hc = g-V2(88,-190); let ha = atan2(hc.y,hc.x); let hr = length(hc)/46*(1+0.040*sin(3*ha+1)+0.018*sin(8*ha)+0.05*(gvn(g*0.09)-0.5)); let hm = ss(2.1,1.15,hr); let ab = V2(-9.0,-74.5), w0 = g-V2(3.05,12); let tt = min(1,max(0,dot(w0,ab)/dot(ab,ab))); let run = 1-ss(2,6.5,length(w0-ab*tt)); let far = ss(160,700,L)
  var h = 6*(gfbm(g*0.017+V2(3,3))-0.47)*(1-hm)*ss(4,45,L)*(1-run*0.85); var sc: Float = 9000; for k in 0..<14 { if sc < fp*3 { break }; var w = ss(fp*3,fp*8,sc); if sc > 100 { w *= far } else if sc > 5 { w *= 1-hm*0.8 }; if sc > 1.8 { w *= 1-run }; if w > 0.002 { h += crtC(g,sc,k)*w }; sc /= 2.2 }
  let hx = hr < 1 ? -13.5+15.9*pow(hr,2.7)+0.55*sin(hr*24)*ss(0.35,0.6,hr)*ss(1,0.86,hr) : 2.4*pow(hr,-4); h += hx*ss(2.6,1.3,hr); if hr < 1 { h += 1.5*(gfbm(g*0.16+V2(7,7))-0.47)*ss(1,0.8,hr) }
  h += 0.24*(gfbm(g*0.95)-0.47)+0.050*(gfbm(g*5.3+V2(9,9))-0.47)+0.010*(gfbm(g*27)-0.47); let pd = (g-V2(2.35,6.1))/V2(2.6,3.6); h = mix(h,0.030*(gvn(g*3)-0.5)+0.012*(gfbm(g*9)-0.47),ss(1.4,0.6,length(pd))); return h-1.06 }
/// 大坑的沿：沿着助跑的方向找最高的一点，再往前半步，起跳时脚下就是空的
let rimP: V2 = { let a = V2(-0.35,-16.4), d = normalize(V2(-1.6,-13.2)); var b = a+d*8, h: Float = -99; for i in 0..<160 { let q = a+d*(6+0.05*Float(i)); var s: Float = 0; for k in -3...3 { s += moonH(q.x+Float(k)*0.12,q.y)/7 }; if s > h { h = s; b = q } }; return b+d*0.25 }()
/// 四个落脚点：醒来的地方，两步助跑，大坑的沿
let foot: [V3] = [V2(3.05,11.2),V2(1.25,-3.2),V2(-0.35,-16.4),rimP].map { V3($0.x,moonH($0.x,$0.y),$0.y) }
let stepT: [Float] = [hit8[2],hit8[3],9.72,hit8[4]]
func hop(_ a: V3,_ b: V3,_ T: Float,_ e: Float) -> V3 { let v0 = (b.y-a.y)/T+0.5*gMoon*T; return V3(mix(a.x,b.x,e/T),a.y+v0*e-0.5*gMoon*e*e,mix(a.z,b.z,e/T)) }
let rightE = normalize(cross(dirE,V3(0,0,1))), upE = cross(rightE,dirE)
func k1(_ k: [(Float,Float)],_ t: Float) -> Float { spl(k.map { ($0.0,V3($0.1,0,0)) },t).x }
func introFov(_ t: Float) -> Float { k1([(0,46),(2.6,46),(3.6,42),(5.6,46),(6.8,54),(8.1,54),(9.7,58),(10.9,58),(11.5,68),(12.4,66),(13.1,56),(13.8,60),(15.0,66),(16.0,76),(16.4,84),(17.0,84)],t) }
/// 地球在画面里有多大（半径占半个画高的比例）：只会越来越大
func sizeE(_ t: Float) -> Float { exp(k1([(0,-1.02),(5.8,-0.98),(8.1,-0.92),(11.0,-0.80),(12.4,-0.70),(13.2,-0.52),(13.9,0.02),(14.8,0.95),(15.5,1.75),(16.17,2.60),(16.6,3.30),(17.2,4.0)],t)) }
/// 离地面多高（地球半径为 1300 份）：小的时候按张角算，近了以后按画面里装得下多少公里算
func altE(_ t: Float) -> Float { let th = tan(introFov(t)*PI/360), s = sizeE(t); return rE/(s*th) }
/// 起跳以后离开月面的高度，指数往上走
func riseM(_ t: Float) -> Float { exp(k1([(11.01,0),(11.25,0.85),(11.6,2.05),(12.0,3.75),(12.4,5.6),(12.8,7.3),(13.27,8.9),(13.9,10.6),(14.4,11.2)],t))-1 }
func cIntro(_ t: Float) -> Cam { let eye: Float = 1.60; var p = foot[0]; let hd = normalize(V3(dirE.x,0,dirE.z))
  for i in 0..<3 where t >= stepT[i] { p = t < stepT[i+1] ? hop(foot[i],foot[i+1],stepT[i+1]-stepT[i],t-stepT[i]) : foot[i+1] }
  if t > stepT[3] { let e = t-stepT[3], v = length(foot[3]-foot[2])/(stepT[3]-stepT[2]), h = riseM(min(t,14.4)); p = foot[3]+hd*(v*e+h*0.42)+V3(0,h,0) }
  func dip(_ c: Float,_ w0: Float,_ w1: Float,_ d: Float) -> Float { let q = (t-c)/(t < c ? w0 : w1); return d*exp(-q*q) }
  let br = (1-ss(5.2,5.8,t))*0.018*sin(t*2.1); p.y += eye+br-dip(stepT[0]-0.12,0.24,0.13,0.40)-dip(stepT[1]+0.05,0.07,0.17,0.50)-dip(stepT[2]+0.02,0.07,0.12,0.42)-dip(stepT[3]-0.04,0.13,0.09,0.66)
  // 看哪里：先看影子，抬头以后地球始终整颗留在画面里；落脚低一点头，起跳后往下带一眼坠远的坑，再抬回去对准
  let pit = k1([(0.5,-22),(1.8,-21),(2.40,-15),(3.05,5),(3.8,7.6),(5.0,7.2),(5.70,0.5),(6.3,3.5),(7.1,6.5),(7.85,2),(8.18,-1.5),(8.75,3),(9.45,4),(9.78,0),(10.35,3.5),(10.9,-1),(11.25,-3),(11.75,-8),(12.2,-6),(12.75,3.5),(13.2,10.6),(13.5,11.75),(14.2,11.75)],t)*PI/180
  let yaw = k1([(0.5,-47),(1.75,-43),(2.40,-17),(3.10,2.5),(4.4,4.2),(5.7,5.4),(7.0,3.5),(8.1,6.4),(9.0,7.5),(9.75,6),(10.4,4.8),(11.01,5.4),(12.0,6.6),(13.2,5.75),(13.5,5.71),(14.2,5.71)],t)*PI/180
  let ro = k1([(0.5,0.08),(2.6,0.02),(4.5,-0.02),(5.85,0.04),(6.9,-0.06),(8.1,0.03),(8.9,0.08),(9.7,-0.02),(10.4,-0.05),(11.01,0),(12.0,0.05),(13.2,0),(14.4,-0.22),(15.4,-0.30),(16.2,-0.12),(16.7,0)],t)
  let f = V3(-sin(yaw)*cos(pit),sin(pit),-cos(yaw)*cos(pit)); let r = normalize(cross(f,V3(0,1,0))), u0 = cross(r,f); return Cam(p: p,f: f,u: u0*cos(ro)+r*sin(ro),fov: introFov(t)) }
/// 扬尘：真空里没有烟，一粒一粒走抛物线，成扇面泼出去；大的几块会翻滚
func regolith(_ f: inout Fr,_ t: Float,_ t0: Float,_ c: V3,_ fw: V3,_ v: Float,_ sd: UInt64) { let e = t-t0; if e < 0 || e > 2.8 { return }; var g = RNG(sd); let side = normalize(cross(fw,V3(0,1,0))), sc: Float = v < 0.5 ? 0.30 : 1; var P: [Ins] = []
  for i in 0..<26 { let a = g.r(-2.3,2.3), q = pow(g.f(),0.7); let d = (fw*cos(a)+side*sin(a))*(v*(0.7+2.2*q))+V3(0,v*g.r(0.10,0.55),0); let p = c+(fw*cos(a)+side*sin(a))*0.25*sc+d*e+V3(0,-0.5*gMoon*e*e,0); let s = g.r(0.35,0.95)*(1+2.0*e)*(0.8+0.3*v)*sc; if p.y < c.y-0.5 { continue }; P.append(Ins(T4(p)*S4(V3(s,s*0.42,1)),V3(0.30,0.285,0.27)*g.r(0.5,1.2),0.085*ss(0,0.10,e)*ss(1.5,0.25,e),k: 21,y: Float(i)*0.73)) }; f.tra.append(("puff",P))
  for i in 0..<420 { let a = g.r(-2.5,2.5)*pow(g.f(),0.5), q = pow(g.f(),1.6), big = i < 9; let u = v*(1.0+3.6*q)*(big ? 0.6 : 1), el = g.r(0.25,0.95); let d = (fw*cos(a)+side*sin(a))*(u*cos(el))+V3(0,u*sin(el),0); let p = c+(fw*cos(a)+side*sin(a))*(0.28*sc*g.r(0.4,1.3))+d*e+V3(0,-0.5*gMoon*e*e,0); let s = (big ? g.r(0.05,0.15) : 0.007+0.022*pow(g.f(),3))*sc; let ax = normalize(V3(g.r(-1,1),1,g.r(-1,1))), sp = g.r(1,5), s0 = g.r(0,6), k = g.r(0.6,1.0); if p.y < moonH(p.x,p.z)-s*0.4 { continue }; f.add("stone",Ins(T4(p)*R4(e*sp+s0,ax)*S4(V3(s,s*k,s*0.9)),V3(0.15,0.145,0.14)*(0.8+0.5*k),0,k: big ? 42 : 0)) } }
/// 路边的石头：大小悬殊，都半埋在尘里
let moonRocks: [Ins] = { var g = RNG(4242); var o: [Ins] = []; for i in 0..<380 { let u = g.f(); let ax = mix(3.05,-7.2,u), z = mix(13,-74,u); let sd: Float = g.f() < 0.5 ? -1 : 1; let off = 1.2+16*pow(g.f(),1.7); let x = ax+sd*off, s = 0.04+0.10*g.f()+1.25*pow(g.f(),14)+(i < 7 ? g.r(0.5,1.1)*(off > 4 ? 1 : 0.3) : 0); if s > 0.5 && off < 3 { continue }; let zz = z+g.r(-2,2); if length(V2(x-2.35,zz-6.1)/V2(2.9,3.8)) < 1.0 { continue }; let h = moonH(x,zz); let b = V3(s*g.r(0.9,1.4),s*g.r(0.55,0.95),s*g.r(0.8,1.2)); o.append(Ins(T4(V3(x,h+b.y*g.r(0.02,0.16),zz))*R4(g.r(0,6.28),V3(0,1,0))*R4(g.r(-0.35,0.35),V3(1,0,0))*S4(b),V3(0.135,0.130,0.125)*g.r(0.85,1.25),0,k: 42)) }; return o }()
/// 我：镜头里看不见，只有影子。立着的一片剪影，正对太阳：高髻、簪子、垂袖、曳地的下摆，一条羽衣
func meShade(_ f: inout Fr,_ t: Float,_ eye: V3) { var air: Float = 0; for i in 0..<3 where t > stepT[i] && t < stepT[i+1] { air = sin((t-stepT[i])/(stepT[i+1]-stepT[i])*PI)*(i == 0 ? 0.75 : 0.9) }; if t >= stepT[3] { air = 1 }
  let sh = normalize(V3(sunE.x,0,sunE.z)), rt = cross(V3(0,1,0),sh); let M = M4(V4(rt,0),V4(0,1,0,0),V4(sh,0),V4(eye.x,eye.y-1.60,eye.z,1))
  func p(_ n: String,_ m: M4) { f.add("shade_"+n,Ins(M*m,V3(0,0,0))) }
  let sw = 0.03*sin(t*1.3); p("cyl",T4(V3(0,0.93,0))*S4(V3(0.36,0.86,0.24))); p("cone",T4(V3(sw,0,0))*S4(V3(0.70,1.30,0.40))); p("box",T4(V3(0,1.29,0))*S4(V3(0.38,0.10,0.2))); p("box",T4(V3(0,1.02,0))*S4(V3(0.40,0.26,0.30))) // 身、下摆、腰带
  p("cyl",T4(V3(0,1.40,0))*S4(V3(0.09,0.14,0.09))); p("sph",T4(V3(0,1.555,0))*S4(V3(0.185,0.235,0.20))); p("sph",T4(V3(-0.045,1.71,0))*S4(V3(0.20,0.15,0.17))); p("sph",T4(V3(-0.13,1.62,0))*S4(V3(0.13,0.16,0.14))); p("box",T4(V3(0.02,1.735,0))*R4(0.30,V3(0,0,1))*S4(V3(0.36,0.012,0.012))); p("sph",T4(V3(0.19,1.785,0))*S4(V3(0.035,0.035,0.03)))
  for s in [Float(-1),1] { let up = 0.10+0.85*air+0.04*sin(t*1.7+s); let A = T4(V3(s*0.17,1.30,0))*R4(s*(up-1.20),V3(0,0,1)); p("box",A*T4(V3(s*0.29,0,0))*S4(V3(0.58,0.085,0.09))); p("cloth",A*T4(V3(s*0.38,-0.30,0))*R4(-s*(0.10+0.40*air),V3(0,0,1))*S4(V3(0.36,0.62,0.05))) }
  f.add("shade_ribbon",Ins(M*T4(V3(-0.2,1.22,0.02))*R4(PI+0.35+0.2*air,V3(0,0,1))*S4(V3(1.5+0.5*air,0.12,0.4)),V3(0,0,0),0,k: 22,y: 0.30,z: 1)); let k = f.dyn["shade_ribbon"]!.count-1; f.dyn["shade_ribbon"]![k].ext.y = 1 }
func spaceSky(_ f: inout Fr) { f.hor = V3(0.0016,0.0018,0.0040); f.top = V3(0.0012,0.0014,0.0036); f.stars = 2; f.key = sunE; f.keyc = V3(1.0,0.955,0.89)*6.0; f.fog = V4(0,0,0,0); f.misc = V4(0,0,0.5,0) }
/// 地球放在镜头前面：a 是它离镜头的方向，alt 是离地高度；富士山偏开画面中心多少（弧度）
func earthAt(_ f: inout Fr,_ alt: Float,_ off: V2,_ roll: Float) { let D = rE+alt; f.earth = V4(f.cam.p+dirE*D,rE); let q = simd_quatf(angle: off.x,axis: upE)*simd_quatf(angle: off.y,axis: rightE)*simd_quatf(angle: roll,axis: dirE); f.eR = q.act(rightE); f.eU = q.act(upE); let n = ss(13.7,16.15,f.t); f.eL = normalize(rightE*(-0.80)+upE*mix(0.16,0.10,n)-dirE*mix(0.62,0.02,n)) }
func eyeOpen(_ t: Float) -> Float { // 第一下撑不住，又沉下去；第二下睁开；眨一下，才全睁开
  if t > 2.6 { return 1.3 }; let fl = 0.012*sin(t*31)*ss(0.5,0.7,t)*(1-ss(1.5,1.8,t)); return max(0,0.012*sin(t*9)*sin(t*9)*(1-ss(0.6,0.7,t))*ss(0.1,0.4,t)+0.34*ss(0.64,1.02,t)-0.20*ss(1.04,1.30,t)+0.52*ss(1.30,1.66,t)-0.70*ss(1.80,1.90,t)+1.34*ss(1.93,2.30,t)+fl) }
func sIntro(_ t: Float,_ f: inout Fr) { spaceSky(&f); f.near = 0.05; let p = f.cam.p; f.shR = 12
  let k = ss(11.5,15.6,t); earthAt(&f,altE(t),V2(mix(0.10,0,k)-0.004*(t-8)*(1-k),mix(-0.05,0,k)),mix(0.20,0.05,k))
  if t < 14.3 { f.moonOn = true; f.shine = 0.17; f.add("stone",moonRocks[0]); for r in moonRocks.dropFirst() { if t < 12.6 { f.add("stone",r) } }; meShade(&f,t,p); let fw = normalize(V3(dirE.x,0,dirE.z)); for (i,v) in [Float(0.9),0.95,1.25].enumerated() { regolith(&f,t,stepT[i+1]-(i == 2 ? 0.05 : 0),foot[i+1]+fw*(i == 2 ? 0.5 : 0.9),fw,v,UInt64(12+i)) } }
  f.ex = 1.12; f.ap = 0.030*(1-ss(0.8,2.2,t)); f.focus = 1.8+2.2*ss(0.8,2.2,t)
  // 16.17 撞进大气：云从中间扑上来，边上带着晚霞
  let en = t-hit8[6]; if en > -0.25 { var v: [Ins] = []; var g = RNG(33); let e = max(0,en+0.2), tr = 120*e+240*e*e; for i in 0..<150 { let a = g.r(0,6.283), r = 4+34*sqrt(g.f()); var z = g.r(10,210)-tr; if z < -6 { z += 210*ceil((-6-z)/210) }; let s = g.r(16,36); let warm = g.f(); v.append(Ins(T4(p+dirE*z+(rightE*cos(a)+upE*sin(a))*r)*S4(V3(s,s*0.72,1)),mix(mix(V3(0.30,0.36,0.62),V3(1.15,0.62,0.42),warm),V3(1.05,0.95,0.80),ss(0.25,0.53,en))*(0.45+0.6*g.f()),0.46*ss(-0.25,0.16,en)*ss(-6,14,z)*ss(220,120,z),k: 21,y: Float(i)*0.7)) }; f.tra.append(("puff",v))
    f.fade = V4(0.90,0.83,0.70,0.55*ss(0.28,0.53,en)) } }
/// 云下面的世界是一张纸。笔的快慢：浪带着人进来，富士顶正好压在重音上，月亮和竹子留足时间
func rawU(_ t: Float) -> Float { let m = inkMk; let f0 = m["富士"]!, f1 = m["松"]!; let k: [(Float,Float)] = [(17.44,0),(18.06,f0),(18.43,mix(f0,f1,0.44)),(18.74,f1),(18.92,m["町"]!),(19.16,m["鸟居"]!),(19.28,m["塔"]!),(19.43,m["狐"]!),(19.60,m["月"]!),(20.26,m["竹"]!),(20.67,1)]; if t <= k[0].0 { return 0 }; for i in 1..<k.count where t < k[i].0 { return mix(k[i-1].1,k[i].1,(t-k[i-1].0)/(k[i].0-k[i-1].0)) }; return 1 }
func drawU(_ t: Float) -> Float { t < 17.44 ? 0 : (rawU(t-0.05)+rawU(t-0.025)+rawU(t)*2+rawU(t+0.025)+rawU(min(20.7,t+0.05)))/6 }
func sPaper(_ t: Float,_ f: inout Fr) { let u = min(1,drawU(t)); let tip = inkAt(u), end = inkMain.last!; do { let q = inkAt(inkMk["富士"]!); f.mapk = V4(q.x-11.55,q.y+4.6,5.4,1-ss(17.45,18.30,t)) }; f.add("box",Ins(T4(V3(-50,0,-0.1))*S4(V3(1700,1300,0.16)),V3(0.90,0.835,0.72),0,k: 7)); let dk = V3(0.02,0.02,0.035)
  // 18.43 富士落墨：山体从峰顶往下洇开
  let e2 = t-18.38; if e2 > 0 { let q = inkAt(inkMk["富士"]!); let pk = V3(q.x-11.55,q.y+6.6,0); f.tra.append(("cloth",[Ins(T4(V3(pk.x,q.y+4,0.012))*S4(V3(18,8,1)),dk,0.96,k: 29,y: 1-exp(-e2*4.5),z: 3)])); var v: [Ins] = []; var g = RNG(52)
    for i in 0..<26 { let a = g.r(0.2,2.9), r = (1+pow(g.f(),1.3)*8)*(1-exp(-e2*12)); let s = g.r(0.25,1.5)/(1+r*0.2); v.append(Ins(T4(pk+V3(cos(a)*r,0.6+sin(a)*r*0.8,0.03))*S4(V3(s,s,1)),dk,0.85,k: 21,y: Float(i)+200)) }; f.tra.append(("puff",v)) }
  // 远山、江水、月晕：一层层淡墨洇出来；离得远的跟着镜头走得慢，纸上就有了前后
  do { let cx = cPaper(t).p.x; let blu = V3(0.050,0.062,0.105), sep = V3(0.075,0.062,0.060); func wash(_ x: Float,_ y: Float,_ w: Float,_ h: Float,_ t0: Float,_ sp: Float,_ par: Float,_ a: Float,_ c: V3,_ sd: Float,_ m: Float,_ z: Float) { let p = 1-exp(-max(0,t-t0)*sp); if p < 0.005 { return }; f.tra.append(("cloth",[Ins(T4(V3(x+(cx-x)*par,y,z))*S4(V3(w,h,1)),c,a,k: 29,y: p,z: m,bend: sd)])) }
    let fj = inkAt(inkMk["富士"]!), tw = inkAt(inkMk["町"]!), to = inkAt(inkMk["鸟居"]!), fo = inkAt(inkMk["狐"]!), mo = inkAt(inkMk["月"]!); let mc = V2(mo.x-6.2,mo.y+7.2)
    wash(fj.x-9,2.6,78,14,17.98,4.5,0.42,0.40,blu,0.13,4,0.004); wash(tw.x-4,7.2,84,16,18.50,4.6,0.36,0.44,blu,0.37,4,0.005); wash(to.x-16,8.6,96,19,18.86,4.6,0.28,0.46,blu,0.71,4,0.006); wash(tw.x-12,4.4,62,10,18.62,5.2,0.16,0.62,sep,0.55,4,0.008); wash(fo.x-22,4.6,70,11,19.10,5.2,0.14,0.60,sep,0.92,4,0.009)
    wash(fj.x+4,-3.6,64,6.5,17.72,4.6,0.05,0.62,blu,0.21,6,0.010); wash(tw.x-8,-3.9,72,7,18.50,4.6,0.05,0.55,blu,0.63,6,0.011); wash(mo.x-2,-3.9,70,7,19.24,4.6,0.05,0.55,blu,0.42,6,0.012)
    wash(mc.x,mc.y,46,40,19.80,5.0,0,0.80,blu,3.05,5,0.007)
    // 朱：鸟居上补两笔，全幅只有这一处红和地图上那一点呼应
    let r0 = to; for (k,(x,y,w,h,a)) in [(Float(-1.78),Float(4.26),Float(4.9),Float(0.40),Float(0.0)),(-1.70,2.98,3.7,0.24,0),(-0.56,1.95,4.1,0.34,1.571),(-3.11,1.95,4.1,0.34,1.571)].enumerated() { let p = min(1.08,max(0,(t-19.15-Float(k)*0.045)/0.16)); if p > 0 { f.tra.append(("cloth",[Ins(T4(V3(r0.x+x,r0.y+y,0.02))*R4(a,V3(0,0,1))*S4(V3(w,h,1)),V3(0.62,0.075,0.035),0.86,k: 29,y: p,z: 7,bend: Float(k)*0.21+0.1)])) } } }
  if u > 0 { for (i,s) in ink.enumerated() { let p = i == 0 ? u : (u+0.09*ss(20.44,20.80,t)-s.t0)/max(0.0001,(s.t1-s.t0)*2.5); if p <= 0 { continue }; f.tra.append(("ink\(i)",[Ins(T4(V3(0,0,0.03+0.0001*Float(i%7))),V3(0,0,fmod(Float(i)*0.377,1)),s.a,k: 20,y: min(1.05,p),z: s.len,bend: fmod(Float(i)*0.137,0.49))])) } }
  if u > 0 && u < 1 { f.tra.append(("puff",[Ins(T4(tip+V3(0,0,0.05))*S4(V3(1.0,1.0,1)),dk,0.9,k: 21,y: 3)])) }
  emberAt(&f,t,u,tip)
  // 第一滴墨
  let e = t-17.06; if e > 0 { var v: [Ins] = []; var g = RNG(41); let o = 1-exp(-e*11); f.tra.append(("cloth",[Ins(T4(V3(1.5,0,0.02))*S4(V3(40,40,1)),dk,0.96,k: 29,y: 8.5*o,z: 2)])); for i in 0..<44 { let a = g.r(0,6.283), r = (6+pow(g.f(),1.5)*20)*o; let s = g.r(0.4,2.8)/(1+r*0.08); v.append(Ins(T4(V3(1.5+cos(a)*r,sin(a)*r*0.75,0.03))*S4(V3(s,s,1)),dk,0.85,k: 21,y: Float(i))) }; f.tra.append(("puff",v)) }
  // 竹子画到底，墨从根上洇出一片地
  let e3 = t-20.62; if e3 > 0 { f.tra.append(("cloth",[Ins(T4(V3(end.x+0.2,end.y+0.10,0.045))*S4(V3(110,60,1)),V3(0.022,0.018,0.016),0.97,k: 29,y: 40*(1-exp(-e3*3.6)),z: 1)])) }
  // 还在云里：从中心往四周掠过
  if t < 18.6 { let cz = cPaper(t).p; var v: [Ins] = []; var g = RNG(35); for i in 0..<64 { let a = g.r(0,6.283), r = 10+60*sqrt(g.f()), z = g.r(42,205); let s = g.r(34,78); let nr = ss(2,22,cz.z-z); if nr <= 0 { continue }; let ax = mix(cz.x-6,cz.x,0.5); v.append(Ins(T4(V3(ax+cos(a)*r*1.4,3+(cz.y-3)*z/cz.z+sin(a)*r,z))*S4(V3(s,s*0.65,1)),mix(V3(0.95,0.80,0.72),V3(1.30,1.18,1.0),g.f()),0.40*nr,k: 21,y: Float(i)*0.7)) }; f.tra.append(("puff",v)) }
  f.key = normalize(V3(0.55,0.45,0.62)); f.keyc = V3(1.55,1.38,1.10); f.top = V3(0.40,0.36,0.36); f.hor = V3(0.30,0.26,0.22); f.fog = V4(0,0,0,0); f.shR = 16; f.near = 0.02; f.bloom = 0.15; f.misc = V4(0,0,0.55,0); f.fade = V4(0.90,0.86,0.78,0.42*(1-ss(swB,16.92,t))); _ = 0 }
/// 镜头自己的路：笔尖怎么拐都不跟，只跟它大致走到哪儿。前后对称地抹平（横 0.27 秒、竖 0.42 秒），所以不会落后，也不会一帧快一帧慢
nonisolated(unsafe) var pPath: [V2] = []
func pTrack(_ t: Float) -> V2 { if pPath.isEmpty { let N = 1440; let raw = (0..<N).map { i -> V3 in inkAt(min(1,drawU(16+Float(i)/240))) }; func sm(_ v: [Float],_ sg: Float) -> [Float] { let r = Int(sg*240*3); let w = (-r...r).map { exp(-0.5*pow(Float($0)/(sg*240),2)) }; let n = w.reduce(0,+); return (0..<N).map { i in var a: Float = 0; for k in -r...r { a += w[k+r]*v[min(max(i+k,0),N-1)] }; return a/n } }; let x = sm(raw.map { $0.x },0.27), y = sm(raw.map { $0.y },0.42); pPath = (0..<N).map { V2(x[$0],y[$0]) } }
  let q = min(max((t-16)*240,0),Float(pPath.count-2)); let i = Int(q); return pPath[i]+(pPath[i+1]-pPath[i])*(q-Float(i)) }
func cPaper(_ t: Float) -> Cam { let end = inkMain.last!, bx = end.x; let fov = k1([(16.6,86),(17.4,70),(18.43,60),(20.2,56),(20.7,62),(21.4,74)],t); // 先直直地掉下来，跟着笔尖走（笔尖在左三分之一），再顺着竹子一头坠到根上
  let z = 21-1.6*s5((t-17.8)/1.4)+176*exp(-max(0,t-swB)/0.30); let hw = z*tan(fov*PI/360)*1.778; let tk = pTrack(t); let tx = tk.x, ty = tk.y
  let fol0 = V3(tx+hw*0.20*s5((t-17.4)/1.1)+4*(1-s5((t-17.0)/1.0)),3.4+ty*0.22+26*exp(-max(0,t-swB)/0.30),z); let fj = inkAt(inkMk["富士"]!), kf = s5((t-16.95)/1.15); let fol = mix(V3(fj.x-11.55,fj.y+4.6,z),fol0,kf); let fl = mix(V3(fj.x-11.55,fj.y+4.6,0),V3(fol0.x-1.2,3.0+ty*0.26,0),kf)
  let q = s5((t-20.06)/0.62); let dv = spl([(20.0,V3(bx+9,8,25)),(20.35,V3(bx+5.5,6.6,18)),(20.69,V3(bx+2.0,3.6,10.5)),(21.0,V3(bx+0.8,-0.2,5.6)),(21.2,V3(bx+0.25,end.y+1.6,2.6)),(21.345,V3(bx+0.05,end.y-0.9,0.55)),(21.6,V3(bx+0.05,end.y-1.0,0.5))],t); let dl = V3(bx+0.25,mix(2.6,end.y-0.4,ss(20.25,20.95,t)),0)
  let ro = k1([(16.6,0.0),(17.4,0.07),(18.5,-0.02),(19.8,-0.02),(20.65,0.03),(21.3,0)],t); return Cam(mix(fol,dv,q),mix(fl,dl,q),fov,ro) }

/// 笔尖就是我们自己：冲进大气时烧起来的那团火，往后收成一条细线，拖着七色的尾巴画完这一笔；最后一竖又烧亮，直直地坠下去
func emberAt(_ f: inout Fr,_ t: Float,_ u: Float,_ tip: V3) { let on = ss(16.95,17.30,t); if on < 0.01 { return }; let hot = 0.42+0.58*exp(-max(0,t-17.4)*1.1)+0.9*ss(19.75,20.5,t); let c = cPaper(t); var v: [Ins] = []
  // 第一笔还没落下：火从画面四边收进来，收到落笔的地方
  let p0 = u > 0 ? tip : inkAt(0); let q = V3(p0.x,p0.y,0.30); let gather = 1-ss(16.95,17.55,t); let z = max(0.5,c.p.z)
  func dot3(_ p: V3,_ r: Float,_ k: V3,_ a: Float) { if a > 0.004 { v.append(Ins(T4(p)*S4(V3(r,r,1)),k,a,k: 21,y: p.x*0.3,z: 1)) } }
  // 尾巴：沿着刚走过的笔道往回取，颜色从白金到橙、粉、青
  if u > 0 { for i in 0..<46 { let b = Float(i)/46; let w = drawU(t-0.36*b); if w <= 0 { break }; let p = inkAt(min(1,w)); let k = i == 0 ? V3(1.0,0.90,0.62) : mix(V3(1.0,0.72,0.30),hueC(0.02+b*0.75),ss(0.05,0.5,b)); dot3(V3(p.x,p.y+0.05*sin(b*9+t*6)*b,0.26-0.10*b),(0.95*(1-b)+0.14)*(0.75+0.35*hot),k,0.34*hot*pow(1-b,1.5)*on) }
    dot3(q,1.5+1.4*hot,V3(1.0,0.62,0.28),0.32*hot*on); dot3(q,0.62,V3(1.0,0.94,0.78),0.95*on) }
  if gather > 0 { for i in 0..<30 { let h = hash2(i,811), h2 = hash2(i,812); let a = h*2*PI+0.6*gather, r = (2.5+z*0.75*pow(gather,1.6))*(0.6+0.7*h2); for j in 0..<5 { let b = Float(j)/5; let rr = r*(1+0.16*b); dot3(q+V3(cos(a+0.10*b)*rr*1.5,sin(a+0.10*b)*rr,0.3),(0.4+z*0.035)*(1-0.6*b),hueC(h+0.1*b),0.17*on*(1-b)*ss(0,0.25,gather)) } } }
  f.tra.append(("puff+",v)) }
