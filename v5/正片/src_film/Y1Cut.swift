import Foundation
import simd
// ───────── 正片 1:26 以后：把 40 镜接到全片的秒数上。段名 cw（城和两座舞台）、ca（竹筒和云海）、cm（月面）─────────
/// 布景的时间怎么走（比 bg 多出几秒）：没写的跟着 u 一比一
let cutBg: [Int:(Float) -> Float] = [52: { 0.3*$0 }]
/// 只渲某一镜、前后多渲一点给转场用：SHOT=分镜台镜号
nonisolated(unsafe) var shotOnly: Int? = ProcessInfo.processInfo.environment["SHOT"].flatMap { Int($0) }
/// 各镜的起点（秒），给渲染器断开历史用
func sbCuts() -> [Float] { shotOnly != nil ? [] : cut9.map { $0.1 } }
func cutAt(_ t: Float) -> (Fr,Env) { var k = 0; if let s = shotOnly { k = cut9.firstIndex { $0.0 == s }! } else { while k+1 < cut9.count && t >= cut9[k+1].1-0.0008 { k += 1 } }; let (id,a) = cut9[k]; let u = shotOnly != nil ? t-a : max(0,t-a); actA0 = a; sbNow = id; var (f,e) = sbGo(id,u); f.t = t; if cutL.isEmpty { cutLyr() }; lyr13(); if let g = l13[id] { g(&f,&e,u,t); return (f,e) }; for K in cutL[id] ?? [] where t > K.t-1.2 && t < K.out+2.4 { kanAdd(&f,lyrK(id,K,u),t) }; return (f,e) }
/// 走到几成：k 正的先快后慢，负的先慢后快；两头都有速度，剪进剪出都在动
func gE(_ u: Float,_ T: Float,_ k: Float) -> Float { abs(k) < 1e-3 ? u/T : (1-exp(-k*u/T))/(1-exp(-k)) }
/// 这一刻有没有在唱字：张嘴 0，合嘴 1
func sing(_ t: Float) -> Int { for l in lrc { for c in l where t > c.t-0.03 && t < c.t+min(0.30,max(0.15,(c.e-c.t)*0.7)) { return 0 } }; return 1 }
extension Chibi {
  /// 两个姿势之间过渡
  static func bl(_ w: Int,_ a: Pose,_ b: Pose,_ x: Float) -> Pose { if x <= 0 { return a }; if x >= 1 { return b }; var P = x < 0.5 ? a : b; P.root = mix(a.root,b.root,x); P.rq = simd_slerp(a.rq,b.rq,x); P.hq = simd_slerp(a.hq,b.hq,x); let R = rig[w]
    for i in 0..<2 { let s: Float = i == 0 ? 1 : -1; let r = V3((R.wr.x-R.sh.x)*s,R.wr.y-R.sh.y,R.wr.z-R.sh.z); if a.hand[i] != nil || b.hand[i] != nil { P.hand[i] = mix(a.hand[i] ?? r,b.hand[i] ?? r,x) }; P.pole[i] = mix(a.pole[i],b.pole[i],x); P.wr[i] = simd_slerp(a.wr[i],b.wr[i],x); P.foot[i] = mix(a.foot[i],b.foot[i],x); P.fp[i] = mix(a.fp[i],b.fp[i],x); P.fy[i] = mix(a.fy[i],b.fy[i],x); P.arm[i] = mix(a.arm[i],b.arm[i],x) }
    P.hair = mix(a.hair,b.hair,x); P.skirt = mix(a.skirt,b.skirt,x); if a.prop == b.prop { P.pp = mix(a.pp,b.pp,x); P.pq = simd_slerp(a.pq,b.pq,x) }; return P }
  /// 小跑：d 是走过的路（按她自己的身量算，厘米）。脚着地那半步钉在地上，不滑；A 半步长，up 抬多高，lean 身子前倾
  static func trot(_ d: Float,_ A: Float,_ up: Float,_ lean: Float) -> Pose { var P = Pose(); let c = d/(4*A); func ft(_ q: Float) -> (Float,Float,Float) { let x = q-floor(q); if x < 0.5 { let s = x*2; return (A*(1-2*s),0,s > 0.62 ? (s-0.62)*1.7 : s < 0.2 ? -(0.2-s)*1.4 : 0) }; let s = (x-0.5)*2, e = s*s*(3-2*s); return (A*(2*e-1),up*pow(sin(PI*s),0.9),mix(0.65,-0.28,e)) }
    let l = ft(c), r = ft(c+0.5); let s = sin(2*PI*c+0.5), b = abs(sin(2*PI*c+0.3)); P.root = V3(0.8*s,-1.2+0.16*up*b,0); P.rq = Q(lean,1,0,0)*Q(-0.13*s,0,1,0)*Q(0.03*s,0,0,1); P.hq = Q(-lean*0.8,1,0,0)*Q(0.10*s,0,1,0)*Q(0.03*(b-0.5),1,0,0); P.foot = [V3(0,0.02+l.1,l.0),V3(0,0.02+r.1,r.0)]; P.fp = [l.2,r.2]
    P.hand = [V3(11,-13+3*abs(s),-1.05*A*s+4),V3(-11,-13+3*abs(s),1.05*A*s+4)]; P.pole = [V3(0.6,-0.4,-1),V3(-0.6,-0.4,-1)]; P.hair = V3(0.10+0.6*lean+0.06*(b-0.5),0,0.05*sin(2*PI*c-0.4)); P.skirt = V3(0.04+0.3*lean,0,0.04*s); P.mo = 0; return P }
}
// ───────── 歌词。整句按镜头排：已经唱过的字在切进来的那一下就到位，没唱到的唱到哪亮到哪 ─────────
nonisolated(unsafe) var cutL: [Int:[Kj]] = [:]
/// 绕着人拍的那几镜，字跟着机位走（u0 是排字时的那一秒），只在自己的竖轴上随镜头轻轻转一点
nonisolated(unsafe) var cutFol: [Int:Float] = [:]
func lyrK(_ id: Int,_ K: Kj,_ u: Float) -> Kj {
  // 第 1 镜：镜头还低的时候字圈收小一点，跟着镜头升起来再张开，不出画
  if id == 201 && cutFol[id] != nil && length(K.p-sbP) < 5 { let c = sb[201]!.cam(u), O = sbP+V3(0,0.10,0); let H = tan(c.fov*PI/360)*(c.p.y-O.y); let k = min(1,0.90*H/(length(K.p-O)+K.s*0.5)); if k >= 1 { return K }; var o = K; o.p = O+(K.p-O)*k; o.s = K.s*k; let g = K.from; o.from = { j,q in let (x,v) = g(j,q); return (O+(x-O)*k,v*k) }; return o }
  guard let u0 = K.u0 ?? cutFol[id] else { return K }; let A = sb[id]!.cam(u0), B = sb[id]!.cam(u); let a = basis(A), b = basis(B); let z = tan(B.fov*PI/360)/tan(A.fov*PI/360); func W(_ v: V3) -> V3 { b*(V3(dot(a[0],v)*z,dot(a[1],v)*z,dot(a[2],v))) }; func T(_ p: V3) -> V3 { B.p+W(p-A.p) }
  var o = K; o.p = T(K.p); o.s = K.s*z; let U = normalize(W(K.u)); o.u = U; o.r = rot(normalize(W(K.r)),U,simd_clamp((u-u0)*0.16,-0.4,0.4)); o.wv = W(K.wv); let g = K.from; o.from = { j,q in let (x,v) = g(j,q); return (T(x),W(v)) }; return o }
func cutS(_ id: Int) -> Float { span9(id).0 }
func cutLyr() { cutL = [:]
  /// 片中第 k 镜放第 l 句；按这一镜第 u0 秒的机位排，离镜头 D 米；at 给出画面坐标（高的一半算 1）和字宽；out 是第几秒散
  func put(_ k: Int,_ l: Int,_ u0: Float,_ D: Float,_ out: Float,_ from: @escaping (Cam,Float,V3,KC) -> (V3,V3),_ wv: V2 = V2(0.0,0.5),_ pick: (Int) -> Bool = { _ in true },_ more: (inout Kj) -> Void = { _ in },at: (Int,Int) -> (Float,Float,Float)) { if !cut9.contains(where: { $0.0 == k }) { return }; let cm = sb[k]!.cam(u0), a = cutS(k); if k > 200 { cutFol[k] = u0 }; let H = tan(cm.fov*PI/360)*D, R = right(cm), U = upv(cm); let L = lcF(l); for (i,c) in L.enumerated() where pick(i) { let (x,y,s) = at(i,L.count); let p = cm.p+normalize(cm.f)*D+R*(x*H)+U*(y*H); var K = Kj(c: c.c,p: p,r: R,u: U,s: s*H,t: max(c.t,a+0.10+0.035*Float(i)),out: a+out+0.045*Float(i)) { j,q in from(cm,H,p,q) }; K.lead = 0.46; K.w = 9; K.N = 38; K.g = 6.6; K.fat = 1.72; K.wv = (R*wv.x+U*wv.y)*(H*0.5); K.fade = 0.8; K.col = V3(1,0.95,0.84); K.col2 = V3(1,0.86,0.64); K.ink = true; if k > 200 { K.u0 = u0 }; more(&K); cutL[k,default: []].append(K) } }
  func side(_ x: Float,_ y: Float) -> (Cam,Float,V3,KC) -> (V3,V3) { { c,H,p,q in (p+right(c)*(x*H+(q.h-0.5)*0.5*H)+upv(c)*(y*H+(q.h2-0.5)*0.5*H),-(right(c)*x+upv(c)*y)*H*2) } }
  /// 贴着地面排成一段弧：头朝外，从左往右念
  func arc(_ k: Int,_ l: Int,_ O: V3,_ up: V3,_ r: Float,_ s: Float,_ st: Float,_ mid: Float,_ out: Float) { if !cut9.contains(where: { $0.0 == k }) { return }; let F = V3(0,-1,0), R0 = cross(F,up); let L = lcF(l), a = cutS(k); for (i,c) in L.enumerated() { let th = (Float(i)-Float(L.count-1)/2)*st+mid; let d = up*cos(th)+R0*sin(th); let p = O+d*r; var K = Kj(c: c.c,p: p,r: cross(F,d),u: d,s: s,t: max(c.t,a+0.06+0.03*Float(i)),out: a+out+0.04*Float(i)) { j,q in let g = th-1.1-0.8*q.h; return (O+(up*cos(g)+R0*sin(g))*(r*(0.55+0.5*q.h2))+V3(0,0.2+0.5*q.h,0),cross(F,d)*3) }; K.lead = 0.42; K.w = 9; K.N = 28; K.g = 5.0; K.fat = 1.4; K.wv = d*1.3+V3(0,0.4,0); K.fade = 0.8; K.col = V3(1,0.95,0.84); K.col2 = V3(1,0.84,0.60); K.ink = true; cutL[k,default: []].append(K) } }
  let cP = sbP, mz: Float = atan2(0.070,0.984), mo = V3(cos(mz),0,sin(mz))
  lyr11({ put($0,$1,$2,$3,$4,$5,$6,$7,$8,at: $9) },side,arc)
  arc(1,11,cP+V3(0,0.10,0),V3(0,0,1),3.58,0.68,15.4*PI/180,0,4.62)
  // 箱庭这一版（第 2–16 镜）：字放在离镜头近的地方，移轴只虚景、不虚字；直排两列分在大鸟居两边，读的次序从右到左
  put(2,12,2.6,5.0,4.5,side(0,-0.6)) { i,n in (i < 7 ? 1.46 : -1.46,0.74-0.235*Float(i < 7 ? i : i-7),0.205) }
  put(3,13,1.2,6.4,2.2,side(0.5,-0.5)) { i,n in (1.42,0.70-0.27*Float(i),0.235) }
  put(4,14,1.3,6.4,2.3,side(-0.9,0)) { i,n in (i < 2 ? -1.46+0.34*Float(i) : 0.86+0.30*Float(i-2),0.02,0.26) }
  put(5,15,3.2,4.0,4.4,side(-0.5,0.4)) { i,n in (i < 7 ? -1.18 : -1.48,0.72-0.24*Float(i < 7 ? i : i-7),0.21) }
  put(6,16,1.3,2.4,2.35,side(-0.1,0.9)) { i,n in (-1.50,0.76-0.25*Float(i),0.215) }
  // 第 8 镜：字立着，一个个跟在她身后的石板上方，从左往右念；从地面升起来，不从她身上穿过（平铺在地上读不出来）
  put(8,17,1.3,1.7,2.35,side(-0.15,-0.7)) { i,n in let h = 4, r = i < h ? 0 : 1, c = i < h ? i : i-h; return (-1.46+0.29*Float(c)+0.12*Float(r),0.70-0.31*Float(r),0.25) }
  put(10,18,1.3,9,2.3,side(0,-0.6)) { i,n in (i < 5 ? -1.29 : -1.54,0.70-0.25*Float(i < 5 ? i : i-5),0.21) }
  put(14,18,1.3,6.0,9,side(0,0.4)) { i,n in (i < 5 ? -1.29 : -1.54,0.70-0.25*Float(i < 5 ? i : i-5),0.21) }
  put(11,19,1.6,7.0,2.3,side(-0.6,0)) { i,n in (-1.46,0.62-0.29*Float(i),0.24) }
  put(12,20,1.3,6.0,9,side(0.6,0)) { i,n in ((Float(i)-Float(n-1)/2)*0.225,-0.72,0.20) }
  put(13,20,1.3,6.0,1.15,side(0.6,0)) { i,n in ((Float(i)-Float(n-1)/2)*0.225,-0.72,0.20) }
  put(13,21,1.3,6.0,9,side(-0.6,0)) { i,n in (-1.44,0.66-0.29*Float(i),0.24) }
  put(19,21,0.3,5.0,9,side(-0.8,0),V2(0,0.5),{ $0 == 4 },{ $0.N = 60; $0.g = 5.0; $0.fat = 1.5; $0.lead = 0.28; $0.t = min($0.t,129.98) }) { i,n in (-1.08,0.10,0.86) }
  put(16,22,1.3,5.6,2.35,side(1.8,-0.25),V2(-1.2,0.5),{ _ in true },{ if $0.t > 139.0 { $0.t = 139.0+($0.t-139.0)*0.4 } }) { i,n in (i < 7 ? 1.48 : 1.20,0.78-0.235*Float(i < 7 ? i : i-7),0.205) }
  do { let L = lcF(23), a = cutS(32); let c = sb[32]!.cam(1.9).p; let n = normalize(V3(c.x,0,c.z)), R = normalize(cross(-n,V3(0,1,0))); for (i,q) in L.enumerated() { let p = n*11.6+V3(0,33.85-2.2*Float(i),0); var K = Kj(c: q.c,p: p,r: R,u: V3(0,1,0),s: 1.98,t: max(q.t,a+0.1),out: a+2.35+0.03*Float(i)) { j,z in let g = (z.h-0.5)*2.2; let d = n*cos(g)+R*sin(g); return (d*12.4+V3(0,20+3*z.h2,0),V3(0,8,0)) }; K.lead = 0.55; K.w = 8; K.N = 40; K.g = 0; K.fat = 1.5; K.wv = V3(0,2.4,0); K.fade = 0.7; K.rm = 11.4; K.col = V3(0.030,0.085,0.040); K.col2 = V3(0.030,0.085,0.040); K.ink = true; K.flat = true; cutL[32,default: []].append(K) } }
  arc(35,24,cP+V3(0,0.60,0),V3(0,0,1),3.06,0.74,13.6*PI/180,-0.50,4.0) }
