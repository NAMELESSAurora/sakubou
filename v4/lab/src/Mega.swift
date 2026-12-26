import Foundation
import simd
/// 巨构鸟居，单位高 1
func megaTorii() -> Mesh { let m = Mesh()
      // 巨构鸟居（单位高 1）：明神系，柱内倾、岛木笠木起翘、贯出头、额束；柱身嵌灯带
      for s in [Float(-1),1] { let a = V3(s*0.375,0,0), b = V3(s*0.333,0.845,0); m.rod(a,b,0.052,.vermilion,seg: 40,r1: 0.043); m.cyl(V3(s*0.375,0,0),0.074,0.066,0.055,.lacquerBlack,seg: 40)
        if hq { for k in 0..<6 { let an = Float(k)*1.0472; let n = 96; for i in 0..<n { let t = 0.080+Float(i)/Float(n)*0.815; if abs(t-0.36) < 0.012 || abs(t-0.64) < 0.012 { continue }; let c = a+(b-a)*t; let r: Float = 0.052-0.009*t+0.0006; m.box(.zero,V3(0.0026,0.0100,0.0016),.glow,xf: T4(c+V3(sin(an)*r,0,cos(an)*r))*R4(an,V3(0,1,0))) } }
          for t in [Float(0.36),0.64] { let c = a+(b-a)*t; let r: Float = 0.052-0.009*t; m.cyl(c-V3(0,0.0075,0),r*1.10,r*1.10,0.015,.lacquerBlack,seg: 40) } } else {
        for i in 0..<34 { let t = 0.07+Float(i)/34*0.90; let c = a+(b-a)*t; let r: Float = 0.052-0.009*t+0.0012; let hot = i%7 == 0; for k in 0..<30 where (k*7+i*13)%5 != 0 || hot { let an = Float(k)/30*2 * .pi; m.box(.zero,V3(hot ? 0.0112 : 0.0030,hot ? 0.0022 : 0.0034,0.0010),.glow,xf: T4(c+V3(sin(an)*r,0,cos(an)*r))*R4(an,V3(0,1,0))) } } } }
      m.box(V3(0,0.655,0),V3(0.92,0.052,0.046),.vermilion); m.box(V3(0,0.745,0),V3(0.052,0.13,0.040),.lacquerBlack); m.box(V3(0,0.745,0.0215),V3(0.030,0.10,0.003),.glow)
      func beam(_ y: Float,_ w: Float,_ h: Float,_ d: Float,_ up: Float,_ mt: Mat) { let n = 44; for i in 0..<n { let u = (Float(i)+0.5)/Float(n)*2-1; let yy = y+up*pow(abs(u),2.6); let sl = up*2.6*pow(abs(u),1.6)*(u < 0 ? -1 : 1)/(w/2); m.box(.zero,V3(w/Float(n)*1.03,h,d),mt,xf: T4(V3(u*w/2,yy,0))*R4(atan(sl),V3(0,0,1))) } }
      beam(0.838,1.06,0.050,0.074,0.026,.vermilion); beam(0.892,1.16,0.052,0.108,0.044,.lacquerBlack); beam(0.866,1.10,0.0045,0.112,0.034,.glow)
  return m }
