import Foundation
import simd
// ───────── 单看人物：一块地面、几盏灯。只给看样用，不并进正片 ─────────
func chBuild() { lvCap = 1; Chibi.kit(); let V = VG(0.05,V3(-7,-0.15,-5),V3(7,0.05,5)); V.fill(V3(-7,-0.10,-5),V3(7,0,5)) { p,i in length(V2(p.x/6.9,p.z/4.6)) > 1 ? 0 : vx(V3(0.205,0.215,0.290)*(0.96+0.08*hash2(i.x/8+30,i.z/8+50))) }; voxLib["@hv_fl"] = V.multi("@hv_fl",1,1) }
/// 整数是第几张：0–2 每人正、斜、侧、背，3–5 脸，6 三人同框，7–9 每人的招牌姿势，10–12 半身斜看，13–15 每人正面、纯黑底，16–18 同前但一动不动，19–21 闭眼合嘴，22 FUSHI
func chView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t), u = t-Float(i); f.t = t; (f.vs,f.vm) = ruler(t,i == 22 || Chibi.rig[i < 3 ? i : i == 6 ? 0 : i%3].tex ? 0.00425 : Chibi.S,[]); if i < 13 { f.add("@hv_fl",vin(T4(V3(0,-0.05,0)))) }; let tt = 1.2+u*4
  func ring(_ a: Float,_ d: Float,_ y: Float,_ l: V3,_ fov: Float) -> Cam { Cam(V3(l.x+d*sin(a),y,l.z+d*cos(a)),l,fov) }
  switch i { case 0...2: for (k,a) in [Float(0),PI*0.25,PI*0.5,PI].enumerated() { heroAt(&f,i,V3((Float(k)-1.5)*[1.02,1.08,1.08][i],0,0),a,tt,0) }; f.cam = Cam(V3(0,1.25,17),V3(0,0.68,0),i == 2 ? 8.6 : 7.9)
  case 3...5: heroAt(&f,i-3,.zero,0,tt,0); f.cam = ring(0.20,6,1.22,V3(0,[1.10,1.08,1.08][i-3],0.05),[6.6,8.0,8.0][i-3])
  case 6: heroAt(&f,1,V3(-1.02,0,0.05),0.12,tt+0.4,1); heroAt(&f,0,V3(0,0,0.12),0,tt,1); heroAt(&f,2,V3(1.02,0,0.05),-0.12,tt+0.9,1); f.cam = Cam(V3(0.1,1.15,14),V3(0.02,0.72,0),8.6)
  case 7...9: let w = i-7; heroAt(&f,w,V3(-0.66,0,0),0,tt,1); heroAt(&f,w,V3(0.66,0,0),-0.7,tt,1); f.cam = Cam(V3(0,1.1,15),V3(0,0.72,0),7.4)
  case 13...15: heroAt(&f,i-13,.zero,0,tt,0); f.cam = Cam(V3(0,0.70,17),V3(0,0.70,0),5.3)
  case 16...18: heroAt(&f,i-16,.zero,0,tt,2); f.cam = Cam(V3(0,0.70,17),V3(0,0.70,0),5.3) // 一动不动，和底模对照
  case 19...21: heroAt(&f,i-19,.zero,0,tt,3); f.cam = ring(0.20,6,1.22,V3(0,1.09,0.05),6.6) // 闭眼合嘴
  case 22: for (k,a) in [Float(0),PI*0.25,PI*0.5,PI].enumerated() { fushiAt(&f,V3((Float(k)-1.5)*0.36,0,0),a,tt) }; f.cam = Cam(V3(0,0.45,6),V3(0,0.10,0),8.0)
  default: let w = min(2,i-10); heroAt(&f,w,.zero,0,tt,0); f.cam = ring(-0.55,6,1.05,V3(0,0.78,0.05),12) }
  f.lamps.append(lmp(V3(2.4,3.0,4.2),0.6,V3(1,0.93,0.86),34)); f.lamps.append(lmp(V3(-3.0,0.7,4.2),0.8,V3(0.84,0.90,1.0),30)); f.lamps.append(lmp(V3(-2.4,2.6,-3.0),0.4,V3(1.0,0.60,0.74),20)); f.lamps.append(lmp(V3(2.8,2.4,-2.8),0.4,V3(0.50,0.85,1.0),18))
  f.near = 0.05; f.focus = length(f.cam.p); f.ap = 0; f.moon = V4(normalize(V3(0.5,0.5,0.6)),0.02); f.key = normalize(V3(0.34,0.44,0.90)); f.keyc = V3(1.0,0.98,0.95); f.stars = 0; f.top = V3(0.020,0.026,0.050); f.hor = V3(0.050,0.062,0.100); f.fog = V4(0.0006,0.006,70,-4); f.misc = V4(1.10,0.42,1,0); e.keyK = 1.9; e.soft = 0.06; e.range = 60; e.bloom = 0.02; e.vig = 0.12; e.fmin = 0.3; e.ap = 0; e.cine = 0; e.cell = 3
  if i >= 13 && i < 19 { f.lamps = [lmp(V3(-6.4,1.7,4.6),1.0,V3(0.97,0.97,1.0),95),lmp(V3(6.4,1.7,4.6),1.0,V3(1.0,0.96,0.93),95),lmp(V3(0,1.0,9),1.0,V3(1,0.99,0.98),70),lmp(V3(0,7,3.0),1.0,V3(1,0.99,0.97),60)]; f.key = normalize(V3(-0.30,0.62,0.72)); f.top = .zero; f.hor = .zero; f.fog = V4(0,0,70,-4); f.moon = V4(normalize(V3(0.5,0.5,0.6)),0); f.misc = V4(1.10,0.42,0,0); e.vig = 0; e.bloom = 0; e.keyK = 0.9 }
  if let h = ProcessInfo.processInfo.environment["HK"]?.split(separator: ",").compactMap({ Float($0) }), h.count >= 4 { e.keyK = h[0]; for k in f.lamps.indices { f.lamps[k].2 *= h[1] }; e.ex = h[2]; f.misc.y = h[3]; if h.count > 6 { f.key = normalize(V3(h[4],h[5],h[6])) } }
  return (f,e) }
