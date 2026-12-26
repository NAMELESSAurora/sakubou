import Foundation
import simd
// ───────── 初见舞台（原作本编「星降る海」）：海上的大鸟居、裂纹发光的台子、一圈十六块的看台、通到岸上的长桥 ─────────
// 比例从官方本编 live 片段上量的，都以主柱间距 D 为一：通高 1.5、横梁 2.3、水面内圈半径 4.25、看台外圈 6.05、台长 1.7、台宽 0.77、桥宽 0.36
let uD: Float = 18.4, uRi: Float = 78, uRo: Float = 111, uSea: Float = -1.15, uDk: Float = 1.45   // 台面离海 2.6
let uX: Float = -322
/// 按真实尺寸（一单位约一米）填一件体素；p 是格心
func vP(_ n: String,_ lo: V3,_ hi: V3,_ lamp: Float = 0,_ s: Float = CS,_ f: @escaping (V3) -> UInt32) { let V = VG(s,lo,hi); V.fill(lo,hi) { p,_ in f(p) }; voxLib[n] = V.multi(n,1,1,lamp: lamp) }
let nSal = V3(1.0,0.56,0.40), nPk = V3(1.0,0.20,0.44), nGd = V3(1.0,0.80,0.26), nCy = V3(0.36,0.88,1.0), uWd = V3(0.44,0.085,0.055), uWd2 = V3(0.30,0.060,0.045)
@inline(__always) func fr1(_ x: Float) -> Float { x-floor(x) }
@inline(__always) func nr(_ x: Float) -> Float { abs(x-x.rounded()) }
/// 五瓣花：返回离花瓣边多远（负的在里面）
func petal(_ x: Float,_ y: Float,_ r: Float) -> Float { let a = atan2(y,x)-PI/2, d = length(V2(x,y)); let k = abs(cos(2.5*a)); return d-r*(0.52+0.48*pow(k,0.55)-0.10*exp(-pow(sin(2.5*a),2)*40)) }
func wood(_ p: V3,_ c: V3 = uWd,_ ax: Int = 2) -> UInt32 { let q = ax == 2 ? V3(p.z*0.5,p.y*3.2,p.x*3.2) : ax == 0 ? V3(p.x*0.5,p.y*3.2,p.z*3.2) : V3(p.y*0.45,p.x*3.4,p.z*3.4); return vx(c*(0.80+0.42*vn3(q*1.3+V3(9,4,2)))) }

func umiKit() { let D = uD, hz = D/2
  // ── 横梁：笠木、两层三角格的岛木、贯、匾 ──
  func cv(_ az: Float) -> Float { 1.55*pow(az/21.1,2.5) }
  func top(_ p: V3) -> UInt32 { let ax = abs(p.x), az = abs(p.z); let y = p.y-cv(az)
    if y >= 25.95 { let end = 21.0+(y-25.95)*0.30; if az > end || y > 27.75 { return 0 }; let w: Float = y < 27.0 ? 2.05 : 2.35-(y-27.0)*1.9; let face = ax > w-0.07, tip = az > end-0.10
      if y > 27.0 { return ax < w ? (y < 27.13 ? vx(nSal,2) : vx(V3(0.115,0.030,0.028)*(nr(p.z/1.15) < 0.07 ? 1.9 : 1))) : 0 }; if ax > w+0.07 { return 0 }
      let ln = y < 26.23 || y > 26.86; if ln { return vx(nSal,2) }; if ax > w { return 0 }; if tip { return vx(nSal,2) }; if face { for c in [Float(0),8.3,-8.3] { let r = length(V2((p.z-c)/1.45,y-26.54)); if r < 0.20 && r > 0.09 { return vx(nSal,2) } }; let k = min(abs(p.z),abs(az-8.3)); if k > 1.0 && abs(y-26.54) < 0.05 && az < 20.3 { return vx(nSal*0.9,2) } }; return wood(p,uWd2) }
    if y >= 23.0 { let up = y > 24.75; let end: Float = up ? 18.9-(25.95-y)*0.35 : 17.7-(24.75-y)*0.42; if az > end { return 0 }; let w: Float = up ? 1.62 : 1.45; if ax > w+0.065 { return 0 }
      let row = up ? 2 : y > 23.875 ? 1 : 0; let y0: Float = [23.0,23.875,24.75][row], h: Float = [0.875,0.875,1.20][row]; let v = (y-y0)/h; let u = p.z/1.03+(row == 1 ? 0.5 : 0); let d = min(nr(u-v*0.5),nr(u+v*0.5))*1.03*0.86; let e = min(v,1-v)*h; let on = d < 0.058 || e < 0.066
      if ax > w { return on ? vx(nSal,2) : 0 }; if az > end-0.07 { return vx(nSal,2) }; if y < 23.07 && ax > 1.0 && nr(p.z/2.06) < 0.02 { return vx(nSal*0.6,2) }; return ax > w-0.13 ? vx(V3(0.52,0.105,0.050)) : wood(p,uWd2) }
    // 匾
    if az < 1.34 && p.y > 19.8 && p.y < 23.2 && ax < 0.62 { let q = V2(az,abs(p.y-21.52)); let wv = 0.05*sin(p.y*9)*sin(p.z*9); let e = min(1.30-q.x,1.62-q.y)+wv; if e < 0 { return 0 }; if e < 0.27 { return vx(e < 0.10 || e > 0.20 ? V3(1.0,0.86,0.36) : V3(0.95,0.62,0.14),2) }; if ax > 0.44 { return 0 }; return e < 0.36 ? vx(V3(0.62,0.44,0.16),4) : e < 0.42 ? vx(V3(1,0.80,0.30)*0.85,2) : vx(V3(0.70,0.42,0.08)*0.72,2) }
    // 贯：上面一道檐，下面一条粉线和一排花
    if p.y >= 19.2 && p.y < 19.95 { if az > 16.7 || ax > 1.02 { return 0 }; let ln = p.y < 19.36 || p.y > 19.76; if ln { return ax < 1.02 ? vx(nSal,2) : 0 }; return ax < 0.92 ? wood(p) : 0 }
    if p.y >= 16.95 && p.y < 19.2 { if az > 16.1 { return 0 }; let w: Float = 0.74; if ax > w+0.065 { return 0 }; let f = ax > w-0.02
      if f || ax > w { // 中间的水引结
        let q = V2(abs(p.z),p.y-18.05); if q.x < 1.35 { let l1 = length(V2((q.x-0.62)/1.15,(q.y-0.26-q.x*0.10)/0.62)); if abs(l1-0.46) < 0.10 && q.x > 0.05 { return vx(nPk,2) }; if abs(q.y+0.62*(q.x-0.02)+0.05) < 0.075 && q.x < 0.95 { return vx(nPk,2) }; if length(q) < 0.17 { return vx(V3(1,0.45,0.60),2) } }
        if abs(p.y-18.02) < 0.07 { return vx(nPk,2) }; let k = (p.z/0.915).rounded(); let d = petal(p.z-k*0.915,p.y-17.47,0.36); let br = Int(k) % 2 == 0; if br ? d < 0 && length(V2(p.z-k*0.915,p.y-17.47)) > 0.07 : abs(d+0.03) < 0.035 { return vx(br ? V3(1,0.74,0.66) : V3(0.85,0.24,0.20)*0.75,2) }; if p.y < 17.02 { return vx(nSal*0.55,2) } }
      return ax > w ? 0 : wood(p) }
    // 柱两侧的小檐
    if p.y >= 19.95 && p.y < 21.5 { let q = abs(az-hz)-1.02; if q > 0 && q < 2.3 && ax < 1.25 { let r = 21.35-0.42*q; if p.y < r && p.y > r-0.28 { return p.y < r-0.10 ? vx(nSal,2) : vx(uWd*0.7) }; if q < 1.45 && p.y <= r-0.28 && ax < 0.85 { return ax > 0.72 ? vx(V3(1,0.70,0.58)*0.9,2) : vx(uWd) } } }
    return 0 }
  let V = VG(CS,V3(-2.6,16.8,-22.3),V3(2.6,29.6,22.3)); V.fill(V3(-2.5,16.9,-22.2),V3(2.5,29.5,22.2)) { p,_ in top(p) }
  for (n,c) in ["月","夜","見"].enumerated() { let N = 13; for e in sgn(c,N) { let j = e/N, i = e%N; for sd in [Float(-1),1] { for a in 0..<1 { _ = a; let z = (Float(i)-6)*0.0625*(sd < 0 ? 1 : -1), y = 22.36-Float(n)*0.84-(Float(j)-6)*0.0625; V.put(V3(sd*0.475,y,z),vx(V3(1,0.97,0.78),2)) } } } }; voxLib["@u_top"] = V.multi("@u_top",1,1,lamp: 3.0)
  // 高潮那一下，整座鸟居从里到外烧亮：同一个外形，全是光
  let V2g = VG(CS,V3(-2.6,16.8,-22.3),V3(2.6,29.6,22.3)); V2g.fill(V3(-2.5,16.9,-22.2),V3(2.5,29.5,22.2)) { p,_ in let v = top(p); if v == 0 { return 0 }; let y = p.y-cv(abs(p.z)); if y > 27.13 { return vx(V3(0.10,0.03,0.03)) }; let b = abs(p.z) < 1.34 && p.y > 19.8 && p.y < 23.2 && abs(p.x) < 0.62; return vx(b ? V3(1,0.86,0.60) : mix(V3(1.0,0.50,0.30),V3(1.0,0.60,0.33),ss(18,27,p.y)*0.8)*(v>>24 == 3 ? 1.0 : 0.88),2) }; voxLib["@u_topG"] = V2g.multi("@u_topG",1,1,lamp: 3.0)
  // ── 主柱、副柱、横枋 ──
  func pil(_ p: V3,_ g: Bool) -> UInt32 { let r = length(V2(p.x,p.z)), an = atan2(p.z,p.x); if p.y > 22.15 && p.y < 23.05 { if r > 1.36 { return 0 }; return p.y < 22.30 || p.y > 22.88 ? vx(nSal,2) : vx(g ? V3(1,0.52,0.30)*0.9 : uWd,g ? 2 : 0) }; let R = 1.00+0.26*pow((23-p.y)/27,3); if r > R+0.065 || p.y > 22.2 { return 0 }
    if r > R { let q = abs(abs(an)-PI/2) > PI/2-0.62 ? min(abs(an),PI-abs(an)) : 9; let l = q*R; return !g && p.y > 10.0 && p.y < 11.1 && abs(l-0.26-(p.y-10.5)*0.10) < 0.08 ? vx(V3(1,0.52,0.42),2) : 0 }
    return g ? vx(mix(V3(1.0,0.66,0.30),V3(1.0,0.55,0.32),ss(2,18,p.y))*0.92,p.y > 2.4 ? 2 : 0) : wood(p,uWd*(p.y < 2 ? 0.7 : 1),1) }
  func sid(_ p: V3,_ g: Bool) -> UInt32 { let ax = abs(p.x), az = abs(p.z), m = max(ax,az), r = length(V2(p.x,p.z)); if p.y > 14.35 { let sf = 14.72+(1.95-m)*0.56; return m < 1.95 && p.y < sf && p.y > sf-0.32 ? (m > 1.84 || p.y < sf-0.24 && m > 1.5 ? vx(nSal,2) : vx(V3(0.115,0.032,0.030))) : m < 1.72 && p.y < 14.62 ? vx(uWd2) : 0 }
    if p.y > 13.55 { if m > 1.34 { return 0 }; return p.y < 13.68 || p.y > 14.18 || (m > 1.27 && min(ax,az) > 1.22) ? vx(nSal,2) : vx(g ? V3(1,0.56,0.30)*0.9 : uWd2,g ? 2 : 0) }
    let R = 0.74+0.16*pow((14-p.y)/18,3); if r > R+0.065 { return 0 }; if r > R { let l = min(az,ax); let b = (p.y > 12.0 && p.y < 13.0 && abs(l-0.20) < 0.065) || (abs(p.y-11.62) < 0.10 && l < 0.30); return b && !g ? vx(V3(1,0.52,0.42),2) : 0 }; return g ? vx(V3(1.0,0.64,0.30)*0.9,p.y > 2.4 ? 2 : 0) : wood(p,uWd*(p.y < 2 ? 0.7 : 1),1) }
  func tie(_ p: V3,_ g: Bool) -> UInt32 { let ax = abs(p.x), az = abs(p.z); let y = p.y > 9.5 ? p.y-11.0 : p.y-5.4; if y < 0 || y > 1.15 || ax > 9.1 { return 0 }; let e = ax > 8.72; if az > (e ? 0.44 : 0.38) { return 0 }; if e { return (y > 1.02 || y < 0.12) && ax > 8.9 ? vx(nSal,2) : vx(uWd2) }; if y > 1.03 && ax > 7.95 && ax < 8.7 { return vx(nSal,2) }; return g ? vx(V3(1.0,0.62,0.30)*0.9,2) : wood(p,uWd,0) }
  for g in [false,true] { let n = g ? "G" : ""; vP("@u_pil"+n,V3(-1.5,-4.6,-1.5),V3(1.5,23.1,1.5),2.4) { pil($0,g) }; vP("@u_sid"+n,V3(-2.1,-4.6,-2.1),V3(2.1,16.0,2.1),2.4) { sid($0,g) }; vP("@u_tie"+n,V3(-9.2,5.3,-0.6),V3(9.2,12.3,0.6),2.4) { tie($0,g) } }
  // ── 台子：黑石面，裂纹里透出蓝光；四周朱栏 ──
  vP("@u_plt",V3(-20.4,-4.7,-7.5),V3(11.7,1.75,7.5),2.6) { p in let az = abs(p.z); let ex = p.x < 0 ? -20-p.x : p.x-11.5
    if p.y < -0.95 { let lx = p.x-5.25*(p.x/5.25).rounded(); if length(V2(lx,az-5.9)) < 0.36 { return vx(V3(0.13,0.05,0.05)) }; if p.y > -2.3 && p.y < -1.9 && (abs(lx) < 0.18 && az < 6.4 || abs(az-5.9) < 0.18 && p.x > -19 && p.x < 10.6) { return vx(V3(0.13,0.05,0.05)) }; return 0 }
    if p.y < 0 { if az > 7.1 || ex > 0 { return 0 }; let rim = az > 6.86 || ex > -0.24; if p.y < -0.30 { return rim ? (p.y > -0.52 ? vx(nPk*0.9,2) : vx(uWd2)) : vx(V3(0.07,0.06,0.09)) }
      if rim { return vx(V3(0.17,0.10,0.11)) }; if p.y > -0.07 { let q = V3(p.x*0.52,3.7,p.z*0.52); let (d,_) = cel2(V2(q.x,q.z)); let m = vn3(V3(p.x*0.23+4,1.5,p.z*0.23)); if d < 0.022 && m > 0.44 && hash2(Int(floor(p.x*0.9))+400,Int(floor(p.z*0.9))+90) > 0.16 { return vx(mix(V3(0.26,0.40,1.0),V3(0.50,0.86,1.0),ss(0.45,0.72,m)),2) } }
      let t = hash2(Int(floor(p.x/1.75))+80,Int(floor(p.z/1.75))+30); let j = min(fr1(p.x/1.75),fr1(p.z/1.75)); return vx(V3(0.080,0.084,0.125)*(0.86+0.30*t)*(j < 0.035 ? 0.55 : 1)) }
    // 栏杆：两侧和台前，桥头和台前中间留口
    let side = az > 6.72 && az < 6.98 && ex < -0.10, front = ex < -0.12 && ex > -0.38 && az < 6.98 && (p.x < 0 || az > 3.6); if !side && !front { return 0 }; let u = side ? p.x : p.z; let k = nr(u/2.1)*2.1; let inn = side ? abs(az-6.85) : abs(ex+0.25); if k < 0.13 { return p.y < 1.22 ? vx(uWd) : p.y < 1.60 && length(V3(k*1.0,(p.y-1.38)*0.75,inn)) < 0.17 ? vx(mGold,4) : 0 }; if inn > 0.07 { return 0 }; return abs(p.y-1.02) < 0.07 || abs(p.y-0.60) < 0.05 ? vx(nPk*0.92,2) : abs(p.y-0.16) < 0.08 ? vx(uWd) : 0 }
  // 台前的小鸟居，木头本色，不亮
  vP("@u_st",V3(-0.7,0,-4.2),V3(0.7,8.8,4.2)) { p in let ax = abs(p.x), az = abs(p.z); let c = V3(0.225,0.150,0.120); let y = p.y-0.42*pow(az/3.95,2.4); if y > 7.75 { return y < 8.35 && az < 3.95+(y-7.75)*0.3 && ax < 0.55-(max(0,y-8.0))*0.7 ? wood(p,y > 8.05 ? c*0.55 : c) : 0 }; if y > 7.25 { return az < 3.5 && ax < 0.36 ? wood(p,c) : 0 }; if p.y > 5.55 && p.y < 6.15 { return az < 3.45 && ax < 0.20 ? wood(p,c) : 0 }; if p.y >= 6.15 && az < 0.30 && ax < 0.24 { return vx(V3(0.62,0.44,0.20),4) }; return length(V2(p.x,az-2.65)) < 0.33-0.012*p.y+(p.y < 0.6 ? 0.10 : 0) ? wood(p,p.y < 0.6 ? c*0.5 : c,1) : 0 }
  // ── 桥：八米一节，木板、朱栏、水里的架子 ──
  vP("@u_br",V3(-4,-4.8,-3.6),V3(4,1.6,3.6),2.6) { p in let az = abs(p.z); if p.y < -0.62 { if p.y < -1.05 { let lx = abs(p.x)-0.9; if length(V2(lx,az-2.35)) < 0.22 { return vx(V3(0.12,0.05,0.05)) }; if abs(p.y+2.2) < 0.16 && abs(lx) < 0.12 && az < 2.9 { return vx(V3(0.12,0.05,0.05)) }; return 0 }; return az < 3.0 && (abs(az-2.3) < 0.26 || abs(abs(p.x)-0.9) < 0.22) ? vx(V3(0.16,0.055,0.05)) : 0 }
    if p.y < -0.35 { if az > 3.35 { return 0 }; if az > 3.14 { return vx(uWd) }; let k = Int(floor(p.x/0.5)); return fr1(p.x/0.5) < 0.14 && p.y > -0.42 ? 0 : vx(V3(0.255,0.150,0.105)*(0.72+0.50*hash2(k+77,p.z > 0 ? 1 : 2))) }
    if az < 3.02 || az > 3.26 { return 0 }; let k = nr(p.x/2)*2; if k < 0.12 { return p.y < 0.86 ? vx(uWd) : p.y < 1.18 && length(V3(k,(p.y-1.0)*0.8,az-3.14)) < 0.15 ? vx(mGold,4) : 0 }; return abs(az-3.14) < 0.07 ? (abs(p.y-0.68) < 0.06 ? vx(nSal*0.86,2) : abs(p.y-0.26) < 0.05 ? vx(uWd) : 0) : 0 }
  // ── 看台：十六块，每块二十二度半，中间留一道水缝 ──
  vP("@u_dk",V3(-18.5,-1.7,-22.2),V3(17,0.75,22.2),5) { p in let X = p.x+94.5; let r = length(V2(X,p.z)); let g = X*sin(PI/16)-abs(p.z)*cos(PI/16)-0.75; if r < uRi || r > uRo || g < 0 { return 0 }; let e = min(min(r-uRi,uRo-r),g); if p.y > 0 { return e > 0.12 && e < 0.26 ? (p.y < 0.62 && nr(r*0.5) < 0.05 || abs(p.y-0.58) < 0.05 ? vx(V3(0.16,0.10,0.17)) : 0) : 0 }
    if p.y < -0.5 { return e < 1.4 && e > 0.8 || p.y > -0.9 && e > 0.3 ? vx(V3(0.050,0.050,0.085)) : 0 }; if e < 0.22 { return p.y < -0.22 && p.y > -0.36 ? vx(V3(0.20,0.50,0.95)*0.8,2) : vx(V3(0.075,0.070,0.120)) }; let a = Int(floor(r/2.75)), b = Int(floor(p.z/2.75)); return vx(V3(0.250,0.262,0.400)*(0.80+0.34*hash2(a+9,b+40))) }
  // ── 人：一小块五米半见方，二十来个，四种；手里的灯另做一件，好让一片片跟着歌摇 ──
  let kc = [V3(0.16,0.13,0.30),V3(0.11,0.17,0.34),V3(0.30,0.12,0.24),V3(0.09,0.22,0.28),V3(0.24,0.20,0.38),V3(0.36,0.30,0.44),V3(0.10,0.09,0.17)], hc = [V3(0.05,0.045,0.08),V3(0.16,0.09,0.10),V3(0.34,0.27,0.24),V3(0.10,0.10,0.20)]
  for q in 0..<4 { var g = RNG(UInt64(900+q)); let A = VG(CS,V3(-2.9,0,-2.9),V3(2.9,2.0,2.9)), B = VG(CS,V3(-2.9,1.2,-2.9),V3(2.9,2.9,2.9)); var P: [V2] = []; var n = 0; while P.count < 25 && n < 600 { n += 1; let c = V2(g.r(-2.5,2.5),g.r(-2.5,2.5)); if P.contains(where: { length($0-c) < 0.80 }) { continue }; P.append(c) }
    for (i,c) in P.enumerated() { let H = g.r(1.45,1.80), k = kc[Int(g.f()*6.99)]*g.r(0.8,1.25), h = hc[Int(g.f()*3.99)], w = g.r(0.20,0.27), up = g.f() < 0.72, sd: Float = g.f() < 0.5 ? -1 : 1; let ob = kc[Int(g.f()*6.99)]*1.5; for iy in 0..<Int(H/CS) { let y = (Float(iy)+0.5)*CS, v = y/H; for ix in -6...6 { for iz in -6...6 { let x = Float(ix)*CS, z = Float(iz)*CS; var on = false; var col = k; if v < 0.80 { let e = (x/(w*(1.08-0.20*v)))*(x/(w*(1.08-0.20*v)))+(z/(w*0.86))*(z/(w*0.86)); on = e < 1; if v > 0.50 && v < 0.58 { col = ob } } else { let r = length(V3(x,(y-H*0.90)*0.95,z)); on = r < 0.150; col = x*1 > 0.06 && z*z < 0.012 && v < 0.93 ? V3(0.55,0.42,0.38) : h }; if on { A.put(V3(c.x+x,y,c.y+z),vx(col)) } } } }
      if up { let ay = H*0.72; for a in 0..<10 { let u = Float(a)/9; A.put(V3(c.x+0.04,ay+u*(H*0.40),c.y+sd*(w*0.9+0.05*sin(u*3))),vx(k*0.9)) } }
      let lc = g.f(); let L = lc < 0.62 ? V3(0.34,0.80,1.0) : lc < 0.80 ? V3(0.80,0.95,1.0) : lc < 0.91 ? V3(0.30,0.52,1.0) : V3(0.74,0.46,1.0); let sy = up ? H*1.10 : H*0.62; for a in 0..<7 { for b in 0..<4 { B.put(V3(c.x+0.04+Float(b%2)*CS+(up ? 0 : 0.28),sy+Float(a)*CS,c.y+sd*w*0.95+Float(b/2)*CS),vx(L,2)) } }; _ = i }
    voxLib["@u_c\(q)"] = A.multi("@u_c\(q)",1,1); voxLib["@u_e\(q)"] = B.multi("@u_e\(q)",1,1) }
  // ── 夜空里的两条灯船：绿色的彩绦，一排灯笼，船底三个紫色喷口 ──
  vP("@u_sh",V3(-15.6,-5.2,-3.6),V3(15.6,7.2,3.6),3.2) { p in let u = p.x/14.6; let az = abs(p.z); let sh = 3.4*pow(abs(u),2.2)*(u < 0 ? 1.35 : 0.85); let dk = 1.1+sh; let kl = -3.0+5.4*pow(abs(u),3.0)*(u < 0 ? 1.1 : 0.7); let bw = 3.1*pow(max(0,1-pow(abs(u),2.6)),0.55); if abs(u) < 1.02 && p.y < dk && p.y > kl { let v = (p.y-kl)/max(0.2,dk-kl); let w = bw*pow(max(0.02,v),0.42); if az < w { if az > w-0.16 || p.y > dk-0.2 || v < 0.10 { if p.y > dk-0.55 && az > w-0.16 { return vx(uWd*0.9) }; if abs(p.y-(dk-1.15)) < 0.10 && az > w-0.09 && nr(p.x/1.75) < 0.09 { return vx(V3(1,0.52,0.26),2) }; let r = Int(floor((p.y+9)/0.42)); return vx(V3(0.150,0.150,0.205)*(0.78+0.36*hash2(r,p.z > 0 ? 3 : 5))) }; return 0 } }
    // 彩绦沿着船舷一荡一荡
    let sw = 0.32*abs(sin(p.x*1.05)); if abs(u) < 0.94 && abs(p.y-(dk-0.10-sw*0.55)) < 0.13 && abs(az-bw-0.05) < 0.14 { return vx(V3(0.34,0.95,0.34),2) }
    if p.y >= dk && abs(u) < 0.62 { let y = p.y-dk; if y < 2.1 && az < 1.9 { let c = nr(p.x/1.9)*1.9; if az > 1.68 { return c < 0.12 || y < 0.7 ? vx(uWd) : y > 1.72 ? vx(uWd*0.8) : 0 }; return y < 0.12 ? vx(V3(0.22,0.13,0.10)) : az < 1.35 && y < 1.5 && y > 0.12 && az > 1.22 ? mW(hash2(Int(floor(p.x/0.95))+70,3),0.8,0) : 0 }; let sf = 2.1+(2.55-az)*0.34; if az < 2.55 && y < sf+0.2 && y > sf-0.06 { return az > 2.42 ? vx(mGold,4) : vx(V3(0.070,0.100,0.150)*(nr(p.x/0.38) < 0.16 ? 1.7 : 1)) } }
    if abs(u) < 0.96 { let k = (p.x/1.9).rounded(); let d = V3(p.x-k*1.9,p.y-(dk+0.95+0.2*sin(k*2)),az-bw+0.25); if length(d) < 0.24 { return vx(V3(1,0.56,0.26),2) }; if abs(d.x) < 0.04 && abs(d.z) < 0.04 && p.y > dk && p.y < dk+0.95 { return vx(mInk) } }; if u < -0.9 && length(p-V3(-15.0,8.1-1.6,0)) < 0.42 { return vx(V3(1,0.72,0.50),2) }
    for c in [Float(-6.2),0,6.2] { let q = V2(p.x-c,p.z); let r = length(V2(q.x/1.5,q.y/1.05)); if r < 1 && p.y < -2.4 && p.y > -4.6 { return p.y < -4.0 ? (r > 0.35 ? vx(V3(0.44,0.40,1.0),2) : vx(V3(0.75,0.72,1.0),2)) : r > 0.78 || p.y > -2.9 ? vx(V3(0.10,0.10,0.16)) : 0 } }; return 0 }
  // ── 沉在水里发光的旧鸟居残片 ──
  let cy = V3(0.16,0.80,1.0); vP("@u_f0",V3(-9,-0.3,-2.2),V3(9,0.3,2.2),5) { p in let w = 1.5+0.02*p.x*p.x*0.3; if abs(p.z) > w || abs(p.x) > 8.6-0.5*abs(p.z) { return 0 }; let k = p.x/3.4; if nr(k) > 0.30 && abs(p.z+0.2) < 0.72 && abs(p.x) < 6.4 { return 0 }; return abs(p.y) < 0.2 ? vx(cy*(0.72+0.28*vn3(p*0.8)),2) : 0 }
  vP("@u_f1",V3(-7,-0.3,-2.6),V3(7,0.3,2.6),5) { p in let a = abs(p.z-0.25*p.x) < 0.95-0.05*p.x && abs(p.x) < 6.5; let b = abs(p.x-2.2) < 0.7 && p.z > -2.5 && p.z < 2.4; return (a || b) && abs(p.y) < 0.2 ? vx(cy*(0.70+0.30*vn3(p*0.7+4)),2) : 0 }
  vP("@u_f2",V3(-3.2,-0.3,-2.4),V3(3.2,0.3,2.4),5) { p in let q = abs(p.x)*0.62+abs(p.z-0.3*p.x)*1.1; return q < 1.9+0.5*vn3(V3(p.x*1.3,0,p.z*1.3)) && abs(p.y) < 0.2 ? vx(cy*(0.75+0.25*vn3(p)),2) : 0 }
  // ── 海里的礁石：黑的，一层层尖上去 ──
  for q in 0..<2 { vP("@u_rk\(q)",V3(-9,-2,-7),V3(9,q == 0 ? 15 : 8,7),0) { p in let o = V3(Float(q)*17+3,5,9); let r = length(V2(p.x/1.25,p.z)); let H: Float = q == 0 ? 13 : 6; let rg = 1-2*abs(vn3(V3(p.x*0.22,p.y*0.05,p.z*0.30)+o)-0.5); let h = H*pow(max(0,1-r/6.4),0.75)*(0.45+0.85*rg)+0.8*(vn3(p*0.9+o)-0.5); let st = floor(h/0.5)*0.5; if p.y > st { return 0 }; let n = vn3(V3(p.x*1.1,p.y*0.5,p.z*1.1)+o); return vx(mix(V3(0.050,0.055,0.080),V3(0.125,0.130,0.165),n)*(p.y < 0.5 ? 0.6 : 1)) } }
  // ── 光做的鱼：一条一米三，身子、分叉的尾、背鳍；颜色在摆的时候给 ──
  vP("@u_fs",V3(-0.8,-0.35,-0.14),V3(0.8,0.35,0.14)) { p in let u = (0.62-p.x)/0.95; if u > 0 && u < 1 { let h = 0.235*pow(sin(PI*min(1,pow(u,0.62)*0.94+0.05)),0.9); if (p.y/h)*(p.y/h)+(p.z/(h*0.46))*(p.z/(h*0.46)) < 1 { return vx(V3(1,1,1),2) }; if p.y > 0 && u > 0.34 && u < 0.62 && p.y < h+0.09 && abs(p.z) < 0.04 { return vx(V3(1,1,1),2) } }; if p.x < -0.27 && p.x > -0.70 && abs(p.z) < 0.04 { let v = (-0.27-p.x)/0.43; if abs(p.y) < 0.05+0.24*v && abs(p.y) > (v-0.55)*0.30 { return vx(V3(1,1,1)*0.85,2) } }; return 0 }
}
/// 平面上的碎格：离最近的格缝多远
func cel2(_ p: V2) -> (Float,Float) { let i = floor(p); var a: Float = 9, b: Float = 9, id: Float = 0; for y in -1...1 { for x in -1...1 { let c = i+V2(Float(x),Float(y)); let X = Int(c.x)+500, Y = Int(c.y)+500; let q = c+V2(0.15+0.7*hash2(X,Y),0.15+0.7*hash2(X+31,Y+7)); let d = length(q-p); if d < a { b = a; a = d; id = hash2(X+3,Y+5) } else if d < b { b = d } } }; return ((b-a)*0.5,id) }

// ───────── 摆 ─────────
nonisolated(unsafe) var umP: [(n: Int,m: M4,a: Float,r: Float,h: Float)] = [], umF: [(q: Int,u: Float,a: Float,r: Float,z: Float,h: Float,c: V3)] = [], umS: [(n: String,m: M4,c: V3)] = []
let umO = T4(V3(uX,uSea+uDk+1.15,0))   // 台面高度就是局部的零
let brEnd: Float = -181.5              // 桥在这里上岸
func umiBuild() { umiKit(); umP = []; umF = []; umS = []; var g = RNG(4171)
  // 看台上一块块的人：按圈排，朝着台心
  let P: Float = 5.5; for k in 0..<6 { let r = uRi+2.9+Float(k)*P*0.985; let n = Int(2*PI*r/P); for i in 0..<n { let a = (Float(i)+0.5*Float(k%2))/Float(n)*2*PI; let sect = abs(fr1((a+PI/16)/(PI/8))-0.5)*(PI/8)*r; _ = sect; let e = min(fr1(a/(PI/8)),1-fr1(a/(PI/8)))*(PI/8)*r; if e < 3.1 { continue }; let q = V3(r*cos(a),-1.0,r*sin(a)); umP.append((Int(g.f()*3.99),T4(q)*R4(-a+PI+PI/2*0+(g.f() < 0.5 ? 0 : 0.12),V3(0,1,0)),a,r,g.f())) } }
  // 桥上也站满了人
  var x: Float = 15; while uX+x < brEnd-14 { umP.append((Int(g.f()*3.99),T4(V3(x,-0.35,0))*R4(PI,V3(0,1,0)),0,x,g.f())); x += 5.5 }
  // 鱼群：四股，绕着鸟居往上盘；再加一层散开的大圈
  let fc = [V3(0.42,0.95,1.0),V3(1.0,0.42,0.72),V3(1.0,0.86,0.42),V3(1.0,1.0,0.96),V3(0.45,1.0,0.80),V3(1.0,0.62,0.36)]
  for i in 0..<3400 { let q = i%7 < 4 ? i%7 : 4; umF.append((q,g.f(),g.r(0,2*PI),sqrt(g.f()),g.r(0.65,1.15)*(g.f() < 0.04 ? 2.2 : 1),g.f(),fc[min(5,Int(pow(g.f(),1.25)*6))])) }
  // 不动的件
  func put(_ n: String,_ m: M4,_ c: V3 = V3(1,1,1)) { umS.append((n,m,c)) }; let I = matrix_identity_float4x4; put("@u_plt",I); put("@u_st",T4(V3(-17.2,0,0)),V3(1.15,0.58,0.46))
  for i in 0..<16 { put("@u_dk",R4(-(Float(i)+0.5)*PI/8,V3(0,1,0))*T4(V3(94.5,-1.0,0))) }
  var b: Float = 15.5; while uX+b < brEnd { put("@u_br",T4(V3(b,0,0))); b += 8 }
  for (x,z,w,k) in [(Float(-150),Float(62),Float(0.4),Float(0.62)),(-128,-88,2.2,0.80),(-176,-24,1.2,0.50),(24,-150,3.0,0.9),(70,148,0.9,1.0),(-40,170,5.1,0.7),(-218,96,3.3,1.1),(140,-120,4.2,0.7)] { umS.append(("@u_rk\(Int(k*10)%2)",T4(V3(x,-uDk-1.2,z))*R4(w,V3(0,1,0))*S4(V3(repeating: k)),V3(1,1,1))) }
  for (n,x,z,w,k) in [(0,Float(-9),Float(-15),Float(0.35),Float(1.0)),(1,-2,17,2.0,1.1),(0,-26,13,-0.7,0.8),(2,-31,-18,1.1,1.0),(1,8,-24,0.5,0.9),(2,22,24,2.4,1.2),(2,-52,30,0.3,1.0),(1,-60,-34,1.4,1.0),(2,48,-46,2.0,1.1),(0,38,52,0.9,0.9),(2,-125,-42,0.8,1.5),(2,-140,20,2.8,1.3),(1,60,-132,1.7,1.6)] as [(Int,Float,Float,Float,Float)] { umS.append(("@u_f\(n)",T4(V3(x,-3.15,z))*R4(w,V3(0,1,0))*R4(0.05*sin(x),V3(1,0,0))*S4(V3(repeating: k)),V3(1,1,1))) }
}
/// 整座舞台。gl：鸟居烧亮到几成（零是霓虹描边，一是整座发光）；fish：鱼群有多盛
func umiAt(_ f: inout Fr,_ e: inout Env,_ t: Float,gl: Float,fish: Float,on: Float = 1) { let c = f.cam, O = umO, hz = uD/2; let G = gl > 0.5 ? "G" : ""; let k = (wfOn ? 0.55 : 1)*(gl > 0.5 ? 0.105+0.04*(gl-0.5)+0.05*exp(-max(0,t-tIg)*2.2) : 0.56+0.5*gl); let kc = gl > 0.5 ? V3(1.0,0.66,0.42) : V3(1,1,1)
  func at(_ n: String,_ m: M4,_ gw: Float,_ col: V3 = V3(1,1,1)) { f.add(n,vin(O*m,col,gw)) }
  at("@u_top"+G,matrix_identity_float4x4,k,kc); for sd in [Float(-1),1] { at("@u_pil"+G,T4(V3(0,0,sd*hz)),k,kc); at("@u_tie"+G,T4(V3(0,0,sd*hz)),k,kc); for q in [Float(-1),1] { at("@u_sid"+G,T4(V3(q*7.2,0,sd*hz)),k,kc) } }
  let far = length(V2(c.p.x-uX,c.p.z)); let be = 0.5+0.5*sin(t*2*PI*93/60); for s in umS { let fl = s.n.hasPrefix("@u_f"); let gw: Float = fl ? 0.85+0.15*sin(t*0.9+s.m[3].x) : s.n == "@u_plt" ? 0.60+0.25*be : 0.8; f.add(s.n,vin(O*s.m,s.c,gw)) }
  // 人和手里的灯：灯绕着手腕摇，一圈一圈错开
  for p in umP { f.add("@u_c\(p.n)",vin(O*p.m)); let ph = t*PI*93/60-p.r*0.055+p.a*2; f.add("@u_e\(p.n)",vin(O*p.m*T4(V3(0,1.2,0))*R4(0.10*sin(ph),V3(1,0,0))*T4(V3(0,-1.2,0)),V3(1,1,1),(0.50+0.18*sin(t*1.7+p.h*12))*mix(1,2.2,ss(120,420,far)))) }
  // 两条灯船在远处慢慢地走
  for (i,sd) in [Float(-1),1].enumerated() { let p = V3(96+Float(i)*10,40+2.2*sin(t*0.35+Float(i)*2),sd*104+6*sin(t*0.12+Float(i))); at("@u_sh",T4(p)*R4(PI/2+0.10*sd,V3(0,1,0))*R4(0.02*sin(t*0.5+Float(i)),V3(0,0,1)),0.75); f.lamps.append(lmp((O*V4(p+V3(0,-6,0),1)).xyz3,2,V3(0.46,0.42,1.0),700*on)) }
  // 鱼群
  if fish > 0.01 && fishTb.contains(sbNow) { if sbNow == 204 { koiRun(&f,t) } } else if fish > 0.01 { for m in umF { if m.h > fish*1.25 { hide(&f,"@u_fs",V3(uX,30,0)); continue }; let q = Float(m.q); let big = m.q == 4; let w: Float = big ? 0.16 : 0.42+0.05*q; let hd = t*w+q*PI*0.5; let ln: Float = big ? 2*PI : 2.6; let th = hd-m.u*ln+(big ? m.a : 0); let wd = (big ? 9 : 6.4)*(0.25+0.75*sin(PI*min(1,m.u*0.9+0.08))); let R0: Float = big ? 44+30*fr1(m.h*7.3) : 19+6.5*q+10*m.u; let R = R0+m.r*wd*cos(m.a); let y: Float = big ? 34+13*sin(th*2.0+0.8)+9*sin(th+2)+m.r*13*sin(m.a) : 12+8.5*q+15*m.u+3*sin(th*1.3+q)+m.r*wd*0.55*sin(m.a); var p = V3(uX+R*cos(th),uSea+uDk+y,R*sin(th)); if fishGap.w > 0 { p = fishPass(p) }; let cd = length(p-c.p); if cd < 7 { hide(&f,"@u_fs",p); continue }; let T = normalize(V3(-sin(th),0.10*cos(th*1.3+q),cos(th))), Rr = normalize(cross(T,V3(0,1,0))), U = cross(Rr,T); let s = m.z*ss(7,16,cd); let wag = 0.24*sin(t*9+m.h*40); let M = M4(V4(T*s,0),V4(U*s,0),V4(Rr*s,0),V4(p,1))*R4(wag,V3(0,1,0)); f.add("@u_fs",vin(M,m.c,(0.34+0.10*sin(t*3+m.h*30))*on)) }
    for q in 0..<4 { let hd = t*(0.42+0.05*Float(q))+Float(q)*PI*0.5-0.9; f.lamps.append(lmp(V3(uX+(24+6.5*Float(q))*cos(hd),uSea+uDk+18+8.5*Float(q),(24+6.5*Float(q))*sin(hd)),2,[V3(0.4,0.9,1),V3(1,0.5,0.8),V3(1,0.85,0.5),V3(0.7,0.95,1)][q],900*fish*on)) } }
  // 灯：鸟居的红光照着台面和水；匾是金的；水里青光往上透
  func L(_ p: V3,_ r: Float,_ c: V3,_ w: Float) { f.lamps.append(lmp((O*V4(p,1)).xyz3,r,c,w*on)) }
  for sd in [Float(-1),1] { L(V3(sd*5.5,24,-9),1.6,V3(1,0.30,0.14),mix(1500,2600,gl)); L(V3(sd*5.5,24,9),1.6,V3(1,0.30,0.14),mix(1500,4200,gl)); L(V3(sd*3.0,21.5,0),0.9,V3(1,0.72,0.28),900); for q in [Float(-1),1] { L(V3(q*11.5,8,sd*12.5),1.2,V3(1,0.34,0.18),mix(380,1900,gl)) } }
  for i in 0..<8 { let a = (Float(i)+0.5)*PI/4; let r: Float = i%2 == 0 ? 24 : 40; L(V3(r*cos(a),2.0,r*sin(a)*1.0),2.2,V3(0.18,0.72,1.0),2600) }; for i in 0..<16 { let a = (Float(i)+0.5)*PI/8; L(V3(98*cos(a),17,98*sin(a)),4,V3(0.30,0.56,1.0),5200) }
  e.umi = V4(uX,0,uRi,(0.9+0.12*be+0.5*gl)*on) }
extension V4 { init(_ p: SIMD3<Float>,_ w: Float,_: Void = ()) { self.init(p.x,p.y,p.z,w) } }
