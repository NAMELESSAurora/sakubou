import Foundation
import simd
// ───────── 金树脚下的小东西：跟树、岛用同一把尺子（2.75 厘米一格），细节靠造型，不靠贴图 ─────────
let GS: Float = 0.0275
@inline(__always) func bxd(_ p: V3,_ c: V3,_ h: V3) -> Bool { let q = abs(p-c); return q.x <= h.x && q.y <= h.y && q.z <= h.z }
/// 点到线段：返回距离和走到哪了
@inline(__always) func sgd(_ p: V3,_ a: V3,_ b: V3) -> (Float,Float) { let d = b-a; let u = min(max(dot(p-a,d)/dot(d,d),0),1); return (length(p-a-d*u),u) }
/// 鸟居：柱子微微内倾，黑色根卷，贯、楔、额束，笠木两头翘起，挂一条注连绳
func tinyTorii() -> VG { let s = GS; let V = VG(s,V3(-0.82,-0.12,-0.16),V3(0.82,1.30,0.16)); let red = V3(0.80,0.17,0.10), dk = V3(0.085,0.075,0.105), gd = V3(0.92,0.70,0.28), st = V3(0.80,0.68,0.42)
  V.fill(V3(-0.82,-0.12,-0.16),V3(0.82,1.30,0.16)) { p,i in let ax = abs(p.x); let c = 0.085*pow(ax/0.76,2.7); let n = hash3(i.x,i.y/3,i.z)
    let px = 0.500-0.035*max(0,p.y); let r = length(V2(ax-px,p.z)); if p.y < 0.13 { if r < 0.088 { return vx(p.y > 0.105 ? gd : dk,p.y > 0.105 ? 4 : 0) } } else if p.y < 1.04 && r < 0.060 { return vx(red*(0.86+0.20*n)) }
    if p.y >= 0.800 && p.y < 0.885 && ax < 0.655 && abs(p.z) < 0.030 { return vx(red*(ax > 0.628 ? 0.55 : 0.88+0.14*n)) }
    if p.y >= 0.885 && p.y < 0.912 && abs(ax-0.47) < 0.075 && abs(p.z) < 0.040 { return vx(dk) }
    if ax < 0.085 && p.y >= 0.850 && p.y < 1.03 && p.z > -0.03 && p.z < 0.062 { let e = ax > 0.057 || p.y < 0.878 || p.y > 1.002; return vx(e ? dk : gd,e ? 0 : 4) }
    if p.y >= 1.030+c && p.y < 1.088+c && ax < 0.700 && abs(p.z) < 0.046 { return vx(red*(0.92+0.12*n)) }
    if p.y >= 1.088+c && p.y < 1.116+c && ax < 0.735 && abs(p.z) < 0.062 { return vx(red*0.72) }
    if p.y >= 1.116+c && p.y < 1.172+c && ax < 0.770 && abs(p.z) < (p.y < 1.144+c ? 0.090 : 0.060) { return ax > 0.742 ? vx(gd,4) : vx(dk*(1+0.5*n)) }
    let rp = 0.735-0.085*(1-pow(ax/0.47,2)); if ax < 0.45 { let d = length(V2(p.y-rp,p.z)); let tw = sin(p.x*58+atan2(p.z,p.y-rp)*2); if d < 0.034+0.004*tw { return vx(st*(0.80+0.24*tw)) }
      for q in [Float(0.115),0.305] { let u = rp-0.03-p.y; if u >= 0 && u < 0.165 { let k = Int(u/0.055); let o = q+(k%2 == 0 ? -0.018 : 0.018); if abs(ax-o) < 0.028 && p.z > 0 && p.z < 0.028 { return vx(V3(0.90,0.90,0.94)*(1-0.05*Float(k)),5) } } } }
    return 0 }; return V }
/// 石灯：六面，基坛、竿、中台、火袋、笠、宝珠
func tinyLantern() -> VG { let s = GS; let V = VG(s,V3(-0.26,-0.08,-0.26),V3(0.26,0.78,0.26)); func oct(_ p: V3) -> Float { max(max(abs(p.x),abs(p.z)),(abs(p.x)+abs(p.z))*0.72) }
  V.fill(V3(-0.26,-0.08,-0.26),V3(0.26,0.78,0.26)) { p,i in let o = oct(p), r = length(V2(p.x,p.z)), y = p.y; var c = pick([V3(0.24,0.25,0.31),V3(0.37,0.38,0.45),V3(0.52,0.52,0.58)],fb3(p*V3(9,16,9)+3,2)*1.4+0.15*hash3(i.x,i.y,i.z)); func moss(_ k: Float) -> UInt32 { let m = ss(0.42,0.62,fb3(p*11+7,2)+k); return vx(mix(c,V3(0.22,0.36,0.15),m*0.8)) }
    if y < 0.055 { return o < 0.200 ? moss(0.10) : 0 }; if y < 0.110 { return o < 0.150 ? moss(0.04) : 0 }
    if y < 0.330 { let b: Float = abs(y-0.22) < 0.016 ? 0.018 : 0; return r < 0.062+b+0.018*pow(abs(y-0.22)/0.11,2) ? vx(c) : 0 }
    if y < 0.385 { return o < 0.085+(y-0.330)*1.25 ? vx(c*1.05) : 0 }
    if y < 0.525 { if o > 0.106 { return 0 }; let l = min(abs(p.x),abs(p.z)); let fr = max(abs(p.x),abs(p.z)); if l < 0.056 && y > 0.405 && y < 0.505 { if fr > 0.080 { return l < 0.012 || abs(y-0.455) < 0.012 ? vx(c*0.5) : 0 }; return vx(V3(1.0,0.60,0.24),2) }; return vx(c) }
    if y < 0.655 { let u = (y-0.525)/0.130; let R = 0.235*pow(1-u,0.72)+0.030; let up = 0.030*ss(0.15,0.24,o); if o < R && y > 0.525+up*0.4 { return moss(u < 0.6 ? 0.12 : 0) }; return 0 }
    if y < 0.760 { let q = (y-0.695)/0.055; let R = 0.050*pow(max(0,1-q*q),0.5)+(y > 0.735 ? 0.012 : 0); if y < 0.670 && r < 0.055 { return vx(c) }; if r < max(R,0.016) { c *= 1.1; return vx(c) } }; return 0 }; return V }
/// 小船：两层船板、朱漆船舷、翘起的水押，舱里点着灯，船头挑一盏提灯，船尾一支橹，甲板上捆着竹子
func tinyBoat() -> VG { let s = GS; let L: Float = 1.05, B: Float = 0.27; let lo = V3(-1.42,-0.12,-0.46), hi = V3(1.42,1.02,0.46); let V = VG(s,lo,hi); let wd = V3(0.46,0.29,0.175), dk = V3(0.125,0.085,0.075), red = V3(0.72,0.13,0.080), gd = V3(0.92,0.70,0.28)
  func bw(_ u: Float) -> Float { let a = max(0,1-pow(abs(u),u > 0 ? 2.6 : 4.2)); return B*pow(a,0.72)+(u < 0 ? 0.035 : 0.012) }; func sheer(_ u: Float) -> Float { 0.185+(u > 0 ? 0.235 : 0.120)*pow(abs(u),2.4) }; func keel(_ u: Float) -> Float { -0.075+(u > 0 ? 0.30 : 0.17)*pow(abs(u),3.4) }
  V.fill(lo,hi) { p,i in let u = p.x/L, z = abs(p.z); let n = hash3(i.x/5,i.y,i.z)
    if abs(u) <= 1 { let k = keel(u), h = sheer(u); let v = (p.y-k)/(h-k); if v >= 0 && v < 1 { let w = bw(u)*(0.52+0.48*pow(v,0.62)); if z < w { let inn = z < w-0.055 && v > 0.30; let fl = p.y < 0.055+max(0,k)
          if inn && !fl { } else if inn { return vx(wd*((i.x &+ 400)%5 == 0 ? 0.72 : 1.12+0.16*n)) } else { if v > 0.86 { return vx(red*(0.95+0.2*n)) }; let q = v*3.2; let sm = abs(fract(q)-0.5) > 0.41; return vx(sm ? dk : wd*(0.60+0.52*floor(q)/3+0.20*n)) } } }
      // 船舷压一条深色的边
      if p.y >= h && p.y < h+0.030 && z < bw(u)+0.018 && z > bw(u)-0.048 { return vx(dk*1.5) } }
    // 水押：船头那根翘起来的木头，包金
    let (d,w) = sgd(p,V3(0.965,0.24,0),V3(1.235,0.60,0)); if d < 0.044-0.012*w { return w > 0.62 ? vx(gd) : vx(dk*1.3) }
    // 舱：柱、腰板、障子
    let x0: Float = -0.62, x1: Float = 0.24, hz: Float = 0.180; if p.x > x0 && p.x < x1 && z < hz && p.y > 0.05 && p.y < 0.475 { let ex = min(p.x-x0,x1-p.x), side = z > hz-0.030, end = ex < 0.030; if side || end { let a = side ? p.x-x0 : z; let bay = side ? (x1-x0)/4 : 0.18; let q = a-bay*floor(a/bay); if q < 0.028 || (side && end) || p.y > 0.445 { return vx(dk*1.4) }; if p.y < 0.185 { return vx(wd*(0.80+0.25*n)) }; if p.y < 0.212 { return vx(dk*1.4) }; let g1 = abs(q-bay*0.5) < 0.015, g2 = abs(p.y-0.33) < 0.015; if g1 || g2 { return vx(V3(0.30,0.17,0.09)) }; return vx(V3(0.80,0.42,0.155)*(0.72+0.35*exp(-pow((p.y-0.30)/0.10,2))),2) }; return 0 }
    // 顶：弧形的桧皮，一条条压着，檐口一线金
    if p.x > x0-0.085 && p.x < x1+0.085 && z < 0.262 { let y0 = 0.470+0.135*(1-pow(z/0.262,2)); let ex = min(p.x-x0,x1-p.x)+0.085; if p.y >= y0 && p.y < y0+0.052 { if ex < 0.028 { return vx(gd) }; let rb = Int(floor((p.x+5)/0.11)); let f = fract((p.x+5)/0.11); return vx(V3(0.215,0.165,0.150)*(f < 0.26 ? 0.62 : 1.05+0.35*hash2(rb,i.z)+0.4*(p.y-y0)/0.05)) }; if z < 0.036 && p.y >= y0 && p.y < y0+0.095 { return ex < 0.055 ? vx(gd) : vx(dk*1.5) } }
    // 檐下三盏小红灯
    for q in [Float(-0.47),-0.19,0.09] { let c = V3(q,0.405,0.232); let e = (V3(p.x,p.y,z)-c)/V3(0.036,0.046,0.036); if length(e) < 1 { return vx(V3(0.95,0.17,0.07),2) }; if abs(p.x-q) < 0.014 && abs(z-0.232) < 0.014 && p.y > 0.44 && p.y < 0.50 { return vx(dk) } }
    // 船头的提灯：弯竿、红绳、一圈圈竹骨
    let a = V3(0.52,0.10,0), b = V3(0.60,0.62,0), c = V3(0.74,0.88,0), e = V3(0.93,0.90,0); if min(sgd(p,a,b).0,min(sgd(p,b,c).0,sgd(p,c,e).0)) < 0.031 { return vx(wd*1.15) }; if abs(p.x-0.93) < 0.014 && z < 0.014 && p.y > 0.80 && p.y < 0.90 { return vx(red) }
    let lp = p-V3(0.93,0.680,0); if abs(lp.y) < 0.135 { let r = length(V2(lp.x,lp.z)); if abs(lp.y) > 0.108 { return r < 0.054 ? vx(dk) : 0 }; let R = 0.100*pow(max(0,1-pow(lp.y/0.150,2)),0.5); if r < R { let rb = (i.y &+ 400)%2 == 0; return vx(rb ? V3(1.0,0.60,0.24) : V3(0.86,0.42,0.14),2) } }
    if abs(p.x-0.93) < 0.014 && z < 0.014 && p.y > 0.47 && p.y < 0.55 { return vx(red) }
    // 橹
    let (o,t) = sgd(p,V3(-0.80,0.50,0.10),V3(-1.36,-0.08,0.36)); if o < (t > 0.62 ? 0.040 : 0.019) { return vx(wd*(t > 0.62 ? 0.75 : 1.25)) }
    // 甲板上的一捆竹子
    for (k,q) in [(-0.045 as Float,0.082 as Float),(0.022,0.080),(-0.012,0.132)].enumerated() { let l = V2(p.z-q.0,p.y-q.1); if length(l) < 0.034 && p.x > 0.27 && p.x < 0.70-0.04*Float(k) { let f = fract(p.x*5.2+Float(k)*0.37); return vx(f < 0.12 ? V3(0.52,0.54,0.28) : V3(0.21,0.40,0.17)*(0.9+0.25*n)) } }
    return 0 }; return V }
/// 鹤：黑颈、丹顶、垂下的黑尾羽，两条腿往后伸
func tinyCrane() -> (VG,VG) { let s = GS; let w = V3(0.74,0.76,0.84), k = V3(0.10,0.10,0.14); let V = VG(s,V3(-0.95,-0.22,-0.16),V3(1.12,0.30,0.16)); V.fill(V3(-0.95,-0.22,-0.16),V3(1.12,0.30,0.16)) { p,i in let e = p/V3(0.36,0.100,0.095); if length(e) < 1 { return vx(w*(p.y < 0 ? 0.82 : 1)) }
      let a = V3(0.28,0.03,0), b = V3(0.56,0.015,0), c = V3(0.86,0.085,0); let q1 = sgd(p,a,b), q2 = sgd(p,b,c); if q1.0 < 0.056-0.018*q1.1 { return vx(q1.1 > 0.55 ? k : w) }; if q2.0 < 0.036 { return vx(q2.1 > 0.62 && p.y > 0.06 ? w : k) }
      if length((p-V3(0.90,0.095,0))/V3(0.062,0.044,0.040)) < 1 { return vx(p.y > 0.105 ? V3(0.82,0.12,0.08) : w) }; if p.x > 0.94 && p.x < 1.09 && abs(p.z) < 0.015 && abs(p.y-0.088) < 0.016 { return vx(V3(0.56,0.50,0.34)) }
      let u = (-0.24-p.x)/0.30; if u > 0 && u < 1 && abs(p.z) < 0.085*(1-u*0.55) && abs(p.y-(0.02-0.10*u*u)) < 0.034 { return vx(k) }
      for z in [Float(-0.028),0.028] { if sgd(p,V3(-0.20,-0.06,z),V3(-0.90,-0.075,z)).0 < 0.015 { return vx(k*1.3) } }; return 0 }
  let W = VG(s,V3(-0.62,-0.10,0),V3(0.42,0.30,1.28)); W.fill(V3(-0.62,-0.10,0),V3(0.42,0.30,1.28)) { p,i in let u = p.z/1.22; if u > 1 { return 0 }; let y = 0.115*sin(u*2.5); let le = 0.155+0.105*sin(u*2.7)-0.27*pow(u,3); let te = -0.245-0.040*sin(u*9)*ss(0,0.2,u)+0.05*u; let th: Float = u < 0.45 && p.x > le-0.10 ? 0.030 : 0.0145; if abs(p.y-y) > th { return 0 }
      if u > 0.60 { let v = (p.z-0.73)/0.49; let f = (le-p.x)/0.125; let id = floor(f); if id < 0 || id > 4 { return 0 }; let gap = fract(f) > 1-0.50*v; if gap || v > 1-0.13*id { return 0 }; return vx(v > 0.10+0.05*id ? k : w,v > 0.10+0.05*id ? 0 : 5) }
      if p.x > le || p.x < te { return 0 }; return p.x < te+0.115 ? vx(k) : vx(w*(p.x < te+0.20 ? 0.90 : 1),5) }; return (V,W) }
func demoTiny() { voxLib["@mtor"] = tinyTorii().multi("@mtor",2,2); voxLib["@mlan"] = tinyLantern().multi("@mlan",2,3,lamp: 0.25); voxLib["@mboat"] = tinyBoat().multi("@mboat",2,2,lamp: 0.40); let (b,w) = tinyCrane(); voxLib["@bird"] = b.multi("@bird",2,2); voxLib["@wing"] = w.multi("@wing",2,2)
  // 岛上放哪：顺着缓坡，正对镜头这一面
  isleUp = V2(isleTop(1.20,1.25)+0.16,isleTop(-0.95,1.35)+0.16); isleGate = [(1.9,3.0,0.10),(2.75,2.05,-0.35)].map { (x,z,a) in (V3(Float(x),isleTop(Float(x),Float(z))-0.03,Float(z)),Float(a)) }; isleLamp = [(1.05,3.35),(3.05,2.95),(3.60,1.75),(-1.1,3.2),(-2.6,2.3),(-3.3,1.0),(0.2,3.55)].map { (x,z) in V3(Float(x),isleTop(Float(x),Float(z))-0.03,Float(z)) }.filter { $0.y > 0.12 } }
