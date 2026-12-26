import Foundation
import simd
// ───────── 第十二稿：跟场景联动的转场 ─────────
// 用户（2026-12-24）：“前景转场特别巧妙，可以多设计一些类似的利用场景元素的转场。”
// 做法跟翻页的漆柱一样：同一件东西、同一条时间线，前后两镜都画，切点藏在它盖满画面的那一刻。
// 东西放在镜头坐标里：横 x、竖 y 都以半个画面高为 1（左右边是 ±1.78），z 朝着看的人。w 是离切点几秒，负的在切之前。
struct Fg { let c: Cam; let z: Float, h: Float; let R: V3, U: V3, F: V3; let g: Float
  init(_ c: Cam,_ e: Env,_ z: Float = 2.2) { self.c = c; g = e.dusk.w > 0 ? 1/max(0.01,e.duskK(c.p+normalize(c.f)*z)) : 1; self.z = z; h = z*tan(c.fov*PI/360); R = right(c); U = upv(c); F = normalize(c.f) }
  var M: M4 { M4(V4(R*h,0),V4(U*h,0),V4(-F*h,0),V4(c.p+F*z,1)) }
  func at(_ x: Float,_ y: Float,_ d: Float) -> V3 { c.p+F*z+(R*x+U*y-F*d)*h }
  func lamp(_ f: inout Fr,_ x: Float,_ y: Float,_ d: Float,_ c: V3,_ w: Float,_ r: Float = 0.25) { f.lamps.append(lmp(at(x,y,d),r*h,c,w*h*h*g)) }
  /// 盖住的时候对焦拉到它身上，移轴的虚带也收掉，前后两镜在切点上才一样
  func rack(_ f: inout Fr,_ e: inout Env,_ k: Float,_ d: Float = 0) { if k <= 0 { return }; let a = f.ap <= 0 ? apPx(1,30,c.fov) : f.ap; f.ap = mix(f.ap,a,k); f.focus = 1/mix(1/max(0.2,f.focus),1/(z-d*h),k); f.tilt.w *= 1-k; e.shut = mix(e.shut,0.5,k) } }
/// 自带光色的件要多亮：把这一镜的压暗和曝光都除掉
func own12(_ f: Fr,_ e: Env,_ G: Fg,_ k: Float) -> Float { 10*k*G.g/max(0.05,f.ex*e.ex) }
/// 切点附近盖得多满
func fgK(_ w: Float,_ a: Float,_ b: Float,_ c: Float,_ d: Float) -> Float { ss(a,b,w)*(1-ss(c,d,w)) }
func S1(_ x: Float,_ y: Float,_ z: Float) -> M4 { S4(V3(x,y,z)) }

let nrK = 5, nrJ = 10, nrH: Float = 0.29, nrW: Float = 0.78
/// 月里的兔子：在圆里坐着，耳朵往后
func usagi(_ q: V2) -> Bool { func el(_ c: V2,_ r: V2,_ a: Float = 0) -> Bool { let d = q-c; let k = cos(a), s = sin(a); let e = V2(d.x*k+d.y*s,-d.x*s+d.y*k)/r; return dot(e,e) < 1 }
  if length(q-V2(-0.205,0.055)) < 0.022 { return false }
  return el(V2(0.10,-0.15),V2(0.28,0.205)) || el(V2(-0.17,0.03),V2(0.150,0.125)) || el(V2(-0.075,0.25),V2(0.048,0.17),-0.38) || el(V2(0.02,0.21),V2(0.045,0.165),-0.78) || el(V2(0.385,-0.09),V2(0.075,0.070)) || el(V2(-0.10,-0.28),V2(0.055,0.12),0.12) || el(V2(0.16,-0.335),V2(0.19,0.055)) }
func fgKit() {
  // 暖帘：五幅藏青布，正中一轮月，月里一只兔子
  for k in 0..<nrK { for j in 0..<nrJ { let X = (Float(k)-Float(nrK-1)/2)*nrW, Y = 1.25-Float(j)*nrH; vP("@f_n\(k)_\(j)",V3(-nrW/2,-nrH-0.012,-0.016),V3(nrW/2,0.012,0.016),0,0.0125) { p in if abs(p.x) > nrW/2-0.006 || abs(p.z) > 0.0126 { return 0 }; let q = V2(X+p.x,Y+p.y); let c = q-V2(0,0.03), r = length(c); let wv = 0.90+0.16*hash2(fdv(q.x+9,0.025),3)+0.05*sin(q.y*80); let sl = min(1,(nrW/2-abs(p.x))/0.13); let ind = V3(0.105,0.150,0.265)*wv*(0.62+0.38*sl)*(1+0.10*sin(q.x*19+2.2*sin(q.y*1.3))), cr = V3(0.93,0.87,0.74)*(0.95+0.06*vn3(V3(q.x*9,q.y*9,2)))
    if r < 0.70 { return usagi(c/1.02) ? vx(ind) : vx(cr) }; if abs(r-0.775) < 0.018 { return vx(cr*0.9) }
    let b = q.y+1.36; if abs(b) < 0.016 || abs(b-0.075) < 0.009 { return vx(cr*0.86) }; if nrW/2-abs(p.x) < 0.020 { return vx(ind*0.62) }; return vx(ind) } } }
  // 定式幕的一道褶：横着一个起伏，颜色靠 tint
  vP("@f_mk",V3(-0.5,-1.0,-0.6),V3(0.5,0,0.6),0,0.02) { p in let z = 0.46*cos(2*PI*p.x); if abs(p.z-z) > 0.10 { return 0 }; let v = 0.34+0.66*pow(0.5+0.5*cos(2*PI*p.x),0.8); return vx(V3(repeating: 0.92*v*(0.95+0.06*hash2(fdv(p.x+3,0.04),3))),2) }
  // 一朵大樱花，脸朝 z。五片分得开，瓣尖有个小缺口，花心淡
  vP("@f_fl",V3(-1.05,-1.05,-0.04),V3(1.05,1.05,0.50),0,0.034) { p in let r = length(V2(p.x,p.y)); if r > 1.02 { return 0 }; let a = atan2(p.y,p.x), s = 2*PI/5; let b = nr(a/s)*s; let t = b/(PI/5); let R = 0.30+0.70*sqrt(max(0,1-pow(t,2.3)))-0.15*exp(-pow(b/0.075,2)); if r > R { return 0 }; let z = 0.05+0.075*r*r; if abs(p.z-z) > 0.040 { if r < 0.26 && p.z > z && p.z < z+0.20 { let c = fr1(a/(2*PI)*5+0.5); if abs(c-0.5) < 0.10 && abs(r-(0.06+0.8*(p.z-z))) < 0.045 { return p.z > z+0.13 ? vx(V3(0.98,0.84,0.56),2) : vx(V3(0.93,0.66,0.74),2) } }; return 0 }
    return vx(mix(V3(0.94,0.62,0.72),V3(0.985,0.83,0.885),ss(0.04,0.66,r))*(1-0.24*ss(0.35,1,t))*(r > R-0.055 ? 0.80 : 1)*(0.97+0.05*vn3(V3(p.x*5,p.y*5,1))),2) }
  vP("@f_br",V3(-0.5,-0.5,-0.5),V3(0.5,0.5,0.5),0,0.05) { p in let r = length(V2(p.y,p.z)); return r < 0.44+0.05*vn3(p*7) ? vx(V3(0.19,0.125,0.115)*(0.7+0.6*vn3(V3(p.x*3,p.y*9,p.z*9)))) : 0 }
  // 行灯：木框、瓦顶。正面那张纸另做一片细的
  vP("@f_ln",V3(-1.52,-1.5,-1.52),V3(1.52,2.12,1.52),0,0.015) { p in let ax = abs(p.x), az = abs(p.z), m = max(ax,az), n = min(ax,az), y = p.y; let wd = V3(0.150,0.092,0.068)*(0.82+0.32*vn3(V3(p.x*3,p.y*14,p.z*3)))
    if y > 1.12 { if y > 1.86 { let r = length(V3(p.x,(y-1.95)*0.9,p.z)); return r < 0.13 ? vx(V3(0.86,0.60,0.25),4) : 0 }; let v = (y-1.12)/0.74; let e = 1.46*pow(1-v,1.55)+0.13+0.05*(1-v)*ss(0.8,1.4,n); if m > e || m < e-0.30 && v > 0.12 { return 0 }; if v < 0.10 { return m > e-0.07 ? vx(V3(0.86,0.60,0.25)*0.9,4) : vx(wd*0.7) }; return vx(V3(0.115,0.112,0.140)*(nr(n/0.22) < 0.13 ? 1.30 : 0.88)) }
    if y < -1.12 { return m < 1.16+0.10*(-1.12-y) ? vx(wd*0.8) : 0 }
    if n > 0.88 && m < 1.0 { return vx(wd) }; if abs(y) > 0.99 { return m < 0.98 && m > 0.80 ? vx(wd) : 0 }; if p.z > 0.5 && az > ax { return 0 }; return m < 0.89 && m > 0.862 ? vx(V3(0.86,0.66,0.40),2) : 0 }
  vP("@f_lp",V3(-0.885,-0.995,0.855),V3(0.885,0.995,0.905),0,0.0058) { p in let q = V2(p.x,p.y); let kb = min(abs(abs(p.x)-0.450),abs(abs(p.y)-0.400)); if kb < 0.0135 { return vx(V3(0.20,0.120,0.080)) }; if p.z > 0.872 || p.z < 0.860 { return 0 }; if length(q) < 0.262 && length(q-V2(0.092,0.052)) > 0.215 { return vx(V3(0.115,0.062,0.040)) }
    let fb = fb3(V3(p.x*7,p.y*2.6,1.3),3), hz = 1-0.16*dot(q,q); let s0 = vn3(V3(p.x*60+p.y*9,p.y*7,4)); return vx(V3(0.86,0.67,0.42)*(0.82+0.30*fb)*hz*(s0 > 0.86 ? 1.08 : 1),2) }
  // 藤色的大伞，伞面朝 z；二十四根骨，一圈白
  vP("@f_um",V3(-1.02,-1.02,-0.06),V3(1.02,1.02,0.52),0,0.0076) { p in let r = length(V2(p.x,p.y)), a = atan2(p.y,p.x), s = 2*PI/24; let b = nr(a/s)*s; let E = 1.0-0.030*(b/(PI/24)); if r > E { return 0 }; let z = 0.40-0.10*r-0.28*r*r; if r < 0.045 && p.z > z-0.03 { return p.z < z+0.075 ? vx(V3(0.86,0.60,0.25),4) : 0 }; if abs(p.z-z) > 0.0105 { return 0 }
    if b*r < 0.0075 { return vx(V3(0.33,0.27,0.52)) }; if r > E-0.030 { return vx(V3(0.86,0.60,0.25)*0.9,4) }; if r > 0.60 && r < 0.76 { return vx(V3(0.94,0.91,0.98)) }; if abs(r-0.79) < 0.006 || abs(r-0.57) < 0.006 { return vx(V3(0.90,0.86,1.0)*0.8) }; let k = 0.93+0.10*hash2(fdv(a+7,s),fdv(r,0.05)); return vx(mix(V3(0.60,0.52,0.86),V3(0.42,0.34,0.74),ss(0.1,1.0,r))*k) }
  // 圆片：上面是她们站过的圆台，底下是月亮，月亮里还是那只兔子
  vP("@f_cn",V3(-1.02,-0.04,-1.02),V3(1.02,0.04,1.02),0,0.0105) { p in let r = length(V2(p.x,p.z)); if r > 1 || abs(p.y) > 0.028 { return 0 }
    if p.y < 0.004 { let q = V2(p.x,p.z); let n = fb3(V3(p.x*2.6+3,p.z*2.6,1.7),4); let mr = usagi((q+V2(0.20,0.27))*1.08) ? 0.34 : ss(0.52,0.60,n)*0.10; let c = V3(0.80,0.745,0.60)*(1-mr)*(1-0.10*ss(0.75,1,r)); return vx(c,2) }
    if r > 0.955 { return vx(V3(0.90,0.62,0.28),2) }; if r > 0.925 { return vx(V3(0.24,0.17,0.36),2) }; if r < 0.44 { let b = p.x/0.062; return vx(V3(0.42,0.44,0.62)*(fr1(b) < 0.16 ? 0.55 : 0.86+0.26*hash2(fdv(p.x+3,0.062),7)),2) }; if r < 0.475 { return vx(V3(0.80,0.96,1.0),2) }
    let li = V3(0.62,0.51,0.90); let sx: Float = 0.150, sy: Float = 0.075; var dm: Float = 9; var row = Int((p.z/sy).rounded(.down)); row -= 1; for j in 0..<3 { let R = row+j; let ox: Float = R%2 == 0 ? 0 : sx/2; let cx = nr((p.x-ox)/sx)*sx, cy = Float(R)*sy; _ = cx; let dx = p.x-ox-((p.x-ox)/sx).rounded()*sx; let d = length(V2(dx,p.z-cy)); if d < sx*0.56 { dm = d } }
    let e = fr1(dm/(sx*0.19)); return vx(li*(dm < 8 && e < 0.26 ? 1.28 : 0.80),2) }
  // 霓虹竹的一节：压扁的半圆身，四根灯管，上头一圈箍。y 从 0 到 1.3
  func bam(_ p: V3) -> UInt32 { let ax = abs(p.x); if ax > 1 { return 0 }; let z = 0.26*sqrt(max(0,1-ax*ax)); let nd = p.y > 1.18 || p.y < 0.035; let zz = z+(nd ? 0.035 : 0); if p.z > zz+0.04 || p.z < -0.02 { return 0 }; let inn = !nd && p.y > 0.10 && p.y < 1.12; var hl: Float = 0
    for t in [Float(-0.74),-0.27,0.27,0.74] { let q = abs(p.x-t); if inn && q < 0.017 && p.z < zz+0.030 { return vx(V3(1.0,0.95,0.93),2) }; let ey = max(0,max(0.10-p.y,p.y-1.12)); hl += exp(-pow(q/0.075,2)-pow(ey/0.06,2)) }
    if p.z > zz { return 0 }; if nd { return abs(p.y-1.24) < 0.020 ? vx(V3(0.92,0.66,0.34),2) : vx(V3(0.24,0.165,0.095)) }
    let g = 0.17+0.06*vn3(V3(p.x*30,p.y*0.7,3))+0.05*ss(0.55,0,abs(p.y-0.65))+0.34*min(1,hl); return vx(V3(1,1,1)*(g*(1-0.40*ax*ax)),2) }
  vP("@f_bm",V3(-1,0,-0.02),V3(1,1.3,0.36),0,0.016) { bam($0) }
  // 竹口：正面的沿低，后面的沿高，中间看得见里头的绿光
  vP("@f_bt",V3(-1,0,-0.06),V3(1,0.62,0.36),0,0.016) { p in let ax = abs(p.x); if ax > 1 { return 0 }; let q = sqrt(max(0,1-ax*ax)); let lo: Float = 0.30-0.24*q, hi: Float = 0.30+0.24*q; if p.y < lo { return bam(V3(p.x,0.5,p.z)) }; let zf = 0.26*q; if p.y < lo+0.040 { return p.z < zf+0.03 && p.z > -0.02 ? vx(V3(0.86,0.98,0.60),2) : 0 }; if abs(p.y-hi) < 0.022 { return p.z < 0 ? vx(V3(0.80,0.96,0.55),2) : 0 }; if p.y < hi { return p.z < -0.02 ? vx(mix(V3(0.52,0.80,0.24),V3(0.12,0.30,0.08),ss(lo,hi,p.y)*0.7),2) : 0 }; return 0 }
}
/// 掀门帘走进去：布从上头落下来，月和兔子停一眼，再从中间往里掀开
func fgNoren(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.66 || w > 1.05 { return }; let G = Fg(f.cam,e,3.1), M = G.M; let fall = 1-shove(w+0.64,9.5), v = 9.5*9.5*max(0,w+0.64)*exp(-9.5*max(0,w+0.64)); let up = 1.5*shove(w-0.26,4.6); let zoom = 1+0.10*max(0,w+0.3)+0.45*shove(w-0.12,3.2)
  for k in 0..<nrK { let s = Float(k)-Float(nrK-1)/2; let t0 = 0.07+0.055*abs(s)+(s > 0 ? 0.02 : 0); let y0 = 1.25+3.0*fall+up; let yw = -0.55*s*0.5*shove(w-t0,5); var P = V3(s*nrW+0.42*s*shove(w-t0,4.2),y0,0.02*Float(k%2)); for j in 0..<nrJ { let J = Float(j); let open = 2.05*shove(w-t0-0.017*J,6.8); let th = open-0.050*v*0.12*J+(0.05+0.10*min(1,v*0.3))*sin(w*8.5-J*0.55+Float(k)*0.7)*(J/Float(nrJ))
      let q = YR(yw)*R4(th,V3(1,0,0)); f.add("@f_n\(k)_\(j)",vin(M*S1(zoom,zoom,1)*T4(P)*q,V3(1,1,1),1)); let d = q*V4(0,-nrH,0,0); P += d.xyz3 } }
  G.lamp(&f,-1.6,1.5,2.0,V3(1.0,0.90,0.76),17); G.lamp(&f,1.9,0.4,1.7,V3(0.66,0.80,1.0),6); G.rack(&f,&e,fgK(w,-0.40,-0.10,0.06,0.40),0.15) }
/// 拉大幕：黑、柿、萌葱三色的定式幕横着跑过去，跑过以后就是 live
func fgMaku(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.66 || w > 0.80 { return }; let G = Fg(f.cam,e,3.1), M = G.M; let xc = 3.0*w+11*w*w*w, vv = 3.0+33*w*w; let gm = own12(f,e,G,0.24); let N = 27, W: Float = 5.1, rows = 5; let H: Float = 2.75, top: Float = 1.34
  func off(_ r: Int) -> Float { -0.050*vv*pow(Float(r)/Float(rows),1.7) }; func zr(_ r: Int,_ i: Int) -> Float { 0.03*sin(Float(r)*1.1+Float(i)*0.5-w*11) }; func bx(_ i: Int) -> Float { xc+W*(Float(i)/Float(N)-0.5)+0.045*sin(Float(i)*0.85-w*15)*(1+0.10*vv) }
  let col = [V3(0.105,0.090,0.165),V3(0.92,0.36,0.130),V3(0.130,0.43,0.285)]
  for i in 0..<N { let a = bx(i), b = bx(i+1); let dz = 0.095*(1+0.35*sin(Float(i)*1.7+w*9)); for r in 0..<rows { let x0 = (a+b)/2+off(r), dx = off(r+1)-off(r), hh = H/Float(rows); f.add("@f_mk",vin(M*M4(V4(b-a+0.003,0,0,0),V4(-dx,hh*1.004,zr(r,i)-zr(r+1,i),0),V4(0,0,dz,0),V4(x0,top-Float(r)*hh,zr(r,i),1)),col[(i/3)%3]*0.1,gm)) } }
  G.rack(&f,&e,fgK(w,-0.40,-0.12,0.10,0.36),0.15) }
/// 樱枝拂过镜头：近的快、远的慢，几层一起扫过去。花要大、要少，后头几朵虚成一片
let skP: [(V3,Float,Float,Float)] = { var o: [(V3,Float,Float,Float)] = []; func hal(_ i: Int,_ b: Int) -> Float { var f: Float = 1, r: Float = 0, i = i; while i > 0 { f /= Float(b); r += f*Float(i%b); i /= b }; return r }; let L: [(Int,Float,Float,Float,Float)] = [(12,1.55,-2.6,3.6,1.9),(24,0.80,-1.2,2.9,1.45),(20,0.54,-0.35,2.7,1.35),(8,0.38,0.35,2.5,1.2)]; var n = 7; for l in L { for i in 0..<l.0 { let h = hash2(n,41); o.append((V3((hal(i+1,2)*2-1)*l.3,(hal(i+1,3)*2-1)*l.4,l.2+0.3*(h-0.5)),l.1*(0.86+0.30*hash2(n,43)),h*6.28,hash2(n,47))); n += 1 } }; return o }()
/// a 是进来的那一镜：那边本来就亮，花要压下来，两边才对得上
func fgSakura(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.80 || w > 0.95 { return }; let G = Fg(f.cam,e,sbNow == 208 ? 4.6 : 3.4), M = G.M; let q0 = max(0,w-0.42), q1 = max(0,-w-0.42); let x = -(2.9*w+10.5*w*w*w+26*q0*q0)+70*q1*q1, y = -0.38*x; let gs = own12(f,e,G,0.165)
  for (p,r,h,h2) in skP { let k: Float = 1+0.16*p.z; let q = V3(p.x+x*k,p.y+y*k-0.30*max(0,abs(p.x)-1.9)+0.05*sin(w*7+h),p.z); f.add("@f_fl",vin(M*T4(q)*R4(h+0.25*sin(w*5+h),V3(0,0,1))*R4(0.50*sin(h*1.7),V3(1,0,0))*R4(0.50*cos(h*2.3),V3(0,1,0))*S1(r,r,r),mix(V3(1.0,0.95,0.97),V3(1.0,0.86,0.91),h2)*(p.z < -1.9 ? 0.40 : 0.50+0.50*ss(-1.4,0.35,p.z))*0.1,gs)) }
  for i in 0..<9 { let u = Float(i)/8*2-1; let k: Float = 0.9; let c = V3(u*2.6+x*k,0.45*u+0.25*sin(u*4)+y*k-0.1,0.10); f.add("@f_br",vin(M*T4(c)*R4(atan2(0.45+cos(u*4),2.6),V3(0,0,1))*S1(0.80,0.105-0.045*abs(u),0.105-0.045*abs(u)),V3(1,1,1),1)) }
  G.lamp(&f,-1.4,1.6,2.0,V3(1.0,0.93,0.90),5); G.rack(&f,&e,fgK(w,-0.42,-0.14,0.10,0.42),-0.4) }
/// 月光原来是灯笼的纸：镜头从纸后头升起来，屋檐往下过去，海就露出来了
let paperC = V3(1.0,0.90,0.68)
func fgLantern(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.30 || w > 1.30 || sbNow == 208 { return }; f.fade = V4(paperC,1-ss(0.02,0.42,w)); let G = Fg(f.cam,e), M = G.M; let u = max(0,w+0.02); let S = 2.62-1.10*shove(u-0.05,3.0); let y = -0.02-6.4*shove(u-0.13,3.1), x = 0.10-0.75*shove(u-0.1,2.6); f.add("@f_ln",vin(M*T4(V3(x,y,-S))*R4(0.035*sin(w*2.2),V3(0,0,1))*YR(0.10*sin(w*1.6)+0.30*shove(u-0.1,2.4))*S1(S,S,S),V3(1,1,1),G.g)); f.add("@f_lp",vin(M*T4(V3(x,y,-S))*R4(0.035*sin(w*2.2),V3(0,0,1))*YR(0.10*sin(w*1.6)+0.30*shove(u-0.1,2.4))*S1(S,S,S),V3(1,1,1),G.g))
  G.lamp(&f,-1.6,1.2,1.6,V3(1.0,0.86,0.66),9); f.lamps.append(lmp(G.at(x,y,-S),0.5*S*G.h,V3(1.0,0.84,0.58),26*S*S*G.h*G.h)); G.rack(&f,&e,fgK(w,-0.3,-0.05,0.12,0.60)) }
/// 月人的伞升到镜头跟前合上，再像两扇门一样往两边让开
func fgKasa(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.72 || w > 1.0 { return }; let G = Fg(f.cam,e,2.4), M = G.M; let rise = 1-shove(w+0.70,8.0); let o = shove(w-0.05,3.6)
  for i in 0..<2 { let s: Float = i == 0 ? -1 : 1; let x = s*(0.90+4.6*o), y = -4.4*(i == 0 ? rise : 1-shove(w+0.63,8.0))+0.35*o; let r: Float = (2.40-0.35*o)*(i == 0 ? 1 : 1.27); f.add("@f_um",vin(M*T4(V3(x,y,i == 0 ? -0.55 : -2.05))*R4(s*1.05*shove(w-0.03,4.4),V3(0,1,0))*R4(0.10*s,V3(1,0,0))*R4(s*(0.55*w+1.6*o)+0.4*s,V3(0,0,1))*S1(r,r,r),i == 0 ? V3(1,1,1) : V3(0.90,0.88,1.0),1)) }
  G.lamp(&f,-1.2,1.7,2.1,V3(0.92,0.90,1.0),26); G.lamp(&f,1.9,-0.8,1.6,V3(1.0,0.84,0.60),8); G.rack(&f,&e,fgK(w,-0.40,-0.10,0.06,0.42),-0.7) }
/// 霓虹竹从镜头前擦过去
func bamC(_ y: Float) -> V3 { let k = simd_clamp((y+2.6)/5.2,0,1); return k < 0.5 ? mix(V3(1.0,0.40,0.66),V3(0.62,0.38,1.0),k*2) : mix(V3(0.62,0.38,1.0),V3(0.26,0.72,1.0),k*2-1) }
func fgBam(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.60 || w > 0.60 { return }; let G = Fg(f.cam,e,2.6), M = G.M; let x = -(6.6*w+30*w*w*w); for j in 0..<4 { let y = -2.75+1.3*Float(j); f.add("@f_bm",vin(M*T4(V3(x+0.05*y,y,0))*R4(-0.05,V3(0,0,1))*S1(2.45,1,1),bamC(y+0.6),G.g)) }
  G.lamp(&f,x*0.5-1.0,1.0,1.8,V3(1.0,0.80,0.78),9); G.rack(&f,&e,fgK(w,-0.34,-0.10,0.08,0.30)) }
/// 贴着竹身往上蹿，竹节一道道往下掉，翻过竹口就是正上方往下看
func fgClimb(_ f: inout Fr,_ e: inout Env,_ w: Float) { if w < -0.72 || w > 0.75 { return }; let G = Fg(f.cam,e,2.6), M = G.M; let x = 5.2*pow(1-ss(-0.70,-0.16,w),1.25); let top = 1.10-6.2*(w-0.10)-3.4*max(0,w-0.10); for j in 0..<9 { let y = top-1.3*Float(j+1); if y > 2.6 || y < -2.9 { f.add("@f_bm",gone(vin(M*T4(V3(9,0,0))))); continue }; f.add("@f_bm",vin(M*T4(V3(x,y,0))*S1(2.35,1,1),bamC(y*0.6),G.g)) }
  f.add("@f_bt",vin(M*T4(V3(x,top,0))*S1(2.35,1,1),bamC(top*0.6),G.g)); G.lamp(&f,-1.0,1.0,1.8,V3(1.0,0.84,0.80),9); G.rack(&f,&e,fgK(w,-0.42,-0.16,0.10,0.40)) }
/// 进来的那一镜 → 用哪样东西
nonisolated(unsafe) let fgIn: [Int:(inout Fr,inout Env,Float) -> Void] = [204:fgNoren,207:fgMaku,208:fgSakura,210:fgLantern,212:fgKasa,216:fgBam,217:fgClimb]
func fgPut(_ f: inout Fr,_ e: inout Env,_ i: Int,_ u: Float) { guard ProcessInfo.processInfo.environment["NOFG"] == nil, let k = cut9.firstIndex(where: { $0.0 == i }) else { return }; fgIn[i]?(&f,&e,u); if k+1 < cut9.count { fgIn[cut9[k+1].0]?(&f,&e,u-(cut9[k+1].1-cut9[k].1)) } }

/// 圆台翻过来就是月亮。前半（往下看的那一镜）是她们站过的圆台，转到侧着只剩一道线；后半（往上看）从那道线转成月亮
let cnR: Float = 0.34
func cnPhi(_ w: Float) -> Float { PI*s5((w+0.52)/1.04) }
func proj(_ c: Cam,_ p: V3) -> (V2,Float) { let v = p-c.p; let d = dot(v,normalize(c.f)), t = tan(c.fov*PI/360); return (V2(dot(v,right(c)),dot(v,upv(c)))/(d*t),d*t) }
/// 前后两镜画的是同一枚圆片。a 是它从哪儿跳起来（画面里的位置、半径），b 是它最后落到哪儿（位置、半径、多远）
func fgCoin(_ f: inout Fr,_ e: Env,_ w: Float,_ a: (V2,Float)?,_ b: (V2,Float,Float)?) { if w < -0.95 || w > 1.45 { return }; let k0 = s5((w+0.95)/0.60), k1 = s5((w-0.50)/0.90); let z0: Float = 10; var p = V2.zero, r = cnR, z = z0
  if let a = a { p = a.0*(1-k0); r = mix(a.1,cnR,k0) }; if let b = b, k1 > 0 { p = b.0*k1; r = exp(mix(log(cnR),log(max(0.02,b.1)),k1)); z = exp(mix(log(z0),log(max(z0,b.2)),k1)) }; let G = Fg(f.cam,e,z); f.dyn[a != nil ? "@sb_fl" : "@far"] = nil
  f.add("@f_cn",vin(G.M*T4(V3(p.x,p.y,0))*R4(PI/2+cnPhi(w),V3(1,0,0))*S1(r,r,r),V3(0.1,0.1,0.1),own12(f,e,G,mix(0.24,0.60,k1)))) }
