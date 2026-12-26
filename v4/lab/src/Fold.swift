import Foundation
import simd
// 折城：纸会卷也会折。城里的一切都按原来的 x 贴在纸的弧线上，曲率由 k(x) 给出；锚点 xc 处纸保持水平
struct Bend { var x0: Float = -1330, dx: Float = 4; var P: [V3] = [], A: [Float] = []
  init(_ xc: Float,_ k: (Float) -> Float) { let n = Int(2660/dx)+1; P = [V3](repeating: .zero, count: n); A = [Float](repeating: 0, count: n); let c = Int((xc-x0)/dx); P[c] = V3(x0+Float(c)*dx,0,0)
    for i in stride(from: c+1, to: n, by: 1) { let x = x0+Float(i)*dx-dx/2; let a = A[i-1]+k(x)*dx; let m = (a+A[i-1])/2; A[i] = a; P[i] = P[i-1]+V3(cos(m),sin(m),0)*dx }
    for i in stride(from: c-1, through: 0, by: -1) { let x = x0+Float(i)*dx+dx/2; let a = A[i+1]-k(x)*dx; let m = (a+A[i+1])/2; A[i] = a; P[i] = P[i+1]-V3(cos(m),sin(m),0)*dx } }
  func at(_ x: Float) -> (V3,Float) { let f = min(max((x-x0)/dx,0),Float(P.count-1)-0.001); let i = Int(f), u = f-Float(i); return (P[i]+(P[i+1]-P[i])*u,A[i]+(A[i+1]-A[i])*u) }
  /// 把原来平铺坐标里的刚体搬到弯过的纸上
  func xf(_ x: Float) -> M4 { let (p,a) = at(x); return T4(p)*R4(a,V3(0,0,1))*T4(V3(-x,0,0)) }
  func pt(_ q: V3) -> V3 { let v = xf(q.x)*SIMD4(q,1); return V3(v.x,v.y,v.z) }
}
func bendCity(_ S: Stage,_ f: inout FrameState,_ b: Bend) { for n in ["sheet","river","grow"] { for (k,i) in (S.ix[n] ?? []).enumerated() { let x = f.insts[i].xf.columns.3.x; if f.insts[i].xf.columns.3.y < -5000 { continue }; f.insts[i].xf = b.xf(x)*f.insts[i].xf; if n == "river" && S.fv[n]![k].z > 0.5 { f.insts[i].tint.y = (b.at(x+6).1-b.at(x-6).1)/12 } } } }
func hideIx(_ S: Stage,_ f: inout FrameState,_ names: [String]) { for n in names { for i in S.ix[n] ?? [] { f.insts[i].xf = T4(V3(0,-9000,0)) } } }
/// 由高度的变化率给出的纸：沿纸走一步，升 d 步，角度取反正弦，这样浪过之后纸正好落回原处
extension Bend { init(rise d: (Float) -> Float) { let n = Int(2660/dx)+1; P = [V3](repeating: V3(x0,0,0), count: n); A = [Float](repeating: 0, count: n); func th(_ x: Float) -> Float { asin(min(0.965,max(-0.965,d(x)))) }; A[0] = th(x0); for i in 1..<n { let a = th(x0+Float(i)*dx); A[i] = a; let m = (a+A[i-1])/2; P[i] = P[i-1]+V3(cos(m),sin(m),0)*dx } } }
/// 一道浪：c 浪头位置，h 高，wf 前坡宽，wb 后坡宽
func wave(_ x: Float,_ c: Float,_ h: Float,_ wf: Float,_ wb: Float) -> Float { let q = x-c, w = q > 0 ? wf : wb; return -2*q/(w*w)*h*exp(-q*q/(w*w)) }
/// 抖落的金箔和花瓣
func goldLeaf(_ S: Stage) { let m = Mesh(); m.box(.zero,V3(1,0.10,1),.glow); S.voxSz["haku"] = 0.10; let p = S.proto("haku", m); var g = RNG(905); for k in 0..<1500 { let x = -330+1560*pow(g.f(),1.35), z = g.r(-560,560); let gold = k%5 < 3; let i = S.put(p, T4(V3(0,-9000,0)), 0, tint: gold ? V3(1.0,0.66,0.20) : V3(1.0,0.42,0.68), seed: g.f(), on: gold ? 1.25 : 0.80, tag: -9); S.reg("haku",i,SIMD4(x,z,g.f(),g.f())) } }
/// 抖开：一记重拍把纸猛地一抖，浪托起镜头窜向远处，城在浪后面弹出来；两小节后卷轴滚到头，纸绷直，余波落在小节线上
let shakeV: Float = 1120/(2*BAR)
func shakeOpen(_ S: Stage,_ f: inout FrameState,_ t: Float,_ u: Float) { let c0: Float = -190+shakeV*t; let X = min(1290,170+shakeV*t); setRoll(S,&f,X,1,moon: 0,lead: 260,gx: c0-40)
  let H: Float = 170*ss(-0.15,0.15,t)*(1-ss(1130,1400,c0)); let tb = t-3.05, c1 = 1330-470*tb, h1: Float = 72*ss(0,0.4,tb)*(1-ss(2.0,4.6,tb)); func echo(_ b: Float,_ h: Float) -> (Float,Float) { let q = t-b*BAR; return (-1330+560*q,h*ss(0,0.6,q)*(1-ss(2.4,4.4,q))) }; let e2 = echo(4,34); let h2: Float = 62*ss(0.55,1.1,t)*(1-ss(900,1300,c0-470))
  let b = Bend(rise: { x in wave(x,c0,H,152,215)+wave(x,c0-470,h2,150,170)+wave(x,c1,h1,190,190)+wave(x,e2.0,e2.1,200,200) })
  bendCity(S,&f,b); let kick: Float = 105*max(0,sin(min(1,max(0,(t-3.0)/0.68)) * .pi)); let rp = b.at(X); for i in (S.ix["roller"] ?? [])+(S.ix["mcap"] ?? []) { f.insts[i].xf = T4(V3(rp.0.x-X,rp.0.y+kick,0))*f.insts[i].xf }
  let ride = b.pt(V3(-70,26,24)); let path = Spline(k: [(0,V3(-140,190,150)),(0.16,V3(-330,262,330)),(0.36,V3(-560,262,300)),(0.66,V3(-900,252,-40)),(1.0,V3(-1240,372,-300))]); let q = clamp((t-0.45)/11.55); let far = path.at(glide(q,0.16)); let lift: Float = 0.35*max(0,b.pt(V3(far.x,0,0)).y); f.cam = lin(ride,far+V3(0,lift,0),ss(0.35,1.35,t))
  let chase = V3(min(c0+260,1000),60,-120); f.look = lin(lin(V3(900,-40,0),chase,ss(0.3,1.5,t)),V3(240,92,-150),ss(3.4,11,t)); f.fov = mix(mix(74,60,ss(0.4,2.4,t)),50,ss(4,10,t)); f.ci1.x = mix(0.5,3.0,ss(4,11,t))
  for (k,i) in (S.ix["haku"] ?? []).enumerated() { let v = S.fv["haku"]![k]; let ti = (v.x+190)/shakeV+0.05*v.z; let q = t-ti; let life = 3.4+3.6*v.w; if q < 0 || q > life { continue }; let vy = 70+190*v.z, vx = 60+230*v.w, dr: Float = 0.9; let k1 = (1-exp(-dr*q))/dr; let p = V3(v.x+vx*k1,150+vy*k1-13*q*q+7*sin(q*2.1+v.z*20),v.y+60*(v.w-0.5)*q+16*sin(q*1.3+v.w*30)); if p.y < 3 { continue }; let sz = (1.7+2.9*v.w)*ss(0,0.12,q)*(1-ss(life-0.8,life,q))*ss(24,110,length(p-f.cam)); f.insts[i].xf = T4(p)*M4(simd_quatf(angle: q*(2.2+4*v.z)+v.w*6,axis: normalize(V3(v.z-0.5,0.55,v.w-0.5))))*S4(V3(sz,sz,sz*0.8)) } }
/// 游城的末尾，地平线先悄悄翘起来
func curl(_ xc: Float,_ e: Float,_ flat: Float) -> Bend { let R: Float = 398; return Bend(xc) { x in let d = abs(x-xc)-flat*(x > xc ? 1 : 1.5); return d < 0 ? 0 : e/R*ss(0,120,d+120*e) } }
/// 岸灯照亮船边的水和樱
func shoreLights(_ f: inout FrameState,_ x: Float,_ k0: Float) { if k0 <= 0 { return }; for q in [Float(-1),1] { for k in 0..<4 { let x1 = (floor(x/62)+Float(k)+0.5)*62; f.extra.append(Light(p: V3(x1,7,tide(x1)+q*60),r: 2.4,color: V3(1.0,0.52,0.24)*34*k0)) } } }
/// 卷起：镜头跟着翻起来的地平线仰上去；转身时城还差一道口子，看着它合成一圈，把满月圈在中间；合拢落在第三小节线上，然后飞过去
func rollUp(_ S: Stage,_ f: inout FrameState,_ t: Float,_ u: Float) { setRoll(S,&f,1290,1,moon: 1.25,gx: 1950); hideIx(S,&f,["roller","skoi","fujiS","kemuri"]); shoreLights(&f,-640,1-ss(0.02,0.22,u)); let xc: Float = -640, R: Float = 398
  let cl = ss(0.47,0.76,u); let e: Float = 0.10+0.62*ss(0,0.60,u)+0.28*pow(cl,1.4); bendCity(S,&f,curl(xc,e,mix(420,0,ss(0,0.52,u)))); let hub = min(R/max(e,0.05),760)
  let s1 = ss(0.28,0.56,u), go = ss(0.68,1.0,u); f.cam = V3(xc,mix(7,hub,s1),mix(tide(xc)+2,-300,go)+330*s1*(1-go)); let y = s1*1.5708-atan((tide(-420)-tide(xc))/(-420-xc))*(1-ss(0,0.4,u)), p = mix(0.10,0.98,ss(0.0,0.34,u))*(1-s1)
  f.look = f.cam+V3(cos(p)*cos(y),sin(p)-0.055/0.667*2*rollR/(rollW/2-300)*go,-cos(p)*sin(y))*100; f.fov = mix(mix(64,82,ss(0,0.4,u)),60,ss(0.62,1,u)); f.ci1.x = mix(1.2,1.0,ss(0,0.3,u))
  // 前景的大鸟居让一让：镜头升过它以后缩小，不伸进筒口；翻过头顶的街区窗子更亮
  let wk: Float = 1+1.5*ss(0.06,0.45,u), tk = mix(1,0.46,ss(0.16,0.50,u)); for (k,i) in (S.ix["grow"] ?? []).enumerated() { let v = S.fv["grow"]![k]; if v.x == -420, S.protos[f.insts[i].proto].name == "mega" { f.insts[i].xf = f.insts[i].xf*S4(V3(tk,tk,tk)) } else { f.insts[i].on *= wk } }
  for (k,i) in (S.ix["mcap"] ?? []).enumerated() { let s = S.fv["mcap"]![k].z; f.insts[i].xf = s > 0 ? T4(V3(0,-9000,0)) : T4(V3(xc,hub,s*(rollW/2+1))) }
  let lk = ss(0.02,0.40,u); f.extra.append(Light(p: V3(xc,hub,-690),r: 120,color: V3(1.0,0.80,0.60)*5*lk,phase: 99)); f.extra.append(Light(p: V3(xc,hub*0.9,420),r: 120,color: V3(0.50,0.54,1.0)*13*lk,phase: 99)) }
