import Foundation
import simd
// ───────── 换装 ─────────
// 只有原作里的两套：0 月读里的装束（底模原样）；1 三人 live 的打歌服
// 头和脸永远是底模自己的。打歌服的身子、裙、胳膊、腿、鞋按官方《ワールドイズマイン》片段量着重做，挂在同一副骨架上，动作不用另写。
// 看到的：无袖高领，酒红近黑，胸前几道细三角、后背一个菱形镂空；一条宽带斜裹在肩下，她右边灰蓝、左边黑；洋红腰带；白色长褶裙；黑绑带鞋。
// 发型：かぐや 右侧高马尾，里头两绺珊瑚色；ヤチヨ 左侧一个丸子，底下垂一条很长的马尾，尾端发粉；彩葉 左侧短马尾，白发绳，没有狐耳狐尾。
extension Chibi {
  static let wear = [["kg","ir","ya"],["kl","il","yl"]]
  nonisolated(unsafe) static var have = Set<String>(), pony: [String: V3] = [:]
  static func wearKit() { _ = kaguya("kl"); _ = iroha("il"); _ = yachiyo("yl"); slats() }
  static let hairMean: (TexFig,Set<Int>,(V3) -> Bool) -> V3 = { G,H,ok in var a = V3.zero, n: Float = 0; G.each { k,_,u,m in if H.contains(m) && G.d[k] == 0 && ok(u) { a += G.col(k); n += 1 } }; return a/max(1,n) }
  /// 眼睛那一圈：换发型、换配色都不许碰，眼妆和虹膜永远是底模原色（用户最在意脸）
  static func eyeAt(_ u: V3) -> Bool { u.z > 9 && abs(u.x) < 21 && u.y > 86 && u.y < 112 }
  /// 把头发拢起来：后脑勺收成一个光滑的椭球，发丝往扎起来的那一点走。zf 之前（脸这一边）的刘海和鬓发不动
  static func updo(_ G: TexFig,_ H: Set<Int>,_ c: V3,_ r: V3,_ zf: (V3) -> Float,_ tie: V3,_ col: V3,_ all: (V3) -> Bool = { _ in false },_ keep: (V3) -> Bool = { _ in false }) { let a = normalize(tie-c), b1 = normalize(cross(a,V3(0.1,1,0.3))), b2 = cross(a,b1); let dk = col*0.66
    func sh(_ u: V3) -> UInt32 { let v = normalize((u-c)/r); let x = dot(v,b1), y = dot(v,b2); let ph = (atan2(y,x)/(2*PI)+0.5)*30; let g = abs(fr1(ph)-0.5)*2, pole = (x*x+y*y).squareRoot(); let k = ss(0.70,1.0,g)*ss(0.04,0.30,pole)*0.55+0.16*hash2(Int(floor(ph))+60,9); return rgb8(mix(col*1.03,dk,k))|1<<24 }
    G.each { k,_,u,m in if H.contains(m) && u.z < zf(u) && !keep(u) && length((u-c)/r) > 1+0.05*ss(zf(u)-7,zf(u),u.z) { G.m[k] = 0; G.c[k] = 0 } }
    let lo = G.cell(c-r), hi = G.cell(c+r); for z in lo.z...hi.z { for y in lo.y...hi.y { for x in lo.x...hi.x { let i = I3(x,y,z), u = G.U(i); if u.z >= zf(u) { continue }; let e = length((u-c)/r); if e > 1 { continue }; let k = G.at(i); if k < 0 { continue }; if G.m[k] == 0 || (e > 0.86 && (all(u) || H.contains(Int(G.m[k])-1))) { G.put(i,0,sh(u)) } } } } }
  /// 一束头发：P 是走向，R 是粗细；一绺绺的沟顺着走，慢慢拧；cl(沿长度 0–1, 第几绺, 沟里多深)
  static func lock(_ name: String,_ P: [V3],_ R: [Float],_ n: Float,_ tw: Float,_ cl: @escaping (Float,Int,Float) -> V3,_ ring: V3? = nil) { skL[name] = P; let N = 40; let K = (0..<P.count).map { Float($0)/Float(P.count-1) }; let Q: [V3] = (0...N).map { spl(zip(K,P).map { ($0,$1) },Float($0)/Float(N)) }, W: [Float] = (0...N).map { max(0.25,k1(zip(K,R).map { ($0,$1) },Float($0)/Float(N))) }
    var lo = V3(repeating: 99), hi = -lo; for (q,w) in zip(Q,W) { lo = simd_min(lo,q-V3(repeating: w*1.2)); hi = simd_max(hi,q+V3(repeating: w*1.2)) }
    sculpt(name,lo,hi) { p in var bd: Float = 9, bt: Float = 0, bv = V3.zero, bx = V3(0,-1,0); for i in 0..<N { let d = Q[i+1]-Q[i]; let t = simd_clamp(dot(p-Q[i],d)/dot(d,d),0,1); let v = p-Q[i]-d*t; let w = W[i]+(W[i+1]-W[i])*t; let e = length(v)/w; if e < bd { bd = e; bt = (Float(i)+t)/Float(N); bv = v; bx = d } }
      if bd > 1.15 { return nil }; if let c = ring, bt < 0.05 { return bd < 1.10 ? c : nil }
      let a = normalize(bx), u = normalize(cross(a,V3(0.13,0.11,1))), w = cross(u,a); let ph = (atan2(dot(bv,w),dot(bv,u))/(2*PI)+0.5)*n+tw*bt; let g = abs(fr1(ph)-0.5)*2; let q = Int(floor(ph)); let j = ((q%Int(n))+Int(n))%Int(n); if bd > 1.04-0.20*ss(0.55,1.0,g)-0.10*hash2(j+7,3)*ss(0.5,1,bt) { return nil }; return cl(bt,j,ss(0.55,1.0,g)) } }
  /// 手腕上沾着旧袖口的颜色，换成手自己的肤色
  static func wrists(_ G: TexFig,_ R: Rig) { var a = V3.zero, n: Float = 0; func on(_ u: V3,_ m: Int) -> Bool { (m == R.skin || R.hm.contains(m)) && length(V3(abs(u.x),u.y,u.z)-R.wr) < 13 }; G.each { k,_,u,m in if on(u,m) && G.d[k] == 0 && length(V3(abs(u.x),u.y,u.z)-R.wr) > 4 { let v = G.col(k); if v.x > v.z+0.03 && v.x > 0.7 && v.y > 0.55 { a += v; n += 1 } } }; let s = n > 0 ? a/n : skn; G.each { k,_,u,m in if on(u,m), length(G.col(k)-s) > 0.13 { G.c[k] = rgb8(s)|1<<24 } } }
  /// 椭球外头的一切都清掉（兔耳、狐耳、发饰），只留 keep 的
  static func shave(_ G: TexFig,_ c: V3,_ r: V3,_ e: Float,_ on: (V3) -> Bool) { G.each { k,_,u,_ in if on(u) && length((u-c)/r) > e { G.m[k] = 0; G.c[k] = 0 } } }
  // ── 打歌服 ──
  static let topC = V3(0.205,0.075,0.130), blk = V3(0.085,0.075,0.095), slate = V3(0.42,0.60,0.68), mag = V3(0.82,0.07,0.38), skn = V3(0.985,0.845,0.760), skirtC = V3(0.93,0.91,0.94)
  static func liveBody(_ N: String,_ R: Rig,_ hem: Float) { let sy = R.sh.y, zc = R.sh.z+0.4, w = R.wst; let A: [(Float,Float)] = [(w-3,10.6),(w,10.2),(w+7,10.2),(sy-6,12.0),(sy-1,11.4),(sy+2,8.4),(sy+4.2,6.3),(sy+7,6.0),(sy+30,6.0)], D: [(Float,Float)] = [(w-3,8.6),(w,8.2),(w+7,8.4),(sy-7,9.0),(sy-1,7.0),(sy+3,6.0),(sy+7,5.9),(sy+30,5.9)]; let pv = V3(0,w,R.zC)
    // 带子：从 a 到 b 的一条斜线，前后都绕
    func band(_ u: V3,_ s: Float) -> Float { let a = V2(s*13,sy-3.6), b = V2(-s*7.5,w+3.0); let d = b-a, p = V2(u.x,u.y)-a; let t = simd_clamp(dot(p,d)/dot(d,d),0,1); return length(p-d*t) }
    // 肩：从颈根到肩头是一道缓坡（斜方肌接三角肌），和手臂根上的圆头相切。以前没有这道坡，露出来的肩头就是一颗球，抬手时更明显
    let shD = normalize(R.el-R.sh); let yA = V3(3.9,sy+2.9,zc-0.4), yB = R.sh; func yoke(_ u: V3) -> Float { let v = V3(abs(u.x),u.y,u.z); if dot(v-R.sh,shD) > 0.9 { return 9 }; let d = yB-yA; let t = simd_clamp(dot(v-yA,d)/dot(d,d),0,1); return length(v-yA-d*t)-mix(3.5,3.74,t) }
    func smn(_ a: Float,_ b: Float,_ k: Float) -> Float { let h = max(k-abs(a-b),0)/k; return min(a,b)-h*h*k*0.25 }
    sculpt(N+"_bd",V3(-17.5,-3.5,-16),V3(17.5,R.neck.y+2.5-w,16)) { p in let u = p+pv; let hx = k1(A,u.y), hz = k1(D,u.y); let e = length(V2(u.x/hx,(u.z-zc)/hz)); let front = u.z > zc
      if u.y < w+5.6 { let q: Float = 1.17; if e > q { return front && abs(u.x) < 3.6 && u.y > w-1.2 && u.y < w+5.2 && e < q+0.12 ? (abs(u.x) > 2.7 || u.y > w+4.4 || u.y < w-0.4 ? V3(0.98,0.34,0.60) : V3(0.50,0.03,0.22)) : nil }; if u.y < w-2.6 { return nil }; let g = (u.y-w+2.6)/8.2; return abs(g-0.88) < 0.075 || abs(g-0.10) < 0.075 ? mag*0.55 : mag*(0.86+0.22*g) }
      if u.y < sy+1 { if band(u,-1) < 2.5 && e < 1.15 { return slate*(band(u,-1) > 1.9 ? 0.72 : 1) }; if band(u,1) < 2.5 && e < 1.11 { return blk*(band(u,1) > 1.9 ? 1.9 : 1) } }
      if e > 1 { if u.y < sy-7 || smn((e-1)*min(hx,hz),yoke(u),3.2) > 0 { return nil } }; if u.y > sy-8 && abs(u.x) > 7.7+0.16*(sy-u.y) { return skn }
      if !front && abs(u.x)/3.4+abs(u.y-(sy-2.2))/5.4 < 1 { return skn }; if !front && abs(u.x)/4.4+abs(u.y-(sy-2.2))/6.9 < 1 { return topC*0.5 }
      if front { for (x0,y0,l) in [(Float(-2.2),sy-1.6,Float(5.6)),(2.2,sy-1.6,5.6)] { let v = (y0-u.y)/l; if v > 0 && v < 1 && abs(u.x-x0*(1-0.12*v)) < 1.15*(1-v)+0.10 { return V3(0.70,0.90,0.90) } } }
      return topC*(u.y > sy+4 ? 1.35 : 0.92+0.18*vn3(u*0.8)) }
    // 裙：很轻的白褶，往下张开；下摆一前一后有一点高低
    let nP: Float = 15; sculpt(N+"_sk",V3(-24,hem-w-2,-21),V3(24,0.8,21)) { p in let u = p+pv; let v = (w-u.y)/(w-hem); let th = atan2(u.x,u.z-zc); if v > 1+0.05*sin(th*2+0.7) { return nil }; let f = cos(th*nP+0.7*sin(th*3)); let rx = 9.7+(hem < 15 ? 10.8 : 12.0)*pow(max(0,v),0.82), rz = rx*mix(0.82,0.90,v); let e = length(V2(u.x/rx,(u.z-zc)/rz)); let o = 1+0.052*ss(0,0.35,v)*f; if e > o || e < o-1.7/rx { return nil }; if e < o-1.0/rx { return V3(0.66,0.58,0.70) }; let g = ss(-0.1,-0.95,f); return mix(skirtC,V3(0.70,0.62,0.78),g*0.75*ss(0,0.3,v)+0.10*v)*(v > 0.955 ? 0.86 : 1) }
    for (i,l) in ["l","r"].enumerated() { let s: Float = i == 0 ? 1 : -1; func mi(_ v: V3) -> V3 { V3(v.x*s,v.y,v.z) }; func box(_ a: V3,_ b: V3,_ r: Float) -> (V3,V3) { (simd_min(a,b)-V3(repeating: r),simd_max(a,b)+V3(repeating: r)) }
      do { let b = mi(R.el-R.sh), L = length(b), d = b/L; let (lo,hi) = box(.zero,b,5.8); sculpt(N+"_ua"+l,lo,hi) { p in let (e,t) = seg(p,.zero,b); let h = dot(p,d); if h > 1.0 && h < 6.4 && e < 4.05+0.45*ss(0.8,2.2,h)*ss(6.6,5.2,h) { return s > 0 ? blk*(h < 1.6 || h > 5.8 ? 1.9 : 1) : slate*(h < 1.6 || h > 5.8 ? 0.72 : 1) }; return e < 3.75-0.45*t ? skn : nil } }
      do { let b = mi(R.wr-R.el); let (lo,hi) = box(.zero,b,4); sculpt(N+"_fa"+l,lo,hi) { p in let (e,t) = seg(p,.zero,b); return e < 3.3-0.75*t ? skn : nil } }
      do { let b = mi(R.kn-R.hip); let (lo,hi) = box(.zero,b,5); sculpt(N+"_th"+l,lo,hi) { p in let (e,t) = seg(p,.zero,b); return e < 4.4-0.7*t ? skn : nil } }
      do { let b = mi(R.an-R.kn); let (lo,hi) = box(.zero,b,5); sculpt(N+"_sh"+l,lo,hi) { p in let (e,t) = seg(p,.zero,b); return e < 3.75-0.8*t ? skn : nil } }
      let k = R.an.y/9; sculpt(N+"_ft"+l,V3(-5.6,-9.4*k,-6.6),V3(5.6,1.5,12)) { q in let p = q/V3(1,k,1); if p.y < -8.95 { return nil }; let rr = length(V2(p.x,p.z)); if p.y > -3.9 && p.y < -2.2 && rr < 3.75 { return p.z > 0 && abs(p.x-2.7*s) < 0.7 ? V3(0.72,0.70,0.74) : blk }
        let zz = (p.z-2.4)/8.0, xx = p.x/4.9; let o = (pow(abs(xx),2.4)+pow(abs(zz),2.4)); if p.y < -7.0 { return o < 1 && !(p.z > -2.6 && p.z < 1.2 && p.y < -8.1) ? V3(0.12,0.11,0.13) : nil }
        let y = (p.y+7.0)/5.2; if o+y*y < 1 { return y > 0.34 && p.z > -2.2 && p.z < 6.0 && !(p.z > 1.9 && p.z < 3.7) ? skn*0.98 : blk }; return rr < 3.0 ? skn : nil } } }
  /// 头发的扎法
  static func liveKg(_ G: TexFig,_ N: String,_ R: Rig,_ bk: [Bool],_ lk: [Bool],_ top: [Bool]) { let H: Set<Int> = [0,1,2,10,14,15]; let c = V3(0,110.2,1.0), r = V3(25.2,25.8,23.6); let hc = hairMean(G,[0]) { $0.y > 108 && $0.z < 4 }
    G.each { k,_,u,m in if bk[k] && !lk[k] { G.m[k] = 0; G.c[k] = 0; return }; if lk[k] { let q = abs(abs(u.x)-13.5); if u.y < 62+q*2.2 { G.m[k] = 0; G.c[k] = 0 } } else if (m == 14 || m == 15) && !eyeAt(u) { G.c[k] = rgb8(hc)|1<<24; G.m[k] = 1 } }
    // 月牙发饰：凸出来的削平，底下补成刘海的颜色；兔耳朝前的那半也削掉
    shave(G,c,r,1.0) { u in u.x > 5 && u.x < 27 && u.y > 107 && u.y < 134 && u.z > 1 && !(u.y < 113 && u.x < 14) }; G.each { k,_,u,m in if u.x > 4 && u.x < 27 && u.y > 110 && u.y < 134 && u.z > 1, length(G.col(k)-hc) > 0.10 || G.col(k).z/max(0.01,G.col(k).x) > hc.z/hc.x+0.05 || (G.col(k).x-G.col(k).y)/max(0.01,G.col(k).x) > (hc.x-hc.y)/hc.x+0.03 { /* 后一条：发饰留下的淡粉印 */ let g = ss(0.62,1.0,abs(fr1(atan2(u.x,u.z)*7+0.2)-0.5)*2); G.c[k] = rgb8(mix(hc*1.03,hc*0.72,g*0.6))|1<<24; G.m[k] = 1 } }
    shave(G,c,r,1.015) { u in u.y > 84 && abs(u.x) > 20.5 && u.z < 12 }; G.each { k,_,u,m in if (m == 1 || m == 2) && u.y > 84 && !eyeAt(u) { G.m[k] = 1; G.c[k] = rgb8(hc*0.86)|1<<24 } }
    let tie = V3(-17.6,122.0,-12.6); updo(G,H,c,r,{ _ in 5.0 },tie,hc,{ $0.z < 4.5 }); wrists(G,R)
    G.each { k,_,u,m in if m == 0 && u.z > 10 && u.x < -15.5 && u.x > -17.6 && u.y > 62 && u.y < 108 { G.c[k] = rgb8(V3(0.90,0.36,0.30))|1<<24 } }
    pony[N] = tie; lock(N+"_pt",[V3(1.5,-1,1),V3(-7,5,-4),V3(-13,1,-6.5),V3(-15.5,-13,-7),V3(-14.5,-30,-6.5),V3(-15.5,-47,-6),V3(-20,-60,-4),V3(-27,-66,-1)],[3.6,6.2,8.0,8.8,8.4,7.0,4.4,0.3],9,1.6,{ t,j,g in let b = j == 6 ? V3(0.90,0.47,0.38) : j%4 == 1 ? mix(hc,V3(0.98,0.86,0.58),0.5) : hc; return mix(b*1.03,b*0.64,g*0.55+0.12*hash2(j,2)) },topC) }
  static func bun(_ G: TexFig,_ c: V3,_ r: Float,_ hc: V3) { let lo = G.cell(c-V3(repeating: r)), hi = G.cell(c+V3(repeating: r)); for z in lo.z...hi.z { for y in lo.y...hi.y { for x in lo.x...hi.x { let i = I3(x,y,z), v = (G.U(i)-c)/r; let e = length(v); if e > 1 { continue }; let ph = (atan2(v.y,v.x)/(2*PI))*2+acos(simd_clamp(v.z,-1,1))/PI*4.0; let g = ss(0.60,1.0,abs(fr1(ph)-0.5)*2); if e > 1-0.13*g { continue }; G.put(i,0,rgb8(mix(hc*1.04,hc*0.64,g*0.65))|1<<24) } } } }
  /// 背后四片劈开的竹：两边各两片，往外上方斜着，头上斜削一刀
  static func slats() { let q: [(V3,V3,Float)] = [(V3(9,74,-7.5),normalize(V3(0.50,0.86,-0.06)),60),(V3(7,73,-9.5),normalize(V3(0.74,0.66,-0.05)),53)]; for (i,l) in ["l","r"].enumerated() { let s: Float = i == 0 ? 1 : -1; sculpt("kg_tk"+l,V3(s > 0 ? 0 : -58,60,-18),V3(s > 0 ? 58 : 0,132,-3)) { p in let u = V3(p.x*s,p.y,p.z); for (a,d,L) in q { let v = u-a, h = dot(v,d); if h < 0 { continue }; let x = normalize(cross(d,V3(0,0,1))); let b = dot(v,x), n = dot(v-d*h,V3(0,0,1))+0.10*b*b*0.30; if abs(b) > 3.1 || abs(n) > 0.75 || h > L-3.1-b*1.7 { continue }; let nd = fr1(h/17.0+0.3); let ed = abs(b) > 2.45 || h > L-4.6-b*1.7; return ed ? V3(0.84,0.56,0.33) : nd < 0.05 ? V3(0.22,0.09,0.06) : mix(V3(0.38,0.16,0.10),V3(0.50,0.24,0.14),vn3(V3(b*2,h*0.2,0))) }; return nil } } }
  static func liveIr(_ G: TexFig,_ N: String) { let hc = hairMean(G,[0,1,2]) { $0.y > 108 && $0.z < 4 }; let c = V3(0,108,-0.4), r = V3(26.4,27.4,26.2); G.each { k,_,u,m in if (4...6).contains(m) && u.y > 84 && !eyeAt(u) { G.m[k] = 0; G.c[k] = 0 } else if abs(u.x) < 5 && u.y > 104 && u.y < 119 && u.z > 8 && (m == 9 && abs(u.x) < 3.4 || (G.col(k).x-G.col(k).y)/max(0.01,G.col(k).x) > 0.29) { // 花钿连同外圈的红边
      G.c[k] = rgb8(skn)|1<<24 } }
    shave(G,c,r,1.0) { u in u.y > 111 && !(abs(u.x) < 7 && u.y > 130) && u.z < 14 }; shave(G,c,r,1.0) { u in u.y > 83 && u.y < 111 && u.z < 6 }; wrists(G,G.rg)
    let tie = V3(21.0,113.0,-15.5); updo(G,[0,1,2,3],c,r,{ u in u.y > 112 ? 12 : 5.5 },tie,hc,{ $0.y > 111 || $0.z < 5 }) { u in abs(u.x) < 7 && u.y > 130 }
    G.each { k,_,u,m in if (m == 3 || m <= 2 && u.y < 87) && u.z < 6 && length((u-c)/r) > 1 { G.m[k] = 0; G.c[k] = 0 } }; pony[N] = tie; let vi = V3(0.46,0.46,0.86); lock(N+"_pt",[V3(-1.5,0,1),V3(6,3,-2.4),V3(11,-4,-4),V3(12,-16,-4),V3(10,-29,-3),V3(11,-37,-1.5)],[3.2,5.4,6.6,6.2,4.2,0.3],8,0.7,{ t,j,g in let b = j%3 == 0 && t > 0.35 ? mix(hc,vi,ss(0.35,0.8,t)) : hc; return mix(b*1.04,b*0.62,g*0.55+0.12*hash2(j,2)) },V3(0.93,0.93,0.97)) }
  static func liveYa(_ G: TexFig,_ N: String,_ tw: [Bool],_ hair: Set<Int> = [0,1]) { let hc = hairMean(G,[0]) { $0.y > 108 && $0.z < 4 }; let c = V3(0,108.4,0.2), r = V3(26.2,26.0,24.4); G.each { k,_,u,m in if tw[k] || (m == 3 || m == 7) && u.y > 88 && !eyeAt(u) { G.m[k] = 0; G.c[k] = 0 } }
    wrists(G,G.rg); let tie = V3(17.0,125.4,-11.0); updo(G,hair,c,r,{ u in u.y > 112 ? 4 : 1.0 },tie,hc); bun(G,V3(20.6,131.2,-12.4),8.6,hc); pony[N] = V3(20.5,122.5,-16.5); let pk = V3(0.93,0.58,0.72); lock(N+"_pt",[V3(0,3,2),V3(5,-6,-2.4),V3(7.5,-22,-4),V3(6.5,-44,-4.5),V3(5.5,-66,-4.5),V3(9,-84,-2.5)],[4.6,6.4,7.4,7.4,5.6,0.3],9,1.2,{ t,j,g in let b = mix(hc,pk,ss(0.45,1.0,t)*0.8+(j%4 == 1 ? 0.35 : 0)); return mix(b*1.03,b*0.72,g*0.5+0.10*hash2(j,2)) }) }
}
extension Chibi.Pose { func on(_ k: Int) -> Chibi.Pose { var P = self; P.fit = k; return P } }
