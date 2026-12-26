import Foundation
import simd
// ───────── 单看人物：影棚一样的光，机位绕一圈。只给看样用，不并进正片 ─────────
func heroBuild() { lvCap = 1; Hero.kit(); let V = VG(0.05,V3(-4,-0.15,-4),V3(4,0.05,4)); V.fill(V3(-4,-0.10,-4),V3(4,0,4)) { p,i in let r = length(V2(p.x,p.z)); if r > 3.9 { return 0 }; let a = ((i.x%16)+16)%16, b = ((i.z%16)+16)%16; return vx(a == 0 || b == 0 ? V3(0.115,0.125,0.175) : V3(0.165,0.175,0.225)*(0.94+0.12*hash2(i.x/16+30,i.z/16+50))) }; voxLib["@hv_fl"] = V.multi("@hv_fl",1,1) }
/// 小数点后面是动作走到第几秒；整数是第几个机位
func heroView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t), u = t-Float(i); f.t = t; (f.vs,f.vm) = ruler(t,Hero.S,[]); f.add("@hv_fl",vin(T4(.zero)))
  var P = i < 8 ? Hero.stand(1.2) : Hero.walk(u*Hero.wT); if i >= 8 { P.root.z -= Hero.wL*u-0; P.ft[0].a.z -= Hero.wL*u; P.ft[1].a.z -= Hero.wL*u }; if i == 5 { P.mou = 2 }; if i == 6 { P.eye = 2; P.mou = 1 }; if i == 7 { P.han = [1,2] }; Hero.put(&f,P,T4(.zero))
  func ring(_ a: Float,_ d: Float,_ y: Float,_ l: Float,_ fov: Float) -> Cam { Cam(V3(d*sin(a),y,d*cos(a)),V3(0,l,0),fov) }
  f.cam = [ring(0,4.2,1.0,0.80,24),ring(PI*0.25,4.2,1.0,0.80,24),ring(PI*0.5,4.2,1.0,0.80,24),ring(PI,4.2,1.0,0.80,24),ring(0.22,1.15,1.46,1.44,18),ring(0.45,1.15,1.46,1.44,18),ring(-0.30,1.15,1.46,1.44,18),Cam(V3(0.9,1.0,1.5),V3(0,0.86,0.02),30),ring(PI*0.5,4.2,1.0,0.80,24),ring(0.5,4.2,1.0,0.80,24)][min(i,9)]
  f.lamps.append(lmp(V3(1.8,2.6,2.6),0.5,V3(1,0.86,0.74),26)); f.lamps.append(lmp(V3(-2.4,1.8,1.6),0.6,V3(0.55,0.70,1.0),13)); f.lamps.append(lmp(V3(-1.2,2.4,-2.4),0.35,V3(1.0,0.45,0.66),18)); f.lamps.append(lmp(V3(1.6,2.2,-2.2),0.35,V3(0.35,0.80,1.0),15))
  f.near = 0.05; f.focus = 4; f.ap = 0; f.moon = V4(normalize(V3(0.5,0.5,0.6)),0.02); f.key = normalize(V3(0.35,0.75,0.60)); f.keyc = V3(0.70,0.80,1.0); f.stars = 0; f.top = V3(0.006,0.012,0.030); f.hor = V3(0.030,0.046,0.085); f.fog = V4(0.0009,0.006,70,-4); f.misc = V4(1.10,0.42,1,0); e.keyK = 1.6; e.soft = 0.05; e.range = 60; e.bloom = 0.03; e.vig = 0.25; e.fmin = 0.3; e.cine = 1; e.cell = 3; return (f,e) }
