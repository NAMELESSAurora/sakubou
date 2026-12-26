import Foundation
import simd
// ───────── 第七稿 0:21–0:23：重拍砸中电线杆竹。镜头迎着流星，砸中以后跟着光绸往下，一直钻进地里 ─────────
let hitA: Float = 21.10, hitB: Float = 23.06
nonisolated(unsafe) var skCam: Cam? = nil
let hitRail: Rail = { func q(_ x: Float,_ y: Float,_ z: Float) -> V3 { plO+V3(x,y,z) }; return Rail(k: [(20.9,q(1.6,6.6,13.8),q(7.4,19.5,-6.0),64,0.05),(21.10,q(1.7,7.2,13.3),q(5.4,17.0,-4.2),62,0.04),(21.33,q(1.8,7.9,12.4),q(1.4,12.0,-0.6),58,0.02),(21.62,q(1.8,7.7,11.0),q(0.3,10.2,0),58,0.0),(21.95,q(1.6,6.0,8.8),q(0,6.4,0),62,-0.03),(22.30,q(1.2,3.7,6.0),q(0,2.6,0),67,-0.05),(22.62,q(0.85,2.0,3.7),q(0.05,0.0,0.2),70,-0.03),(22.88,q(0.5,0.95,2.1),q(0.05,-1.0,0.45),70,0.02),(23.06,q(0.22,0.30,1.25),q(0.02,-1.6,0.62),66,0.06)]) }()
func hitCam(_ t: Float) -> Cam { held(hitRail.at(t),t,0.004,31) }
nonisolated(unsafe) var hitL: [Kj] = []
func hitBuild() { openBuild(); hitL = []; for (i,c) in lcF(0).enumerated() where c.t < 23.0 { let cm = hitCam(c.t+0.30); let R = right(cm), U = upv(cm); let D: Float = 5.4; let p = cm.p+cm.f*D+R*(1.75+0.0*Float(i))+U*(1.15-1.25*Float(i)); let b = plO+V3(0,min(10.8,cm.p.y+2),0.7); var K = Kj(c: c.c,p: p,r: R,u: U,s: 1.10,t: c.t,out: c.t+0.95) { j,q in (b+V3(cos(q.h*6.28),q.h2*2-1,sin(q.h*6.28))*0.9,V3(0,-4,0)) }; K.lead = 0.42; K.w = 12; K.N = 32; K.g = 2.6; K.fat = 1.3; K.wv = V3(0,-1.8,0.4); K.fade = 0.7; hitL.append(K) } }
func hitAt(_ t: Float) -> (Fr,Env) { skCam = hitCam(t); var (f,e) = strikeAt(t-21.33+skHit); f.t = t; let O = plO; var v: [Ins] = []; for K in hitL { kanAdd(&f,K,t) }
  // 光到了杆脚：石板缝里亮起来，一道道往外爬，越来越亮，把镜头接进地里
  let g = eoK((t-21.98)/0.85,2.2), hot = ss(22.0,22.9,t); if g > 0 { for k in 0..<13 { let a = Float(k)/13*2*PI+0.35*hash2(k,99); let L = 1.8+2.8*hash2(k,100); let pts = (0...40).map { i -> V3 in let q = Float(i)/40; let b = a+0.55*(vn(V2(q*4+Float(k)*3,1))-0.5)*2*q; let r = 0.62+L*q; return O+V3(r*cos(b),0.05,r*sin(b)) }; silk(f,&v,pts,{ q in 0.15*(1-q)+0.015 },{ q in 1.7*(1-q)*hot*ss(0,0.12,g*1.15-q)*(0.75+0.25*sin(q*13-t*9+Float(k))) },{ q in mix(V3(1.0,0.84,0.50),hueC(Float(k)*0.077+q*0.35),ss(0,0.35,q)) }) }; f.lamps.append(lmp(O+V3(0.2,0.35,1.2),0.25,V3(1.0,0.70,0.36),70*hot)); puf(&v,O+V3(0.05,-0.1,0.7),1.2+2.4*ss(22.5,23.05,t),V3(1.0,0.66,0.34),0.10*hot+0.65*ss(22.7,23.05,t),2) }
  f.tra.append(("puff+",v)); f.focus = max(0.6,length(f.cam.p-(O+V3(0,min(11,f.cam.p.y),0))));  f.ap = apPx(2.4,f.focus,f.cam.fov); return (f,e) }
