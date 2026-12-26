import Foundation
import simd
// ───────── 第九稿：会动的人 ─────────
// 写动作只写“到什么时候摆成什么样”，中间怎么过去交给弹簧：胯先走，胸跟着，头和手最后到，到了还会晃一下。
// 脚踩住就不滑，够不着了自己迈步；头发、袖子、裙摆、尾巴是真的在甩，碰到头、身子、胳膊、腿会让开。
// 每一镜从开头前 1.3 秒算起，固定步长 1/120 秒，所以从哪一帧接着渲都一样。
/// 一个姿势。长度是人物单位（一单位约一厘米，全高约 136），转动写成转轴乘角度
struct Mo { var h = V3.zero /* 胯挪多少 */, hr = V3.zero /* 胯转 */, cr = V3.zero /* 胸相对胯 */, nr = V3.zero /* 头相对脚下的朝向：x 低头 y 往她左 z 歪头 */
  var hL = V3(17,-20,6), hR = V3(-17,-20,6) /* 手相对肩，胸的坐标 */, wL = V3.zero, wR = V3.zero, eL = V3(0.7,-0.5,-0.6), eR = V3(-0.7,-0.5,-0.6)
  var fL = V3.zero, fR = V3.zero /* 脚相对站姿，y 是抬起 */, gL = V3.zero, gR = V3.zero /* 脚：x 踮、y 外撇 */
  var bL = V3(0,1,0.4), bR = V3(0,1,0.4), s = V3.zero /* x 压扁拉长 */
  static let n = MemoryLayout<Mo>.size/16
  func zip(_ b: Mo,_ f: (Int,V3,V3) -> V3) -> Mo { var o = self, b = b; withUnsafeMutableBytes(of: &o) { x in withUnsafeBytes(of: &b) { y in let p = x.bindMemory(to: V3.self), q = y.bindMemory(to: V3.self); for i in 0..<Mo.n { p[i] = f(i,p[i],q[i]) } } }; return o }
  func to(_ b: Mo,_ x: Float) -> Mo { x <= 0 ? self : x >= 1 ? b : zip(b) { _,p,q in p+(q-p)*x } }
  func plus(_ b: Mo) -> Mo { zip(b) { _,p,q in p+q } }
  /// 左右换过来
  var flip: Mo { func m(_ v: V3) -> V3 { V3(-v.x,v.y,v.z) }; func r(_ v: V3) -> V3 { V3(v.x,-v.y,-v.z) }; var o = self; o.h = m(h); o.hr = r(hr); o.cr = r(cr); o.nr = r(nr); o.hL = m(hR); o.hR = m(hL); o.wL = r(wR); o.wR = r(wL); o.eL = m(eR); o.eR = m(eL); o.fL = m(fR); o.fR = m(fL); o.gL = r(gR); o.gR = r(gL); o.bL = m(bR); o.bR = m(bL); return o } }
/// 脚下那一点：在哪、朝哪；j 跳起多高（人物单位）；fly 不踩地
struct Rt { var p: V3, q: simd_quatf, j: Float = 0, fly = false; init(_ p: V3,_ yaw: Float,j: Float = 0,fly: Bool = false) { self.p = p; q = simd_quatf(angle: yaw,axis: V3(0,1,0)); self.j = j; self.fly = fly }; init(_ p: V3,q: simd_quatf,fly: Bool = true) { self.p = p; self.q = q; self.fly = fly } }
/// 演员表：这一位怎么走、怎么动
struct Role { var w = 0, fit = 0, robe = false, prop = 0, blade = 0 /* 1 左手 2 右手 3 两手 */, k: Float = 2.2, hz: Float = 1, lead: Float = 0.07, idle: Float = 1, gait: Float = 1, rec = false /* 记下右手拳心走过的路 */, jog: Float = 0 /* 1 = 小跑：步子少而大、带腾空、前倾屈肘 */, wind = V3.zero, hago: Float = 0 /* 羽衣垂多长，0 没有 */, u0: Float = -1.3
  var pp = V3.zero, pq = simd_quatf(angle: 0,axis: V3(0,1,0)), spin: Float = 0 }
struct Xf { var q: simd_quatf, p: V3; static let id = Xf(q: simd_quatf(angle: 0,axis: V3(0,1,0)),p: .zero); func at(_ v: V3) -> V3 { q.act(v)+p }; func inv(_ v: V3) -> V3 { q.inverse.act(v-p) }
  /// 绕静止时的 c 转 r，再把 c 放到 to
  init(q: simd_quatf,p: V3) { self.q = q; self.p = p }; init(_ r: simd_quatf,_ c: V3,_ to: V3) { q = r; p = to-r.act(c) } }
func rv(_ v: V3) -> simd_quatf { let a = length(v); return a < 1e-6 ? simd_quatf(angle: 0,axis: V3(0,1,0)) : simd_quatf(angle: a,axis: v/a) }
func eul(_ v: V3) -> simd_quatf { simd_quatf(angle: v.y,axis: V3(0,1,0))*simd_quatf(angle: v.z,axis: V3(0,0,1))*simd_quatf(angle: v.x,axis: V3(1,0,0)) }
func qft(_ a: V3,_ b: V3) -> simd_quatf { let x = normalize(a), y = normalize(b); let d = dot(x,y); if d > 0.99999 { return simd_quatf(angle: 0,axis: V3(0,1,0)) }; if d < -0.9995 { var n = cross(x,V3(0,0,1)); if length(n) < 0.1 { n = cross(x,V3(1,0,0)) }; return simd_quatf(angle: .pi,axis: normalize(n)) }; return simd_quatf(from: x,to: y) }
final class Act9 { var role: Role, R: Chibi.Rig, nm: String, ch: [Chn], nb: Int; var path: (Float) -> Rt, mo: (Float) -> Mo
  static let dt: Float = 1/120; let S = Chibi.S; let a0: Float; var n: Int; let O: V3, U: Float
  var y = Mo(), yd = Mo(); var first = true
  struct Foot { var p = V3.zero, yaw: Float = 0, pit: Float = 0, t: Float = 1, T: Float = 0.22, a = V3.zero, ay: Float = 0, st = 0 /* 0 踩着 1 迈步 2 悬空 */, was = false, s0: Float = 0 }; var ft = [Foot(),Foot()]
  var ph: Float = 0, gw: Float = 0, sag: Float = 0, acS = V3.zero; var sw: [Float] = [0,0], gA: [Float] = [0,0]; var XF: [Xf] = [], root = Xf.id, sq: Float = 0, blade = [V3(0,1,0),V3(0,1,0)]
  let Lt: Float, Ls: Float, La: Float, Lb: Float; let hc: V3, hrd: V3
  init(_ r: Role,_ abs0: Float,_ path: @escaping (Float) -> Rt,_ mo: @escaping (Float) -> Mo) { role = r; R = Chibi.rig[r.w]; nm = r.w == 0 && r.robe ? "kr" : Chibi.wear[r.fit][r.w]; let m = skLib[nm]!; ch = m.ch; nb = m.nb; self.path = path; self.mo = mo; a0 = abs0; n = Int(((abs0+r.u0)*120).rounded()); O = path(0).p; U = 1/(S*r.k); Lt = length(R.kn-R.hip); Ls = length(R.an-R.kn); La = length(R.el-R.sh); Lb = length(R.wr-R.el); hc = V3(0,r.w == 0 ? 110 : 107,1); hrd = r.w == 0 ? V3(27,27,25.5) : V3(28,27,27); XF = [Xf](repeating: .id,count: m.nb) }
  func mi(_ v: V3,_ i: Int) -> V3 { i == 0 ? v : V3(-v.x,v.y,v.z) }
  func rt(_ u: Float) -> (Xf,Rt) { let r = path(u); return (Xf(q: r.q,p: (r.p-O)*U),r) }
  // 每一样东西的快慢：（频率，阻尼）
  static let sp: [(Float,Float)] = [(3.4,0.72),(3.0,0.70),(2.6,0.66),(2.5,0.72),(2.9,0.62),(2.9,0.62),(2.4,0.50),(2.4,0.50),(2.6,0.9),(2.6,0.9),(5,1),(5,1),(4,0.9),(4,0.9),(3.6,0.62),(3.6,0.62),(5,0.45)]
  func run(_ u: Float) { let N = Int(((a0+u)*120).rounded()); while n < N || first { step() } }
  var u: Float { Float(n)/120-a0 }
  func step() { let dt = Act9.dt; if !first { n += 1 }; let u = self.u; let (B,r) = rt(u); let (B2,_) = rt(u+dt), (B1,_) = rt(u-dt); let vel = (B2.p-B1.p)/(2*dt); let vl = B.q.inverse.act(vel); let sd = Float(role.w)*2.1+1
    var x = mo(u+role.lead); let id = role.idle; do { let b = sin(u*1.85+sd), c = sin(u*0.83+sd*2), d = sin(u*0.57+sd*3); x.h += V3(0.7*c,0.35*b,0)*id; x.cr += V3(-0.020*b,0.025*d,0.012*c)*id; x.nr += V3(0.022*sin(u*0.71+sd),0.045*sin(u*0.47+sd*1.7),0.028*c)*id; x.hL += V3(0.5*b,0.5*b,0.4*d)*id; x.hR += V3(-0.5*b,0.5*b,-0.4*c)*id }
    // ── 走和跑 ──
    let spd = length(V2(vl.x,vl.z)); let g1: Float = r.fly || role.gait <= 0 ? 0 : ss(14,42,spd); gw += (g1-gw)*min(1,dt*14); let jg = role.jog; let runK = max(ss(120,230,spd),jg*ss(38,95,spd)); let LL = Lt+Ls; let stp0 = min(simd_clamp((9+spd*0.115)*(0.4+0.6*LL/37),10,56)*role.gait,LL*0.44/mix(0.62,0.36,runK)); /* 再快就不加步频了，步子迈大、中间腾空：一秒最多 3.9 圈；小跑 2.35 圈，不然像原地扑腾 */ let stp = role.gait >= 1 ? max(stp0,spd/(2*mix(3.9,2.35,jg))) : stp0; if gw > 0.01 { ph += spd/(2*max(8,stp))*dt } // 一圈两步
    let beta = min(mix(0.62,0.36,runK),LL*0.44/stp), spr = max(ss(1.02,1.5,stp/stp0),jg*0.85); let fwd = spd > 1 ? V3(vl.x,0,vl.z)/spd : V3(0,0,1)
    // 身子跟着使劲：起跑往前扑、刹车往后坐、拐弯往里靠
    if jg > 0 && gw > 0.001 { let ac = B.q.inverse.act((B2.p+B1.p-B.p*2)/(dt*dt)); acS += (ac-acS)*(first ? 0 : min(1,dt*9)); let kz = simd_clamp(acS.z/981*0.30,-0.16,0.20), kx = simd_clamp(acS.x/981*0.34,-0.20,0.20); x.hr += V3(kz*0.55,0,-kx*0.6)*gw; x.cr += V3(kz*0.45,0,-kx*0.4)*gw; x.nr += V3(-kz*0.5,0,kx*0.6)*gw }
    if gw > 0.001 { let s = sin(2*PI*ph), c = cos(2*PI*ph), c2 = cos(4*PI*ph); let A = simd_clamp(stp*0.33,3,13); x.h += V3(0.9*s*(1-runK),(mix(-0.9-1.0*c2,mix(-2.8+2.6*sin(4*PI*(ph+0.02)),-1.6+1.5*jg-(3.6+1.9*jg)*cos(4*PI*(ph-beta/2)),spr),runK)),0)*gw; x.hr += V3(mix(0.03,0.13+0.09*jg,runK),-0.10*c,0.045*s)*gw; x.cr += V3(mix(0.02,0.10+0.08*jg,runK)+0.03*c2,0,-0.05*s)*gw; x.nr += V3(-0.10*jg*runK+0.03*c2+0.03*jg*cos(4*PI*(ph-0.06)),-0.03*c,0.03*s)*gw
    }
    // 胳膊不走弹簧：弹簧跟不上步频，会晚半拍。肩先走，肘晚一点，腕最后；和对侧的腿一起往前
    var armW: [Float] = [0,0]; if role.prop == 0 && role.blade == 0 && role.gait > 0 { if length(x.hL-Mo().hL) < 9 { armW[0] = 1 }; if length(x.hR-Mo().hR) < 9 { armW[1] = 1 } }
    for i in 0..<2 { gA[i] += (armW[i]*min(1,role.gait)-gA[i])*(first ? 1 : min(1,dt*10)) }
    let sW = ss(14,120,spd)
    func swing(_ i: Int) -> (V3,V3,V3) { let s: Float = i == 0 ? 1 : -1; let f = 2*PI*ph+(i == 0 ? PI : 0); let c = cos(f), c1 = cos(f-0.42), c2 = cos(f-0.95) // 1 摆到最前，−1 摆到最后
      let a = mix(0.03,-0.24,runK)+mix(0.16+0.30*sW,0.98,runK)*(c > 0 ? c*mix(1,0.86,runK) : c); let fl = mix(0.26+0.20*max(0,c1),1.62+0.36*c1,runK); let out = mix(0.17,0.36-0.10*c,runK), inn = mix(-0.10,0.46*(0.5+0.5*c1),runK)
      let ua = normalize(V3(s*out,-cos(a),sin(a))), fa = normalize(V3(-s*inn,-cos(a+fl),sin(a+fl))); return (ua*La+fa*Lb,ua+V3(s*0.10,0,0),V3(mix(0.10,0.26,runK)*c2,0,-s*0.10*c2*runK)) }
    let crG = V3(0,mix(0.20,0.30,runK)*cos(2*PI*ph)*gw,0)
    // ── 弹簧 ──
    if first { y = x; yd = Mo().zip(Mo()) { _,_,_ in .zero } } else { let f = role.hz; y.wUp(&yd,x,dt,f) }
    sq = y.s.x+simd_clamp(yd.h.y*0.0009,-0.05,0.05)
    // ── 身子 ──
    let hip0 = V3(0,R.yR,R.zC); var hq = B.q*eul(y.hr); var hp = B.at(hip0+y.h+V3(0,r.j,0)); let cq0 = eul(y.cr+crG); let feetFree = r.fly || r.j > 0.6
    // ── 脚 ──
    for i in 0..<2 { let an = mi(R.an,i); let off = i == 0 ? x.fL : x.fR, rot = i == 0 ? x.gL : x.gR; let D = B.at(V3(an.x+off.x,an.y,an.z+off.z)); let yawB = atan2(2*(B.q.vector.w*B.q.vector.y+B.q.vector.x*B.q.vector.z),1-2*(B.q.vector.y*B.q.vector.y+B.q.vector.x*B.q.vector.x)); let yD = yawB+rot.y; var F = ft[i]; if first { F.p = D; F.yaw = yD }
      func wrap(_ a: Float) -> Float { var a = a; while a > PI { a -= 2*PI }; while a < -PI { a += 2*PI }; return a }
      if feetFree { let t = Xf(hq,hip0,hp).at(an+off+V3(0,1.2,0)); let k = first ? 1 : 1-exp(-dt*(F.st == 2 ? 26 : 14)); F.p += (t-F.p)*k+(first ? .zero : (B.p-lastB)*(1-k)); F.yaw += wrap(yD-F.yaw)*k; F.pit += (0.42+rot.x-F.pit)*(1-exp(-dt*12)); F.st = 2 }
      else if gw > 0.35 { F.t = 1; var q = ph+(i == 0 ? 0 : 0.5); q -= floor(q); let stance = q < beta; let side = V3(an.x*0.72,0,0); let rate = spd/(2*max(8,stp)); if stance { F.was = true; F.st = 0; let s = q/beta; let gy = B.at(V3(0,an.y,0)).y+ss(0.62,1,s)*3.2*mix(0.7,1,runK); F.p.y += (gy-F.p.y)*min(1,dt*48); let tp = s < 0.18 ? -0.22*(1-s/0.18) : 0.75*ss(0.58,1,s); F.pit += (tp-F.pit)*min(1,dt*30) }
        else { let s1 = (q-beta)/(1-beta); /* 刚落地：从脚现在的地方接着迈 */ if F.was || F.st == 2 { F.was = false; F.a = F.p; F.ay = F.yaw; F.s0 = min(0.9,s1) }; F.st = 1; let s = max(0,(s1-F.s0)/(1-F.s0)); let left = (1-s1)*(1-beta)/max(0.2,rate); let (Bt,_) = rt(u+left); let tgt = Bt.at(side+V3(0,an.y,an.z)+fwd*(stp*beta)); let e = s*s*(3-2*s); var p = mix(F.a,tgt,e); let lift = mix(3.6,7.5+2.5*jg,runK)*(1-F.s0*0.7)*sin(PI*pow(s,0.85)); p.y = mix(F.a.y,tgt.y,e)+lift; F.p = p; let yT = atan2((Bt.q.act(V3(0,0,1))).x,(Bt.q.act(V3(0,0,1))).z); F.yaw = F.ay+wrap(yT-F.ay)*e; let tp = mix(mix(0.8,1.05,runK),-0.24,ss(0.15,0.95,s)); F.pit += (tp-F.pit)*min(1,dt*24) } }
      else if off.y > 0.4 { let t = D+B.q.act(V3(0,off.y,0)); let k = 1-exp(-dt*22*role.hz); F.p += (t-F.p)*k; F.yaw += wrap(yD-F.yaw)*k; F.pit += (rot.x-F.pit)*k; F.st = 1; F.was = true; F.t = 1 }
      else { let o = ft[1-i]; let d = length(V2(D.x-F.p.x,D.z-F.p.z)), dy = abs(wrap(yD-F.yaw)); if F.st == 2 { F.t = 0; F.T = 0.07; F.a = F.p; F.ay = F.yaw; F.st = 1 } else if F.t >= 1 { let far = d > 13 || dy > 1.0; if (d > 2.2 || dy > 0.30 || abs(F.p.y-D.y) > 0.3) && (o.t >= 1 || o.t > 0.55 && far) { F.t = 0; F.T = simd_clamp(0.17+d*0.004,0.17,0.26)/max(0.8,role.hz); F.a = F.p; F.ay = F.yaw; F.st = 1 } else { F.st = 0 } }
        if F.t < 1 { F.t = min(1,F.t+dt/F.T); let e = F.t*F.t*(3-2*F.t); F.p = mix(F.a,D,e); F.p.y += (1.2+min(5,length(V2(F.a.x-D.x,F.a.z-D.z))*0.30))*sin(PI*F.t); F.yaw = F.ay+wrap(yD-F.ay)*e; F.pit += (rot.x+0.35*sin(PI*F.t)-F.pit)*min(1,dt*30); if F.t >= 1 { F.st = 0 } } else { F.pit += (rot.x-F.pit)*min(1,dt*18) }; F.was = true }
      ft[i] = F }
    lastB = B.p
    // 腿够不着就把胯放低
    do { var nd: Float = 0; let m = Lt+Ls-0.4; if !feetFree { for i in 0..<2 { let j = Xf(hq,hip0,hp).at(mi(R.hip,i)); let v = j-ft[i].p; if length(v) > m { let hz2 = length_squared(V2(v.x,v.z)); let ny = max(m*m*0.36,m*m-hz2).squareRoot(); nd = max(nd,v.y-ny) } } }
      nd = min(nd,mix(12,4.5,gw)); sag = first ? nd : sag+(nd-sag)*(1-exp(-dt*22)); hp.y -= sag
      // 还够不着：后脚提前离地跟上来，身子不往下砸
      if !feetFree { for i in 0..<2 { let j = Xf(hq,hip0,hp).at(mi(R.hip,i)); let v = ft[i].p-j; let l = length(v); if l > m { ft[i].p = j+v*(m/l) } } } }
    let hX = Xf(hq,hip0,hp); XF[BN.hip] = hX; let sc = V3(0,R.wst,R.zC); let sX = Xf(hq*simd_slerp(simd_quatf(angle: 0,axis: V3(0,1,0)),cq0,0.5),sc,hX.at(sc)); XF[BN.spine] = sX; let cc = V3(0,R.wst+7,R.zC); let cq = hq*cq0; let cX = Xf(cq,cc,sX.at(cc)); XF[BN.chest] = cX; hq = hX.q
    // 头：朝哪看是相对脚下说的，身子拧着头也能看住一处；脖子只转一半
    var hd = B.q*eul(y.nr); do { let rel = cq.inverse*hd; let a = 2*acos(min(1,abs(rel.vector.w))); let mxA: Float = 1.15; if a > mxA { hd = cq*simd_slerp(simd_quatf(angle: 0,axis: V3(0,1,0)),rel,mxA/a) } }; let nq = simd_slerp(cq,hd,0.5), nb0 = R.neck-V3(0,4,0); let nX = Xf(nq,nb0,cX.at(nb0)); XF[BN.neck] = nX; let rel = cq.inverse*hd; let up = rel.act(V3(0,1,0)); let tilt = acos(simd_clamp(up.y,-1,1)); let hX2 = Xf(hd,R.neck,nX.at(R.neck)+cq.act(V3(0,2.6*tilt,1.2*max(0,up.z)))); XF[BN.head] = hX2
    // ── 胳膊 ──
    var pP = V3.zero, pQ = simd_quatf(angle: 0,axis: V3(0,1,0)); if role.prop > 0 { pP = role.pp; pQ = role.pq }; _ = pP; _ = pQ
    for i in 0..<2 { let s: Float = i == 0 ? 1 : -1; var tg = i == 0 ? y.hL : y.hR; let gm = gA[i]*gw; let G = swing(i); tg = mix(tg,G.0,gm); let l = max(1,length(tg)); let v = tg/l; let cv = V3(s*3,R.sh.y-2,R.sh.z); let el0 = simd_clamp((v.y+0.35)*0.42,-0.06,0.52); let cl = cq*simd_quatf(angle: s*el0,axis: V3(0,0,1))*simd_quatf(angle: -s*simd_clamp(v.z*0.30-v.x*s*0.05,-0.15,0.30),axis: V3(0,1,0)); let clX = Xf(cl,cv,cX.at(cv)); XF[BN.clav+i] = clX; let sh = clX.at(mi(R.sh,i)); tg = cX.at(mi(R.sh,i)+tg)
      // 手不进头、不进身子
      tg = clear(tg,3.4,hX2,cX); let pole = cq.act(mix(i == 0 ? y.eL : y.eR,G.1,gm)); var d = tg-sh; let m = La+Lb-0.25; var L = length(d); if L > m { d *= m/L; L = m }; L = max(abs(La-Lb)+0.6,L); let uu = normalize(d); let c = (La*La+L*L-Lb*Lb)/(2*L), h = max(0.01,La*La-c*c).squareRoot(); var n0 = pole-uu*dot(pole,uu); n0 = length(n0) > 1e-3 ? normalize(n0) : normalize(cross(uu,V3(0.1,1,0.2))); let n1 = cross(uu,n0); let w = sh+uu*L; func elb(_ a: Float) -> V3 { sh+uu*c+(n0*cos(a)+n1*sin(a))*h }
      var best: Float = 1e9, ba: Float = 0; for q in -10...10 { let a = Float(q)*0.21; let e = elb(a); var p: Float = 0; for (pt,rr) in [(e,Float(4.2)),(mix(e,w,0.5),3.6),(mix(sh,e,0.6),2.0)] { p += length(clear(pt,rr,hX2,cX)-pt) }; let co = p*0.9+a*a*0.55+0.5*(a-sw[i])*(a-sw[i]); if co < best { best = co; ba = a } }; sw[i] += (ba-sw[i])*(first ? 1 : min(1,dt*13)); let e = elb(sw[i])
      let q1 = qft(cl.act(mi(R.el-R.sh,i)),e-sh)*cl; XF[BN.ua+i] = Xf(q1,mi(R.sh,i),sh); let q2 = qft(q1.act(mi(R.wr-R.el,i)),w-e)*q1; XF[BN.fa+i] = Xf(q2,mi(R.el,i),e); let q3 = q2*eul((i == 0 ? y.wL : y.wR)+G.2*gm); XF[BN.ha+i] = Xf(q3,mi(R.wr,i),w); blade[i] = cq.act(normalize(i == 0 ? y.bL : y.bR)) }
    // ── 腿 ──
    for i in 0..<2 { let F = ft[i]; let j = hX.at(mi(R.hip,i)); let fq = B.q0(F.yaw,feetFree ? B.q : nil); let kd = fq.act(V3(0,0,1)); let (k,a) = Chibi.ik(j,F.p,Lt,Ls,kd+hq.act(V3(0,0,0.4))); let q1 = qft(hq.act(mi(R.kn-R.hip,i)),k-j)*hq; XF[BN.th+i] = Xf(q1,mi(R.hip,i),j); let q2 = qft(q1.act(mi(R.an-R.kn,i)),a-k)*q1; XF[BN.sh+i] = Xf(q2,mi(R.kn,i),k); XF[BN.ft+i] = Xf(fq*simd_quatf(angle: F.pit,axis: V3(1,0,0)),mi(R.an,i),a) }
    if role.rec { palm.append(O+XF[BN.ha+1].at(mi(R.wr+normalize(R.wr-R.el)*5,1))/U) }
    chains(B,u,dt); root = B; first = false }
  /// 右手拳心：第几秒在世界里的哪儿（从 role.u0 起，一秒 120 格）
  var palm: [V3] = []
  func palmAt(_ u: Float) -> V3? { if palm.isEmpty { return nil }; let x = min(Float(palm.count-1),max(0,(u-role.u0)*120)); let i = min(palm.count-1,Int(x)), j = min(palm.count-1,i+1); return mix(palm[i],palm[j],x-Float(i)) }
  var lastB = V3.zero
  /// 把一个点从头和身子里请出来
  func clear(_ p0: V3,_ r: Float,_ H: Xf,_ C: Xf) -> V3 { var p = p0; let a = H.inv(p); let R0 = hrd+V3(repeating: r); let v = (a-hc)/R0; let e = length(v); if e < 1 { let q = hc+(a-hc)/max(0.2,e); p = H.at(q) }; let b = C.inv(p); let top = R.sh.y-3; if b.y < top+2 { let wx: Float = role.fit == 1 ? 11.5 : 15.5, wz: Float = role.fit == 1 ? 8.8 : 13, dn = max(0,R.wst-b.y)*0.22; let q = V2(b.x/(wx+dn+r),(b.z-R.zC)/(wz+dn+r)); let e2 = length(q); if e2 < 1 { let k = mix(1,1/max(0.25,e2),ss(top+2,top-4,b.y)); p = C.at(V3(b.x*k,b.y,R.zC+(b.z-R.zC)*k)) } }; return p }
  // ── 头发、袖子、裙摆、尾巴、羽衣 ──  力学在 T4Cloth.swift
  var cl: Cloth9? = nil
  func chains(_ B: Xf,_ u: Float,_ dt: Float) { if noCloth { return }; if cl == nil { cl = Cloth9(self); if role.hago > 0 { cl!.hg = Hago9(R,role.hago); cl!.hg!.O = O; cl!.hg!.U = U; cl!.hg!.grip = grip9 }; cl!.start(XF) } else { let fly = path(u).fly; cl!.step(XF,u,dt,role.wind,fly ? nil : B.at(.zero).y) }; cl!.write(&XF) }
}
extension Mo { mutating func wUp(_ d: inout Mo,_ x: Mo,_ dt: Float,_ f: Float) { var x = x; withUnsafeMutableBytes(of: &self) { a in withUnsafeMutableBytes(of: &d) { b in withUnsafeBytes(of: &x) { c in let y = a.bindMemory(to: V3.self), v = b.bindMemory(to: V3.self), t = c.bindMemory(to: V3.self); for i in 0..<Mo.n { let (fr,z) = Act9.sp[i]; let w = 2*PI*fr*f; v[i] += ((t[i]-y[i])*(w*w)-v[i]*(2*z*w))*dt; y[i] += v[i]*dt } } } } } }
extension Xf { func q0(_ yaw: Float,_ b: simd_quatf?) -> simd_quatf { b ?? simd_quatf(angle: yaw,axis: V3(0,1,0)) } }
// ───────── 上场 ─────────
nonisolated(unsafe) var acts9: [String:Act9] = [:], actA0: Float = 0
extension Chibi {
  static func dq(_ X: Xf) -> (V4,V4) { let r = X.q.vector, t = X.p*S; let d = V4(0.5*(t.x*r.w+t.y*r.z-t.z*r.y),0.5*(-t.x*r.z+t.y*r.w+t.z*r.x),0.5*(t.x*r.y-t.y*r.x+t.z*r.w),-0.5*(t.x*r.x+t.y*r.y+t.z*r.z)); return (r,d) }
  static func emit(_ f: inout Fr,_ a: Act9,_ u: Float,_ eye: Int,_ mo: Int,_ tn: V3) { let B = a.root, r = a.role, n = a.nm, k = r.k; let q0 = B.q.inverse; let bw = B.p/a.U+a.O; let sy = 1+a.sq, sx = 1/sy.squareRoot(); let M = T4(bw)*M4(B.q)*S4(V3(sx,sy,sx)*k); var D: [V4] = []; D.reserveCapacity(a.nb*2); func loc(_ X: Xf) -> Xf { Xf(q: q0*X.q,p: q0.act(X.p-B.p)) }
    for X in a.XF { let (r,d) = dq(loc(X)); D.append(r); D.append(d) }; f.skin.append(SkA(n: n,M: M,dq: D,tint: tn)); func m4(_ X: Xf,_ c: V3) -> M4 { let L = loc(X); var m = M4(L.q); m.columns.3 = V4(L.at(c)*S,1); return m }
    func A(_ nn: String,_ m: M4) { f.add("@h_"+nn,vin(M*m,tn)) }; let far = bw-V3(0,60,0); let H = m4(a.XF[BN.head],a.R.neck); for j in 0..<2 { if j == eye { A("\(n)_ey\(j)",H) } else { hide(&f,"@h_\(n)_ey\(j)",far) } }; for j in 0..<4 { if j == mo { A("\(n)_mo\(j)",H) } else { hide(&f,"@h_\(n)_mo\(j)",far) } }
    let C = a.XF[BN.chest]; if n == "kg" && have.contains("kg_tkl") { let m = m4(C,.zero); A("kg_tkl",m); A("kg_tkr",m) }
    if r.prop > 0 { let q = r.pq*simd_quatf(angle: r.spin*u,axis: V3(0,1,0)); A(r.prop == 1 ? "ir_kb" : r.w == 1 ? "ir_um" : "ya_um",m4(C,r.pp)*M4(q)) }
    for i in 0..<2 where r.blade&(1<<i) != 0 { let h = loc(a.XF[BN.ha+i]).at(a.mi(a.R.wr,i)); let d = q0.act(a.blade[i]); var m = M4(simd_quatf(from: V3(0,1,0),to: normalize(d+V3(1e-4,0,0)))); m.columns.3 = V4(h*S,1); A(r.w == 1 ? "ir_sb" : "kg_sb",m) }
    if r.w == 2 && r.fit == 0 { let b = sin(u*2*PI/3.4+0.6); A("ya_oc",m4(C,oc)*M4(Q(0.03*b+simd_clamp(a.yd.h.y*0.004,-0.2,0.2),1,0,0)*Q(0.02*sin(u*1.1),0,0,1))); A("ya_ss",m4(C,slug)*M4(Q(-0.16,0,0,1)*Q(0.22+0.05*sin(u*0.8),0,1,0)*Q(0.03*b,0,0,1))) } }
  /// 演：key 每镜每人一个名字；u 这一镜走到第几秒
  static func play(_ f: inout Fr,_ key: String,_ r: Role,_ u: Float,eye: Int? = nil,mo mouth: Int = 1,_ path: @escaping (Float) -> Rt,_ mo: @escaping (Float) -> Mo) { let k = "\(key)/\(r.w)/\(r.fit)/\(actA0)"; var a = acts9[k]; if a == nil || a!.u > u+0.003 { a = Act9(r,actA0,path,mo); if acts9.count > 24 { acts9 = [:] }; acts9[k] = a }; /* 道具的位置和转角每帧都要更新 */ a!.role.pp = r.pp; a!.role.pq = r.pq; a!.role.wind = r.wind; a!.run(u); emit(&f,a!,u,eye ?? blink(u+Float(r.w)*1.3+hash2(key.utf8.reduce(0) { ($0 &* 31 &+ Int($1)) & 0xFFFF },3)*5),mouth,tint) }
}
