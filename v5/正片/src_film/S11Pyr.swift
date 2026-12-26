import Foundation
import simd
// ───────── 海上的金字塔（第二版）─────────
// 第一版一层三米四高、六层，整座还没有她的大鸟居宽，凑近看只有平板和纸窗。
// 这一版七层、每层是一圈真的殿：石基、朱柱、圆窗和障子、斗拱椽头、瓦檐、栏杆。
// 塔高三十八米半，加上大鸟居七十二米；水边另有一圈码头。正面是二十米宽的大台阶，中间一条流光的御路。
let pyO = V3(-640,-1.0,18), pyM: Float = 6.4, pyH: Float = 5.5, pyN = 7
/// 第 i 层台沿离中心多远、台面多高
func pyR(_ i: Int) -> Float { (Float(pyN)+1.5-Float(i))*pyM }
func pyY(_ i: Int) -> Float { Float(i+1)*pyH }
let pyTop: Float = 7*5.5
/// 顶上那只圆：离台面多高，多大
let pyMoonY: Float = 11.8, pyMoonK: Float = 1.22
/// 第 i 层台阶歇脚的平台，离中心多远（人站在这里不会陷进台阶）
func pyLd(_ i: Int) -> Float { pyR(i)-5.95 }
func pyKitB() { let st = V3(0.150,0.155,0.235), dk = V3(0.040,0.038,0.062), gd = V3(1.0,0.74,0.34), pap = V3(1.0,0.85,0.60), ro = V3(0.40,0.090,0.066), ti = V3(0.095,0.112,0.180), pl = V3(0.24,0.215,0.225), au = V3(0.86,0.60,0.25), cy = V3(0.36,0.92,1.0)
  let h = pyM/2, H = pyH
  /// 离最近的那条线多远：每隔 d 一条
  func gr(_ x: Float,_ d: Float,_ o: Float = 0) -> Float { nr((x-o)/d)*d }
  func stone(_ a: Float,_ b: Float,_ w: Float,_ k: Float = 1) -> UInt32 { let r = fdv(b,0.62), o = r%2 == 0 ? Float(0) : w/2; let j = min(gr(a,w,o),gr(b,0.62)); return vx(st*k*(j < 0.035 ? 0.50 : 0.84+0.30*hash2(fdv(a-o+80,w),r+31))) }
  /// 一段殿。朝 +x 的一面，z 沿着台沿。c 转角，两面都做；kd 0 圆窗，1 障子
  func seg(_ p: V3,_ c: Bool,_ kd: Int) -> UInt32 { let ex = h-p.x, ez = c ? h-p.z : 99; let e = min(ex,ez); if e < 0 { return 0 }; let al = c ? max(ex,ez) : 99, w = ex < ez ? p.z : p.x, y = p.y
    let up = c ? 0.80*pow(max(0,1-al/6.0),2.2) : 0
    // 栏杆、地灯
    if y > H { let v = y-H; if v > 1.30 { return 0 }
      if e > 2.24 && e < 2.52 { let q = gr(w,3.2,h), q2 = gr(w,1.6,h), d = abs(e-2.38); if q < 0.13 { if v < 0.98 { return vx(ro*1.05) }; return length(V3(q,(v-1.13)*0.85,d)) < 0.145 ? vx(au,4) : 0 }; if d < 0.085 { if abs(v-0.80) < 0.07 { return vx(ro*1.1) }; if abs(v-0.46) < 0.045 { return vx(ro*0.9) }; if v < 0.14 { return vx(dk*1.6) } }; if q2 < 0.07 && d < 0.07 && v < 0.80 { return vx(ro*0.95) }; return 0 }
      if !c && kd == 0 { let a = abs(w), b = abs(e-3.05); let m = max(a,b); if v < 0.10 { return m < 0.27 ? vx(dk*1.6) : 0 }; if v < 0.66 { return m < 0.21 ? (min(a,b) > 0.145 ? vx(V3(0.10,0.07,0.06)) : vx(V3(1.0,0.80,0.52),2)) : 0 }; if v < 0.90 { return m < 0.34-(v-0.66)*1.1 ? vx(dk*1.5) : 0 } }
      return 0 }
    // 台面：大块石板，一道嵌进地里的光
    if y > H-0.16 && e > 2.12 { if e < 2.62 { return vx(st*0.62) }; if abs(e-3.62) < 0.095 { return vx(gd,2) }; if abs(e-3.62) < 0.24 { return vx(st*0.45) }; let a = gr(p.x,1.6,h), b = gr(p.z,1.6,h); return vx(st*(min(a,b) < 0.035 ? 0.50 : 0.90+0.26*hash2(fdv(p.x+40,1.6),fdv(p.z+40,1.6)))) }
    if e > 2.12 && y > 4.98 { return e < 2.24 ? (abs(y-5.16) < 0.05 && gr(w,0.8,0.4) < 0.055 ? vx(au,4) : vx(ro*0.62)) : vx(dk) }
    // 瓦檐：往下是一道往外翘的弧，转角挑起来
    if e < 2.30 && y > 3.60 { let yr = 3.98+up+1.04*pow(e/2.2,1.35); let rb = gr(w,0.64,0.32); let hip = c && abs(ex-ez) < 0.17
      if y > yr-0.24 && y < yr+(hip ? 0.27 : rb < 0.115 ? 0.10 : 0) { if hip { return e < 0.22 ? vx(au,4) : vx(ti*0.75) }; if e < 0.12 { return rb < 0.115 ? vx(au*0.9,4) : vx(ti*1.25) }; return vx(ti*(rb < 0.115 ? 1.45 : 0.85+0.20*hash2(fdv(e,0.42)+9,fdv(w+40,0.64)))) }
      if y > yr-0.34 && y < yr && e > 0.08 && e < 0.32 { return vx(ro*0.9) }
      if y > yr-0.52 && y < yr-0.20 && e > 0.30 { if rb < 0.10 { return e < 0.42 ? vx(au,4) : vx(ro*0.70) }; if y > yr-0.30 { return vx(V3(0.17,0.115,0.090)) } }
      if y > yr { return 0 } }
    // 檐下的灯笼，一间一只
    if !c && e > 0.86 && e < 1.54 { let b = abs(w)-1.6; if kd == 1 && y > 2.62 { let d = length(V2(b,e-1.20)); if y > 3.50 { if d < 0.045 { return vx(dk) } } else { let v = (y-3.05)/0.40; if abs(v) < 1 { let R = 0.30*sqrt(max(0,1-v*v*0.72)); if d < R { return abs(v) > 0.84 ? vx(dk*1.4) : nr(v*2.5) < 0.09 ? vx(V3(0.86,0.42,0.20),2) : vx(V3(1.0,0.60,0.30),2) } } } } }
    if y > 1.22 { // 墙身
      if e > 1.98 && y > 4.06 { return abs(y-4.24) < 0.045 && e < 2.10 ? vx(gd,2) : e > 2.10 || y > 4.36 ? vx(dk) : 0 }
      let cw = kd == 1 || c ? gr(w,3.2,h) : gr(w,6.4,h); let ce = c ? length(V2(ex-2.14,ez-2.14)) : 9; let cr = min(length(V2(cw,e-2.14)),ce)
      if cr < 0.235 { return y < 1.46 || abs(y-3.52) < 0.05 || abs(y-1.62) < 0.03 ? vx(au,4) : vx(ro*1.12) }
      if y > 3.68 { return e > 1.98 ? (cr < 0.42 && e < 2.06 ? vx(au,4) : vx(ro*0.92)) : 0 } // 大梁，柱头包金
      if y > 3.56 { return e > 2.20 ? vx(dk) : 0 }
      if y > 3.16 { if e < 2.10 { return 0 }; if y > 3.50 || y < 3.24 { return vx(ro*0.75) }; let s = 0.5+0.5*sin(w*2.1+sin(w*0.9)*1.4); return e > 2.24 ? (abs((y-3.24)/0.26-0.5) < 0.18+0.26*s ? vx(pap*V3(1,0.84,0.62),2) : vx(dk)) : 0 } // 栏间：云纹
      if c && al > 2.0 && w > 0.2 { return e > 2.22 ? vx(pl*0.8) : 0 }
      if kd == 0 && !c { // 圆窗：窗里透出竹影
        let v = y-2.20, r = length(V2(w,v)), a = abs(w); if r < 0.98 { if r > 0.86 { return e > 2.08 ? vx(ro*0.85) : 0 }; if e < 2.24 { return 0 }; if e < 2.32 { for (z,b,k) in [(Float(-0.36),Float(0.050),Float(0.10)),(0.10,0.038,0.06),(0.44,0.030,-0.05)] { if abs(w-z-k*v) < b { return vx(V3(0.10,0.13,0.07)) } }; for (z,q,s) in [(Float(-0.36),Float(0.34),Float(1)),(-0.30,-0.10,1),(0.10,0.52,-1),(0.12,0.10,1),(0.42,-0.22,-1),(0.40,0.30,-1)] { let d = V2((w-z)*s,v-q); let L = d.x*0.86-d.y*0.50, T = d.x*0.50+d.y*0.86; if L > 0 && L < 0.44 && abs(T) < 0.055*sin(PI*L/0.44) { return vx(V3(0.11,0.15,0.07)) } } ; return 0 }; return vx(pap*(1.0-0.22*r),2) }
        if r < 1.05 { return e > 2.12 ? vx(au,4) : 0 }
        if a > 1.55 && a < 2.55 { if y > 1.50 && y < 3.00 { if a < 1.64 || a > 2.46 || y < 1.58 || y > 2.92 { return e > 2.12 ? vx(ro*0.8) : 0 }; if e < 2.22 { return 0 }; if e < 2.30 { return gr(a,0.274,1.64) < 0.040 ? vx(V3(0.14,0.075,0.060)) : 0 }; return vx(pap*0.92,2) } }
        if y < 1.40 { return e > 2.14 ? vx(ro*0.6) : 0 }; return e > 2.22 ? vx(pl) : 0 }
      // 障子：一间两扇，下面是腰板
      let m = gr(w,1.6,h); if y < 1.38 { return e > 2.10 ? vx(ro*0.6) : 0 }; if m < 0.075 { return e > 2.16 ? vx(V3(0.17,0.095,0.075)) : 0 }; if y < 1.80 { return e > 2.24 ? (m > 0.18 && y > 1.47 && y < 1.71 ? vx(V3(0.24,0.145,0.100)) : vx(V3(0.17,0.095,0.075))) : 0 }; if e < 2.22 { return 0 }; if e < 2.30 { return abs(y-1.83) < 0.04 || abs(y-2.62) < 0.030 || abs(m-0.80) < 0.030 && y > 2.62 ? vx(V3(0.15,0.085,0.070)) : 0 }; return vx(pap*(0.94+0.06*hash2(fdv(w+40,1.6),5)),2) }
    // 石基：两层条石，压面石底下藏一道光
    if y > 1.04 { return e > 0.62 ? (e < 0.80 ? vx(st*1.35) : vx(st*(gr(w,1.6,h) < 0.035 ? 0.55 : 1.0))) : 0 }
    if y > 0.86 { return e < 0.88 ? 0 : e < 0.98 ? vx(gd,2) : vx(dk) }
    let b = 0.86-0.10*y; if e < b { return 0 }; return e < b+0.4 ? stone(w,y,1.6,0.95) : vx(dk) }
  let lo = V3(-h,0,-h), hi = V3(h,H+1.35,h)
  vP("@p_sa",lo,hi,3.2) { seg($0,false,0) }
  vP("@p_sb",lo,hi,3.2) { seg($0,false,1) }
  vP("@p_co",lo,hi,3.2) { seg($0,true,1) }
  // 台阶：二十二级，到头有一段歇脚的平台。hw 半宽；御路只有正面有
  func stair(_ p: V3,_ hw: Float,_ ramp: Bool) -> UInt32 { let e = h-p.x, az = abs(p.z), y = p.y; if e < 0 || az > hw { return 0 }; let run = H; let sl = min(e,run); let k = floor(e/0.25); let top = e < run ? (k+1)*0.25 : H; let bal = hw-1.05
    if az > bal { let q = az-bal; if az > hw-0.12 { return y < sl+0.30 ? stone(e,y,1.6,0.8) : 0 }
      if q < 0.80 { let s0 = min(e+0.10,run)+0.42; if y < s0 { if q < 0.09 && y > s0-0.24 && y < s0-0.12 { return vx(gd,2) }; return y > s0-0.10 ? vx(st*1.35) : stone(e,y,1.6,0.95) }; let v = y-s0, d = abs(q-0.42); let pe = e > run+0.1 ? abs(e-run-0.52) : gr(e,1.375,0.0)
        if e > run+0.18 && e < run+0.86 { let m = max(d,pe); if v < 0.12 { return m < 0.34 ? vx(st*1.3) : 0 }; if v < 0.62 { return m < 0.15 ? vx(st) : 0 }; if v < 0.76 { return m < 0.32 ? vx(st*1.2) : 0 }; if v < 1.26 { return m < 0.25 ? (min(d,pe) > 0.17 ? vx(st*0.8) : vx(V3(1.0,0.82,0.54),2)) : 0 }; if v < 1.62 { return m < 0.42-(v-1.26)*0.85 ? vx(st*1.2) : 0 }; return 0 }
        if pe < 0.10 && d < 0.10 { return v < 0.86 ? vx(ro*1.1) : v < 1.10 && length(V3(d,(v-0.97)*0.85,pe)) < 0.13 ? vx(au,4) : 0 }; if d < 0.075 { return abs(v-0.70) < 0.065 || abs(v-0.34) < 0.045 ? vx(ro) : 0 }; return 0 }
      return y < sl+0.32 ? vx(st*0.8) : 0 }
    if ramp && az < 1.62 { if az > 1.34 { let s = min(e+0.22,run+0.03); return y < s ? (y > s-0.09 ? vx(st*1.5) : vx(st*0.9)) : 0 }; let s = min(e+0.06,run); if y > s { return 0 }; if y < s-0.10 { return vx(dk) }; let u = e; for (a,f0,o) in [(Float(0.58),Float(1.142),Float(0)),(0.58,1.142,PI),(0.98,0.571,0.6)] { if abs(p.z-a*sin(u*f0*2+o)) < 0.055+0.02*cos(u*f0*2+o) { return vx(cy,2) } }; return vx(V3(0.060,0.075,0.125)) } // 御路：三股拧在一起的水
    if y > top { return 0 }; let f = e-k*0.25; if k == 21 && f < 0.09 && y > H-0.21 && y < H-0.08 { return vx(gd,2) }; if e > run+0.10 && e < run+0.22 && top-y < 0.08 { return vx(gd,2) }; if e < run && top-y < 0.08 && f < 0.09 { return vx(st*1.3) }; return vx(st*(0.88+0.22*hash2(fdv(p.z+40+Float(Int(k)%2)*0.8,1.6),Int(k)+3))) }
  vP("@p_st",V3(-h,0,-1.5*pyM),V3(h,H+2.1,1.5*pyM),3.2) { stair($0,1.5*pyM,true) }
  vP("@p_sn",V3(-h,0,-h),V3(h,H+2.1,h),3.2) { stair($0,h,false) }
  // 顶上的地：石板拼的方，中间一朵十二瓣的光，外面两道圈
  let F: Float = 1.5*pyM; vP("@p_fl",V3(-F,-0.4,-F),V3(F,0.02,F),3) { p in let r = length(V2(p.x,p.z)), a = atan2(p.z,p.x); if p.y < -0.12 { return vx(dk) }; for (q,w) in [(Float(8.9),Float(0.075)),(8.45,0.035),(5.4,0.06)] { if abs(r-q) < w { return vx(gd,2) } }; if r < 5.0 && r > 1.2 { let k = nr(a/(PI/6))*PI/6; let pe = 0.62*sin(PI*lin(1.2,5.0,r)); let d = abs(k*r-pe*1.35); if d < 0.05 { return vx(cy,2) } }; if abs(r-1.1) < 0.06 { return vx(cy,2) }; if r > 5.4 && r < 8.45 { let j = min(gr(r,1.525,5.4),nr(a/(PI/12)+0.5*Float(fdv(r-5.4,1.525)%2))*PI/12*r); return vx(st*(j < 0.04 ? 0.5 : 0.95+0.2*hash2(fdv(r,1.525),fdv(a+4,PI/12)))) }; let j = min(gr(p.x,1.6),gr(p.z,1.6)); return vx(st*(r < 5.4 ? 0.62 : j < 0.035 ? 0.5 : 0.9+0.24*hash2(fdv(p.x+40,1.6),fdv(p.z+40,1.6)))) }
  // 水边的码头
  func quay(_ p: V3,_ c: Bool) -> UInt32 { let ex = h-p.x, ez = c ? h-p.z : 99; let e = min(ex,ez), w = ex < ez ? p.z : p.x, y = p.y; if e < 0.25 { return 0 }; if y > 0 { let a = gr(w,6.4), b = abs(e-0.95), m = max(a,b); if c { return 0 }; if y < 0.12 { return m < 0.30 ? vx(st*1.3) : 0 }; if y < 0.74 { return m < 0.21 ? (min(a,b) > 0.14 ? vx(dk*1.6) : vx(V3(1.0,0.82,0.54),2)) : 0 }; return y < 0.98 && m < 0.36-(y-0.74)*1.1 ? vx(dk*1.5) : 0 }
    if y > -0.16 { if e < 0.55 { return vx(st*1.4) }; if abs(e-1.75) < 0.05 { return vx(gd,2) }; let j = min(gr(p.x,2.1333),gr(p.z,2.1333)); return vx(st*(j < 0.035 ? 0.5 : 0.85+0.25*hash2(fdv(p.x+40,2.1333),fdv(p.z+40,2.1333)))) }
    if y > -0.34 { return e < 0.50 ? 0 : e < 0.60 ? vx(gd,2) : vx(dk) }; return e < 0.45 ? 0 : e < 0.9 ? stone(w,y+3,1.6,0.8) : vx(dk) }
  vP("@p_qy",V3(-h,-1.3,-h),V3(h,1.0,h),3.2) { quay($0,false) }
  vP("@p_qc",V3(-h,-1.3,-h),V3(h,1.0,h),3.2) { quay($0,true) }
  // 角楼：一座方灯塔
  vP("@p_tw",V3(-2.2,0,-2.2),V3(2.2,8.6,2.2),2) { p in let ax = abs(p.x), az = abs(p.z), m = max(ax,az), n = min(ax,az), y = p.y
    func roof(_ y0: Float,_ R: Float,_ r1: Float,_ hh: Float) -> UInt32 { let v = (y-y0)/hh; if v < -0.35 || v > 1 { return 0 }; let u = pow(n/max(0.01,m),3)*0.34*pow(m/R,2); let vv = (y-y0-u)/hh; if vv > 1 || m > R { return 0 }; let s = 1-pow(max(0,min(1,(R-m)/(R-r1))),1.0); let yt = pow(1-s,1.55); if vv > yt+0.02 { return 0 }; if vv < yt-0.26/hh*1.2 { return m < R-0.5 && vv > -0.02 ? vx(dk) : 0 }; if m > R-0.10 { return nr(n/0.44)*0.44 < 0.09 ? vx(au,4) : vx(ti*1.3) }; return vx(ti*(m-n < 0.13 ? 0.7 : nr(n/0.44)*0.44 < 0.09 ? 1.5 : 0.9)) }
    if y < 0.5 { return m < 1.42-0.2*y ? (y > 0.40 ? vx(st*1.35) : stone(ax > az ? p.z : p.x,y,0.9)) : 0 }
    if y < 2.9 { if abs(m-1.0) < 0.12 && abs(n-1.0) < 0.12 { return y < 0.66 ? vx(au,4) : vx(ro*1.1) }; if y > 2.62 { return m < 1.12 && m > 0.86 ? vx(ro*0.9) : 0 }; if m < 0.94 { if m > 0.86 { return n < 0.05 || n > 0.80 || abs(y-1.02) < 0.05 || y < 1.0 || abs(y-1.9) < 0.035 ? vx(V3(0.17,0.095,0.075)) : 0 }; return m > 0.70 ? (y < 1.0 ? vx(dk) : vx(pap,2)) : 0 }; return 0 }
    if y < 4.05 { let q = roof(2.98,2.08,0.98,1.0); if q != 0 { return q } }
    if y < 5.5 && y > 3.6 { if abs(m-0.72) < 0.09 && abs(n-0.72) < 0.09 { return vx(ro*1.1) }; if m < 0.66 { if m > 0.58 { return abs(y-4.60) < 0.035 || n < 0.035 || y > 5.3 ? vx(V3(0.17,0.095,0.075)) : 0 }; return m > 0.44 ? vx(V3(1.0,0.80,0.50),2) : 0 } }
    if y > 5.3 && y < 7.1 { let q = roof(5.52,1.78,0.08,1.45); if q != 0 { return q } }
    if y > 6.8 { let r = length(V2(p.x,p.z)); if r < 0.05 && y < 8.4 { return vx(au,4) }; for k in 0..<4 { if abs(y-7.15-Float(k)*0.27) < 0.045 && r < 0.24-0.035*Float(k) { return vx(au,4) } }; if length(V3(p.x,y-8.38,p.z)) < 0.13 { return vx(gd,2) } }; return 0 }
  // 大鸟居：两根主柱各带前后两根袖柱，横梁上铺瓦，中间一条粗注连绳
  func tor(_ p: V3,_ rope: Bool) -> UInt32 { let y = p.y, az = abs(p.z), ax = abs(p.x); let cv = 2.5*pow(az/21,2.5); let rd = V3(0.47,0.108,0.074)
    if y > 28 { let v = y-cv; let end = 19.4+(v-28)*0.42; if v < 28 || az > end { return 0 }
      if v > 31.0 { let t = 1.9-(v-31.0)*0.62; if v > 32.9 { return ax < 0.36 && v < 33.5 ? (az > end-0.5 ? vx(au,4) : vx(ti*0.8)) : 0 }; if ax > t { return 0 }; if az > end-0.20 { return vx(au,4) }; let rb = nr(p.z/0.72)*0.72; if ax > t-0.13 { return ax > 1.74 && rb < 0.14 ? vx(au,4) : rb < 0.13 ? vx(ti*1.5) : ax > t-0.07 && rb < 0.2 ? 0 : vx(ti*0.9) }; return vx(ti) }
      if v > 30.72 { return ax < 1.55 ? (ax > 1.40 ? vx(gd,2) : vx(dk)) : 0 }; if v > 29.5 { return ax < 1.42 ? (az > end-0.22 ? vx(au,4) : wood(p,V3(0.10,0.060,0.052))) : 0 }; if ax > 1.12 { return 0 }; if v < 28.16 { return ax > 0.94 ? vx(gd,2) : wood(p,rd*0.8) }; if ax > 1.05 && nr(p.z/4.2)*4.2 < 0.42 && abs(v-28.85) < 0.42 && abs(nr(p.z/4.2)*4.2)+abs(v-28.85) < 0.46 { return vx(au,4) }; return wood(p,rd) }
    if y > 25.4 && y < 28 && az < 1.35 && ax < 0.72 { if az > 1.15 || y < 25.6 || y > 27.6 { return vx(au,4) }; return ax > 0.62 ? (abs(length(V2(az,y-26.6))-0.62) < 0.10 ? vx(gd,2) : 0) : vx(V3(0.045,0.045,0.070)) }
    if y > 23.0 && y < 25.0 && az < 16.6 && ax < 0.82 { if az > 16.36 { return vx(au,4) }; if ax > 0.76 { return y < 23.18 || y > 24.82 ? vx(gd,2) : abs(az-10.6) > 1.6 ? wood(p,rd) : 0 }; return wood(p,rd) }
    // 注连绳：两头细中间粗，拧着的
    let ry = 21.5-1.9*(1-pow(az/10.2,2)); if rope && az < 10.4 && y > 17 && y < 23 { let R = 0.95-0.055*az; let q = V2(p.x+0.9,y-ry); let r = length(q); if r < R { let g = nr((atan2(q.y,q.x)+p.z*1.25)/(PI*2/3))*(PI*2/3)*r; return r > R-0.10 && g < 0.14 ? 0 : vx(V3(0.66,0.49,0.25)*(0.76+0.30*fr1(p.z*2.2+atan2(q.y,q.x)*0.8))) }; for c in [Float(3.4),7.6] { let v = ry-R-y+0.15; if v < 0 || v > 3.0 { continue }; let k = floor(v/0.75), o: Float = Int(k)%2 == 0 ? -0.26 : 0.26; if abs(p.x+0.9) < 0.06 && abs(az-c-o) < 0.40-0.03*k { return fr1(v/0.75) < 0.07 ? vx(V3(0.60,0.60,0.68)) : vx(V3(0.96,0.96,0.99)) } }; let v = ry-R-y+0.15; if az < 0.5 && v > 0 && v < 2.0 { let r2 = length(V2(p.x+0.9,p.z)); if r2 < 0.16+0.16*v { return v < 0.4 ? vx(au,4) : vx(V3(0.66,0.49,0.25)*(0.7+0.4*fr1(atan2(p.z,p.x+0.9)*4))) } } }
    // 主柱
    let c = 14.0-0.115*y; let rr = length(V2(p.x,az-c)); let R: Float = y < 2.2 ? 1.95 : 1.52-0.014*y; if y < 28 && rr < R { if y < 2.2 { return y > 2.02 ? (rope ? vx(gd,2) : vx(au,4)) : vx(V3(0.055,0.050,0.075)*(nr(y/0.7)*0.7 < 0.04 ? 0.5 : 1)) }; if y < 3.5 || abs(y-13.4) < 0.42 || abs(y-22.2) < 0.36 { let j = nr(atan2(p.x,az-c)/(PI/6))*PI/6*rr; return y > 2.4 && j < 0.12 && abs(nr(y/0.6)*0.6) < 0.10 ? vx(dk) : vx(au,4) }; return wood(p,rd*1.06,1) }
    // 袖柱和贯
    if y < 13.2 { let q = length(V2(ax-3.6+0.05*y,az-c)); if y < 11.6 && q < (y < 1.2 ? 0.98 : 0.68) { return y < 1.2 ? vx(V3(0.055,0.050,0.075)) : abs(y-1.6) < 0.3 || y > 11.3 ? vx(au,4) : wood(p,rd,1) }; if abs(az-c) < 0.36 && ax < 4.1 && (abs(y-4.6) < 0.46 || abs(y-9.4) < 0.46) { return ax > 3.95 ? vx(au,4) : wood(p,rd,0) }
      if y > 11.6 && ax > 1.6 { let u = max(abs(ax-3.05),abs(az-c)); let v = y-11.6; return u < 1.35-v*0.82 && v > 0 && ax < 4.5 ? (u > 1.24-v*0.82 && v < 0.2 ? vx(au,4) : vx(ti*(nr(p.z/0.44)*0.44 < 0.09 ? 1.5 : 0.95))) : 0 } }
    return 0 }
  vP("@p_to",V3(-4.7,0,-22.4),V3(4.7,35.6,22.4),6) { tor($0,true) }
  // 水里那座：直接按六成大小做，格子和别的一样大；不挂绳，镜头要从底下过
  vP("@p_tg",V3(-2.9,0,-13.5),V3(2.9,21.4,13.5),4) { tor($0/0.6,false) }
  // 顶上的圆：青玉一样的一面，中间亮、边上深，刻着几道细圈和一圈十二瓣；外框乌木包金
  let mR: Float = 10.5; vP("@p_mn",V3(-0.45,-mR-0.2,-mR-0.2),V3(0.45,mR+0.2,mR+0.2),7) { p in let r = length(V2(p.y,p.z)), a = atan2(p.y,p.z); if r > mR { return 0 }
    if r > mR-0.52 { if r < mR-0.42 { return vx(au,4) }; let k = nr(a/(PI/18))*PI/18*r; return abs(p.x) > 0.34 ? (k < 0.10 && abs(r-mR+0.21) < 0.10 ? vx(au,4) : 0) : vx(V3(0.060,0.055,0.080)) }
    if abs(p.x) > 0.16 { return 0 }; var k = mix(1.0,0.60,pow(r/mR,2.2)); for q in [Float(9.55),9.30,6.35] { if abs(r-q) < 0.045 { k *= 0.55 } }
    if r > 6.35 && r < 9.30 { let u = (r-6.35)/2.95; let d = abs(nr(a/(PI/6))*PI/6*r-1.42*sin(PI*pow(u,0.8))*0.92); if d < 0.05 { k *= 0.62 } }
    if r < 6.3 { k *= 1-0.10*ss(0.50,0.62,fb3(V3(p.y*0.20+7,p.z*0.20,2.5),3)) }
    return vx(mix(V3(0.34,0.88,0.95),V3(0.84,1.0,0.98),ss(1.0,0.15,r/mR))*k,2) }
  // 水上的灯：木筏托着一只方灯，四面各剪一弯月
  vP("@p_ln",V3(-0.75,-0.25,-0.75),V3(0.75,1.75,0.75),3) { p in let ax = abs(p.x), az = abs(p.z), m = max(ax,az), n = min(ax,az), y = p.y; let wd = V3(0.17,0.105,0.075); let w = ax > az ? p.z : p.x
    if y < 0 { return m < 0.68 && (y > -0.08 || nr(p.z/0.27)*0.27 < 0.09) ? vx(wd*(y > -0.08 ? 1.25 : 0.8)) : 0 }; if y < 0.10 { return m < 0.52 ? vx(dk*1.6) : 0 }
    if y < 1.18 { if m > 0.46 { return 0 }; if n > 0.36 { return vx(wd) }; if m > 0.40 { return 0 }; if m > 0.33 { if y < 0.18 || y > 1.09 { return vx(wd) }; let d1 = length(V2(w,y-0.66)), d2 = length(V2(w-0.10,y-0.70)); return d1 < 0.215 && d2 > 0.185 ? vx(V3(0.16,0.10,0.09)) : 0 }; return vx(V3(1.0,0.86,0.62),2) }
    if y < 1.24 { return m < 0.62 ? vx(dk*1.8) : 0 }; let R = 0.62-pow((y-1.24)/0.30,0.7)*0.48; if y < 1.52 { return m < R ? vx(ti*(m-n < 0.07 ? 0.7 : 1.2)) : 0 }; return length(V3(p.x,y-1.58,p.z)) < 0.09 ? vx(au,4) : 0 } }
