import Foundation
import simd
// ───────── 第九稿：头发、裙摆、袖子、尾巴、羽衣的力学 ─────────
// 一步 1/240 秒。每个点只受真的力：重力、空气（横着挡得多、顺着滑过去）、布和头发自己的弹性（只跟上一节比，不跟身子比）。
// 然后两头一起让，保证不拉长、不折角、不穿；撞上了就贴着走，不弹开。
// 静止时要正好是建模的样子：先放着让它自己垂，差多少就把“天生的弯度”补多少（calib）。
/// 一条链每一节的脾气
struct Tem { var ks: Float /* 弹性 */, kd: Float /* 内耗 */, cN: Float, cT: Float, lim: Float /* 一节最多弯多少 */, mg: Float /* 自己有多粗 */ }
struct Cap { var a: V3, b: V3, va: V3, vb: V3, r: Float }
func slX(_ a: Xf,_ b: Xf,_ t: Float) -> Xf { t >= 1 ? b : Xf(q: simd_slerp(a.q,b.q,t),p: mix(a.p,b.p,t)) }
final class Cloth9 { let ch: [Chn], R: Chibi.Rig, role0: Role, nm: String; var x: [[V3]] = [], v: [[V3]] = [], rv: [[V3]] = [], Ln: [[Float]] = [], T: [[Tem]] = []; var F0: [simd_quatf], sAng: [Float], sVel: [Float]; var cl: [[Float]] = [] /* 站着时离每根胳膊腿多远 */; let sk: [Int], sl: [(Int,Int)]; var hz: [[Float]] = []
  let hc: V3, hrd: V3; var prevXF: [Xf] = [], hg: Hago9? = nil; let G: Float = 981
  nonisolated(unsafe) static var calibs: [String:[[V3]]] = [:]
  init(_ a: Act9) { ch = a.ch; R = a.R; role0 = a.role; nm = a.nm; hc = a.hc; hrd = a.hrd; F0 = ch.map { _ in Xf.id.q }; sAng = ch.map { _ in 0 }; sVel = sAng; sk = a.ch.indices.filter { a.ch[$0].kind == 1 }; sl = (0..<2).compactMap { s in let q = a.ch.indices.filter { a.ch[$0].kind == 2 && a.ch[$0].side == s }; return q.count == 2 ? (q[0],q[1]) : nil }
    let id = [Xf](repeating: .id,count: a.nb); let C = caps(id,id,1)
    for c in ch { x.append(c.pts); v.append(c.pts.map { _ in .zero }); var r = [V3.zero], l: [Float] = [0], t = [Tem(ks: 0,kd: 0,cN: 0,cT: 0,lim: 0,mg: 0)]; for i in 1...c.K { let d = c.pts[i]-c.pts[i-1]; r.append(d); l.append(max(0.05,length(d))); let f = Float(i-1); let w = i < c.rr.count ? c.rr[i] : 4.5
        switch c.kind { case 1: let robe = role0.fit == 0; t.append(Tem(ks: (robe ? 620 : 470)*exp(-0.28*f)+70,kd: 8,cN: 4.2,cT: 1.0,lim: i == 1 ? (robe ? 0.46 : 0.62) : 0.34,mg: 6.5))
        case 2: t.append(Tem(ks: 420*exp(-0.35*f)+110,kd: 24,cN: 7.0,cT: 2.8,lim: i == 1 ? 0.42 : 0.24,mg: 2.2))
        case 3: t.append(Tem(ks: 1500*exp(-0.30*f)+260,kd: 11,cN: 2.0,cT: 0.8,lim: 0.42,mg: 4.0))
        case 4: t.append(Tem(ks: 2600,kd: 0,cN: 26,cT: 26,lim: 0.5,mg: 1))
        default: let lk = c.nm == "lk" || c.nm == "er"; t.append(Tem(ks: (lk ? 900 : 640)*exp(-(lk ? 0.55 : 0.42)*f)+(lk ? 90 : 55),kd: lk ? 9 : 8,cN: lk ? 3.6 : 3.0,cT: 0.8,lim: i == 1 ? 0.95 : 0.40,mg: simd_clamp(w*0.72,2.2,7.5))) } }
      rv.append(r); Ln.append(l); T.append(t); cl.append(c.pts.flatMap { p in C.map { k -> Float in let d = k.b-k.a; let s = simd_clamp(dot(p-k.a,d)/max(1e-3,dot(d,d)),0,1); return length(p-k.a-d*s)-k.r } }) }
    for a in sk.indices { let b = sk[(a+1)%sk.count]; hz.append(zip(ch[sk[a]].pts,ch[b].pts).map { length($0-$1) }) }
    calib() }
  /// 头发、裙摆、袖子、尾巴各能甩开多少（弧度）。披着羽衣飘着的人身子是斜的，头发要能垂下来，放宽
  func swMax(_ k: Int) -> Float { if role0.hago > 0 || role0.robe && role0.wind != .zero { return 1.25 }; return k == 0 ? 0.46 : k == 1 ? 0.30 : k == 2 ? 0.55 : 0.55 }
  func caps(_ A: [Xf],_ B: [Xf],_ dt: Float) -> [Cap] { func mi(_ v: V3,_ i: Int) -> V3 { i == 0 ? v : V3(-v.x,v.y,v.z) }; var o: [Cap] = []; func add(_ ba: Int,_ pa: V3,_ bb: Int,_ pb: V3,_ r: Float,_ ex: Float = 0) { let a = A[ba].at(pa), b0 = A[bb].at(pb); let a2 = B[ba].at(pa), b2 = B[bb].at(pb); let b = b0+(ex > 0 ? normalize(b0-a)*ex : .zero); o.append(Cap(a: a,b: b,va: (a-a2)/dt,vb: (b0-b2)/dt,r: r)) }
    for i in 0..<2 { add(BN.ua+i,mi(R.sh,i),BN.fa+i,mi(R.el,i),3.4); add(BN.fa+i,mi(R.el,i),BN.ha+i,mi(R.wr,i),3.2,4); add(BN.th+i,mi(R.hip,i),BN.sh+i,mi(R.kn,i),4.6); add(BN.sh+i,mi(R.kn,i),BN.ft+i,mi(R.an,i),4.2) }; return o }
  /// 身子和裙子的半宽（左右、前后）
  func prof(_ y: Float) -> V2 { let w: Float = role0.fit == 1 ? 10.5 : 14.5; if y > R.wst { return V2(w,w*0.8) }; let t = R.wst-y; return role0.fit == 1 ? V2(w+t*0.24,w*0.84+t*0.22) : V2(w+t*0.20,w*0.88+t*0.17) }
  /// 放着让它垂，差多少补多少；同一套衣服只算一次
  func calib() { let key = "\(nm)/\(role0.fit)"; if let c = Cloth9.calibs[key] { rv = c; return }; let nb = (ch.map { $0.b0+$0.K }.max() ?? 19)+1; let id = [Xf](repeating: .id,count: nb); prevXF = id
    for r in 0..<34 { for _ in 0..<(r == 0 ? 240 : 70) { sub(1/240,id,id,nil,0,.zero,true) }
      for (ci,c) in ch.enumerated() where c.kind != 4 { var q = Xf.id.q; for i in 1...c.K { let d = x[ci][i]-x[ci][i-1], want = c.pts[i]-c.pts[i-1]; let e = want-q.inverse.act(d); var n = rv[ci][i]+e*0.55; let l = length(n), L = Ln[ci][i]; let mx: Float = 2.2; if l > L*mx { n *= L*mx/l }; rv[ci][i] = n; q = qft(q.act(want),d)*q } } }
    for ci in ch.indices { x[ci] = ch[ci].pts; v[ci] = ch[ci].pts.map { _ in .zero } }; Cloth9.calibs[key] = rv }
  /// 开场：摆成站着的样子跟着身子
  func start(_ A: [Xf]) { prevXF = A; for (ci,c) in ch.enumerated() { let P = A[c.par]; x[ci] = c.pts.map { P.at($0) }; v[ci] = c.pts.map { _ in .zero }; F0[ci] = P.q; if c.kind == 2 { let (q,p) = sleeve(ci,P,1); F0[ci] = q; x[ci] = c.pts.map { p+q.act($0-c.pts[0]) } } } }
  /// 袖子是套在胳膊上的筒：不管胳膊怎么转，垂的那一面总往下滑
  func sleeve(_ ci: Int,_ P: Xf,_ h: Float) -> (simd_quatf,V3) { let c = ch[ci]; let n0 = normalize(c.pts[1]-c.pts[0]); let D = P.q.act(n0); let i = c.side; let ax0 = normalize((i == 0 ? R.wr : V3(-R.wr.x,R.wr.y,R.wr.z))-(i == 0 ? R.sh : V3(-R.sh.x,R.sh.y,R.sh.z))); let ax = P.q.act(ax0); let dn = V3(0,-1,0); let dp = dn-ax*dot(dn,ax); let l = length(dp); var t: Float = 0; if l > 0.05 { let u = dp/l; t = atan2(dot(cross(D,u),ax),dot(D,u)); /* 胳膊翻过头顶时左右两边一样远，认准原来那边，别来回跳 */ if abs(t) > 1.9 && abs(sAng[ci]) > 0.15 && t*sAng[ci] < 0 { t += sAng[ci] > 0 ? 2*PI : -2*PI } }; t = simd_clamp(t,-1.75,1.75)*ss(0.15,0.55,l); sVel[ci] += ((t-sAng[ci])*170-sVel[ci]*24)*h; sAng[ci] += sVel[ci]*h; let q = simd_quatf(angle: sAng[ci],axis: ax)*P.q; let o = P.at(c.pts[0]-n0*3.5); /* 胳膊垂着、举着的时候，袖口顺着胳膊往下坠，不会横着撑开 */ let D1 = q.act(n0); let an = acos(simd_clamp(dot(D1,dn),-1,1)); let cx = cross(D1,dn); let cl = length(cx); var q2 = q; if cl > 1e-3 && an > 0.02 { q2 = simd_quatf(angle: 1.05*(1-exp(-an*0.85/1.05)),axis: cx/cl)*q }; return (q2,o+q.act(n0*3.5)) }
  /// 从上一刻走到这一刻，分两小步
  func step(_ A: [Xf],_ u: Float,_ dt: Float,_ wind: V3,_ fl: Float?) { let n = 2; let h = dt/Float(n); let P0 = prevXF; var last = P0; for k in 1...n { let t = Float(k)/Float(n); let X = k == n ? A : zip(P0,A).map { slX($0,$1,t) }; sub(h,X,last,fl,u+dt*(t-1),wind,false); hg?.sub(self,h,X,last,u+dt*(t-1),wind); last = X }; prevXF = A }
  func sub(_ h: Float,_ A: [Xf],_ B: [Xf],_ floorY: Float?,_ u: Float,_ wind: V3,_ cal: Bool) { let W0 = wind*(1/3.2); let ws = length(W0); let gust = ws > 1 ? 0.86+0.20*sin(u*1.9)+0.12*sin(u*4.3+1) : 1; let CP = cal ? [] : caps(A,B,h)
    let H = A[BN.head], Hb = B[BN.head], C = A[BN.chest], Cb = B[BN.chest], P = A[BN.hip], Pb = B[BN.hip]
    // ── 力 ──
    var nx = x; var fr = [[simd_quatf]](); fr.reserveCapacity(ch.count)
    for (ci,c) in ch.enumerated() { let K = c.K, X = x[ci], V = v[ci]; var q0 = A[c.par].q, p0 = A[c.par].at(c.pts[0]); if c.kind == 2 && !cal { (q0,p0) = sleeve(ci,A[c.par],h) }; if c.kind == 3 { q0 = q0*simd_quatf(angle: cal ? 0 : 0.16*sin(u*2.9)+0.07*sin(u*4.7+1),axis: V3(0,1,0)) }; let v0 = cal ? V3.zero : (p0-X[0])/h; F0[ci] = q0
      var a = [V3](repeating: .zero,count: K+1), q = q0; var fq = [q0]; for i in 1...K { let t = T[ci][i]; let d = X[i]-X[i-1]; let e = X[i-1]+q.act(rv[ci][i])-X[i]; a[i] += e*t.ks; if i > 1 { a[i-1] -= e*t.ks*0.55 }
        let dv = (i == 1 ? v0 : V[i-1])-V[i]; let kd = cal ? t.kd*2 : t.kd; a[i] += dv*kd; if i > 1 { a[i-1] -= dv*kd*0.6 }
        // 空气：风一阵一阵，跑得越快布面抖得越密
        let tn = d/max(1e-3,length(d)); var vr = V[i]-W0*gust; let sp = length(vr); if sp > 40 && !cal && c.kind != 4 { let f = Float(i); let ph = u*(5.5+min(6,sp*0.012))-f*0.95+Float(ci)*1.7; var s = cross(tn,vr/sp); let sl = length(s); s = sl > 0.15 ? s/sl : normalize(cross(tn,V3(0.3,0.2,1))); let am = min(150,sp)*0.17*(f/Float(K)); vr -= (s*sin(ph)+cross(tn,s)*(0.7*sin(ph*0.73+2)))*am }
        let vT = tn*dot(vr,tn), vN = vr-vT; a[i] -= vN*(t.cN+0.005*length(vN))+vT*t.cT; if c.kind != 4 { a[i].y -= c.kind == 3 ? G*0.35 : G }
        q = qft(q.act(c.pts[i]-c.pts[i-1]),d)*q; fq.append(q) }
      if cal { a[0] = .zero }; nx[ci][0] = p0; for i in 1...K { var w = V[i]+a[i]*h; if cal { w *= 0.965 }; let m = length(w); if m > 1500 { w *= 1500/m }; v[ci][i] = w; nx[ci][i] = X[i]+w*h }; fr.append(fq) }
    // ── 约束 ──
    var hit = ch.map { [Bool](repeating: false,count: $0.K+1) }, hn = ch.map { [V3](repeating: .zero,count: $0.K+1) }, hv = hn
    for it in 0..<5 { for (ci,c) in ch.enumerated() { let K = c.K; let Lc = Ln[ci]; nx[ci].withUnsafeMutableBufferPointer { p in
          for i in 1...K { let d = p[i]-p[i-1], l = max(1e-3,length(d)); let e = d*((l-Lc[i])/l); if i == 1 { p[1] -= e } else { p[i] -= e*0.5; p[i-1] += e*0.5 } }
          // 一节最多弯这么多，弯过了两头一起让，不会折角
          var q = F0[ci]; for i in 1...K { let r0 = q.act(c.pts[i]-c.pts[i-1]); let r = r0/Lc[i]; let d = p[i]-p[i-1]; let l = max(1e-3,length(d)); let w = d/l; let cs = simd_clamp(dot(w,r),-1,1); let mx = T[ci][i].lim; if cs < cos(mx) { var pr = w-r*cs; let pl = length(pr); pr = pl > 1e-3 ? pr/pl : normalize(cross(r,V3(0.31,0.2,0.93))); let n = r*cos(mx)+pr*sin(mx); let e = p[i-1]+n*l-p[i]; let g: Float = i == 1 ? 1 : 0.62; p[i] += e*g; if i > 1 { p[i-1] -= e*(1-g)*0.6 } }; let d2 = p[i]-p[i-1]; q = qft(r0,d2)*q } } }
      // 整条离静止的样子最多偏这么多（2026-12-24 用户：“布料的物理效果有些浮夸且穿模”）：过了六成就越来越推不动，不会甩平、不会横穿脸和手
      if !cal { for (ci,c) in ch.enumerated() where c.kind != 4 { let mx: Float = swMax(c.kind); let q = F0[ci]; let o = nx[ci][0]; for i in 1...c.K { let r = normalize(q.act(c.pts[i]-c.pts[0])); let d = nx[ci][i]-o; let l = length(d); if l < 1e-3 { continue }; let w = d/l; let an = acos(simd_clamp(dot(w,r),-1,1)); let a0 = mx*0.6; if an <= a0 { continue }; let t = min(mx,a0+(an-a0)*0.94); var pr = w-r*cos(an); let pl = length(pr); if pl < 1e-4 { continue }; pr /= pl; nx[ci][i] = o+(r*cos(t)+pr*sin(t))*l } } }
      // 裙摆一圈是一整块布：不许撑大，挤一点可以起褶
      if !sk.isEmpty { let n = sk.count; let K = ch[sk[0]].K; for i in 1...K { for a in 0..<n { let A1 = sk[a], B1 = sk[(a+1)%n]; let d = nx[B1][i]-nx[A1][i]; let l = max(1e-3,length(d)), L = hz[a][i]; let g: Float = l > L*1.04 ? 0.5*(l-L*1.04)/l : l < L*0.80 ? 0.30*(l-L*0.80)/l : 0; let e = d*g; nx[A1][i] += e; nx[B1][i] -= e }
          // 左右邻居差太多就拉平一点：布有自己的硬挺
          if it == 4 { let c0 = (0..<n).map { nx[sk[$0]][i]-nx[sk[$0]][0] }; let hp = P.q.inverse; let r = (0..<n).map { hp.act(c0[$0])-(ch[sk[$0]].pts[i]-ch[sk[$0]].pts[0]) }; for a in 0..<n { let m = (r[(a+1)%n]+r[(a+n-1)%n])*0.5-r[a]; nx[sk[a]][i] += P.q.act(m)*0.05 } } } }
      // 袖子前后两片是一块布，差得太远就互相拉住
      for (a,b) in sl { for i in 1...ch[a].K { let d = nx[b][i]-nx[a][i]; let l = max(1e-3,length(d)), L = length(ch[b].pts[i]-ch[a].pts[i]); let g: Float = l > L*1.10 ? 0.5*(l-L*1.10)/l : l < L*0.70 ? 0.4*(l-L*0.70)/l : 0; nx[a][i] += d*g; nx[b][i] -= d*g } }
      if cal { continue }
      // ── 不穿 ──
      for (ci,c) in ch.enumerated() where c.kind != 4 { let K = c.K; for i in 1...K { let mg = T[ci][i].mg; var p = nx[ci][i]; let p00 = p; var n = V3.zero, vc = V3.zero; let out = c.kind == 1 ? P.q.act(normalize(V3(c.pts[i].x,0,c.pts[i].z-R.zC))) : .zero
          for (j,k) in CP.enumerated() { if j%4 < 2 && (c.kind == 1 || c.kind == 2) { continue }; let d = k.b-k.a; let t = simd_clamp(dot(p-k.a,d)/max(1e-3,dot(d,d)),0,1); let w = p-k.a-d*t; let l = length(w); let need = k.r+min(cl[ci][i*CP.count+j],mg)
            // 裙子永远在腿外面：只往外推，腿踢过去也不会把布夹到里面去
            if c.kind == 1 { let al = dot(w,out), pp = l*l-al*al; if pp < need*need { let g = (need*need-pp).squareRoot()-al; if g > 0 { p += out*min(1.6,g); n += out; vc = mix(k.va,k.vb,t) } }; continue }
            if l < need && l > 1e-3 { let g = min(1.6,need-l); p += w/l*g; n += w/l; vc = mix(k.va,k.vb,t) } }
          if c.kind == 0 || c.kind == 2 { let mr = c.pts[i]; func shell(_ X: Xf,_ Xb: Xf,_ a: V3,_ a2: V3) { let w = X.at(a2)-p; let l = length(w); if l < 1e-4 { return }; let g = min(1.6,l); p += w/l*g; n += w/l; vc = (X.at(a)-Xb.at(a))/h }
            do { let r = hrd+V3(repeating: mg*0.8); let a = H.inv(p); let e = length((a-hc)/r), e0 = min(1,length((mr-hc)/r)); if e < e0 { shell(H,Hb,a,hc+(a-hc)*(e0/max(0.2,e))) } }
            func cyl(_ X: Xf,_ Xb: Xf,_ y0: Float,_ y1: Float) { let a = X.inv(p); if a.y < y0 || a.y > y1 { return }; let w = prof(a.y); let e = length(V2(a.x/(w.x+mg*0.8),(a.z-R.zC)/(w.y+mg*0.8))); let w0 = prof(mr.y); let e0 = min(1,length(V2(mr.x/(w0.x+mg*0.8),(mr.z-R.zC)/(w0.y+mg*0.8)))); if e < e0 && e > 0.05 { let k = e0/e; shell(X,Xb,a,V3(a.x*k,a.y,R.zC+(a.z-R.zC)*k)) } }
            cyl(C,Cb,R.wst+4,R.sh.y+2); cyl(P,Pb,8,R.wst+4) }
          if let fy = floorY, c.kind != 1 { let m = fy+min(1.5+mg*0.3,c.pts[i].y); if p.y < m { p.y = m; n.y += 1 } }
          if p != p00 { nx[ci][i] = p; let l = length(n); if l > 1e-3 { hit[ci][i] = true; hn[ci][i] = n/l; hv[ci][i] = vc } } } } }
    // ── 收尾：长度严丝合缝，速度按实际走的算；贴着的只留顺着滑的那一份 ──
    for (ci,c) in ch.enumerated() { let K = c.K; /* 相对发根，一秒最多走这么远：被挤开也只能滑过去，不能一格弹出去 */ if !cal { let rd = nx[ci][0]-x[ci][0]; for i in 1...K { let d = nx[ci][i]-x[ci][i]-rd; let l = length(d), m = (300+500*Float(i)/Float(K))*h; if l > m { nx[ci][i] = x[ci][i]+rd+d*(m/l) } } }; var cr = [V3](repeating: .zero,count: K+2); for i in 1...K { let d = nx[ci][i]-nx[ci][i-1]; let q = nx[ci][i-1]+d*(Ln[ci][i]/max(1e-3,length(d))); cr[i] = q-nx[ci][i]; nx[ci][i] = q }
      for i in 1...K { var w = (nx[ci][i]-x[ci][i])/h-cr[i+1]*(0.85/h); if hit[ci][i] { let n = hn[ci][i]; var r = w-hv[ci][i]; let vn = dot(r,n); r -= n*vn; r *= 0.985; w = hv[ci][i]*0.9+r }; let m = length(w); if m > 1200 { w *= 1200/m }; v[ci][i] = w }; if !cal { v[ci][0] = .zero }; x[ci] = nx[ci] } }
  /// 把每一节写回骨头
  func write(_ XF: inout [Xf]) { for (ci,c) in ch.enumerated() { var q = F0[ci]; if c.kind == 3 { q = XF[c.par].q }; for j in 0..<c.K { q = qft(q.act(c.pts[j+1]-c.pts[j]),x[ci][j+1]-x[ci][j])*q; XF[c.b0+j] = Xf(q,c.pts[j],x[ci][j]) } } }
}
// ───────── 羽衣：一整条绸子 ─────────
// 从左手垂出去的一端 → 左腕 → 左肘 → 脑后飘着的一弯 → 右肘 → 右腕 → 右手垂出去的一端。只有四处钉在手臂上，别处全是风。
/// 有人攥着羽衣左边那一头：给时间，回拳心在世界里的位置。开演前设好，演完清掉
nonisolated(unsafe) var grip9: ((Float) -> V3?)? = nil
final class Hago9 { var O = V3.zero, U: Float = 1, grip: ((Float) -> V3?)? = nil, gw: Float = 0 /* 攥着是 1，松手后慢慢回 0 */, gl: Float = 13, gk: Float = 13 /* 攥在第几节（0 是梢），绷直了就往梢上滑，滑到头松脱；<0 没人攥 */
  let nT = 24, nD = 4, nA = 18; let n: Int; var x: [V3] = [], v: [V3] = [], L: [Float] = []; let pin: [Int]; let len: Float; var on = false; let R: Chibi.Rig
  init(_ r: Chibi.Rig,_ l: Float) { R = r; len = l; n = 2*nT+2*nD+nA+1; pin = [nT,nT+nD,nT+nD+nA,nT+2*nD+nA] }
  func anchors(_ A: [Xf]) -> [V3] { func mi(_ v: V3,_ i: Int) -> V3 { i == 0 ? v : V3(-v.x,v.y,v.z) }; let C = A[BN.chest]; func w(_ i: Int) -> V3 { let s: Float = i == 0 ? 1 : -1; let e = A[BN.fa+i].at(mi(R.el,i)), h = A[BN.ha+i].at(mi(R.wr,i)); return mix(e,h,0.80)+C.q.act(V3(s*2.5,-3.5,-1)) }; func e(_ i: Int) -> V3 { let s: Float = i == 0 ? 1 : -1; return A[BN.fa+i].at(mi(R.el,i))+C.q.act(V3(s*5.5,1,-6)) }; return [w(0),e(0),e(1),w(1)] }
  func arch(_ A: [Xf],_ s: Float) -> V3 { let C = A[BN.chest]; let p = [V3(20,R.sh.y-4,-14),V3(37,R.sh.y+10,-25),V3(33,R.sh.y+42,-34),V3(0,R.sh.y+64,-37),V3(-33,R.sh.y+42,-34),V3(-37,R.sh.y+10,-25),V3(-20,R.sh.y-4,-14)]; return C.at(crvR(p,s)) }
  func begin(_ A: [Xf],_ w: V3) { on = true; let P = anchors(A); let dn = normalize(w*0.004+V3(0,-1,0)); x = [V3](repeating: .zero,count: n); v = x; for i in 0..<n { if i < pin[0] { let k = Float(pin[0]-i)/Float(nT); x[i] = P[0]+(dn*len+A[BN.chest].q.act(V3(24,0,-14)))*k; if let g = grip?(-1.3) { let G = (g-O)*U, fi = Float(i); x[i] = fi >= gk ? mix(G,P[0],(fi-gk)/(Float(nT)-gk))-V3(0,30*sin(PI*(fi-gk)/(Float(nT)-gk)),0) : G-V3(0,(gk-fi)*len/Float(nT),0) } } else if i > pin[3] { let k = Float(i-pin[3])/Float(nT); x[i] = P[3]+(dn*len+A[BN.chest].q.act(V3(-24,0,-14)))*k } else if i <= pin[1] { x[i] = mix(P[0],P[1],Float(i-pin[0])/Float(nD)) } else if i >= pin[2] { x[i] = mix(P[2],P[3],Float(i-pin[2])/Float(nD)) } else { x[i] = arch(A,Float(i-pin[1])/Float(nA)) } }
    // 每段多长：垂的两头按给的长度，腕到肘松一点，脑后那一弯按站着时的弧长
    let id = [Xf](repeating: .id,count: A.count); let p0 = anchors(id); var al: Float = 0; for i in 0..<nA { al += length(arch(id,Float(i+1)/Float(nA))-arch(id,Float(i)/Float(nA))) }; L = (0..<n-1).map { i in i < pin[0] || i >= pin[3] ? len/Float(nT) : i < pin[1] || i >= pin[2] ? length(p0[0]-p0[1])*1.22/Float(nD) : al*1.03/Float(nA) } }
  func sub(_ c: Cloth9,_ h: Float,_ A: [Xf],_ B: [Xf],_ u: Float,_ wind: V3) { if !on { begin(A,wind) }; let P = anchors(A); let W0 = wind*(1/3.2); let ws = length(W0); let Wd = ws > 1 ? W0/ws : V3(0,-1,0); let C = A[BN.chest]; let sd = normalize(C.q.act(V3(1,0,0))-Wd*dot(C.q.act(V3(1,0,0)),Wd)+V3(1e-3,0,0)), bk = cross(Wd,sd); var p = x
    for i in 0..<n where !pin.contains(i) { var a = V3(0,-150,0); let tail = i < pin[0] ? Float(pin[0]-i)/Float(nT) : i > pin[3] ? Float(i-pin[3])/Float(nT) : 0; let side: Float = i < n/2 ? 1 : -1
      let t0 = x[min(n-1,i+1)]-x[max(0,i-1)]; let tn = t0/max(1e-3,length(t0)); if i > 0 && i < n-1 { a += ((x[i-1]+x[i+1])*0.5-x[i])*1500; a += ((v[i-1]+v[i+1])*0.5-v[i])*16 }
      // 风里带着一长一短两道波，从手腕往梢上跑；两边错开
      var W = W0*(0.88+0.16*sin(u*1.7+side)); if tail > 0 { let s = tail*len; let am = (34+ws*0.24)*ss(0.02,0.55,tail); W += (sd*(sin(s*0.036-u*4.3+side*1.4)+0.45*sin(s*0.083-u*7.1+side))+bk*(0.85*sin(s*0.031-u*3.6+side*2.6+1)+0.4*sin(s*0.090-u*6.3)))*am; W += sd*(side*(26+ws*0.10)*(1-0.5*tail)) } else { W = W*0.25+C.q.act(V3(sin(u*1.6+Float(i)*0.33),cos(u*1.3+Float(i)*0.27),sin(u*1.1+Float(i)*0.41))*16) }
      let vr = v[i]-W; let vT = tn*dot(vr,tn), vN = vr-vT; a -= vN*(5.2+0.008*length(vN))+vT*0.9
      if i > pin[1] && i < pin[2] { a += (arch(A,Float(i-pin[1])/Float(nA))-x[i])*46+V3(0,150,0) }
      v[i] += a*h; let m = length(v[i]); if m > 1300 { v[i] *= 1300/m }; p[i] = x[i]+v[i]*h }
    for (k,i) in pin.enumerated() { p[i] = P[k] }
    // 攥着的那一点跟着拳头走；两只手的距离超过手里到腕上这段料子的长度，料子就从拳头里滑出去
    var GP: V3? = nil; if grip == nil { gk = -1 }; if gk >= 0, let g = grip?(u+h) { let G = (g-O)*U; let l = len/Float(nT), d = length(P[0]-G); let k1 = Float(nT)-d/(l*1.01); if k1 < gk { gk += max(k1-gk,-0.9) }; if gk < 0.25 { gk = -1 } else { GP = G } }; if gk >= 0 { gl = gk; gw = 1 } else { gw *= exp(-h/0.35) }
    func hold() { if let G = GP { let i = min(nT-1,Int(gk)), w = gk-Float(i); let e = G-mix(p[i],p[i+1],w); let s = (1-w)*(1-w)+w*w; p[i] += e*((1-w)/s); if i+1 < nT { p[i+1] += e*(w/s) } } }
    let H = A[BN.head], X2 = A[BN.hip]; for _ in 0..<12 { func pull(_ i: Int,_ wa: Float,_ wb: Float) { let d = p[i+1]-p[i], l = max(1e-3,length(d)); if l < L[i] && i >= pin[0] && i < pin[3] { return }; let e = d*((l-L[i])/l); let s = wa+wb; if s <= 0 { return }; p[i] += e*(wa/s); p[i+1] -= e*(wb/s) }
      hold(); if gk >= 0 { let g = Int(gk); for i in 0..<pin[0] { pull(i,i < g ? 1 : 0.5,i+1 == pin[0] ? 0 : i < g ? 0.15 : 0.5) } } else { for i in stride(from: pin[0]-1,through: 0,by: -1) { pull(i,1,i+1 == pin[0] ? 0 : 0.35) } }; hold(); for i in pin[3]..<n-1 { pull(i,i == pin[3] ? 0 : 0.35,1) }; for i in pin[0]..<pin[3] { pull(i,pin.contains(i) ? 0 : 1,pin.contains(i+1) ? 0 : 1) }
      for i in 0..<n where !pin.contains(i) { let a = H.inv(p[i]); let r = c.hrd+V3(repeating: 4); let e = length((a-c.hc)/r); if e < 1 { let w = H.at(c.hc+(a-c.hc)/max(0.3,e))-p[i]; let l = length(w); if l > 1e-4 { p[i] += w/l*min(1.2,l) } }
        for (X,y0,y1) in [(C,R.wst+4,R.sh.y),(X2,Float(6),R.wst+4)] { let a = X.inv(p[i]); if a.y < y0 || a.y > y1 { continue }; let w = c.prof(a.y)+V2(3,3); let e = length(V2(a.x/w.x,(a.z-R.zC)/w.y)); if e < 1 && e > 0.05 { let q = X.at(V3(a.x/e,a.y,R.zC+(a.z-R.zC)/e))-p[i]; let l = length(q); if l > 1e-4 { p[i] += q/l*min(1.2,l) } } } } }
    hold(); for i in 0..<n { v[i] = (p[i]-x[i])/h }; x = p }
}
