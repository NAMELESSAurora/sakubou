import Foundation
import simd
// ───────── 三个原创小人：節（守竹）、汐（打鼓）、灯（提灯）。一宽、一圆、一高，只看剪影也分得开 ─────────
let KS: Float = 0.02
let kSkin = V3(0.93,0.76,0.64), kInk = V3(0.07,0.06,0.09)
@inline(__always) func elp(_ p: V3,_ c: V3,_ r: V3) -> Float { length((p-c)/r) }
/// 脸：两只竖长的眼睛、一点高光、淡淡的腮。返回 0 表示这一格不是脸
func kFace(_ p: V3,_ c: V3,_ eye: V3) -> UInt32 {
  if elp(p,c,V3(0.25,0.22,0.23)) >= 1 { return 0 }
  let d = p-c; let ax = abs(d.x)
  if d.z > 0.13 {
    if abs(ax-0.095) < 0.031 && abs(d.y+0.025) < 0.052 { if d.y > -0.005 && d.x-(d.x > 0 ? 0.095 : -0.095) < -0.004 { return vx(V3(0.98,0.97,0.94)) }; return vx(d.y < -0.045 ? eye : kInk) }
    if abs(ax-0.155) < 0.030 && abs(d.y+0.100) < 0.016 { return vx(V3(0.95,0.60,0.54)) }
    if ax < 0.022 && abs(d.y+0.112) < 0.011 { return vx(V3(0.62,0.30,0.28)) }
  }
  return vx(kSkin)
}
/// 節：斗笠大过肩膀，背一截会亮的竹筒
func kidFushi() -> VG { let lo = V3(-0.52,-0.02,-0.50), hi = V3(0.52,1.40,0.50); let V = VG(KS,lo,hi); let green = V3(0.10,0.21,0.17), straw = V3(0.80,0.67,0.41), hair = V3(0.23,0.29,0.26), amber = V3(1.0,0.66,0.24)
  V.fill(lo,hi) { p,i in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x)
    // 斗笠
    let hy = p.y-0.985; if hy >= 0 && hy < 0.33 { let R = 0.47*(1-hy/0.35)+0.015; if r < R && r > R-0.075 { let ring = Int((hy/0.02).rounded(.down))%4 == 0; let rib = abs(sin(a*9)) < 0.16; return vx(straw*(ring ? 0.70 : rib ? 0.84 : 1.0)) } }
    if hy >= 0.30 && hy < 0.37 && r < 0.035 { return vx(V3(0.62,0.20,0.14)) }
    // 背上的竹筒
    let q = p-V3(0.03,0,-0.30); let br = length(V2(q.x-0.10*(p.y-0.62),q.z)); if p.y > 0.30 && p.y < 0.95 && br < 0.105 { let n = fr1((p.y-0.30)/0.215); if n < 0.10 { return vx(V3(0.50,0.56,0.32)) }; if br > 0.075 && abs(sin(atan2(q.z,q.x)*3)) < 0.30 && n > 0.22 && n < 0.86 { return vx(amber,2) }; return vx(V3(0.36,0.52,0.28)*(0.9+0.15*n)) }
    // 头发和脸
    let hc = V3(0,0.84,0); if elp(p,hc+V3(0,0.03,-0.02),V3(0.275,0.25,0.26)) < 1 { let front = p.z > 0.07 && p.y < 0.925+0.030*sin(p.x*34) && abs(p.x) < 0.215; if !front { return vx(hair*(0.88+0.2*hash3(i.x,i.y/4,i.z))) } }
    let f = kFace(p,hc,V3(0.70,0.46,0.18)); if f != 0 { return f }
    // 蓑衣一样的长披风，下摆一圈琥珀线
    if p.y > 0.07 && p.y < 0.66 { let u = (p.y-0.07)/0.59; let R = mix(0.30,0.145,pow(u,0.8))+0.012*sin(a*11)*(1-u); if r < R { if p.y > 0.105 && p.y < 0.127 { return vx(amber*0.86,4) }; if p.z > 0 && abs(p.x) < 0.011 { return vx(green*0.55) }; return vx(green*(0.86+0.30*(0.5+0.5*sin(a*11)))) } }
    // 手和木屐
    if elp(V3(abs(p.x),p.y,p.z),V3(0.20,0.42,0.13),V3(0.055,0.050,0.055)) < 1 { return vx(kSkin) }
    if elp(V3(abs(p.x),p.y,p.z),V3(0.215,0.50,0.06),V3(0.085,0.115,0.10)) < 1 { return vx(green*1.18) }
    if p.y >= 0 && p.y < 0.08 && abs(abs(p.x)-0.095) < 0.055 && p.z > -0.09 && p.z < 0.13 { return vx(p.y > 0.05 ? V3(0.90,0.88,0.82) : V3(0.40,0.26,0.16)) }
    return 0 }
  return V }
/// 汐：圆滚滚的蓑衣，一层层像浪，两根鼓槌
func kidShio() -> VG { let lo = V3(-0.62,-0.02,-0.46), hi = V3(0.62,1.26,0.52); let V = VG(KS,lo,hi); let indigo = V3(0.10,0.17,0.42), foam = V3(0.88,0.94,0.98), coral = V3(0.95,0.43,0.35), wood = V3(0.72,0.52,0.32)
  V.fill(lo,hi) { p,i in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x); let m = V3(abs(p.x),p.y,p.z)
    // 鼓槌
    let (sd,_) = sgd(m,V3(0.40,0.44,0.20),V3(0.50,0.98,0.30)); if sd < 0.022 { return vx(wood) }; if length(m-V3(0.505,1.00,0.305)) < 0.048 { return vx(foam) }
    // 头发：往一边卷起来的一道浪
    let hc = V3(0,0.80,0.02); let (cd,cu) = sgd(p,V3(-0.12,1.02,0),V3(0.17,1.13,0.02)); if cd < 0.095*(1-0.55*cu) { return vx(cu > 0.80 ? foam : coral) }
    if abs(p.y-0.925) < 0.021 && elp(p,hc+V3(0,0.03,-0.02),V3(0.285,0.26,0.27)) < 1 && elp(p,hc,V3(0.235,0.21,0.215)) > 1 { return vx(foam) }
    if elp(p,hc+V3(0,0.03,-0.02),V3(0.275,0.25,0.26)) < 1 { let front = p.z > 0.08 && p.y < 0.895+0.022*sin(p.x*26+1) && abs(p.x) < 0.215; if !front { return vx(coral*(0.86+0.2*hash3(i.x,i.y/4,i.z))) } }
    let f = kFace(p,hc,V3(0.20,0.42,0.74)); if f != 0 { return f }
    // 袖口：浪边
    if elp(m,V3(0.345,0.45,0.13),V3(0.135,0.095,0.120)) < 1 { return vx(m.x > 0.415+0.018*sin(p.z*40) ? foam : indigo*1.15) }
    if length(m-V3(0.415,0.44,0.20)) < 0.052 { return vx(kSkin) }
    // 蓑衣：四层，每层边上一线白
    if p.y > 0.06 && p.y < 0.64 { let u = (0.64-p.y)/0.145; let k = fr1(u); let R = 0.185+0.050*floor(u)+0.052*k+0.010*sin(a*13+floor(u)*2); if r < R { return vx(k > 0.84 ? foam : indigo*(0.80+0.10*floor(u)+0.16*(0.5+0.5*sin(a*26)))) } }
    if p.y >= 0 && p.y < 0.08 && abs(abs(p.x)-0.11) < 0.060 && p.z > -0.08 && p.z < 0.15 { return vx(V3(0.86,0.80,0.68)) }
    return 0 }
  return V }
/// 灯：细高个，灯笼形的裙子自己会亮，头上一对纸折的角
func kidTomo() -> VG { let lo = V3(-0.42,-0.02,-0.40), hi = V3(0.56,1.70,0.44); let V = VG(KS,lo,hi); let red = V3(0.80,0.18,0.11), paper = V3(1.0,0.86,0.62), smoke = V3(0.40,0.33,0.52), white = V3(0.95,0.93,0.89)
  V.fill(lo,hi) { p,i in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x); let m = V3(abs(p.x),p.y,p.z)
    // 纸角：一折一折收上去
    let hy = (p.y-1.36)/0.27; if hy >= 0 && hy < 1 { let cx = 0.125+0.080*hy; let w = 0.062*(1-hy)+0.008; if abs(m.x-cx) < w && abs(p.z+0.01) < w*0.62 { return vx(abs(m.x-cx) < 0.011 ? red : white) } }
    // 手里挑着的小灯
    let (sd,_) = sgd(p,V3(0.22,0.74,0.16),V3(0.40,1.40,0.20)); if sd < 0.017 { return vx(V3(0.30,0.20,0.16)) }
    let lc = V3(0.43,1.22,0.20); if abs(p.x-lc.x) < 0.012 && abs(p.z-lc.z) < 0.012 && p.y > 1.31 && p.y < 1.41 { return vx(kInk) }; if elp(p,lc,V3(0.088,0.105,0.088)) < 1 { return abs(p.y-lc.y) > 0.083 ? vx(kInk) : vx(paper,2) }
    // 头发齐到下巴，两侧长一点
    let hc = V3(0,1.17,0); if elp(p,hc+V3(0,0.03,-0.02),V3(0.275,0.25,0.26)) < 1 { let front = p.z > 0.08 && p.y < 1.265-0.10*max(0,p.x) && abs(p.x) < 0.205; if !front { return vx(smoke*(0.86+0.22*hash3(i.x,i.y/4,i.z))) } }
    if abs(m.x-0.235) < 0.036 && abs(p.z-0.03) < 0.085 && p.y > 0.93 && p.y < 1.18 { return vx(smoke*0.92) }
    let f = kFace(p,hc,V3(0.66,0.24,0.42)); if f != 0 { return f }
    // 上身和袖子
    if p.y > 0.76 && p.y < 0.99 && r < 0.125 { return vx(p.z > 0 && m.x < 0.11*(p.y-0.80)/0.19 ? white : smoke*1.12) }
    let (ad,au) = sgd(m,V3(0.12,0.92,0.02),V3(0.215,0.74,0.14)); if ad < 0.045+0.022*au { return vx(au > 0.93 ? white : smoke*1.12) }; if length(m-V3(0.22,0.71,0.155)) < 0.042 { return vx(kSkin) }
    // 灯笼裙：竹篾一圈圈，中间糊着透光的纸
    if p.y > 0.09 && p.y < 0.78 { let u = (p.y-0.09)/0.69; let R = 0.135+0.150*sin(PI*min(1,u*0.96+0.06)); if r < R { if u < 0.05 || u > 0.95 { return vx(kInk) }; let k = fr1(u*8); if k < 0.20 { return vx(red*0.72) }; let pan = abs(sin(a*3)); return pan < 0.52 && r > R-0.045 ? vx(paper*V3(1.0,0.88,0.80),2) : vx(red*(0.90+0.16*k)) } }
    if p.y >= 0 && p.y < 0.10 && abs(m.x-0.065) < 0.040 && p.z > -0.05 && p.z < 0.10 { return vx(p.y > 0.05 ? white : kInk) }
    return 0 }
  return V }
/// 样台：一块圆木台，只为看清三个人
func kidsKit() { for (n,V) in [("@kidF",kidFushi()),("@kidS",kidShio()),("@kidT",kidTomo())] { voxLib[n] = V.multi(n,2,3) }
  let lo = V3(-2.3,-0.14,-1.5), hi = V3(2.3,0.0,1.5); let D = VG(KS,lo,hi); D.fill(lo,hi) { p,i in let e = length(V2(p.x/2.25,p.z/1.45)); if e >= 1 || p.y > -0.001 { return 0 }; if e > 0.965 { return vx(V3(0.62,0.15,0.10)) }; let b = Int(((p.z+4)/0.24).rounded(.down)); let gap = fr1((p.z+4)/0.24) < 0.085; return vx(V3(0.30,0.20,0.15)*(gap ? 0.45 : 0.85+0.25*hash2(b,i.x/38))) }; voxLib["@kidD"] = D.multi("@kidD",2,3) }
func kidsBuild() { lvCap = 1; demoGlyph(); kidsKit() }
/// 0 正面三人，1 背面三人，2–4 单人近看
func kidsView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); f.t = t; (f.vs,f.vm) = ruler(t,KS,[]); let i = Int(t); let back: Float = i == 1 ? PI : 0
  let P: [(String,Float,Float)] = [("@kidF",-1.12,0.16),("@kidS",0,0),("@kidT",1.12,-0.16)]; f.add("@kidD",vin(T4(.zero))); for q in P { f.add(q.0,vin(T4(V3(q.1,0,0.1))*YR(q.2+back))) }
  let x: Float = i >= 2 && i <= 4 ? P[i-2].1 : 0; f.cam = i < 2 ? Cam(V3(0,1.15,5.0),V3(0,0.78,0),36) : Cam(V3(x+0.75,1.15,2.75),V3(x,0.76,0.1),36)
  f.lamps.append(lmp(V3(-2.6,3.0,3.2),0.9,V3(1.0,0.86,0.72),70)); f.lamps.append(lmp(V3(3.0,2.4,-2.2),0.7,V3(0.45,0.62,1.0),60)); f.lamps.append(lmp(V3(1.12,0.45,0.55),0.2,V3(1.0,0.62,0.34),2.2)); f.lamps.append(lmp(V3(-1.12,0.62,back > 0 ? 0.6 : -0.45),0.15,V3(1.0,0.66,0.26),1.6))
  f.near = 0.05; f.focus = length(f.cam.p-V3(x,0.8,0.1)); f.ap = 0; f.moon = V4(normalize(V3(0.5,0.5,0.6)),0.05); f.key = normalize(V3(-0.5,0.6,0.7)); f.keyc = V3(0.66,0.76,1.0); f.stars = 1; f.top = V3(0.0030,0.0100,0.026); f.hor = V3(0.024,0.050,0.090); f.fog = V4(0.0009,0.006,70,-4); f.misc = V4(1.10,0.42,1,0)
  e.keyK = 3; e.soft = 0.03; e.range = 20; e.bloom = 0.06; e.vig = 0.2; e.fmin = 0.3; e.cine = 1; e.cell = 3; return (f,e) }
