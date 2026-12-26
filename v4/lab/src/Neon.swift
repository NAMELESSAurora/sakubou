import Foundation
import simd
let neonC: [V3] = [V3(1.0,0.05,0.42), V3(0.03,0.78,1.0), V3(0.52,0.10,1.0), V3(1.0,0.36,0.03), V3(0.05,1.0,0.55)]
extension Stage {
  /// 招牌外框与图案霓虹：月、鸟居、青海波、灯笼
  func addNeon() { let names = ["signL","signW","signS"]; var fr: [Int: Int] = [:], box: [Int: (V3,V3)] = [:]
    for k in 0..<protos.count where names.contains(protos[k].name) { var lo = V3(repeating: 9), hi = V3(repeating: -9); for v in protos[k].mesh.vtx { let p = V3(v.px,v.py,v.pz); lo = simd_min(lo,p); hi = simd_max(hi,p) }; box[k] = (lo,hi); let m = Mesh(); let a: Float = 0.055, t: Float = 0.030; let zc = (lo.z+hi.z)/2, xc = (lo.x+hi.x)/2, yc = (lo.y+hi.y)/2
      for sx in [lo.x-a, hi.x+a] { m.box(V3(sx,yc,zc),V3(t,hi.y-lo.y+2*a,t),.glow) }; for sy in [lo.y-a, hi.y+a] { m.box(V3(xc,sy,zc),V3(hi.x-lo.x+2*a+t,t,t),.glow) }
      m.lights = [Light(p: V3(xc,yc,hi.z+0.28), r: 0.09, color: V3(1,1,1)*0.95), Light(p: V3(xc,yc,lo.z-0.28), r: 0.09, color: V3(1,1,1)*0.95)]; fr[k] = proto("neonF\(k)", m) }
    func ring(_ m: Mesh, _ c: V2, _ r: Float, _ a0: Float, _ a1: Float, _ t: Float) { let n = max(6, Int(abs(a1-a0)*r/0.03)); for i in 0...n { let a = a0+(a1-a0)*Float(i)/Float(n); m.box(V3(c.x+cos(a)*r,c.y+sin(a)*r,0),V3(t,t,t),.glow) } }
    func motif(_ k: Int) -> Mesh { let m = Mesh(); let t: Float = 0.034; switch k {
      case 0: ring(m,V2(0,0),0.42,0,2 * .pi,t); ring(m,V2(0.13,0.07),0.30,1.0,5.6,t)
      case 1: for s in [Float(-1),1] { m.box(V3(s*0.25,-0.12,0),V3(t,0.72,t),.glow) }; m.box(V3(0,0.10,0),V3(0.72,t,t),.glow); for i in 0..<30 { let u = Float(i)/29*2-1; m.box(V3(u*0.46,0.28+0.07*u*u,0),V3(t*1.1,t*1.6,t),.glow) }
      case 2: for (x,y) in [(Float(-0.30),Float(-0.2)),(0.30,-0.2),(0,0.06)] { for r in [Float(0.29),0.19,0.09] { ring(m,V2(x,y),r,0,.pi,t*0.9) } }
      default: ring(m,V2(0,0),0.33,0.55,2.6,t); ring(m,V2(0,0),0.33,3.7,5.75,t); for y in [Float(-0.17),0,0.17] { m.box(V3(0,y,0),V3(0.60-abs(y)*0.5,t,t),.glow) }; m.box(V3(0,0.42,0),V3(t,0.16,t),.glow); m.box(V3(0,-0.40,0),V3(t,0.20,t),.glow) }
      m.lights = [Light(p: V3(0,0,0.32), r: 0.12, color: V3(1,1,1)*2.0), Light(p: V3(0,0,-0.32), r: 0.12, color: V3(1,1,1)*2.0)]; return m }
    let mo = (0..<4).map { proto("neonM\($0)", motif($0)) }; var g = RNG(77); var n = 0
    for b in base where fr[b.proto] != nil { let c = neonC[[0,1,0,1,2,3,0,1,4,2][n%10]]; put(fr[b.proto]!, b.xf, b.panel, tint: c, seed: g.f(), on: 2.6); if n%2 == 0 { let (lo,hi) = box[b.proto]!; let c2 = neonC[[1,0,3,2,0][(n/2)%5]]; put(mo[(n/2)%4], b.xf*T4(V3((lo.x+hi.x)/2,hi.y+0.62,(lo.z+hi.z)/2)), b.panel, tint: c2, seed: g.f(), on: 2.6) }; n += 1 }; let lm = Mesh(); lm.box(.zero,V3(0.55,0.75,0.55),.glow); _ = proto("lamp", lm); print("霓虹 \(n)") } }
