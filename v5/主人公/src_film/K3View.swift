import Foundation
import simd
// ───────── 对照用：两座舞台各自单独摆好，机位照着原作的几个全景来，方便并排比 ─────────
func liveBuild() { lvCap = 1; demoGlyph(); foldKit(); megaKit(); umiBuild(); soraBuild() }
func liveView(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t); f.t = t+70; (f.vs,f.vm) = ruler(t,CS,[]); let u = fr1(t); let y0 = uSea+uDk+1.15; func U(_ x: Float,_ y: Float,_ z: Float) -> V3 { V3(uX+x,y0+y,z) }
  func W(_ x: Float,_ y: Float,_ z: Float) -> V3 { V3(sX+x,sY+y,sZ+z) }; let q = u*0.4
  let C: [Cam] = [Cam(U(176+q,66,0),U(0,4.5,0),46),Cam(U(-62+q,31,0),U(0,13,0),50),Cam(U(150,74,-112+q),U(22,3,-14),46),Cam(U(-66+q,30,-1),U(0,20.5,-1),30),Cam(U(66,1.0,-118+q),U(0,25,14),50),Cam(U(-24,3.0,-5+q),U(0,15,0),64)
    ,Cam(W(-21,14,-30+q),W(3,3.5,3),60),Cam(W(-9,17,-22+q),W(2,-1,1),50),Cam(W(-30,-22,-34+q),W(2,0,2),62),Cam(W(0.1+q,21,0),W(0.1+q+0.4,0,0),62),Cam(W(-15+q*0.3,1.3,-5),W(6,4.4,2.6),50),Cam(W(-62,2,-46+q),W(4,4,2),50)]
  f.cam = C[min(i,C.count-1)]; if i == 9 { f.cam.u = normalize(V3(0.6,0,1)) }
  let S = Sht(66); if i < 6 { umiAt(&f,&e,f.t,gl: i == 0 || i == 4 ? 1 : 0,fish: i == 4 ? 1 : 0) } else { soraAt(&f,f.t,S,chk: i == 9 && u > 0.5,on: 1) }
  if i < 6 { e.aur = V4(0.10,i == 0 ? PI : i == 2 ? 2.4 : 0,0.22,0) }
  f.near = 0.12; f.focus = length(f.cam.p-(i < 6 ? U(0,14,0) : W(0,2,0))); f.ap = apPx(i == 3 ? 7 : 2.0,f.focus,f.cam.fov); f.moon = V4(normalize(V3(0.965,0.176,0.165)),0.085); f.key = normalize(V3(0.965,0.25,0.10)); f.keyc = V3(0.72,0.80,1.0); f.stars = 2; f.top = V3(0.0022,0.0100,0.0270); f.hor = V3(0.020,0.046,0.080); f.fog = V4(0.0011,0.006,46,-4); f.misc = V4(1.10,0.42,1,0)
  e.keyK = 2.2; e.soft = 0.03; e.cast = 2.2; e.range = 60; e.wA = V4(1,-1.15,0.16,0.045); e.wA2 = V4(0.55,2.8,1.6,0); WSP = 14; e.wabs = V4(0.30,0.10,0.075,1.2); e.bloom = 0.075; e.vig = 0.50; e.fmin = 0.3; e.band = V4(0.21,0.118,0.105,0.050); e.bandA = 1.8; e.cine = 1; e.cell = 12; e.ray = V4(0.5,1,0.82,0.76); e.shut = 0.28; return (f,e) }
