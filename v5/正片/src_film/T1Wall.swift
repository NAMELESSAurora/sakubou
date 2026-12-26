import Foundation
import simd
// ───────── 门窗细作：格子比楼身再细一倍。柱、贯、长押、门扇、窗框、组子、栏间、出格子、帘子都是一件件真的，有前后 ─────────
// 坐标还是原来的格（一格 0.025），只是按半格取样，所以楼的大小、位置一点没变
/// 每隔 per 一道 w 宽的线
@inline(__always) func lnq(_ a: Float,_ per: Float,_ w: Float) -> Bool { let f = a/per; return (f-floor(f))*per < w }
@inline(__always) func pmd(_ a: Float,_ per: Float) -> Float { a-floor(a/per)*per }
let kGold = V3(0.86,0.64,0.28), kStone = V3(0.36,0.355,0.39)
/// 纸后头的光：灯在屋里偏上，越往边角越暗。分成几档，好并面
/// 窗棂会挡掉一部分光：总在远处的件（高楼、城山、天守）要再亮一点，灯火才不会比原来暗
nonisolated(unsafe) var glowK: Float = 1.16
@inline(__always) func glowW(_ u: Float,_ v: Float,_ h: Float,_ k: Float = 1) -> UInt32 { let e = exp(-((u-0.5)*(u-0.5)*4.0+(v-0.64)*(v-0.64)*4.4)); let q = min(1,(glowK*k*(0.30+0.34*e)*18).rounded()/18); return vx(mix(V3(1.0,0.66,0.34),V3(1.0,0.86,0.64),(h*4).rounded()/4)*q,2) }
@inline(__always) func glassW(_ u: Float,_ v: Float) -> UInt32 { vx(glassD*(v-u*0.35 > 0.42 && v-u*0.35 < 0.62 ? 2.1 : 1.15)) }
@inline(__always) func woodW(_ c: V3,_ a: Float,_ b: Float) -> UInt32 { vx(c*(0.90+0.20*hash2(fdv(a,1),fdv(b,9)))) }
/// 一扇障子：边框、腰板、组子，纸在后头半格。d1 从扇面量进去
func shojiW(_ pu: Float,_ pv: Float,_ pw: Float,_ ph: Float,_ d1: Float,_ on: Bool,_ h: Float,_ P: TPal,_ waist: Float = 0.22) -> UInt32 {
  if d1 < 0 { return 0 }; if d1 > 1.5 { return vx(P.beam*0.35) }; if pu < 0.75 || pu > pw-0.75 || pv < 1 || pv > ph-1 { return vx(P.beam*1.40) }
  let wb = waist*ph; if waist > 0 && pv < wb+1 { if pv > wb { return vx(P.beam*1.40) }; return d1 < 0.5 ? 0 : vx(P.raf*(lnq(pu,2,0.5) ? 0.50 : 0.80)) }
  let y0 = waist > 0 ? wb+1 : 1; let nc = max(2,((pw-1.5)/2.7).rounded()), nr = max(2,((ph-1-y0)/3.3).rounded()); let cw = (pw-1.5)/nc, rh = (ph-1-y0)/nr
  if d1 < 0.5 { return pu > 1.3 && lnq(pu-0.75,cw,0.5) || pv > y0+0.4 && lnq(pv-y0,rh,0.5) ? vx(P.beam*1.25) : 0 }
  return on ? glowW(pu/pw,pv/ph,h) : vx(V3(0.150,0.155,0.200)) }
/// 一扇格子门：细竖格、两道横档、腰板、拉手
func koshiW(_ pu: Float,_ pv: Float,_ pw: Float,_ ph: Float,_ d1: Float,_ h: Float,_ P: TPal,_ grip: Bool) -> UInt32 {
  if d1 < 0 { return 0 }; if d1 > 1.5 { return vx(P.beam*0.35) }; let hx = grip ? pu-(pw-3) : pu-2; if pv > ph*0.38 && pv < ph*0.38+3 && hx > 0 && hx < 1 { return d1 < 0.5 && pv > ph*0.38+0.5 && pv < ph*0.38+2.5 ? vx(kGold,4) : vx(V3(0.07,0.05,0.05)) }
  if pu < 1 || pu > pw-1 || pv < 1 || pv > ph-1 { return vx(P.beam*1.45) }; let wb = ph*0.27; if pv < wb+1 { if pv > wb { return vx(P.beam*1.45) }; if d1 < 0.5 { return pv < 2 || pv > wb-1 || pu < 2 || pu > pw-2 ? vx(P.raf*0.95) : 0 }; return vx(P.raf*(lnq(pu,2.5,0.5) ? 0.46 : 0.74)) }
  if d1 < 0.5 { return lnq(pu-1,1.5,0.5) ? vx(P.beam*1.30) : abs(pv-ph*0.50) < 0.5 || abs(pv-ph*0.76) < 0.25 ? vx(P.beam*1.10) : 0 }; return glowW(pu/pw,pv/ph,h,0.95) }
/// 栏间：门头上那一条透光的花格，三种
func ranmaW(_ u: Float,_ v: Float,_ w: Float,_ hh: Float,_ d: Float,_ k: Int,_ h: Float,_ P: TPal) -> UInt32 {
  if d < 0 { return 0 }; if u < 0.75 || u > w-0.75 || v < 0.5 || v > hh-0.5 || abs(u-w/2) < 0.5 { return vx(P.beam*1.25) }; if d < 0.5 { return 0 }
  if d < 1 { var on = false; switch k { case 0: on = lnq(u-0.75,1.5,0.5) || abs(v-hh/2) < 0.25
      case 1: on = lnq(u+v,3,0.5) || lnq(u-v+90,3,0.5)
      default: let c = pmd(u,w/4)-w/8; let r = length(V2(c,v-hh/2)); on = r < 2.2 && r > 1.6 || abs(v-hh/2) < 0.25 && r > 1.6 }; return on ? vx(P.beam*1.2) : 0 }
  return d > 2 ? vx(P.beam*0.35) : glowW(u/w,v/hh,h,0.86) }
let norenC = [V3(0.105,0.110,0.300),V3(0.420,0.060,0.105),V3(0.265,0.095,0.300),V3(0.085,0.215,0.215),V3(0.62,0.56,0.46)]
let waresC = [V3(0.80,0.76,0.70),V3(0.46,0.20,0.12),V3(0.16,0.22,0.42),V3(0.66,0.48,0.22),V3(0.20,0.34,0.26),V3(0.55,0.24,0.32)]
/// 敞开的店：暖帘、柜台、台上的东西、吊灯、后墙的架子
func shopW(_ u: Float,_ v: Float,_ w: Float,_ kt: Float,_ m: Float,_ h1: Float,_ h2: Float,_ h3: Float,_ P: TPal,_ sd: Int) -> UInt32 { let d = -m
  if v > kt-1.5 && v < kt-0.5 && m > 0 && m < 1 { return vx(V3(0.52,0.42,0.22)) }; let pk = Int(u/(w/3)); let nb: Float = kt-8.5+(pk == 1 ? 0.5 : 0)
  if v < kt-0.5 && v > nb && d < 0.5 { if m > 0 { return 0 }; if v < kt-3 && pmd(u,w/3) < 0.5 { return 0 }; let c = norenC[Int(h1*4.99)], ink = h1 > 0.8 ? V3(0.30,0.09,0.09) : V3(0.84,0.80,0.73); let r = length(V2(u-w/2,v-(kt-5))); if r < 2.9 && r > 2.2 || r < 1.4 && abs(u-w/2) > 0.3 { return vx(ink) }; return vx(c*(v < nb+0.75 ? 0.72 : lnq(u,2,0.5) ? 0.88 : 1)) }
  if m > 0 { return 0 }; if d < 0.5 { return 0 }; if u < 0.5 || u > w-0.5 { return vx(P.raf*0.45) }; let cu = h3 < 0.5 ? u : w-u; let cw = w*0.64
  if v < 9 && cu < cw && d > 2.5 && d < 6 { if v > 8 { return vx(P.raf*1.45) }; if d < 3 { return 0 }; if d > 3.5 { return vx(P.raf*0.5) }; return vx(P.raf*(lnq(u,4,0.5) || v < 2.5 ? 0.60 : 1.0)) }
  if v >= 9 && v < 14 && cu < cw-0.5 && d > 3.5 && d < 5.5 { let i = fdv(u,2.5); let q = hash3(i,sd,5); if pmd(u,2.5) < 2 && v < 9+1.5+3*q { return vx(waresC[Int(hash3(i,sd,9)*5.99)]*(v > 9.5+3*q ? 1.15 : 0.95)) } }
  let lp = length(V3(u-w*0.62,(v-(kt-6))*0.8,d-4.5)); if lp < 1.7 { return abs(v-(kt-6)) > 1.6 ? vx(V3(0.10,0.06,0.06)) : vx(V3(1.0,0.74,0.42)*(lnq(v,1,0.5) ? 0.86 : 0.70),2) }; if abs(u-w*0.62) < 0.3 && abs(d-4.5) < 0.3 && v > kt-6 { return vx(V3(0.10,0.06,0.06)) }
  if d > 6.5 && d < 8 { for s in [Float(6),10.5,15] { if v > s && v < s+0.5 { return vx(P.raf*1.0) }; if d > 7 && v >= s+0.5 && v < s+4 { let i = fdv(u,2); let q = hash3(i+Int(s)*7,sd,3); if q > 0.22 && pmd(u,2) < 1.5 && v < s+1.5+2.4*q { return vx(waresC[Int(hash3(i,Int(s)+sd,8)*5.99)]*0.9) } } }; if lnq(u,w/2,0.5) { return vx(P.raf*0.8) } }
  return d >= 8 ? glowW(u/w,v/kt,h2,0.92) : 0 }
/// 出格子：从墙面探出来的格窗，底下两只托脚，顶上一片小板檐
func bayW(_ u: Float,_ v: Float,_ w: Float,_ b0: Float,_ b1: Float,_ m: Float,_ on: Bool,_ h: Float,_ P: TPal,_ per: Float = 1.5) -> UInt32 { let d = -m; let inn = u > 1 && u < w-1
  if m > 0 { if !inn { return 0 }; if v >= b0-2.5 && v < b0 { return (abs(u-3) < 0.5 || abs(u-w+3) < 0.5) && m < (v-b0+2.5)*1.2 ? vx(P.beam*1.2) : 0 }; if v >= b0 && v < b0+1 { return m < 3 ? vx(P.beam*1.35) : 0 }; if v >= b1-1 && v < b1 { return m < 3 ? vx(P.beam*1.25) : 0 }; if v >= b1 && v < b1+1.5 { return m < 4.4-(v-b1)*1.6 ? vx(P.tile*(lnq(u,2,0.5) ? 0.9 : 1.6)) : 0 }; if v < b0 || v > b1 || m > 2.5 { return 0 }
    if m > 2 { return lnq(u-1,per,0.5) || u < 2 || u > w-2 || abs(v-(b0+b1)/2) < 0.25 ? vx(P.raf*1.0) : 0 }; return (u < 1.5 || u > w-1.5) && lnq(m,1,0.5) ? vx(P.raf*0.8) : 0 }
  if v < b0 { return vx(P.raf*(lnq(u,3,0.5) ? 0.44 : 0.70)) }; if v >= b1 { return d < 0.5 ? 0 : vx(P.wall*0.9) }; let pw = w/2; let k = u < pw ? 0 : 1; return shojiW(u-Float(k)*pw,v-b0,pw,b1-b0,d-0.5*Float(k),on,h,P,0) }
/// 帘子：一根根竹篾，两道编绳，底下一根压条
func sudareW(_ u: Float,_ v: Float,_ w: Float,_ y0: Float,_ y1: Float,_ m: Float) -> UInt32 { if m < 0 || m > 0.5 || u < 0.5 || u > w-0.5 || v < y0 || v > y1 { return 0 }; if v > y1-1 || v < y0+0.5 { return vx(V3(0.36,0.24,0.13)) }; if abs(u-w*0.22) < 0.25 || abs(u-w*0.78) < 0.25 { return vx(V3(0.46,0.10,0.10)) }; return vx(lnq(v,1,0.5) ? V3(0.58,0.47,0.27) : V3(0.37,0.28,0.15)) }
/// 推开的窗看得见屋里：天花、后墙、一盏灯
func roomW(_ u: Float,_ v: Float,_ d: Float,_ h: Float,_ P: TPal) -> UInt32 { if d < 6 { return u > 0.42 && u < 0.58 && v > 0.62 && v < 0.80 && d > 3 && d < 5 ? vx(V3(1.0,0.80,0.50)*0.82,2) : 0 }; if v < 0.22 { return vx(P.raf*0.7) }; return vx(mix(V3(1.0,0.60,0.30),V3(1.0,0.74,0.46),h)*(v > 0.86 ? 0.28 : 0.40),2) }
func tWallF(_ x: Float,_ y: Float,_ z: Float,_ F: TFl,_ P: TPal) -> UInt32 {
  let v = y-F.y0, fh = F.fh; if v < 0 || v >= fh { return 0 }; let dx = abs(x)-F.hx, dz = abs(z)-F.hz, m = max(dx,dz); if m > 7.5 { return 0 }; if m < -9 { return vx(P.beam*0.35) }; let d = -m, lt = P.beam
  // 栏杆：地覆、平桁、架木三道，转角的木头交叉着探出去；柱头包金
  if m > 0 && F.bal != 0 { let rc = F.bal == 2 ? V3(0.62,0.125,0.080) : P.beam*1.35; let a0 = dx > dz ? z : x; if v < 2 { return m <= 6.5 ? vx(m > 5.75 ? rc*0.8 : v > 1.25 ? P.raf*(lnq(m,1.5,0.5) ? 0.44 : 0.66) : lnq(a0+400,5,1.5) || m < 1 ? P.raf*0.5 : V3.zero+P.raf*0.30) : 0 }
    let ox = dx > 5 && dx <= 6 && dz < 7.5, oz = dz > 5 && dz <= 6 && dx < 7.5; if ox || oz { let a = oz ? x : z; let cn = dx > 4.5 && dz > 4.5 && dx < 6.5 && dz < 6.5; if cn { if v < 13.5 { return v > 12 ? vx(kGold,4) : vx(rc*1.05) } }; if v >= 9.5 && v < 10.5 || v >= 6 && v < 6.75 || v < 2.75 { return vx(rc*(v > 9 ? 1.12 : 0.95)) }; if v < 9.5 && lnq(a+400.75,11,1.5) || v >= 6.5 && v < 9.5 && lnq(a+400.25,3.667,0.5) { return vx(rc) } }
    if m > 3.6 { return 0 } }
  let onx = dx > dz; let al = onx ? z : x, hl = onx ? F.hz : F.hx; let side = (onx ? 1 : 3)+((onx ? x : z) > 0 ? 0 : 1); let nb = max(2,Int((2*hl/20).rounded())); let bw = 2*hl/Float(nb); let b = max(0,min(nb-1,Int((al+hl)/bw))); let q = al+hl-Float(b)*bw; let pc = min(q,bw-q); let cor = hl-abs(al) < 2.5; let iy = Int(F.y0), sd = F.sd
  let h1 = hash3(b+sd*13,side*7+iy,3), h2 = hash3(b+sd*13,side*7+iy,8), h3 = hash3(b+sd*17,side*5+iy,21); let u = q-1.5, w = bw-3; let gy = F.y0 < 12
  if F.st == 7 || F.st == 8 { // 高楼：一间间真的窗。窗台、中挺、上亮子，帘子拉到不同的高度
    if m > 1.5 { return 0 }; let s0: Float = F.st == 8 ? 5 : fh*0.38, s1: Float = F.st == 8 ? 13 : fh-2.5; let per: Float = F.st == 8 ? 5 : 6; let a = al+hl; let k = fdv(a,per); let pu = pmd(a,per), pv = v-s0, ph = s1-s0
    if hl-abs(al) < 3 { return m < 0.5 ? vx(P.beam*1.15) : 0 }; if v < 1 || v >= s1 { return m < 0.5 ? vx(P.beam*(v < 1 ? 1.3 : 1.1)) : 0 }; if v >= s0-1 && v < s0 { return vx(P.beam*1.35) }; if m > 0 { return m < 0.5 && lnq(a+0.25,per*4,1) && v > 1 ? vx(P.beam*1.2) : 0 }
    if v < s0 { let g = v < 1.5 || v > s0-1.5 || pmd(a,per*2) < 0.5; return g ? vx(P.wall*0.52) : d < 0.5 ? (pmd(a,per*2) < 1.5 || pmd(a,per*2) > per*2-1 || v < 2 || v > s0-2 ? vx(P.wall*0.84) : 0) : vx(P.wall*(F.st == 7 ? (h3 < 0.5 ? 0.86 : 0.72) : 0.78)) }
    if pu < 0.75 { return vx(P.beam*1.2) }; if d < 0.5 { return 0 }; if d < 1 { return pu < 1.25 || pu > per-0.5 || pv < 0.5 || pv > ph-0.5 || abs(pu-per/2-0.4) < 0.25 || abs(pv-ph*0.70) < 0.25 ? vx(P.beam*1.45) : 0 }; if d > 2 { return vx(P.beam*0.35) }
    let o = hash3(k+side*50,sd+iy,4); let on: Bool; if F.st == 8 { let n = vn(V2(Float(k)*0.33+Float(side)*17+Float(sd)*5.3,2.5)); on = n+0.22*(o-0.5) > 1-F.lit } else { on = hash3(b+sd*13,side*7,iy) < F.lit && o > 0.10 }
    if !on { return glassW(pu/per,pv/ph) }; let sh = ph*(0.30+0.70*hash3(k,sd+iy,side+6)); let hi: Float = F.st == 7 ? 1.36 : 1.06; if pv > sh { return vx(mix(V3(1.0,0.74,0.46),V3(0.98,0.84,0.66),o)*min(1,(lnq(pv,1,0.5) ? 0.46 : 0.52)*glowK*hi),2) }; return glowW(pu/per,pv/ph,o,hi) }
  if F.st == 3 { // 塔身：圆柱包金箍，连子窗，桟唐户
    let red = P.beam; if m > 1 { return 0 }; if pc < 1.75 || cor { let e = cor ? 0 : pc; return m < 0.75-e*0.3 ? (v > 3 && v < 4 || v > fh-6 && v < fh-5 ? vx(kGold,4) : vx(red*1.15)) : 0 }; if v < 3 || v > fh-4 { return m < 0.5 ? (abs(v-1.5) < 0.5 && pmd(q,bw/2) < 1 && m > 0 ? vx(kGold,4) : vx(red)) : 0 }
    if v > fh-6 { return m < 0.5 ? vx(red*0.92) : 0 }; let pv = v-3, ph = fh-9
    if b == nb/2 && nb%2 == 1 { if m > 0 { return 0 }; let pw = w/2; let k: Float = u < pw ? 0 : 1; let pu = k == 0 ? u : w-u; let d1 = d-1; if d1 < 0 { return 0 }; if d1 > 1.5 { return vx(red*0.35) }; if pu < 1 || pu > pw-0.75 || pv < 1 || pv > ph-1 || abs(pv-ph*0.40) < 0.5 || abs(pv-ph*0.20) < 0.5 { if d1 < 0.5 && (abs(pv-ph*0.40) < 0.5 || abs(pv-ph*0.20) < 0.5) && (pu < 1.5 || pu > pw-1.5) { return vx(kGold,4) }; return vx(red*1.05) }; if pv < ph*0.40 { return d1 < 0.5 ? 0 : vx(red*0.62) }; if d1 < 0.5 { return lnq(u+pv,2.5,0.5) || lnq(u-pv+90,2.5,0.5) ? vx(red*0.85) : 0 }; return glowW(pu/pw,pv/ph,h1) }
    let cx = abs(u-w/2), hw = w*0.36, y0 = ph*0.30, y1 = ph*0.80; if cx < hw+1 && pv > y0-1 && pv < y1+1 { if cx > hw || pv < y0 || pv > y1 { return m < 0.5 ? vx(red*1.08) : 0 }; if m > 0 { return 0 }; if d < 0.5 { return 0 }; if lnq(u-w/2+40.25,1.5,1) { return d < 1.5 ? vx(V3(0.13,0.30,0.22)*(d < 1 ? 1.1 : 0.8)) : (h2 < 0.6 ? glowW(0.5+cx/w,0.4,0.2,0.8) : vx(glassD)) }; return d < 2 ? 0 : (h2 < 0.6 ? glowW(0.5+cx/w,0.4,0.2,0.8) : vx(glassD)) }
    return m > 0 ? 0 : vx(P.wall*(pv < ph*0.12 ? 0.86 : 1)) }
  if F.st == 4 { // 土藏：海鼠墙的灰线鼓出来，观音开的厚窗扇一层层收边
    if m > 2.5 { return 0 }; let c0 = abs(u-w/2); if v >= fh-3 { return m < 0.5 ? vx(P.wall*0.88) : 0 }; if gy && b == nb/2 && v < fh*0.66 { let hw: Float = 6, top = fh*0.62; let s = max(c0-hw,v-top); if s > 2 { return m > 0 ? 0 : vx(P.wall) }; if s > 0 { return m < 1-0.5*floor(s) ? vx(V3(0.085,0.085,0.105)) : m > 0 ? 0 : vx(P.wall) }; if d < 1 { return 0 }; if c0 < 0.5 { return vx(V3(0.03,0.03,0.04)) }; if abs(v-top*0.5) < 1 && c0 < 2 { return vx(kGold,4) }; return d < 1.5 && !(c0 > hw-1 || v > top-1 || abs(v-top*0.5) < 1 || v < 1) ? 0 : vx(V3(0.13,0.12,0.14)) }
    if v < fh*0.34 && gy { let p1 = pmd(u+v,16), p2 = pmd(u-v+160,16); let on = p1 < 1.5 || p2 < 1.5; if m > 0 { return on && m < 0.5 ? vx(V3(0.74,0.73,0.71)) : 0 }; return on ? vx(V3(0.70,0.69,0.67)) : vx(V3(0.115,0.120,0.155)*(0.9+0.25*hash2(fdv(u+v,16),fdv(u-v,16)))) }; if gy && v < fh*0.34+1 { return m < 1 ? vx(P.wall*0.9) : 0 }
    let y0 = fh*0.44, y1 = fh*0.78; if b%2 == 0 && !(gy && b == nb/2) { if c0 < 4 && v > y0 && v < y1 { if d < 1 { return 0 }; if d < 1.5 { return lnq(u-w/2+40.25,1.5,0.5) || abs(v-(y0+y1)/2) < 0.25 ? vx(V3(0.10,0.10,0.12)) : 0 }; return h1 < F.lit ? glowW(0.5+(u-w/2)/8,(v-y0)/(y1-y0),h2) : glassW(0.5+(u-w/2)/8,(v-y0)/(y1-y0)) }; if c0 < 5 && v > y0-1 && v < y1+1 { return m < 1 ? vx(P.wall*1.05) : 0 }; if c0 >= 5 && c0 < 9.5 && v > y0-1 && v < y1+1 { let e = min(min(c0-5,9.5-c0),min(v-y0+1,y1+1-v)); return m < 1+0.5*min(2,floor(e)) ? vx(e < 1 ? V3(0.10,0.10,0.13) : P.wall*(e < 2 ? 0.92 : 1.04)) : 0 }; if v >= y1+2 && v < y1+4 && c0 < 9.5 { return m < 2.5-(v-y1-2)*0.8 ? vx(P.tile*(lnq(u,2,0.5) ? 0.9 : 1.6)) : 0 } }
    return m > 0 ? 0 : vx(P.wall*(0.94+0.02*(4*vn(V2(al*0.11,y*0.09))).rounded())) }
  // ── 木造的几种：柱子站在础石上，比墙面鼓出来；柱头托着檐 ──
  if gy && v < 2.5 && (pc < 2.25 || cor) { return m < 1 ? vx(kStone*(v > 2 ? 1.12 : 0.92)) : 0 }; if (pc < 1.5 || cor) && m < 0.5 { return m > 0 && abs(v-(fh-7)) < 0.5 && (cor ? hl-abs(al) > 1 : pc < 0.6) ? vx(kGold,4) : woodW(lt*1.05,cor ? al : q,y) }; if pc < 1 && v > fh-10 && v < fh-1 && m > 0 { return m < 0.5+(v-fh+10)*0.62 ? vx(lt*1.18) : 0 }; if cor && m > 0 { return 0 }
  if v < 1.5 { return m < 0.5 || F.st == 1 && gy && m > 1 && m < 5 && v < 1 && (b == nb/2) && abs(u-w/2) < 5.5 ? vx(m > 1 ? kStone*1.05 : lt*0.95) : 0 }; if v >= fh-3 { return m < 0.5 ? vx(lt*(v < fh-2.5 ? 0.75 : 1.12)) : 0 }; if u < 0 || u > w { return m < 0.5 ? vx(lt) : 0 }
  if F.st == 1 { let kt = fh-12.5; if v >= kt && v < kt+1.5 { return m < 0.5 ? vx(lt*1.2) : 0 }; if v >= kt+1.5 { return m > 0 ? 0 : ranmaW(u,v-kt-1.5,w,fh-3-kt-1.5,d,Int(h2*2.99),h3,P) }; let mid = b == nb/2; let tp = mid ? (h2 < 0.45 ? 0 : 1) : h1 < 0.34 ? 0 : h1 < 0.56 ? 1 : h1 < 0.86 ? 2 : 3
    if tp == 0 { return shopW(u,v,w,kt,m,h2,h1,h3,P,b+sd*3+side*11) }; if tp == 2 { return bayW(u,v,w,6,kt-1.5,m,h3 < F.lit,h2,P) }; if m > 0 { return tp == 3 && m < 0.5 && (abs(v-5) < 0.75 || abs(v-12) < 0.75) && u > 1 && u < w-1 ? vx(P.raf*1.05) : 0 }; let ph = kt-1.5, pw = w/2+0.5
    if tp == 1 { return u < pw ? koshiW(u,v-1.5,pw,ph,d-0.5,h2,P,true) : d < 1.5 ? 0 : koshiW(u-(w-pw),v-1.5,pw,ph,d-1.5,h3,P,false) }
    if v > kt-6 { if d < 0.5 { return lnq(u,1.5,0.5) || v < kt-5.5 ? vx(lt*1.2) : 0 }; return glowW(u/w,(v-kt+6)/6,h2,0.85) }; return vx(P.raf*(lnq(u,2.5,0.5) ? 0.40 : 0.66+0.16*hash2(fdv(u,2.5),b+sd))) }
  if F.st == 2 { // 通长的障子：上头一条亮子，外头一道矮栏
    if F.bal == 0 && m > 1 && m < 1.75 { return v < 8.5 && (v > 7.75 || abs(v-5) < 0.25 || lnq(u,3,0.5)) ? vx(lt*1.3) : 0 }; if m > 0.5 { return 0 }; let y1 = fh-9; if v >= y1 && v < y1+1 { return vx(lt*1.2) }; if m > 0 { return 0 }; if v >= y1+1 { return ranmaW(u,v-y1-1,w,fh-3-y1-1,d,h2 < 0.5 ? 0 : 2,h3,P) }; let n: Float = 4, pw = w/n; let k = min(3,floor(u/pw)); let pu = u-k*pw, ph = y1-1.5, off: Float = Int(k)%2 == 0 ? 0.5 : 1.5; let hk = hash3(b*4+Int(k),sd+side,iy)
    if hk < 0.14 && h1 < F.lit { return d < 0.5 ? 0 : d >= 7.5 ? vx(lt*0.35) : roomW(u/w,(v-1.5)/ph,d,h2,P) }; return shojiW(pu,v-1.5,pw,ph,d-off,h1 < F.lit,0.3+0.7*hk,P,0.24) }
  // 长押一道，压着钉隐
  if v > fh-7.75 && v < fh-6.25 { return m < 0.5 ? vx(lt*1.15) : 0 }; if v >= fh-6.25 { return m > 0 ? 0 : d < 0.5 ? 0 : vx(P.wall*0.96) }; let yt = fh-7.75
  func plaster() -> UInt32 { let ks = fh*0.24; if v < ks { if m > 0 { return m < 0.5 && (lnq(u-1,5,0.5) || v > ks-0.75) ? vx(P.raf*0.95) : 0 }; return pmd(v,2) > 1 && d < 0.5 && v < ks-0.75 ? 0 : vx(P.raf*(pmd(v,2) < 0.5 ? 0.42 : 0.60+0.14*hash2(fdv(v,2),b+sd))) }; if d < 0.5 { return 0 }; return vx(P.wall*(0.93+0.025*(4*vn(V2(al*0.13+Float(side)*9,y*0.10))).rounded())) }
  let kind: Int; if F.st == 5 { kind = h1 > 0.78 ? 3 : 4 } else if F.st == 6 { kind = h1 > 0.60 ? 6 : 1 } else { kind = h1 < 0.40 ? 1 : h1 < 0.56 ? 2 : h1 < 0.68 ? 3 : h1 < 0.78 ? 5 : h1 < 0.90 ? 4 : 0 }
  switch kind {
  case 4: return bayW(u,v,w,5,yt-1.5,m,h2 < F.lit,h3,P,F.st == 5 ? 1.5 : 2)
  case 5: let r = length(V2(u-w/2,v-(fh*0.24+yt)/2)); let R = min(w/2-1.5,(yt-fh*0.24)/2-1.25); if r < R+1 { if r > R { return m < 1 ? vx(lt*1.35) : 0 }; if m > 0 || d < 0.5 { return 0 }; if d < 1 { let c = u-w/2, e = v-(fh*0.24+yt)/2; return abs(c+R*0.35) < 0.25 || abs(c-R*0.30) < 0.25 || abs(c-R*0.55) < 0.25 || abs(e+R*0.30) < 0.25 || abs(e-R*0.45) < 0.25 ? vx(P.raf*0.95) : 0 }; return d > 2 ? vx(lt*0.35) : glowW(0.5+(u-w/2)/(2*R)*0.8,0.5+(v-(fh*0.24+yt)/2)/(2*R)*0.8,h3) }; return plaster()
  case 6: if m > 0 { return m < 0.5 && lnq(u-1,5,0.5) ? vx(P.raf*0.9) : 0 }; return pmd(v,2.5) > 1.5 && d < 0.5 ? 0 : vx(P.raf*(pmd(v,2.5) < 0.5 ? 0.40 : 0.62+0.18*hash2(fdv(v,2.5),b+sd)))
  case 0: return plaster()
  default: break }
  // 有框的窗：窗框鼓出来，窗台更鼓；上头一片小板檐；两扇错着。kind 2 旁边多一只戸袋，kind 3 外头挂帘子
  let sx: Float = kind == 2 ? 6 : h2 < 0.45 ? 1.25 : w*0.16; let x0 = sx, x1 = w-(kind == 2 ? 1.25 : sx), y0 = fh*(h3 < 0.5 ? 0.24 : 0.30)+1.5, y1 = yt-1.75
  if kind == 3 { let s = sudareW(u,v,w,mix(y0,y1,0.12+0.45*h3),yt,m); if s != 0 { return s } }; if kind == 2 && u > 0.75 && u < 5.25 && v > y0-1 && v < y1+1 { if m < 1.5 { let e = u < 1.5 || u > 4.5 || v < y0 || v > y1; return m > 1 && !e ? 0 : vx(P.raf*(e ? 1.05 : lnq(v,2.5,0.5) ? 0.42 : 0.72)) }; return 0 }
  if v >= y1+1 && v < y1+2.25 && u > x0-1.5 && u < x1+1.5 && kind != 3 { return m < 3.4-(v-y1-1)*1.4 ? vx(P.raf*(v > y1+1.5 ? 0.9 : 0.6)) : 0 }
  if u > x0-1 && u < x1+1 && v > y0-1 && v < y1+1 { if v < y0 { return m < 1.75 ? vx(lt*1.45) : 0 }; if u < x0 || u > x1 || v > y1 { return m < 1 ? vx(lt*1.35) : 0 }; if m > 0 { return 0 }; let pw = (x1-x0)/2; let k: Float = u-x0 < pw ? 0 : 1; if h1*7-floor(h1*7) < 0.22 && k == 1 && h3 < F.lit { return d >= 7.5 ? vx(lt*0.35) : d < 0.5 ? 0 : roomW((u-x0)/(2*pw),(v-y0)/(y1-y0),d,h2,P) }; return shojiW(u-x0-k*pw,v-y0,pw,y1-y0,d-0.5*k,h3 < F.lit,h2,P,h2 > 0.6 ? 0.22 : 0) }
  return plaster() }
/// 一樘完整的窗：鼓出来的框、窗台、小板檐、两扇错着的障子。返回 nil 表示不在窗的范围里
func winW(_ u: Float,_ v: Float,_ w: Float,_ h: Float,_ m: Float,_ on: Bool,_ hh: Float,_ P: TPal,_ waist: Float = 0) -> UInt32? {
  if v >= h+1 && v < h+2.25 && u > -1.5 && u < w+1.5 { return m < 3.4-(v-h-1)*1.4 ? vx(P.raf*(v > h+1.5 ? 0.9 : 0.6)) : 0 }; if u <= -1 || u >= w+1 || v <= -1 || v >= h+1 { return nil }
  if v < 0 { return m < 1.75 ? vx(P.beam*1.45) : 0 }; if u < 0 || u > w || v > h { return m < 1 ? vx(P.beam*1.35) : 0 }; if m > 0 { return 0 }; let pw = w/2; let k: Float = u < pw ? 0 : 1; return shojiW(u-k*pw,v,pw,h,-m-0.5*k,on,hh,P,waist) }
/// 大件：一层一层分着填，省内存。边上多填两格，出面时只留自己这一段
func slab(_ n: String,_ s: Float,_ lo: V3,_ hi: V3,_ lamp: Float,_ f: @escaping (V3,I3) -> UInt32) -> Vox { let ko = keepOcc; keepOcc = false; defer { keepOcc = ko }; let a = Int(floor(lo.y/s))-1, b = Int(ceil(hi.y/s))+1; let out = Vox(); out.s = s; out.name = n; var y = a
  while y < b { let e = min(b,y+80); let p0 = V3(lo.x,Float(y-2)*s,lo.z), p1 = V3(hi.x,Float(e+2)*s,hi.z); let V = VG(s,p0,p1); V.fill(p0,p1,f); let v = V.vox(n,lamp); out.q += v.q.filter { Int($0.y) >= y && Int($0.y) < e }; out.lights += v.lights.filter { $0.p.y >= Float(y)*s && $0.p.y < Float(e)*s }; y = e }; out.bounds(); return out }
/// 城门那么大的格子门：粗框、三道横档、钉帽、腰板、门环
func koshiBig(_ pu: Float,_ pv: Float,_ pw: Float,_ ph: Float,_ d1: Float,_ h: Float,_ P: TPal) -> UInt32 { if d1 < 0 { return 0 }; if d1 > 3 { return vx(P.beam*0.35) }; let wb = ph*0.30
  if pu < 2 || pu > pw-2 || pv < 2 || pv > ph-2 || abs(pv-wb) < 1 || abs(pv-ph*0.62) < 0.75 { let nail = abs(pv-wb) < 0.8 && abs(pmd(pu,4)-2) < 0.8; return d1 < 0.5 ? (nail ? vx(kGold,4) : 0) : vx(P.beam*1.45) }
  if length(V2(pu-pw+4,pv-ph*0.40)) < 1.5 && d1 < 1 { return length(V2(pu-pw+4,pv-ph*0.40)) > 0.8 ? vx(kGold,4) : 0 }; if pv < wb { return d1 < 1.5 ? 0 : vx(P.raf*(lnq(pu,4,0.5) ? 0.45 : 0.74)) }
  if d1 < 1.5 { return d1 > 0.5 && lnq(pu-2,3.4,1) ? vx(P.beam*1.25) : 0 }; return glowW(pu/pw,pv/ph,h,0.95) }
