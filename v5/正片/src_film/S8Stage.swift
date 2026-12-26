import Foundation
import simd
// ───────── 第八稿自己的两座舞台。扇台：海上一把半开的纸扇，竹梁做骨；節鼓：一截横切的巨竹，竹节做看台，鼓面是一层水 ─────────
// 占地、台面高度和看台坡度跟城里原来那两块地一致，桥、山门、街道和机位都不用挪
let fnN = 14, fnW: Float = 2.164/14, fnR: Float = 150          // 扇：十四瓣，张开一百二十四度，半径一百五十米
let drR: Float = 70.5, drT: Float = 25, drB: Float = -14        // 鼓：外半径、上沿、下沿（相对台面）
let bmG = V3(0.20,0.42,0.22), bmI = V3(0.86,0.80,0.62), seam = V3(1.0,0.70,0.36)
/// 扇面高度：越往外越抬，瓣与瓣之间是平滑的波，没有折痕
@inline(__always) func fnY(_ r: Float,_ an: Float) -> Float { 1.2+2.4*ss(20,fnR,r)+1.1*(r/fnR)*cos(2*PI*an/fnW) }
func stageKit() {
  let hw = fnR*sin(fnW/2)+1
  vP("@fn_p",V3(10,-1.5,-hw),V3(fnR+1,7,hw),0,0.25) { p in
    let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); if abs(an) > fnW/2+0.0006 || r < 12 || r > fnR { return 0 }
    let y = fnY(r,an), e = (fnW/2-abs(an))*r
    if e < 0.80 && p.y < y+0.45 && p.y > y-0.90 { return p.y > y+0.18 && e < 0.26 ? vx(seam,2) : vx(bmI*(0.80+0.25*vn3(V3(r*0.3,p.y*3,2)))) }
    if p.y > y || p.y < y-0.55 { return 0 }
    if r > fnR-1.2 { return vx(V3(0.90,0.66,0.28),4) }
    let q = (r-46-7*cos(2*PI*an/fnW))/21; if r > 46 && nr(q)*21 < 0.22 { return vx(V3(0.92,0.70,0.32),4) }
    return vx(mix(V3(0.93,0.88,0.77),V3(0.13,0.20,0.42),ss(46,140,r+7*cos(2*PI*an/fnW)))*(0.92+0.14*vn3(p*0.6))) }
  // 扇骨伸出纸外，往上弯，梢头挑一盏长灯
  do { let V = VG(0.25,V3(144,0,-3),V3(182,46,3)); let A = V3(148,3,0), B = V3(172,7,0), C = V3(177,38,0)
    V.tube({ u in A*((1-u)*(1-u))+B*(2*u*(1-u))+C*(u*u) },{ u in 0.95-0.50*u },260) { u,_ in fr1(u*6) < 0.05 ? vx(bmI*0.6) : vx(bmG*(0.9+0.3*u)) }
    V.fill(V3(174,28,-3),V3(181,37.4,3)) { p,_ in let d = p-V3(177,32.4,0); if length(V2(d.x,d.z)/1.9) < 1-pow(abs(d.y)/4.6,3) && abs(d.y) < 4.4 { return abs(d.y) > 3.9 ? vx(V3(0.10,0.07,0.08)) : fr1(d.y*0.9) < 0.12 ? vx(V3(0.62,0.20,0.12)) : vx(V3(1.0,0.78,0.50),2) }; return 0 }
    voxLib["@fn_r"] = V.multi("@fn_r",1,1) }
  // 扇钉：桥走到这里就上台
  vP("@fn_k",V3(-14,-3,-14),V3(14,3,14),0,0.25) { p in let r = length(V2(p.x,p.z)); if r > 13.4 || p.y > 1.6 { return 0 }; if r > 12.6 { return p.y > 0.9 && p.y < 1.2 ? vx(seam,2) : vx(V3(0.90,0.66,0.28),4) }; return vx(p.y > 1.2 && abs(r-8) < 0.25 ? V3(0.90,0.66,0.28) : V3(0.30,0.16,0.12)*(0.85+0.3*vn3(p*0.8))) }
  // 鼓身：十五度一片
  vP("@dr_w",V3(5,drB-1,-9.6),V3(72.5,drT+0.6,9.6),0,0.125) { p in
    let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); if abs(an) > PI/24+0.0008 { return 0 }
    var nd: Float = 0; for y0 in [Float(-9),19] { nd = max(nd,exp(-pow((p.y-y0)/1.1,2))) }
    let R = drR+0.95*nd; let fib = 0.86+0.26*vn3(V3(an*160,p.y*0.10,3))
    if r > 67.6 && r < R && p.y > drB && p.y < drT { if p.y > drT-0.4 { return vx(bmI*(r > 69 ? 0.95 : 1.05)) }; if r > R-0.20 && (abs(p.y+7.4) < 0.13 || abs(p.y-17.4) < 0.13) { return vx(seam,2) }; if r < 67.9 { return vx(bmI*0.72*fib) }; return vx(mix(bmG,bmI*V3(0.80,0.92,0.66),0.55*nd)*fib) }
    if p.y > drB && p.y < drB+0.6 && r < 68 { return vx(bmI*0.62*fib) }
    if r >= 39 && r < 67.7 { let k = floor((r-39)/3.4), d = r-39-k*3.4; let y = 0.6+k*2.9; if p.y < y && p.y > y-0.45 { return d < 0.24 && p.y > y-0.22 ? vx(seam*V3(1,0.92,0.85),2) : vx(bmI*(nr(an*24+0.5*k) < 0.025 ? 0.55 : 0.80)*fib) }; if d < 0.35 && p.y <= y-0.45 && p.y > y-2.95 { return vx(bmG*0.62*fib) } }
    return 0 }
  // 鼓面：一层深色的水，三圈细光
  vP("@dr_s",V3(-40,-1,-40),V3(40,0.6,40),0,0.25) { p in let r = length(V2(p.x,p.z)); if r > 39.2 || p.y > 0 || p.y < -0.5 { return 0 }; for q in [Float(13),26,38.4] where abs(r-q) < 0.14 { return vx(seam,2) }; return vx(V3(0.045,0.060,0.085)) }
  // 三根竹柱，从城里的地面撑到鼓底
  vP("@dr_l",V3(-6.4,-45,-6.4),V3(6.4,drB+0.1,6.4),0,0.25) { p in let r = length(V2(p.x,p.z)); let nd = exp(-pow((fr1((p.y+45)/10)*10-9)/0.7,2)); if r > 5.0+0.7*nd { return 0 }; return vx(mix(bmG*0.92,bmI*0.8,0.6*nd)*(0.86+0.26*vn3(V3(atan2(p.z,p.x)*12,p.y*0.10,7)))) } }
/// 扇台：O 落在台面中心，扇钉朝着桥
func fanAt(_ f: inout Fr,_ O: M4,_ on: Float) { let K = O*T4(V3(60,0,0)); f.add("@fn_k",vin(K))
  for i in 0..<fnN { let a = PI+(Float(i)-Float(fnN-1)/2)*fnW; f.add("@fn_p",vin(K*YR(a),V3(1,1,1),0.7*on)) }
  for i in 0...fnN { let a = PI+(Float(i)-Float(fnN)/2)*fnW; let M = K*YR(a); f.add("@fn_r",vin(M,V3(1,1,1),0.8*on)); f.lamps.append(lmp((M*V4(177,32,0,1)).xyz3,2,V3(1.0,0.72,0.42),1500*on)) } }
/// 節鼓：O 是鼓面中心
func drumAt(_ f: inout Fr,_ O: M4,_ on: Float) { for i in 0..<24 { f.add("@dr_w",vin(O*YR(Float(i)*PI/12),V3(1,1,1),0.7*on)) }; f.add("@dr_s",vin(O,V3(1,1,1),0.7*on))
  for i in 0..<3 { let a = Float(i)*2*PI/3+0.5; f.add("@dr_l",vin(O*T4(V3(48*cos(a),0,48*sin(a))))) }
  for i in 0..<8 { let a = Float(i)*PI/4; f.lamps.append(lmp((O*V4(52*cos(a),22,52*sin(a),1)).xyz3,2.5,V3(1.0,0.74,0.46),1300*on)); f.lamps.append(lmp((O*V4(82*cos(a),-6,82*sin(a),1)).xyz3,4,V3(0.70,0.86,0.80),2600*on)) } }
func stageBuild() { lvCap = 1; demoGlyph(); stageKit() }
/// 看样：0 扇台远看，1 从桥头看扇台，2 節鼓外侧，3 節鼓看台上
func stageView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); f.t = t; (f.vs,f.vm) = ruler(60,CS,[]); let i = Int(t); swell = 1
  if i < 2 { fanAt(&f,T4(.zero),1) } else { drumAt(&f,T4(V3(0,44,0)),1) }
  f.cam = [Cam(V3(170,120,150),V3(-30,4,0),50),Cam(V3(92,13,16),V3(-60,14,0),62),Cam(V3(150,30,120),V3(0,34,0),50),Cam(V3(45,64,24),V3(-14,46,-4),66)][min(i,3)]
  f.near = 0.3; f.focus = 160; f.ap = 0; let mo = normalize(V3(-0.80,0.34,-0.50)); f.moon = V4(mo,0.075); f.key = normalize(V3(0.45,0.62,0.64)); f.keyc = V3(0.72,0.82,1.0); f.stars = 2; f.top = V3(0.0026,0.0058,0.026); f.hor = V3(0.020,0.026,0.078); f.fog = V4(0.00060,0.0030,60,-4); f.misc = V4(1.05,0.40,1,0)
  e.keyK = 4.0; e.soft = 0.03; e.range = 60; e.bloom = 0.06; e.vig = 0.35; e.cine = 1; e.cell = 30; e.gN = 64; e.sea = seaP; e.wA = V4(1,-1.15,0.34,0.045); e.wA2 = V4(1.9,2.2,1.6,0); return (f,e) }
