import Foundation
import simd
// 科幻部件：外形来自传统或日常，用途来自未来
func acUnit() -> Mesh { let m = Mesh(); let w: Float = 0.86, h: Float = 0.64, d: Float = 0.32
  m.box(V3(0,h/2,0),V3(w,h,d),.plasterWhite); m.box(V3(0,h-0.03,0.005),V3(w+0.03,0.05,d+0.03),.copper); m.box(V3(-0.10,h*0.48,d/2+0.004),V3(0.54,0.54,0.012),.lacquerBlack)
  let c = V3(-0.10,h*0.48,d/2+0.02); for r in [Float(0.245),0.165,0.085] { let n = Int(r*2 * .pi/0.012); for i in 0..<n { let a = Float(i)/Float(n)*2 * .pi; m.box(c+V3(cos(a)*r,sin(a)*r,0),V3(0.016,0.016,0.016),.copper) } }
  for k in 0..<5 { let a = Float(k)*1.2566+0.3; for i in 0..<16 { let r = 0.03+Float(i)*0.0125; m.box(c+V3(cos(a+r*1.6)*r,sin(a+r*1.6)*r,-0.010),V3(0.05,0.05,0.008),.plasterWhite) } }
  for i in 0..<9 { m.box(V3(0.31,0.10+Float(i)*0.052,d/2+0.004),V3(0.16,0.018,0.012),.lacquerBlack) }; m.box(V3(0.31,h-0.085,d/2+0.008),V3(0.10,0.030,0.014),.glow)
  for x in [Float(-0.30),0.30] { m.box(V3(x,-0.03,0),V3(0.05,0.06,d+0.10),.lacquerBlack) }; return m }
func vending(_ sd: Int) -> Mesh { var g = RNG(sd); let m = Mesh(); let w: Float = 1.02, h: Float = 1.86, d: Float = 0.74; let body: Mat = sd%2 == 0 ? .vermilion : .plasterWhite
  m.box(V3(0,h/2,-d/2),V3(w,h,d),body); m.box(V3(0,h+0.03,-d/2),V3(w+0.05,0.07,d+0.05),.tile); m.box(V3(0,1.27,0.004),V3(0.88,0.92,0.02),.lacquerBlack); for r in 0..<3 { m.box(V3(0,0.99+Float(r)*0.285,0.010),V3(0.84,0.15,0.02),.glow) }
  let cm: [Mat] = [.vermilion,.moss,.gold,.copper,.maple,.tile,.woodDark]; for r in 0..<3 { let y = 0.90+Float(r)*0.285; m.box(V3(0,y-0.012,0.035),V3(0.84,0.022,0.05),.lacquerBlack); for i in 0..<8 { let x = -0.37+Float(i)*0.1057; let k = cm[(i/2+r*2+g.i(3))%7]; let hh: Float = r == 0 ? 0.13 : 0.17; if voxOn { let can = r == 0; m.cyl(V3(x,y,0.044),0.029,0.029,can ? hh*0.86 : hh*0.66,k,seg: 14); if can { m.cyl(V3(x,y+hh*0.86,0.044),0.024,0.024,0.010,.copper,seg: 12) } else { m.cyl(V3(x,y+hh*0.66,0.044),0.027,0.012,hh*0.18,k,seg: 12); m.cyl(V3(x,y+hh*0.84,0.044),0.013,0.013,hh*0.16,.plain,seg: 10) }; m.cyl(V3(x,y+hh*0.24,0.044),0.0305,0.0305,hh*0.20,.plain,seg: 14) } else { m.box(V3(x,y+hh/2,0.042),V3(0.066,hh,0.045),k); m.box(V3(x,y+hh+0.010,0.042),V3(0.036,0.026,0.030),.plasterWhite) }; m.box(V3(x,y-0.042,0.040),V3(0.050,0.018,0.012),.glow) } }
  m.box(V3(0,0.62,0.006),V3(0.84,0.17,0.02),.tile); m.box(V3(0.30,0.62,0.02),V3(0.14,0.12,0.02),.lacquerBlack); m.box(V3(0.30,0.645,0.032),V3(0.09,0.03,0.01),.glow); m.box(V3(-0.12,0.26,0.004),V3(0.52,0.22,0.03),.lacquerBlack); m.box(V3(0,h-0.075,0.012),V3(0.84,0.10,0.02),.glow)
  let alt: Mat = body == .vermilion ? .plasterWhite : .vermilion; for s in [Float(-1),1] { let x = s*(w/2+0.004); m.box(V3(x,h*0.40,-d/2),V3(0.022,0.13,d-0.05),alt); m.box(V3(x,h*0.335,-d/2),V3(0.022,0.030,d-0.05),.gold); for q in 0..<9 { m.box(V3(x,0.14+Float(q)*0.040,-d/2),V3(0.026,0.020,d*0.56),.lacquerBlack) }
    for i in -9...9 { for j in -9...9 { let r = hypot(Float(i),Float(j)), r2 = hypot(Float(i)-4,Float(j)-2); if r <= 9 && r2 > 7 { m.box(V3(x+s*0.004,1.32+Float(j)*0.016,-d*0.30+Float(i)*0.016),V3(0.022,0.017,0.017),.gold) } } }
    for q in [Float(0.02),d-0.02] { m.box(V3(x,h/2,-q),V3(0.026,h-0.04,0.030),.lacquerBlack) }; m.box(V3(x,h-0.06,-d/2),V3(0.026,0.030,d-0.04),.lacquerBlack) }
  m.lights = [Light(p: V3(0,1.27,0.10),n: V3(0,0,1),u: V3(0.40,0,0),v: V3(0,0.42,0),color: V3(1,1,1)*4.5)]; return m }
/// 管线束：沿 +x 走，长 L；带卡箍、弯头和下垂的竖管
func pipeRun(_ L: Float, _ sd: Int) -> Mesh { var g = RNG(sd); let m = Mesh(); let spec: [(Float,Float,Mat)] = [(0,0.055,.copper),(0.12,0.030,.lacquerBlack),(0.19,0.036,.copper),(0.26,0.022,.lacquerBlack)]
  for (y,r,mt) in spec { m.rod(V3(-L/2,-y,0),V3(L/2,-y,0),r,mt,seg: 10); if g.f() < 0.75 { let x = g.r(-L*0.42,L*0.42), dl = g.r(0.7,2.2); m.rod(V3(x,-y,0.02),V3(x,-y-dl,0.02),r*0.92,mt,seg: 10); m.box(V3(x,-y,0.01),V3(r*3,r*3,r*2.6),mt); m.box(V3(x,-y-dl,0.0),V3(r*3.4,0.10,r*3),.lacquerBlack) } }
  var x = -L/2+0.4; while x < L/2 { m.box(V3(x,-0.14,-0.03),V3(0.05,0.46,0.06),.lacquerBlack); x += 1.15 }; m.box(V3(g.r(-1,1),-0.12,0.05),V3(0.30,0.36,0.13),.plasterWhite); return m }
/// 小吃屋台：朱漆柱、短暖帘、木台面、冒汽的锅
func yatai() -> Mesh { let m = Mesh(); let w: Float = 1.9, d: Float = 1.05
  for x in [-w/2,w/2] { for z in [-d/2,d/2] { m.box(V3(x,1.20,z),V3(0.075,2.2,0.075),.vermilion) } }; m.box(V3(0,0.86,0),V3(w+0.16,0.07,d+0.22),.woodLight); m.box(V3(0,0.52,d/2-0.02),V3(w-0.06,0.62,0.05),.woodDark); m.box(V3(0,0.52,-d/2+0.02),V3(w-0.06,0.62,0.05),.woodDark); for s in [Float(-1),1] { m.box(V3(s*(w/2-0.02),0.52,0),V3(0.05,0.62,d-0.06),.woodDark) }
  for i in 0..<9 { m.box(V3(-0.84+Float(i)*0.21,0.52,d/2+0.015),V3(0.05,0.56,0.03),.woodLight) }
  for s in [Float(-1),1] { let c = V3(s*(w/2+0.09),0.30,0.05); for i in 0..<44 { let a = Float(i)/44*2 * .pi; m.box(c+V3(0,cos(a)*0.27,sin(a)*0.27),V3(0.06,0.055,0.055),.vermilion) }; for k in 0..<4 { let a = Float(k) * .pi/4; m.box(.zero,V3(0.035,0.52,0.035),.woodLight,xf: T4(c)*R4(a,V3(1,0,0))) } }
  // 弧形屋顶与檐下灯条
  m.surf(20,2,.tile,uvS: V2(2.4,1.4)) { u, v in let a = (u-0.5)*1.9; return V3((v-0.5)*(w+0.5),2.28+cos(a)*0.34,sin(a)*(d/2+0.34)/0.81) }; m.surf(20,2,.woodDark,uvS: V2(2.4,1.4),flip: true) { u, v in let a = (u-0.5)*1.9; return V3((v-0.5)*(w+0.46),2.23+cos(a)*0.34,sin(a)*(d/2+0.33)/0.81) }
  m.box(V3(0,2.36,d/2+0.22),V3(w+0.4,0.035,0.035),.glow); m.lights.append(Light(p: V3(0,2.30,d/2+0.24),n: V3(0,-0.5,0.86),u: V3(w/2,0,0),v: V3(0,0.02,0.01),color: V3(1,1,1)*3)); m.lights.append(Light(p: V3(0,1.95,0),r: 0.10,color: V3(1,1,1)*1.5)); m.box(V3(0,2.0,0),V3(0.14,0.14,0.14),.glow)
  m.noren(-w/2+0.05,w/2-0.05,2.10,0.40,d/2+0.05,n: 5,seed: 31); m.noren(-w/2+0.05,w/2-0.05,2.10,0.34,-d/2-0.05,n: 5,seed: 32)
  for (x,r) in [(Float(-0.55),Float(0.20)),(0.0,0.17),(0.48,0.20)] { m.cyl(V3(x,0.90,-0.08),r,r*0.96,0.20,.copper,seg: 24); m.cyl(V3(x,1.10,-0.08),r*1.08,r*1.08,0.03,.woodLight,seg: 24) }
  for i in 0..<7 { let x = -0.8+Float(i)*0.25; m.cyl(V3(x,0.90,0.36),0.045,0.060,0.07,[Mat.plasterWhite,.vermilion,.tile][i%3],seg: 12) }; return m }
/// 蹲坐的猫，三花：圆头、立耳、尾巴绕到脚前
func cat(_ sd: Int) -> Mesh { let m = Mesh(); let w: Mat = .brocade, o: Mat = .garment, p: Mat = .lacquerBlack // 坐姿三花猫：脸朝 +z，坐高约 0.46
  func blob(_ c: V3,_ r: V3,_ mt: (V3) -> Mat) { let nu = 44, nv = 28; func P(_ i: Int,_ j: Int) -> V3 { let t = -Float(i)/Float(nu)*2 * .pi, a = (0.002+0.996*Float(j)/Float(nv)) * .pi; return c+V3(sin(a)*cos(t)*r.x,-cos(a)*r.y,sin(a)*sin(t)*r.z) }; for i in 0..<nu { for j in 0..<nv { let a = P(i,j), b = P(i+1,j), d = P(i,j+1), e = P(i+1,j+1); m.quad(a,b,e,d,mt((a+b+d+e)/4)) } } }
  // 花斑：背上左橘右黑，头顶两块，从脖子到前胸全白
  func coat(_ q: V3) -> Mat { let n = 0.018*sin(q.x*61+q.y*37)+0.014*sin(q.z*53-q.y*41); if q.y > 0.285 { if q.z > 0.088+n || q.y < 0.345+n { return w }; return q.x < -0.012+n ? o : q.x > 0.020+n ? p : w }; if q.z > 0.030+n { return w }; let a = V3(q.x+0.060,q.y-0.185,q.z+0.085), b = V3(q.x-0.055,q.y-0.120,q.z+0.120); return length(a*V3(1,0.85,1)) < 0.088+n ? o : length(b*V3(1,0.9,1)) < 0.080+n ? p : w }
  blob(V3(0,0.105,-0.055),V3(0.104,0.108,0.118),coat); blob(V3(0,0.185,-0.020),V3(0.082,0.120,0.092),coat); blob(V3(0,0.250,0.012),V3(0.064,0.070,0.066),coat); blob(V3(0,0.195,0.048),V3(0.056,0.095,0.048),coat)
  for s in [Float(-1),1] { blob(V3(s*0.076,0.072,0.002),V3(0.044,0.072,0.082),coat); blob(V3(s*0.078,0.016,0.062),V3(0.028,0.017,0.046)) { _ in w }; m.limb([V3(s*0.030,0.200,0.066),V3(s*0.034,0.100,0.084),V3(s*0.034,0.018,0.088)],0.024,0.019,w,seg: 14); blob(V3(s*0.034,0.015,0.104),V3(0.024,0.016,0.032)) { _ in w } }
  blob(V3(0,0.352,0.042),V3(0.090,0.072,0.078),coat); for s in [Float(-1),1] { blob(V3(s*0.020,0.330,0.106),V3(0.026,0.020,0.022)) { _ in w }; blob(V3(s*0.058,0.338,0.066),V3(0.036,0.036,0.044)) { _ in w } }
  for s in [Float(-1),1] { let c: Mat = s < 0 ? o : p; for k in 0..<18 { let t = Float(k)/18; m.box(V3(s*(0.054+t*0.014),0.398+t*0.080,0.034-t*0.004),V3(0.066*(1-t)+0.004,0.0050,0.026*(1-t*0.6)),c); if t > 0.10 && t < 0.72 { m.box(V3(s*(0.054+t*0.014),0.398+t*0.080,0.049-t*0.010),V3(0.034*(1-t),0.0050,0.008),.maple) } }
    m.box(V3(s*0.040,0.358,0.112),V3(0.022,0.030,0.018),.lacquerBlack); m.box(V3(s*0.040-0.005,0.367,0.122),V3(0.008,0.009,0.006),.brocade) }
  m.box(V3(0,0.342,0.128),V3(0.014,0.009,0.010),.maple)
  m.limb([V3(0.010,0.034,-0.150),V3(0.090,0.026,-0.150),V3(0.150,0.024,-0.075),V3(0.150,0.024,0.030),V3(0.100,0.026,0.110),V3(0.050,0.028,0.132)],0.026,0.018,o,seg: 14); blob(V3(0.052,0.028,0.132),V3(0.030,0.022,0.022)) { _ in p }
  for i in 0..<44 { let a = Float(i)/44*2 * .pi; m.box(V3(cos(a)*0.066,0.284-0.010*sin(a),0.020+sin(a)*0.066),V3(0.013,0.017,0.013),.vermilion) }; blob(V3(0,0.264,0.092),V3(0.015,0.015,0.013)) { _ in .gold }; return m }
/// 檐塔：层层小檐叠成的高楼，顶上相轮是天线环
func skyTower(_ w: Float, _ floors: Int, _ sd: Int) -> Mesh { var g = RNG(sd); let m = Mesh(); let fh: Float = 3.4; var y: Float = 0; var a = w; let grp = 4+g.i(3); var k = 0
  while k < floors { let n = min(grp, floors-k); let h = Float(n)*fh; m.box(V3(0,y+h/2,0),V3(a,h,a),sd%3 == 0 ? .woodDark : .tile); for s in 0..<4 { let f = Mesh(); let nb = max(4,Int(a/2.2)); for i in 0...nb { f.box(V3(-a/2+a*Float(i)/Float(nb),y+h/2,a/2+0.1),V3(0.32,h,0.4),i%nb == 0 ? .vermilion : .woodDark) }; for j in 0..<n { if hq { let r0 = g.i(nb+2)-2, rl = 1+g.i(4); for i in 0..<nb { let run = i >= r0 && i < r0+rl; if g.f() > (run ? 0.92 : 0.16) { continue }; for q in 0..<2 { f.box(V3(-a/2+a*(Float(i)+0.32+0.36*Float(q))/Float(nb),y+(Float(j)+0.54)*fh,a/2+0.02),V3(a/Float(nb)*0.24,fh*0.60,0.16),.glow) } } } else { for i in 0..<nb where g.f() < 0.62 { f.box(V3(-a/2+a*(Float(i)+0.5)/Float(nb),y+(Float(j)+0.52)*fh,a/2+0.02),V3(a/Float(nb)*0.66,fh*0.52,0.16),.glow) } }; f.box(V3(0,y+Float(j)*fh+0.15,a/2+0.16),V3(a,0.34,0.4),.woodDark) }
      // 小檐
      let ov: Float = 1.9; f.surf(12,3,.tile,uvS: V2(a+ov*2,2.4)) { u, v in let x = u*2-1; let ww = (a/2+ov)*(1-v)+(a/2-0.3)*v; return V3(x*ww,y+h-0.4+1.5*v+0.7*pow(abs(x),4)*(1-v),ww) }; f.box(V3(0,y+h-0.35,a/2+ov*0.86),V3(a+ov*1.5,0.16,0.22),.led); m.add(f,R4(Float(s) * .pi/2,V3(0,1,0))) }
    y += h+0.9; a *= 0.93; k += n }
  for s in 0..<4 { let f = Mesh(); f.surf(12,6,.tile,uvS: V2(a+4,4)) { u, v in let x = u*2-1; let ww = (a/2+2.4)*(1-v)+0.4*v; return V3(x*ww,y-0.4+a*0.62*pow(v,1.35)+0.9*pow(abs(x),4)*(1-v),ww) }; m.add(f,R4(Float(s) * .pi/2,V3(0,1,0))) }
  let ty = y+a*0.6; m.cyl(V3(0,ty-0.4,0),0.34,0.16,a*0.9,.copper,seg: 8); for i in 0..<7 { m.cyl(V3(0,ty+1.0+Float(i)*a*0.095,0),1.5-Float(i)*0.13,1.5-Float(i)*0.13,0.36,i%2 == 0 ? .led : .copper,seg: 16) }; return m }
/// 竖长霓虹：一列符号，给高楼用
func neonColumn(_ h: Float, _ sd: Int) -> Mesh { var g = RNG(sd); let m = Mesh(); let u: Float = 1.0; let n = Int(h/(u*4.2)); m.box(V3(0,h/2,-0.25),V3(4.2,h,0.3),.lacquerBlack); for s in [Float(-1),1] { m.box(V3(s*2.0,h/2,0),V3(0.22,h,0.22),.glow) }
  for k in 0..<n { let c = V3(0,h-2.6-Float(k)*4.2,0); switch g.i(5) { case 0: for i in 0..<28 { let a = Float(i)/28*2 * .pi; m.box(c+V3(cos(a)*1.3,sin(a)*1.3,0),V3(0.32,0.32,0.2),.glow) }; m.box(c,V3(1.0,0.3,0.2),.glow)
      case 1: m.box(c+V3(0,1.0,0),V3(2.8,0.3,0.2),.glow); m.box(c+V3(0,0.35,0),V3(2.2,0.28,0.2),.glow); for s in [Float(-1),1] { m.box(c+V3(s*0.8,-0.3,0),V3(0.3,2.6,0.2),.glow) }
      case 2: for i in 0..<3 { m.box(c+V3(0,1.1-Float(i)*1.0,0),V3(2.4,0.28,0.2),.glow) }; m.box(c,V3(0.3,2.6,0.2),.glow)
      case 3: m.box(c+V3(-0.7,0,0),V3(0.3,2.6,0.2),.glow); m.box(c+V3(0.7,0,0),V3(0.3,2.6,0.2),.glow); for i in 0..<3 { m.box(c+V3(0,1.15-Float(i)*1.15,0),V3(1.7,0.28,0.2),.glow) }
      default: for i in 0..<10 { let t = Float(i)/9; m.box(c+V3(-t*1.2,1.2-t*2.4,0),V3(0.34,0.34,0.2),.glow); m.box(c+V3(t*1.2,1.2-t*2.4,0),V3(0.34,0.34,0.2),.glow) }; m.box(c+V3(0,0.1,0),V3(1.8,0.28,0.2),.glow) } }; return m }
func vn(_ x: Float,_ y: Float) -> Float { let i = floor(x), j = floor(y); let a = x-i, b = y-j; let u = a*a*(3-2*a), v = b*b*(3-2*b); func h(_ p: Float,_ q: Float) -> Float { let s = sin(p*127.1+q*311.7)*43758.547; return s-floor(s) }; let p = h(i,j)*(1-u)+h(i+1,j)*u, q = h(i,j+1)*(1-u)+h(i+1,j+1)*u; return p*(1-v)+q*v }
