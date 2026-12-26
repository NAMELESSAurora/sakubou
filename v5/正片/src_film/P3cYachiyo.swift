import Foundation
import simd
extension Chibi {
  /// ヤチヨ：人用底模的外形和颜色；敞开的羽织、两侧的绿松裙、注连绳是后加的一层，章鱼和海蛞蝓单独成件。
  /// 材质号（只拿来拆件）：0 发 1 发里粉 2 皮肤 3 金 4 和服 5 腰带暗紫 6 红里 7 紫绳 8 绿松 9 纸垂 10 鞋底；30 羽织
  static func yachiyo(_ N: String = "ya") -> Rig { let G = TexFig(dir+"ya.cvt",329*0.425); func sn(_ x: Float,_ y: Float,_ z: Float) -> V3 { G.sn(x,y,z) }
    let R = Rig(yR: 52,neck: sn(0,83,2),sh: sn(14,76,3),el: sn(23.5,66,3.5),wr: sn(36,55.5,5.2),hip: sn(7.5,29,5),kn: sn(7,17,5),an: sn(6.8,7,5),wst: sn(0,56,0).y,zC: sn(0,0,4).z,hb: sn(24,108,-12),tex: true,skin: 2,hm: [2],hz: -3)
    let PA: [(Float,Float)] = [(26,26.5),(30,25.2),(40,22.4),(48,19.5),(54,17.6),(60,16.9),(66,16.3),(72,14.7),(78,12.7),(90,12)], PB: [(Float,Float)] = [(26,20),(30,19),(40,18),(48,17),(54,14.6),(66,13.9),(72,12.3),(78,10.2)]
    func out(_ u: V3) -> Bool { let x = u.x/k1(PA,u.y), z = (u.z-5.5)/k1(PB,u.y); return x*x+z*z > 1 }
    func arm(_ u: V3,_ a: Int) -> Bool { if a == 0 || a == 1 || a == 30 { return false }; if u.y < 37 { return u.y > 22 && abs(u.x) > 21 && u.z > -3 && u.z < 11 && (a == 7 && abs(u.x) > 24 || a == 6) }; return u.y < 82 && u.z > -5 && u.z < 14 && abs(u.x) > 9 && out(u) }
    let top = G.grow({ u,a in a == 0 && u.y > 116 }) { u,a in a == 0 && !(abs(u.x) > 3.4 && abs(u.x) < 15.8 && u.y > 92.5 && u.y < 104.0 && u.z > 8) }
    let tw = G.grow({ u,a in a <= 1 && u.y > 69 && u.y < 72 && u.z < -9 }) { u,a in u.y < 108 && u.z < -7 && abs(u.x) > (u.y > 96 ? 21 : 17) && a <= 1 }
    let lk = G.grow({ u,a in a == 0 && u.y > 85 && u.y < 88 && u.z > 5 && abs(u.x) > 13 }) { u,a in a == 0 && u.z > 4 && u.y < 90 }
    let lg = G.grow({ u,a in u.y > 9.5 && u.y < 12 && abs(u.x) < 12 && u.z > 0 && u.z < 10 }) { u,_ in let x = abs(u.x)-(5.5+0.14*u.y), z = u.z-5; return u.y < 30 && (u.y < 8 ? abs(u.x) < 12.5 && u.z > -4 && u.z < 19 : x*x+z*z < (5.4+0.085*u.y)*(5.4+0.085*u.y)) }
    if N == "yl" { G.rg = R; liveYa(G,N,tw); lids(G,N,R,(3.0,20.4,93.2,106.8),(5.0,86.2,92.0),top,V3(0.36,0.08,0.15),V3(0.80,0.14,0.20),V3(0.56,0.18,0.25)); G.cut(N+"_hd",R.neck,{ k,u,a in lk[k] || u.y >= 83 && !(u.y < 88 && a >= 4 && a != 9 && u.z < 11) }); limbs(G,N,R,lg,arm,0.75); liveBody(N,R,12.5); return R }
    let nv = V3(0.172,0.136,0.300)
    // 袖子、垂发底下看不见的格子，颜色按衣服补
    G.inner { k,u,a in tw[k] || lk[k] || lg[k] || a == 2 || u.y > 82 || u.y < 24 || a == 4 || a == 6 || a == 8 ? nil : !out(u) && u.y > 53.5 && u.y < 69 ? ([3,5,7].contains(a) ? nil : V3(0.22,0.09,0.22)) : nv }
    G.each { k,_,u,a in if (a == 3 || a == 5) && u.y > 40 && u.y < 82 && arm(u,a) { G.c[k] = rgb8(nv)|1<<24 }; if (a == 7 || a == 3) && u.y > 52 && u.y < 72 && abs(u.x) > 13.0 && abs(u.x) < 22 && u.z > 1 { G.m[k] = 5; G.c[k] = rgb8(nv)|1<<24 }; if a == 8 && u.y > 17 && u.y < 42 && abs(u.x) > 13 && u.z > 0 && !lg[k] && out(V3(u.x*1.10,u.y,5.5+(u.z-5.5)*1.10)) { G.m[k] = 5; G.c[k] = rgb8(nv)|1<<24 } } // 底模上的四菱格抹平，下面按原作的四颗菱重画
    // ── 羽织敞开 ──  w：半边开口；开口以外、身子前半圈加一层，前襟翻出红里
    let W: [(Float,Float)] = [(12,18.6),(20,17.4),(30,16.2),(40,14.8),(50,13.6),(58,13.0),(66,12.6),(72,11.2),(78,7.8),(82,5.0),(90,4.2)]
    let shide = V3(0.97,0.97,0.98), pur = V3(0.270,0.180,0.385), tq = V3(0.090,0.640,0.660)
    G.each { k,p,u,a in guard G.d[k] < 2, u.z > 3, u.y > 11, u.y < 83, !lg[k], !out(u) || u.y < 40, a == 4 || a == 5 && u.y < 53 else { return }; let w = k1(W,u.y), x = abs(u.x); if x > w+0.6 { return }; let v = G.col(k), l = dot(v,V3(0.3,0.59,0.11))/0.165
      if u.y < 54 { let xi = mix(w+0.4,9.6,ss(47,15,u.y)); if x > xi && u.y > 17 { let f = 0.5+0.5*sin((x-xi)*2.3+u.y*0.05); G.c[k] = rgb8(simd_clamp(mix(tq*0.72,tq*1.15,f)*min(1.1,0.35+0.65*l),.zero,V3(repeating: 1)))|1<<24 } else { G.c[k] = rgb8(simd_clamp(mix(v,pur*min(1.25,0.3+0.7*l),0.62),.zero,V3(repeating: 1)))|1<<24 } }
      else if u.y > 67 { G.c[k] = rgb8(simd_clamp(mix(v,V3(0.30,0.16,0.37)*min(1.2,0.3+0.7*l),0.6),.zero,V3(repeating: 1)))|1<<24 } }
    /// 四菱格：四颗菱拼成一朵，浅蓝绿
    func pat(_ u: V3) -> V3? { if u.y < 14 || u.y > 38 { return nil }; let U = (atan2(abs(u.x),u.z-5.5)-1.10)*25.5, V = u.y-26.3; for (cu,cv) in [(Float(0),Float(4.9)),(0,-4.9),(4.9,0),(-4.9,0)] { let g = abs(U-cu)+abs(V-cv); if g < 4.15 { return g < 0.95 ? nv*0.9 : mix(V3(0.30,0.70,0.72),V3(0.54,0.89,0.87),ss(4.1,1.2,g)) } }; return nil }
    do { var D: [I3: (Float,UInt32)] = [:]; let q = G.q; G.each { k,p,u,a in guard G.d[k] == 0, u.z > 2, u.y > 13.5, u.y < 84.5, a >= 3, a != 6 || u.y > 74, a != 9, !lg[k], !tw[k], !lk[k], !out(u) else { return }; let w = k1(W,u.y), e = abs(u.x)-w; if e < 0 { return }; let rr: Float = u.z > 5 ? 2.3 : 1.2, r = Int(rr)
        let trim = u.y > 44 ? 1.35 : max(0.95,1.35-(44-u.y)*0.03); let v = G.col(k), l = dot(v,V3(0.3,0.59,0.11))/0.165; var c = nv*(a == 4 ? simd_clamp(V3(repeating: l),V3(repeating: 0.45),V3(repeating: 1.2)).x : 1); if e < trim { c = V3(0.80,0.10,0.18)*(e < trim*0.35 ? 0.72 : 1) }
        for x in -r...r { for y in -r...r { for z in -r...r { let s = Float(x*x+y*y+z*z); if s > rr*rr || s == 0 { continue }; let g = p &+ I3(x,y,z), gk = G.at(g); if gk < 0 || G.m[gk] > 0 || abs((Float(g.x)+0.5)/q) < k1(W,(Float(g.y)+0.5)/q) { continue }; if s < (D[g]?.0 ?? 99) { D[g] = (s,e >= trim ? pat(G.U(g)).map { $0.y > 0.5 ? rgb8($0*0.40)|3<<24 : rgb8($0)|1<<24 } ?? rgb8(c)|1<<24 : rgb8(c)|1<<24) } } } } }; for (g,v) in D { G.put(g,30,v.1) } }
    // ── 注连绳 ── 腰带下沿一道，两股拧着，中间略垂；压住纸垂的上端
    do { let q = G.q; for i in -330...330 { let x = Float(i)/q*0.11, f = x/15.2; if abs(x) > 13.4 { continue }; let y = 55.6-1.9*(1-f*f); let xi = Int(floor(x*q)), yi = Int(floor(y*q)); var zf = -999; for a in -1...1 { for b in -2...2 { zf = max(zf,G.front(xi+a,yi+b) ?? -999) } }; if zf < 0 { continue }; let zc = min(Float(zf),k1([(0,21.4),(5,21.9),(9,20.7),(11.5,17.9),(13.4,15.2)],abs(x))*q)+0.6; let r: Float = 2.75-0.5*abs(f)
          for a in -3...3 { for b in -3...3 { let s = Float(a*a+b*b).squareRoot(); if s > r { continue }; let ph = x*2.05+atan2(Float(b),Float(a))/(2*PI)*2, g = abs(fr1(ph)-0.5)*2; let c = mix(V3(0.920,0.800,0.560),V3(0.640,0.480,0.270),ss(0.62,0.95,g)); G.put(I3(xi,yi+a,Int(zc.rounded())+b),31,rgb8(c)|1<<24) } } } }
    G.each { k,_,u,a in if a == 4 || a == 5 || a == 30 { let v = G.col(k); if v.z > v.y*1.3 && v.x < 0.55 { G.c[k] = rgb8(v*V3(1.02,1.10,0.80))|1<<24 } } } // 渲染器会把暗蓝推艳，压回底模看上去的藏青
    // ── 分件 ──
    for i in 0..<2 { let s: Float = i == 0 ? 1 : -1, w = i == 0 ? "l" : "r"; G.cut("ya_tw"+w,V3(R.hb.x*s,R.hb.y,R.hb.z),{ k,u,_ in tw[k] && u.x*s > 0 },{ k,u,a in a == 0 && u.x*s > 20 && u.x*s < 29 && u.y >= 108 && u.y < 113 && u.z < -7 && u.z > -15 && G.d[k] > 0 }) }
    lids(G,"ya",R,(3.0,20.4,93.2,106.8),(5.0,86.2,92.0),top,V3(0.36,0.08,0.15),V3(0.80,0.14,0.20),V3(0.56,0.18,0.25))
    G.cut("ya_hd",R.neck,{ k,u,a in lk[k] || u.y >= 83 && !(u.y < 88 && a >= 4 && a != 9 && u.z < 11) })
    limbs(G,"ya",R,lg,arm,0.75); G.cut("ya_sk",V3(0,R.wst,R.zC),{ _,u,a in u.y < R.wst || a == 31 || a == 9 && u.y < 64 && u.z > 8 },nil,last: true); G.cut("ya_bd",V3(0,R.wst,R.zC),{ _,_,_ in true },nil,last: true); return R }

  // ───────── 章鱼、海蛞蝓、FUSHI：底模里没有，照原作手工建，格子和人一样大 ─────────
  static let cu: Float = 0.425 // 一格多少单位
  static func sculpt(_ name: String,_ lo: V3,_ hi: V3,_ f: (V3) -> V3?) { let q = 1/cu; let a = lo*q, b = hi*q; let B = CB(a-V3(repeating: 2),b+V3(repeating: 2)); for z in Int(a.z)...Int(b.z) { for y in Int(a.y)...Int(b.y) { for x in Int(a.x)...Int(b.x) { if let c = f(V3(Float(x)+0.5,Float(y)+0.5,Float(z)+0.5)*cu) { B.put(I3(x,y,z),rgb8(simd_clamp(c,.zero,V3(repeating: 1)))|1<<24) } } } }; B.save(name,0,S*cu) }
  static func ell(_ p: V3,_ c: V3,_ r: V3) -> Float { length((p-c)/r) }
  static func seg(_ p: V3,_ a: V3,_ b: V3) -> (Float,Float) { let d = b-a; let t = simd_clamp(dot(p-a,d)/dot(d,d),0,1); return (length(p-a-d*t),t) }
  /// 章鱼：原点在底边中心，脸朝 z。上窄下宽的钟形，趴在胸前往后仰
  static func octopus() { let pk = V3(0.955,0.530,0.765), dk = V3(0.835,0.390,0.640), pu = V3(0.500,0.200,0.540), H: Float = 15.2
    let arms: [[V3]] = [[V3(-6.6,1.4,4.9),V3(-7.6,-1.6,4.4),V3(-7.6,-4.4,3.6),V3(-6.0,-5.9,3.9),V3(-4.7,-5.2,4.4)],[V3(6.8,1.4,4.9),V3(7.7,-1.4,4.4),V3(8.0,-4.0,3.4),V3(6.8,-5.5,3.7)]]
    sculpt("ya_oc",V3(-14,-7.5,-11),V3(14,18,12)) { p in
      for A in arms { for i in 1..<A.count { let (d,t) = seg(p,A[i-1],A[i]); let k = (Float(i-1)+t)/Float(A.count-1); if d < 1.75-0.75*k { return mix(pk,dk,ss(-0.2,-1.4,(p.z-A[i].z))) } } }
      let h = p.y/H; let c = V3(0,0,-5.8*h) // 往后仰
      let x = p.x, z = p.z-c.z; let th = atan2(x,z); let ww: Float = h < 0.72 ? mix(11.2,6.9,pow(max(0,h)/0.72,0.92)) : 6.9*(max(0,1-pow((h-0.72)/0.29,2))).squareRoot()
      let rip = 1+0.045*sin(th*7+0.6)*ss(0.55,0.0,h), wx = ww*rip, wz = ww*0.66*rip; if wx < 0.3 { return nil }; let r = (x*x/(wx*wx)+z*z/(wz*wz)).squareRoot()
      // 耳鳍：头顶两侧各一片，里面深紫
      for s in [Float(1),-1] { let e = V3(6.3*s,12.6,-4.6); let d = p-e; let u = V3(d.x*0.80+d.y*0.60*s,-d.x*0.60*s+d.y*0.80,d.z); let v = length(V3(u.x/2.7,u.y/1.9,u.z/1.0)); if v < 1 && r > 0.96 { return length(V2((u.x-0.3*s)/1.6,u.y/0.95)) < 1 && u.z > 0.25 ? pu*1.15 : mix(pk,dk,0.25) } }
      let front = z > -0.5; let yb: Float = front ? 0.55+0.75*sin(th*5+0.9) : -1.4 // 前沿波浪，后沿低一截，露出里面的紫
      if p.y < yb || h > 1.01 || r > 1 { return nil }; if p.y < 2.4 && r < 0.84 { return p.y > 1.9 ? pu*0.75 : nil }; if !front && p.y < 1.0 { return pu }; if r < 0.90 && p.y < 3 { return pu }
      var c0 = mix(pk,dk,0.55*ss(0.28,0.0,h)+0.30*ss(0.35,1.0,abs(x)/wx)*ss(0.9,0.2,h)); if !front { return c0 }
      // 眼：离得开，竖椭圆，深灰蓝
      for s in [Float(1),-1] { let e = V2((x-4.35*s)/0.95,(p.y-11.0)/1.25); if length(e) < 1 { return e.y < -0.35 ? V3(0.40,0.40,0.54) : V3(0.170,0.165,0.265) } }
      if length(V2((x+1.2)/1.15,(p.y-13.6)/0.62)) < 1 { return V3(1,0.985,0.995) }
      // 三列疏的深粉点，两列之间的褶线
      for j in -1...1 { for i in 0..<3 { let y = (floor((7.8-Float(i)*2.3)/cu)+0.5)*cu, X = (floor(Float(j)*(3.9+Float(i)*0.8)/cu)+0.5)*cu; if length(V2(x-X,p.y-y)) < 0.52 { return V3(0.760,0.290,0.590) } } }
      for (a,b) in [(V2(-2.0,7.4),V2(-2.9,3.4)),(V2(2.0,7.4),V2(2.9,3.4)),(V2(-5.9,6.6),V2(-8.0,3.0)),(V2(5.9,6.6),V2(8.0,3.0))] { if seg(V3(x,p.y,0),V3(a,0),V3(b,0)).0 < 0.24 { return V3(0.880,0.440,0.690) } }
      c0 = mix(c0,V3(1,0.72,0.88),0.35*ss(0.62,0.95,h)); return c0 } }
  /// 白海蛞蝓：扁圆一小团，两根深灰的长触角，眯着眼。原点在肚子底下
  static func seaslug() { let wh = V3(0.965,0.985,0.985), sd = V3(0.790,0.860,0.890), gr = V3(0.265,0.310,0.365)
    sculpt("ya_ss",V3(-5,-0.5,-4.5),V3(5,10.5,5)) { p in
      for s in [Float(1),-1] { let a = V3(1.9*s,4.9,0.4), b = V3(3.0*s,8.9,0.9); let (d,t) = seg(p*V3(1,1,1.35)-V3(0,0,0.2),a,b); let w = 0.95*sin(PI*min(1,0.22+0.72*t)); let d2 = seg(V3(p.x,p.y,0),V3(a.x,a.y,0),V3(b.x,b.y,0)).0; if d < w && p.y > 4.6 { return d2 < w*0.45 && p.z > 0.3 && t > 0.05 && t < 0.80 ? V3(0.86,0.90,0.93) : mix(gr*1.5,gr,ss(0.2,0.7,t)) } }
      let n = 1+0.035*sin(atan2(p.y-2.9,p.x)*13)*ss(0.5,-1.5,abs(p.z)-1); if ell(p,V3(0,2.9,0),V3(4.35,3.15,3.6)*n) > 1 || p.y < 0.15 { return nil }
      if p.z > 0 { for s in [Float(1),-1] { if length(V2((p.x-1.75*s)/0.75,(p.y-2.75)/0.42)) < 1 { return V3(0.16,0.17,0.20) } }; if length(V2((p.x)/0.75,(p.y-1.85)/0.36)) < 1 { return V3(0.30,0.31,0.36) }
        for d in [V2(-2.6,4.2),V2(0.2,4.6),V2(3.0,3.7)] { if length(V2(p.x,p.y)-d) < 0.42 { return V3(0.700,0.755,0.790) } } }
      return mix(wh,sd,ss(2.0,0.2,p.y)*0.8) } }
  /// FUSHI：浅灰、毛边的半圆团，黑点，两只黑边长耳，半闭眼。原点在地面，脸朝 z，团身高 15 上下（一格 0.425 厘米）
  static func fushi() { let g = V3(0.505,0.510,0.560), dk = V3(0.135,0.155,0.195), bk = V3(0.050,0.055,0.080); let R3 = V3(12.4,14.4,10.6)
    let dots: [V3] = [V3(-7.2,9.6,1),V3(-1.6,8.4,1),V3(-9.8,5.0,1),V3(2.0,12.0,1),V3(4.0,7.9,1),V3(7.6,10.0,1),V3(9.9,2.4,1),V3(-5,9,-1),V3(4.5,11,-1),V3(7,5,-1),V3(-1.5,5.5,-1),V3(-9,4,-1)]
    // 毛簇：一根根短尖，往外往下翘；脸上不长，轮廓和下摆密一些
    var tufts: [(V3,V3)] = []; for i in 0..<230 { let y = (Float(i)+0.5)/230, a = Float(i)*2.39996+0.6*hash2(i,5); let r = (1-y*y).squareRoot(); let n = V3(r*sin(a),y,r*cos(a)); if n.z > 0.36 && n.y < 0.94 { continue }; let b = n*R3*0.985; if dots.contains(where: { d in d.z*b.z > 0 && length(V2(b.x-d.x,b.y-d.y)) < 2.6 }) { continue }; let o = normalize(n/R3); let d = normalize(o+V3(0,-0.45,0)+0.25*V3(hash2(i,1)-0.5,0,hash2(i,2)-0.5)); tufts.append((b,b+d*(1.5+0.9*hash2(i,3)))) }
    sculpt("fs",V3(-15.5,-0.4,-13.5),V3(15.5,23,13.5)) { p in
      for s in [Float(1),-1] { let a = V3(6.0*s,11.4,-0.6), b = V3(7.7*s,21.6,-1.2), (d,t) = seg(V3(p.x,p.y,p.z*1.5+0.45),a,b); let w = 2.35*pow(sin(PI*min(1,0.20+0.74*t)),0.8); if d < w && p.y > 10.5 { let d2 = seg(V3(p.x,p.y,0),V3(a.x,a.y,0),V3(b.x,b.y,0)).0; return d2 < w-1.05 && p.z > -0.8 && t < 0.88 ? V3(0.90,0.895,0.92) : bk } }
      if p.y < 0 { return nil }; let e = length(p/R3); func base() -> V3 { var c = mix(g,g*0.80,ss(6,0,p.y)); c = mix(c,V3(0.74,0.74,0.78),ss(0.60,0.98,p.x/R3.x)*0.85); return c }
      if e > 1 { if e > 1.25 { return nil }; for (a,b) in tufts { if abs(p.x-a.x) > 3 || abs(p.y-a.y) > 3 || abs(p.z-a.z) > 3 { continue }; let (d,t) = seg(p,a,b); if d < 0.95*(1-t)+0.12 { return mix(base(),V3(0.70,0.70,0.745),0.12+0.30*t) } }; return nil }
      if p.z > 0 { for s in [Float(1),-1] { let q = V2(p.x-5.6*s,p.y-4.1); if abs(q.y) < 0.24 && abs(q.x) < 2.25 { return bk }; if q.y < 0 && length(q/V2(1.75,1.55)) < 1 { return q.y < -0.75 && abs(q.x) < 0.9 ? V3(0.20,0.21,0.29) : bk }; let a = length(q/V2(1.95,1.95)); if q.y > 0 && a > 0.78 && a < 1.06 { return dk } }
        let m = V2(p.x+0.4,p.y-3.7); if abs(m.x) < 1.5 && abs(m.y-0.30*m.x*m.x) < 0.27 { return dk } }
      for d in dots where p.z*d.z > 0 { let n = V3(d.x/R3.x,d.y/R3.y,0); let z = (max(0.02,1-n.x*n.x-n.y*n.y)).squareRoot()*R3.z*(d.z > 0 ? 1 : -1); if length(p-V3(d.x,d.y,z)) < 1.12 { return dk } }
      return base() } }
}
