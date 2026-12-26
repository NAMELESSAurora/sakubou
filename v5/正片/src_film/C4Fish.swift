import Foundation
import simd
// ───────── 萨卡班甲鱼：ヤチヨ 的坐骑，灰色，五米多长。头朝 +x ─────────
func sacKit() { let g0 = V3(0.225,0.235,0.265), g1 = V3(0.47,0.485,0.52)
  func prof(_ x: Float) -> (Float,Float) { // 半高、半宽
    let u = (x+1.75)/4.35; if u < 0 || u > 1 { return (0,0) }; let nose = pow(max(0,1-pow(max(0,(u-0.56)/0.44),2.7)),0.5), back = pow(ss(-0.12,0.60,u),0.95); return (0.86*nose*back+0.02,1.12*nose*back+0.02) }
  vP("@sac",V3(-1.8,-1.1,-1.3),V3(2.8,1.1,1.3),0) { p in
    for sd in [Float(-1),1] { let c = V3(2.08,0.23,sd*0.60); let d = p-c, r = length(d); if r < 0.265 { let n = d/max(r,1e-4); let k = dot(n,normalize(V3(1,0.02,sd*0.42))); if r < 0.17 { return vx(g0) }; return k > 0.86 ? vx(V3(0.012,0.012,0.018)) : k > 0.36 ? vx(V3(0.86,0.87,0.88)) : k > 0.16 ? vx(V3(0.03,0.03,0.04)) : vx(g0*0.9) } }
    let (hy,hz) = prof(p.x); if hy < 0.03 { return 0 }; let y = p.y+0.05*ss(0,1,(p.x+1.75)/4.35), z = p.z; let ey = y < 0 ? hy*0.82 : hy; let q = pow(abs(y)/ey,2.25)+pow(abs(z)/hz,2.25); if q > 1 { return 0 }; if q < 0.62 && p.x < 2.0 { return q < 0.40 ? 0 : vx(g0*0.5) }
    // 倒三角的嘴、两粒鼻孔，都在正脸上
    if p.x > 1.9 { let my = p.y+0.06; if my < 0 && my > -0.30 && abs(z) < 0.27*(1+my/0.30) { return vx(V3(0.045,0.040,0.050)) }; if abs(p.y-0.20) < 0.036 && abs(abs(z)-0.115) < 0.036 { return vx(V3(0.06,0.06,0.07)) } }
    let up = ss(-0.35,0.45,y/hy); var c = mix(g1,g0,up)*(0.92+0.16*vn3(p*2.3)); 
    // 头甲到这里为止，沿边一道浅色的棱；后身是斜着的长鳞，线很细
    let ed: Float = 0.20-0.34*pow(abs(y)/hy,1.6); if p.x > ed { if p.x < ed+0.11 { c *= 1.35 } else if abs(p.x-ed-0.15) < 0.035 { c *= 0.55 }; let sy = y-0.02-0.10*(p.x-0.4); if abs(sy) < 0.034 && p.x < 1.62 && abs(z) > hz*0.5 { c *= 0.52 } }
    else { let a = atan2(y,abs(z)); let row = fr1((p.x+a*0.38)/0.46); if row < 0.10 { c *= 0.66 }; if abs(y) < 0.05 { c *= 0.72 } }
    return vx(c) }
  vP("@sact",V3(-1.75,-0.95,-0.35),V3(0.15,0.95,0.35),0) { p in // 尾：细下去的一截，末端一把圆扇
    let d = V2(p.x+1.02,p.y); let r = length(d); let an = atan2(d.y,-d.x); if r < 0.70 && abs(p.z) < 0.075 { let ray = nr(an*11/PI); return vx(mix(g1,g0,ss(0.1,0.68,r))*(ray < 0.13 ? 0.60 : 1)*(r > 0.62 ? 1.25 : 1)) }
    let u = (p.x+1.15)/1.25; if u > 0 && u < 1 { let hy = 0.11+0.155*u*u, hz = 0.09+0.20*u*u; if pow(p.y/hy,2)+pow(p.z/hz,2) < 1 { return vx(g0*1.15) } }; return 0 } }
/// 游：身子慢慢起伏，尾巴晚半拍摆
func sacAt(_ f: inout Fr,_ M: M4,_ t: Float) { let b = M*T4(V3(0,0.10*sin(t*1.3),0))*YR(0.05*sin(t*2.2))*R4(0.035*sin(t*1.3+0.6),V3(0,0,1)); f.add("@sac",vin(b)); f.add("@sact",vin(b*T4(V3(-1.55,0.02,0))*YR(0.34*sin(t*2.2-1.1)))) }
func openView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t), u = fr1(t); let tt = t*0.6+3; f.t = tt; glyKeys = glyP.keys.sorted(); (f.vs,f.vm) = ruler(t,CS,[]); let O = plO; func Q(_ x: Float,_ y: Float,_ z: Float) -> V3 { O+V3(x,y,z) }; var v: [Ins] = []
  if i == 0 { // 光顺着根钻进地里，笋把路面顶开
    f.cam = Cam(Q(-3.3+u*0.2,0.95,6.4),Q(0.75,2.0,0),52); for x in -4..<5 { for z in -7..<3 { let c = Q(Float(x)*8,0,Float(z)*8); f.add("@pla\(z == 0 ? 1 : abs(x*3+z*5)%3 == 1 ? 0 : 2)",vin(T4(c))) } }
    let P0 = V3(4.2,0,-4.5); poleAt(&f,tt,O+P0,0.6,false,0.05,1.1); for (p,h) in plN where length(p-P0) > 5 { poleAt(&f,tt,O+p,h*4,false,h,0.7) }
    f.add("@w_sh",vin(T4(Q(0,-1.05,0))*YR(0.7)*S4(V3(repeating: 0.44)),V3(1,1,1),0.42)); for k in 0..<9 { let a = Float(k)/9*2*PI+0.2+0.2*(hash2(k,95)-0.5); let r: Float = 1.95+0.45*hash2(k,96); f.add("@lgc\(k)",vin(T4(Q(r*cos(a),0.10+0.16*hash2(k,97),r*sin(a)))*YR(-a+0.5*(hash2(k,94)-0.5))*R4(-(0.16+0.34*hash2(k,98)),V3(0,0,1))*R4(0.3*(hash2(k,93)-0.5),V3(1,0,0)))) }
    // 裂缝里的光：从笋脚往外爬，越远越细
    for k in 0..<11 { let a = Float(k)/11*2*PI+0.35*hash2(k,99); let L = 2.4+4.2*hash2(k,100); let pts = (0...40).map { i -> V3 in let q = Float(i)/40; let b = a+0.55*(vn(V2(q*4+Float(k)*3,1))-0.5)*2*q; let r = 0.62+L*q; return Q(r*cos(b),0.06,r*sin(b)) }; silk(f,&v,pts,{ q in 0.16*(1-q)+0.015 },{ q in 1.5*(1-q)*(0.7+0.3*sin(q*13-tt*6+Float(k))) },{ q in mix(V3(1.0,0.84,0.50),hueC(Float(k)*0.09+q*0.35),ss(0,0.35,q)) }); f.lamps.append(lmp(Q(1.0*cos(a),0.12,1.0*sin(a)),0.10,mix(V3(1.0,0.74,0.40),hueC(Float(k)*0.09),0.5),16)) }
    puf(&v,Q(0,0.25,0),2.6,V3(1.0,0.72,0.42),0.15,2)
    for k in 0..<150 { let h = hash2(k,101), h2 = hash2(k,102), h3 = hash2(k,103); let w = fr1(h+tt*0.2); let a = h2*2*PI; let r = 0.75+1.7*w; glyBill(&f,k,Q(r*cos(a),4.4*w*(1-0.35*w)*(0.5+h3),r*sin(a)),0.085*(0.6+0.7*h3)*(1-0.5*w),mix(V3(1.0,0.76,0.38),hueC(h2+0.1),0.55),1.4*(1-w)) }
    for k in 0..<12 { let h = hash2(k,104), h2 = hash2(k,105), h3 = hash2(k,106); let a = h*2*PI, r = 1.0+1.6*h2; f.add("@lgb",vin(T4(Q(r*cos(a),0.2+1.5*h3*(1-abs(h2-0.4)),r*sin(a)))*R4(h3*5,normalize(V3(h,h2,h3)+V3(0.1,0.1,0.1)))*S4(V3(0.16+0.20*h2,0.045,0.10+0.16*h)))) }
    f.lamps.append(lmp(Q(-2.6,3.0,3.6),0.5,V3(0.62,0.74,1.0),70)); f.lamps.append(lmp(Q(2.6,1.6,2.8),0.4,V3(1.0,0.56,0.72),34))
    f.focus = length(f.cam.p-Q(0,1.6,0)); f.ap = apPx(3.4,f.focus,f.cam.fov); f.moon = V4(normalize(V3(0.32,0.42,-0.85)),0.0001); f.key = normalize(V3(0.32,0.55,-0.75)); f.keyc = V3(0.50,0.72,1.0); f.top = V3(0.0040,0.020,0.048); f.hor = V3(0.016,0.060,0.105); f.fog = V4(0.018,0.10,8,0); e.range = 26; e.cell = 2.2; e.wet = V4(1.7,0,0,0); e.keyK = 1.1
  } else { // 登录鸟居：无边的静水、灯笼、一道青色的水幕
    let G = V3(0,-1.15,0); let C = [Cam(G+V3(-31+u,2.6,5),G+V3(0,6.6,-0.4),50),Cam(G+V3(-12.5+u*0.5,2.1,1.6),G+V3(0,5.1,-0.3),64),Cam(G+V3(-60+u,10,-22),G+V3(0,8.5,2),44),Cam(G+V3(-15,3.2,9),G+V3(-5,3.4,4.6),48)]; f.cam = C[min(i-1,3)]; f.add("@lg_t",vin(T4(G)*YR(PI/2)))
    for k in 0..<760 { let h = hash2(k,111), h2 = hash2(k,112), h3 = hash2(k,113); let r = 11+pow(h,1.55)*620; let a = h2*2*PI; let p = V3(r*cos(a),-1.15,r*sin(a)); if abs(p.z) < 6.8 && abs(p.x) < 5 || length(p-f.cam.p) < 9 { continue }; let fl: Float = 0.035*sin(tt*1.1+h3*20); f.add("@tro",vin(T4(p+V3(0,fl,0))*YR(h3*6.28+0.05*sin(tt*0.4+h*9))*R4(0.05*sin(tt*0.9+h*30),V3(1,0,0))*S4(V3(repeating: 0.55)),V3(1,1,1),0.62)); if r < 70 { f.lamps.append(lmp(p+V3(0,0.45,0),0.14,V3(1.0,0.80,0.50),9)) } }
    // 水幕：一根根竖着的光丝，缓缓地飘；碰到的地方推开几圈，圈到边上就断
    let tl = V3(0.05,0.92,0.74), t2 = V3(0.14,0.66,0.95); let c0 = V2(3.9,0.75)
    func W(_ y: Float,_ z: Float) -> V3 { let d = length(V2(y-c0.x,z-c0.y)); return G+V3(0.16*sin(d*2.6-tt*3.2)*exp(-d*0.35)+0.10*sin(z*1.3+tt*0.8)*sin(y*0.5+tt*0.5),y,z) }
    for k in 0..<74 { let h = hash2(k,121), h2 = hash2(k,122); let z0 = -4.28+8.56*(Float(k)+h)/74; let top = 9.30-0.2*h2; silk(f,&v,(0...26).map { i in let y = top*Float(i)/26; return W(y,min(4.3,max(-4.3,z0+0.10*sin(y*0.8+tt*0.9+h*9)*(1-Float(i)/26)))) },{ _ in 0.22+0.42*h2 },{ q in (0.13+0.34*pow(h,3))*(0.60+0.40*sin(q*7+tt*2.2+h*30))*(1.15-0.35*q) },{ q in mix(tl,t2,h*0.8+0.2*q) },0.05) }
    puf(&v,G+V3(0.3,4.4,0),6.4,tl,0.27,2); puf(&v,W(c0.x,c0.y),1.9,V3(0.55,1,0.90),0.16,3)
    for q in 0..<4 { let ph = fr1(tt*0.22+Float(q)*0.25); let R = 0.35+3.9*ph; silk(f,&v,(0...110).map { i in let a = Float(i)/110*2*PI; return W(max(0.02,min(9.3,c0.x+R*sin(a))),min(4.35,max(-4.35,c0.y+R*cos(a)*0.94)))+V3(-0.04,0,0) },{ _ in 0.10 },{ u in let a = u*2*PI; let y = c0.x+R*sin(a), z = c0.y+R*cos(a)*0.94; let ins: Float = y > 0.1 && y < 9.1 && abs(z) < 4.2 ? 1 : 0; return ins*0.75*pow(1-ph,1.5)*ss(0,0.1,ph)*ss(0.30,0.66,vn(V2(3*cos(a)+Float(q)*7+9,3*sin(a)+tt*0.4+9))) },{ _ in V3(0.30,1,0.84) },0.2) }
    for k in 0..<190 { let h = hash2(k,131), h2 = hash2(k,132), h3 = hash2(k,133); let w = fr1(h+tt*0.10); let z = (h2-0.5)*8.2; glyBill(&f,k,G+V3(0.4+4.5*w*h3-0.8,0.3+8.8*fr1(h3+tt*0.05*(0.5+h)),z*(1+0.35*w)),0.10+0.11*h3,mix(tl,V3(0.55,1.0,0.88),h),1.0*(1-w)) }
    for y in [Float(1.2),3.8,6.4,8.6] { for z in [Float(-2.4),2.4] { f.lamps.append(lmp(G+V3(-0.5,y,z),0.5,tl,150)) } }; f.lamps.append(lmp(G+V3(-10,9,-10),0.8,V3(1.0,0.66,0.46),620)); f.lamps.append(lmp(G+V3(-10,9,10),0.8,V3(1.0,0.56,0.46),480))
    // 坐骑在门边候着
    let yw: Float = i < 4 ? PI*1.0 : PI*(0.86+0.12*Float(i-4)); let sp = i < 4 ? G+V3(-16,2.3,9.2) : G+V3(-6.5,2.25,7.4)
    _ = yw; let c2 = f.cam.p-sp; let face = atan2(c2.x,c2.z)+(i < 4 ? 0.22 : 0.38-0.30*Float(i-4)-0.25*u); let bob = V3(0,0.14*sin(tt*1.1),0); f.holoAdd("h_sac",T4(sp+bob-V3(0,1.75,0))*YR(face)*R4(0.03*sin(tt*1.1+0.6),V3(0,0,1)),3.5,tt,gain: 1.0,col: V3(0.42,0.80,1.0),wy: -1.15,dot: 1.7); f.lamps.append(lmp(sp+V3(0,-0.6,0),0.6,V3(0.62,0.80,1.0),90))
    f.focus = i == 4 ? 9 : length(f.cam.p-(G+V3(0,4,0))); f.ap = apPx(2.0,f.focus,f.cam.fov); f.moon = V4(normalize(V3(0.90,0.36,-0.42)),0.058); f.key = normalize(V3(0.90,0.5,-0.42)); f.keyc = V3(0.60,0.74,1.0); f.top = V3(0.0022,0.0100,0.0270); f.hor = V3(0.012,0.040,0.080); f.fog = V4(0.0011,0.006,46,-4); e.range = 60; e.cell = 12; e.keyK = 1.5; e.wA = V4(1,-1.15,0.05,0.045); e.wA2 = V4(0.55,2.8,1.6,0); WSP = 14; e.wabs = V4(0.30,0.10,0.075,1.2); e.cloud = [V4(158,44,0.0072,1),V4(0.27,0.40,0.62,0),V4(0,1.5,0,2)]; e.c3 = V4(142,1,0.17,3.4) }
  f.tra.append(("puff+",v)); openEnv(&f,&e); return (f,e) }
