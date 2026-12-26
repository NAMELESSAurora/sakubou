import Foundation
import simd
// ───────── 镜二：冲出火焰，栽进云里；云的白就是纸的白。一笔画完，竹子一笔落到底，跟着它扎进土里 ─────────
let inkA: Float = 486.0/30, swP: Float = 16.72
func plungeCam(_ t: Float) -> Cam { let k = Rail(k: [(16.00,V3(40,980,520),V3(20,230,210),84,0.62),(16.20,V3(36,820,460),V3(18,170,190),84,0.50),(16.45,V3(28,560,350),V3(14,60,150),82,0.26),(16.62,V3(22,372,276),V3(10,-60,120),80,0.12),(16.80,V3(18,205,216),V3(8,-120,120),78,0.0)]); return held(k.at(t),t,0.012,7) }
func inkBuild() { demoGlyph(); buildInk(E) }
func inkAt2(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); f.t = t; f.near = 0.05; e.cine = 1; e.cell = 4; e.fmin = 0.3; e.bar = barK(t)
  if t < swP { f.cam = plungeCam(t); f.key = normalize(V3(0.80,0.44,-0.36)); f.keyc = V3(1.0,0.92,0.84); f.stars = 2; f.top = V3(0.012,0.024,0.075); f.hor = V3(0.10,0.12,0.24); f.misc = V4(1.0,0.4,1,0); f.focus = 640; f.ap = 0; e.keyK = 6.5; e.bloom = 0.075; e.vig = 0.45; e.shut = 0.35; f.ex = 1.10
    e.cloud = [V4(196,96,0.0027,1),V4(0.80,0.80,0.88,0),V4(0,2.2,0,2)]; e.rush = V3(1.25*pow(1-ss(16.17,16.60,t),1.5)+0.42*exp(-pow((t-16.20)/0.09,2)),0,t)
    let w = ss(16.44,16.70,t); f.fade = V4(0.90,0.86,0.78,w*w); return (f,e) }
  f.cam = cPaper(t); sPaper(t,&f); e.keyK = 1; e.bloom = 0.03; e.vig = 0.34; e.shut = 0.16+0.22*ss(18.1,18.7,t)*(1-ss(19.9,20.2,t)); e.ap = 0; f.ap = 0; f.focus = 20; e.cine = 0.35; f.ex = 1.16
  return (f,e) }
