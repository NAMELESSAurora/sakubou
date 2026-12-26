import Foundation
import simd
// ───────── 绘卷第一次展开：一张平的锦绘，一拍一版印出来，然后画里的竖线一排排抬起来，站成一座城 ─────────
// 画怎么平：每件东西的竖轴压倒在纸面上（长度不变，只留一丝厚度保住前后），所以立起来的时候什么都没有变大。
// 画上每一点都记着自己印在纸上的哪里，立起来以后纤维、擦痕还跟着它，看得出是同一张画。
/// 每一件附带的东西：世界 → 印在纸上的位置（x 沿卷、y 离纸多高、z 横着）；正在换的两种格子、换了多少；是哪一类；立起来多少
struct UkI { var pm = matrix_identity_float4x4; var a: Float = 0, b: Float = 0, m: Float = 0, cls: Float = 0, rise: Float = 1 }
struct UkP { var on = false; var v = [V4](repeating: .zero,count: 24) }
let ukA: Float = tFold, ukZ: Float = 62.95                       // 从哪一秒到哪一秒走这一路
let ukB = B(22,2), ukR = B(22,3), ukG = B(23), ukF = B(23,2)      // 蓝版、朱和黄土、灯火的金（同时开始立）、开始变细
let ukS0 = V2(-14,-4)                                               // 从纸的哪一处先立
/// 平着的时候，竖线朝纸面哪边倒：平直的那一段斜着，往前弯起来以后一律横着倒（横着纸不弯，才贴得住）
func ukDir(_ s: Float) -> V2 { let a: Float = 0.60*(1-ss(34,84,s)); return V2(sin(a),cos(a)) }
/// 这一处什么时候开始抬
func ukT(_ s: Float,_ z: Float) -> Float { let d = length(V2(s-ukS0.x,(z-ukS0.y)*0.85)); return ukG+0.03+1.66*(1-exp(-d/118))+0.05*(vn(V2(s*0.05+3,z*0.05))-0.5) }
let ukDur: Float = 0.86
/// 抬起来：起头重，越抬越快，到头稳稳站住，只剩一点点余波
func ukE(_ u: Float) -> Float { if u <= 0 { return 0 }; let q = min(u,1); let a = q*q*(3-2*q); let e = a*0.62+pow(q,2.6)*0.38; if u < 1 { return e }; let y = u-1; return 1+0.022*sin(y*9.5)*exp(-y*4.2) }
/// 整幅画面这会儿用多大的格子：一拍的半拍细一倍
let ukC: [Float] = [0.5,0.25,0.125,0]
func ukCell(_ t: Float) -> (Float,Float,Float) { for k in 0..<3 { let a = ukF+Float(k)*bt*0.5; if t < a { return (ukC[k],ukC[k],0) }; if t < a+0.27 { return (ukC[k],ukC[k+1],(t-a)/0.27) } }; return (0,0,0) }
/// 纸卷滚到哪了
func ukRoll(_ t: Float) -> Float { let u = (t-ukA)/0.86; return u >= 1.5 ? 1e4 : mix(-104,120,u*(1.0-0.20*(1-u)*(1-u))) }
/// 由世界坐标找回是纸上哪一处
struct ShInv { var p: [V2] = [], a: [Float] = []; init(_ S: Sht) { for i in stride(from: 0,to: S.p.count,by: 12) { p.append(S.p[i]); a.append(S.a[i]) } }
  func at(_ q: V2) -> Float { var b: Float = 1e12, k = 0; for i in p.indices { let d = p[i]-q; let e = dot(d,d); if e < b { b = e; k = i } }; let T = V2(cos(a[k]),sin(a[k])); return shA+Float(k)*6+min(max(dot(q-p[k],T),-6),6) } }
nonisolated(unsafe) var ukLy: [String:(Int,Int)] = [:]
/// 收尾的一道：把这一帧里纸上的每一件压平、量好
func ukApply(_ f: inout Fr,_ e: inout Env,_ t: Float,_ S: Sht) { if t >= ukZ { return }; let I = ShInv(S); let (ca,cb,cm) = ukCell(t); let su = t < 59.3 ? ukRoll(t) : 1e4; let cull = t < 59.3
  let wa0 = f.dyn["@w_wa"]?.first; let names = Array(f.dyn.keys); var out = [[UkI]](repeating: [],count: names.count), arr = names.map { f.dyn[$0]! }; let ly = ukLy
  out.withUnsafeMutableBufferPointer { O in arr.withUnsafeMutableBufferPointer { R in let O = O.baseAddress!, R = R.baseAddress!; DispatchQueue.concurrentPerform(iterations: names.count) { k in let n = names[k]; var u = [UkI](repeating: UkI(),count: R[k].count); let river = n == "box", mesh = !n.hasPrefix("@") && n != "box"; if n.hasPrefix("@w_cp") && t < 60.7 { for i in u.indices { R[k][i].m[3].y -= 3000 }; O[k] = u; return }; let ground = n.hasPrefix("@gd") || n == "@edg"; let glyph = n.hasPrefix("@g") && n.dropFirst(2).allSatisfy { $0.isNumber }; let rod = n == "@dr" || n == "@dc"; let lyr = ly[n] ?? (0,0)
    for i in u.indices { let M = R[k][i].m; let P = V3(M[3].x,M[3].y,M[3].z); if glyph && !(i >= lyr.0 && i < lyr.1) { if t < 61.9 { R[k][i].m[3].y -= 3000 }; continue }
      if mesh { if t < 61.5 && abs(P.z) < shW+6 && P.x > shA-20 && P.x < 260 { R[k][i].m[3].y -= 3000 }; continue }; let s0 = I.at(V2(P.x,P.y)); if s0 < shA-12 || s0 > shB+12 || abs(P.z) > shW+6 { continue }; let F = S.at(s0,0); let Fi = F.inverse; let q = Fi*V4(P,1); if q.y > 110 && abs(P.z) < shW+6 && t < 61.5 && P.y < 200 || t < 60.9 && !rod && s0 < shA+1 { R[k][i].m[3].y -= 3000; continue }; if q.y < -14 || q.y > 110 { continue }
      if cull && s0 > su-1 { R[k][i].m[3].y -= 3000; continue }
      if glyph { u[i].cls = 6; u[i].pm = T4(V3(s0,0,0))*Fi; continue }
      if river { let zc = rvC(R[k][i].par.y), hw = rvH(R[k][i].par.y); var A = T4(V3(s0,0,0))*Fi; let e = Fi*M[0]; let sl = e.z/max(e.x,1e-4); let A0 = A; for c in 0..<4 { A[c].y = A0[c].z-sl*(A0[c].x-(c == 3 ? s0 : 0)) }; A[3].y -= zc; A[3].w = hw; u[i] = UkI(pm: A,cls: 3); continue }
      if ground || rod || n.hasPrefix("@kin") { u[i] = UkI(pm: T4(V3(s0,0,0))*Fi,a: 0,b: 0,m: 0,cls: ground ? 1 : rod ? 5 : 2); continue }
      let v = (t-ukT(s0,q.z))/ukDur; let ep = ukE(v); let lo: Float = 0.014; let an = lo+(PI/2-lo)*ep; let d = ukDir(s0); let c = cos(an), sn = sin(an); let L = M4(V4(1,0,0,0),V4(c*d.x,sn,c*d.y,0),V4(0,0,1,0),V4(0,0.34*(1-min(1,max(0,ep))),0,1)), Gm = M4(V4(1,0,0,0),V4(d.x,1,d.y,0),V4(0,0,1,0),V4(0,0,0,1))
      R[k][i].m = F*L*Fi*M; var w = UkI(); w.pm = T4(V3(s0,0,0))*Gm*L.inverse*Fi; w.cls = n == "@w_wa" ? 8 : 2; w.rise = min(1,max(0,ep)); let g = min(max(v/0.30,0),1); if g < 1 { w.a = 0; w.b = ca; w.m = g } else { w.a = ca; w.b = cb; w.m = cm }; u[i] = w }
    O[k] = u } } }
  for (k,n) in names.enumerated() { f.dyn[n] = arr[k]; f.uk[n] = out[k] }
  if t < 61.7 { f.holo = []; f.tra = [] }
  var U = UkP(); U.on = true; func pl(_ b: Float) -> V4 { let u = t-b; return V4(u < 0 ? 0 : ss(-0.02,0.10,u),1-ss(bt*0.55,bt*0.97,u),u,0) } // 印上去多少、错开多少
  U.v[0] = V4(t,su,9.0,t < 59.3 ? 1 : 0); U.v[1] = pl(ukB); U.v[2] = pl(ukR); U.v[3] = pl(ukG); U.v[1].w = ss(ukA+0.04,ukA+0.26,t)
  let dk = ss(ukF+0.02,ukF+0.86,t), lit = ss(61.86,62.78,t); U.v[4] = V4(dk,lit,1-ss(ukA+0.02,ukA+0.50,t),0); U.v[5] = V4(shA,shB,shW,0); U.v[6] = V4(lgS,lgZ,lgR,0); U.v[7].w = 2*tan(f.cam.fov*PI/360)*max(6,(S.at(I.at(V2(f.cam.p.x,f.cam.p.y)),0).inverse*V4(f.cam.p,1)).y)/1080; let cc = f.cam, thh = tan(cc.fov*PI/360); if let q = wa0 { let P = q.m[3]; let sq = I.at(V2(P.x,P.y)); let l = S.at(sq,0).inverse*P, d = ukDir(sq); U.v[14] = V4(sq+d.x*l.y,l.z+d.y*l.y,40.5,0) } else { U.v[14] = V4(0,0,40.5,0) }; U.v[10] = V4(cc.p,0); U.v[11] = V4(right(cc)*thh*16/9,0); U.v[12] = V4(upv(cc)*thh,0); U.v[13] = V4(normalize(cc.f),0); do { let c = ukLab(1.5); U.v[8] = V4(c.x,c.z,6.4,20.5); U.v[9] = V4(ukRo,ss(ukA+0.05,ukA+0.25,t)*(1-ss(ukG+0.16,ukG+0.50,t)),ss(60.20,60.80,t),ss(ukF,ukF+0.55,t)) }; do { // 金云要用的：镜头在纸上哪一处、身边让开多大一圈、最后散掉多少；纸沿卷翘起来多少
    let sc = I.at(V2(f.cam.p.x,f.cam.p.y)); U.v[15] = V4(sc,f.cam.p.z,mix(-30,64,ss(ukG+0.05,ukG+0.95,t)),ss(61.42,61.98,t)); for i in 0..<32 { let s = shA+(shB-shA)*Float(i)/31; U.v[16+i/4][i%4] = S.a[min(S.a.count-1,max(0,Int((s-shA)*2)))] } }
  f.ukP = U; f.fade = .zero }
// ── 镜头：先从高处看整幅卷子铺开，一路落下来；立起来的时候贴着河俯冲，接回原来那条飞进城的路 ──
/// 原来那条路照飞，只是晚一点出发、快一点追上：这一刻飞到原路的哪一处
let ukSK: [(Float,Float)] = [(60.0,-27),(60.45,-26.5),(60.78,-18),(61.08,-2),(61.42,23),(61.76,50),(62.10,79),(62.48,110),(62.82,135.5),(63.05,148),(63.3,158)]
let ukJ: Float = 63.02
func rideTau(_ t: Float) -> Float { if !wfOn || t >= ukJ { return t }; let s = t < 60.45 ? Float(-26.9) : spl(ukSK.map { ($0.0,V3($0.1,0,0)) },t).x; return mix(rideT(s),t,s5((t-61.40)/(ukJ-61.40))) }   // 最后 0.7 秒揉回原来那条路，速度也对上
func rideAtW(_ t: Float) -> V3 { rideAt(rideTau(t)) }
let ukCK: [(Float,Float,Float,Float)] = [(58.0,-70,4,168),(58.37,-66,4,156),(58.85,-55,3,118),(59.39,-46,1,78),(60.04,-40,-3,54),(60.35,-34,-5,40),(60.65,-24,-6,24),(60.95,-10,0,13),(61.25,9,7,9.4)]
func ukFly(_ t: Float,_ S: Sht) -> Cam { let k = spl(ukCK.map { ($0.0,V3($0.1,$0.3,$0.2)) },t); let F = S.at(k.x,k.z,k.y); let T = V3(F[0].x,F[0].y,F[0].z), N = V3(F[1].x,F[1].y,F[1].z), Z = V3(0,0,1); let ro: Float = mix(0.60,PI/2,ss(59.75,60.75,t)), pi: Float = 0.03+1.30*s5((t-59.70)/1.15); let up = Z*cos(ro)+T*sin(ro); let c = Cam(p: V3(F[3].x,F[3].y,F[3].z),f: normalize(-N*cos(pi)+up*sin(pi)),u: normalize(up*cos(pi)+N*sin(pi)),fov: 60)
  let w = s5((t-60.50)/0.72); if w <= 0 { return c }; let r = rideCam(t,S); return slp(c,r,w) }
let ukRo: Float = 0.60
func ukLab(_ k: Float) -> V3 { let U = V3(sin(ukRo),0,cos(ukRo)), R = normalize(cross(V3(0,-1,0),U)); return V3(-40,0.75,-3)-R*39+U*(14.5-k*8.9) }
/// 题字：先竖着写在纸上，城立起来的时候字也跟着离了纸，飞到原来的位子
func ukRide(_ K0: Kj,_ w: Rw,_ t: Float,_ S: Sht) -> Kj { if !wfOn || w.g != 0 || t > 61.5 { return K0 }; var K = K0; let ro = ukRo; let U = V3(sin(ro),0,cos(ro)), R = normalize(cross(V3(0,-1,0),U)); let z: Float = 8.2; let c0 = ukLab(Float(w.k)); let q = s5((t-ukG-0.08-0.02*Float(w.k))/1.05); let kk = Float(w.k)-1.5, o0 = -U*8.9*kk, o1 = K0.r*K0.s*1.12*kk // 四个字一直是一行：整行转过去，中途不叠在一起
  let dv = normalize(mix(-U,K0.r,q)-V3(0,1,0)*(3.2*q*(1-q))); let of = dv*(mix(8.9,K0.s*1.12,q)*kk); K.p = mix(c0,K0.p,q)+V3(0,1,0)*(9*q*(1-q)*2)+of-mix(o0,o1,q); K.r = normalize(mix(R,K0.r,q)); let u1 = mix(U,K0.u,q); K.u = normalize(u1-K.r*dot(u1,K.r)); K.s = mix(z,K0.s,q); K.g = K0.g; K.fat = mix(2.3,max(K0.fat,2.1),q); K.lead = 0.30; K.w = 16; K.nc = 0; return K }
