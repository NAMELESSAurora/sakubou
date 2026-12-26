import Foundation
import simd
/// 单件展台：深色地面，左暖右冷两块大灯，背后一条洋红边光；镜头绕一圈
func sceneObj(_ n: String) -> Scene { let v = Vox(VX+n+".vx"), g = Vox(); let H = v.hi.y-v.lo.y, R0 = max(H,max(v.hi.x-v.lo.x,v.hi.z-v.lo.z)); g.s = H/60; g.box(-900,-3,-900,1800,3,1800,V3(0.10,0.10,0.13)); g.bounds()
  var lk = Look(); lk.keyI = 0; lk.fog = 0; lk.skyA = V3(0.02,0.022,0.04); lk.skyB = V3(0.035,0.03,0.06); lk.expo = 1.2; lk.range = R0*6; lk.win = 1.5
  let day = args.contains("--day"); if day { lk.keyI = 2.4; lk.key = V3(1.0,0.95,0.86)*1.6; lk.moonDir = normalize(V3(0.75,0.80,0.45)); lk.skyA = V3(0.55,0.66,0.85); lk.skyB = V3(0.75,0.78,0.84); lk.expo = 0.62; lk.win = 0; lk.bloom = 0.02 }
  func quad(_ p: V3,_ c: V3,_ s: Float) -> FreeLight { let q = p*R0, t = V3(0,H*0.5,0); let n = normalize(t-q), u = normalize(cross(n,V3(0,1,0))); return FreeLight(p: q,n: n,u: u*s*R0,v: cross(u,n)*s*R0,c: c) }
  let L = [quad(V3(1.5,1.7,1.2),V3(1.0,0.86,0.70)*5,0.45),quad(V3(0.9,1.0,-1.9),V3(0.30,0.55,1.0)*3.2,0.5),quad(V3(-1.8,1.5,0.4),V3(1.0,0.18,0.52)*4,0.4)]
  return Scene(vox: [v,g],look: lk,at: { _ in ([Placed(v: 0,xf: tr(V3(0,-v.lo.y,0))),Placed(v: 1,xf: tr(.zero),tint: day ? V3(4,4,4) : V3(1,1,1))],day ? [] : L) },cam: { t in let a = 0.55+t*0.35, el: Float = t < 0 ? 0.95 : 0.12; let D = R0*2.05; return Cam(eye: V3(cos(a)*cos(el)*D,H*0.45+sin(el)*D,sin(a)*cos(el)*D),at: V3(0,H*0.50,0),fov: 38,focus: D,ap: 0) }) }
