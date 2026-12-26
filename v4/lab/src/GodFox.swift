import Foundation
import simd
// 神狐：端坐在大鸟居背后的巨大全息。头顶为单位高 1，朝 +z；九尾在身后展开成光背，头后一圈由朔到望、再归于朔的月相
var godEye: (Float) -> Float = { _ in 1 }      // 睁眼程度 0…1
var godBow: (Float) -> Float = { _ in 0 }      // 低头程度 0…1
/// 毛皮：u 的小数记“离尾尖多近”，v 记烘好的明暗。方块面只有六个朝向，形体的转折要靠原来的平滑法线先算好：月亮在背后，所以轮廓和朝上的面最亮，正面留一点从城里返上来的光
func furPart(_ m: Mesh,_ part: Float,_ along: Bool,_ f: () -> Void) { let s = m.vtx.count; f(); for i in s..<m.vtx.count { m.vtx[i].u = part+0.01+(along ? 0.97*min(1,max(0,m.vtx[i].v)) : 0); let n = normalize(V3(m.vtx[i].nx,m.vtx[i].ny,m.vtx[i].nz)); let up = 0.5+0.5*n.y; let rim = pow(1-min(1,abs(n.z)),1.35); let front = max(0,dot(n,normalize(V3(-0.28,0.42,0.86)))); m.vtx[i].v = min(1,0.02+0.70*rim*(0.25+0.75*up)+0.30*pow(front,3)+0.07*up) } }
func godFox(_ t: Float) -> Mesh { let m = Mesh(); let br = 0.006*sin(t*0.9); let bow = godBow(t), eye = godEye(t)
  // 九尾：一层压一层的扇面，尾尖外卷，摆得极慢
  for k in 0..<8 { let q = (Float(k)-3.5)*1.13; let back: Float = k%2 == 0 ? 0 : 0.075; let sw = 0.045*sin(t*0.42+q*0.85); let a0 = q*0.335; let L: Float = 1.44-0.045*abs(q)*abs(q)*0.55-(k%2 == 0 ? 0 : 0.10); let sg: Float = q > 0 ? 1 : -1
    var p: [V3] = []; for i in 0...7 { let s = Float(i)/7; let a = a0*(0.55+0.45*s)+sg*(0.10*sin(s*3.6-0.5)+0.30*pow(max(0,s-0.62)/0.38,2)*0.55)+sw*s*s; p.append(V3(q*0.018+sin(a)*L*s,0.10+cos(a)*L*s,-0.17-back-0.10*sin(s*3.14)-0.012*abs(q))) }
    furPart(m,18,true) { m.tubeR(p,[0.030,0.046,0.070,0.092,0.102,0.092,0.060,0.003],0.62,nu: 26,nv: 44) } }
  // 第九尾绕到身前，盘在脚边
  furPart(m,18,true) { m.tubeR([V3(0.16,0.09,-0.16),V3(0.34,0.075,-0.02),V3(0.33,0.065,0.20),V3(0.16,0.060,0.33),V3(-0.06,0.055,0.35),V3(-0.24,0.060,0.27)],[0.040,0.070,0.082,0.078,0.058,0.003],0.80,nu: 22,nv: 40) }
  // 身体：后腿坐地，胸毛蓬起，前足并拢
  furPart(m,15,false) { m.tubeR([V3(0,0.02,-0.10),V3(0,0.18,-0.085),V3(0,0.36,-0.045),V3(0,0.54,-0.005),V3(0,0.68,0.02),V3(0,0.78,0.035)],[0.150,0.200+br,0.168+br,0.122,0.084,0.072],0.92,nu: 40,nv: 50)
    m.ellip(V3(0,0.460,0.065),V3(0.108+br,0.165,0.080),36,28); m.ellip(V3(0,0.60,0.050),V3(0.084,0.12,0.070),32,24)
    for s in [Float(-1),1] { m.ellip(V3(s*0.165,0.155,-0.02),V3(0.105,0.160,0.165),32,24); m.ellip(V3(s*0.175,0.030,0.115),V3(0.062,0.032,0.095),24,16); m.tubeR([V3(s*0.078,0.44,0.075),V3(s*0.076,0.30,0.120),V3(s*0.066,0.16,0.142),V3(s*0.062,0.035,0.150)],[0.062,0.050,0.038,0.036],0.95,nu: 22,nv: 26); m.ellip(V3(s*0.062,0.026,0.180),V3(0.044,0.027,0.062),22,14) }
    // 胸前三撮尖毛
    // 胸前一层层细长的毛束，长短错开，越往下越长
    var g = RNG(19); for r in 0..<9 { let t = Float(r)/8; let y0 = 0.800-0.400*t, n = 9+r%2, rx = 0.066+0.052*sin(min(1,t*1.25)*1.57), l = 0.085+0.110*t; for i in 0..<n { let a = ((Float(i)+0.5)/Float(n)*2-1)*1.55+g.r(-0.07,0.07); let L = l*g.r(0.75,1.25); let c = V3(sin(a)*rx,y0+g.r(-0.012,0.012),0.024+cos(a)*rx*0.90); let o = V3(sin(a),0,cos(a)*0.9); let w = 0.0275*g.r(0.8,1.15); m.tubeR([c-o*0.030+V3(0,0.03,0),c+o*0.014-V3(0,L*0.40,0),c+o*(0.016+0.010*g.f())-V3(sin(a) * -0.012,L,0)],[w,w*0.78,0.001],0.70,nu: 12,nv: 14) } } }
  // 头：窄吻、宽颊、长耳；bow 让它慢慢低头看向脚下
  let H = T4(V3(0,0.80,0.045))*R4(0.10+0.30*bow,V3(1,0,0)); let h0 = m.vtx.count
  furPart(m,15,false) { m.ellip(V3(0,0.092,0.022),V3(0.098,0.092,0.104),40,28); m.ellip(V3(0,0.056,0.078),V3(0.052,0.046,0.070),30,20); m.tubeR([V3(0,0.064,0.100),V3(0,0.046,0.170),V3(0,0.030,0.235),V3(0,0.022,0.282)],[0.042,0.030,0.0215,0.012],0.90,nu: 24,nv: 22)
    for s in [Float(-1),1] { for (dy,l,z) in [(Float(0.052),Float(0.078),Float(0.01)),(0.006,0.050,0.025),(0.092,0.058,-0.01)] { m.tubeR([V3(s*0.062,dy+0.034,z+0.02),V3(s*(0.074+l*0.50),dy-0.004,z),V3(s*(0.074+l),dy-0.066,z-0.02)],[0.050,0.034,0.002],0.55,nu: 16,nv: 14) }
      m.tubeR([V3(s*0.056,0.140,0.012),V3(s*0.072,0.235,0.004),V3(s*0.092,0.372,-0.018)],[0.046,0.037,0.002],0.42,nu: 22,nv: 26) } }
  holoPart(m,16) { for s in [Float(-1),1] { m.tubeR([V3(s*0.060,0.182,0.028),V3(s*0.073,0.245,0.018),V3(s*0.087,0.330,0.000)],[0.020,0.017,0.002],0.36,nu: 14,nv: 16)
      // 隈取：眼尾上挑的朱线、颊上两道
      m.limb([V3(s*0.052,0.112,0.112),V3(s*0.068,0.122,0.096),V3(s*0.082,0.142,0.066),V3(s*0.090,0.168,0.034)],0.0052,0.0030,.silk,seg: 8); m.limb([V3(s*0.060,0.056,0.128),V3(s*0.084,0.046,0.096),V3(s*0.108,0.026,0.052)],0.0058,0.0020,.silk,seg: 8); m.limb([V3(s*0.054,0.034,0.130),V3(s*0.074,0.020,0.100),V3(s*0.092,-0.002,0.062)],0.0050,0.0020,.silk,seg: 8) }
    
    // 额上一枚上弦的月牙
    }; furPart(m,19,false) { m.ellip(V3(0,0.028,0.290),V3(0.0100,0.0078,0.009),14,10); for s in [Float(-1),1] { m.ellip(.zero,V3(0.0330,0.0060+0.0085*eye,0.010),22,14,xf: T4(V3(s*0.050,0.091,0.1085))*R4(s*0.50,V3(0,1,0))*R4(s*0.30,V3(0,0,1))) } }; holoPart(m,7) { for i in 0..<15 { let a = -1.25+Float(i)/14*2.5; let w = 0.0062*cos(a*1.20)+0.0010; m.ellip(V3(sin(a*1.25)*0.024,0.178-cos(a*1.25)*0.023,0.088+0.010*cos(a)),V3(w,w,0.010),10,8) } }
  do { let e0 = m.vtx.count; for s in [Float(-1),1] { m.ellip(.zero,V3(0.0270,0.0012+0.0074*eye,0.011),22,12,xf: T4(V3(s*0.050,0.091,0.1155))*R4(s*0.50,V3(0,1,0))*R4(s*0.30,V3(0,0,1))) }; for i in e0..<m.vtx.count { m.vtx[i].u = 17.5; m.vtx[i].v = eye } }
  for i in h0..<m.vtx.count { let p = xp(H,V3(m.vtx[i].px,m.vtx[i].py,m.vtx[i].pz)), n = xd(H,V3(m.vtx[i].nx,m.vtx[i].ny,m.vtx[i].nz)); m.vtx[i].px = p.x; m.vtx[i].py = p.y; m.vtx[i].pz = p.z; m.vtx[i].nx = n.x; m.vtx[i].ny = n.y; m.vtx[i].nz = n.z; }
  // 注连绳与胸前的宝珠
  holoPart(m,7) { for k in 0..<54 { let a = Float(k)/54*2 * .pi; m.ellip(V3(sin(a)*0.128,0.640-0.034*cos(a),0.040+cos(a)*0.122),V3(0.0085,0.011,0.0085),8,6) }; m.ellip(V3(0,0.572,0.172),V3(0.030,0.030,0.030),22,16) }
  return m }
let haloC = V3(0,0.905,-0.115)
func godHalo() -> Mesh { let m = Mesh()
  // 光背：细环上十五枚月相，由朔渐盈到望，再渐亏归朔
  let hc = V3(0,0.905,-0.115), hr: Float = 0.405; do { let rot: Float = 0; m.limb((0...120).map { let a = Float($0)/120*2 * .pi; return hc+V3(sin(a)*(hr-0.056),cos(a)*(hr-0.056),0) },0.0017,0.0017,.glow,seg: 5)
    let n = 16; for k in 0..<n { let a = Float(k)/Float(n)*2 * .pi+rot; let c = hc+V3(sin(a)*hr,cos(a)*hr,0); var ph = Float(k)/Float(n)*2-0; if ph > 1 { ph = 2-ph }; let lit = 1-ph; let wax: Float = Float(k) < Float(n)/2 ? -1 : 1; let R: Float = 0.0300, R2: Float = 0.0276, g: Float = 0.0005, dz: Float = 0.0042; let N = Int(R/g)
      func bar(_ x0: Float,_ x1: Float,_ y: Float) { if x1-x0 < 0.0002 { return }; m.box(c+V3((x0+x1)*0.5,y,0),V3(x1-x0,g*1.02,dz),.glow) }
      for iy in -N...N { let y = (Float(iy)+0.0)*g; let hw = sqrt(max(0,R*R-y*y)), hi = sqrt(max(0,R2*R2-y*y)); let term = max(-hw,hw*(1-2*lit)); if lit > 0.02 { if wax > 0 { bar(term,hw,y) } else { bar(-hw,-term,y) } }; bar(-hw,-hi,y); bar(hi,hw,y) } } }
  return m }
