import Foundation
import simd
// ───────── 查重影：一样东西的件数中途变了，渲染器就认不出哪件是上一帧的哪件，会拖出一帧重影 ─────────
/// 逐帧走一镜，列出：一组里件数变过的；歌词纸片里编号错位、认成别人的
func mateCheck(_ id: Int,_ f0: Int,_ f1: Int,_ fps: Float) { var P: [String:[Ins]] = [:]; var cnt: [String:(Int,Int,Int)] = [:], bad: [String:(Int,Int,Int)] = [:]
  var ho: [String:(Int,Int,Int,Float,Int)] = [:] // 全息：头一帧、末一帧、帧数、最高占画面几成、那一帧
  func seen(_ i: Int,_ f: Fr) { let c = f.cam, R = right(c), U = upv(c), th = tan(c.fov*PI/360); func scr(_ p: V3) -> (V2,Float) { let d = p-c.p, z = dot(d,c.f); return (V2(dot(d,R)/(max(z,0.01)*th*16/9),dot(d,U)/(max(z,0.01)*th)),z) }; for (n,h) in f.holo where h.c.y < 0.5 && h.a.y*h.a.z > 0.15 { let a = scr(h.m[3].xyz3), b = scr((h.m*V4(0,h.a.w,0,1)).xyz3); if min(a.1,b.1) < 0.3 { continue }; let m = (a.0+b.0)*0.5; if abs(m.x) > 1.05 || abs(m.y) > 1.4 { continue }; let H = length(V2((a.0.x-b.0.x)*16/9,a.0.y-b.0.y))/2; if H < 0.04 { continue }; let o = ho[n] ?? (i,i,0,0,i); ho[n] = (o.0,i,o.2+1,max(o.3,H),H > o.3 ? i : o.4) } }
  func pos(_ x: Ins) -> (V3,V3) { (V3(x.m[3].x,x.m[3].y,x.m[3].z),V3(x.m[0].x,x.m[0].y,x.m[0].z)) }
  func tag(_ k: String) -> String { var s = Substring(k); while let c = s.last, c.isNumber { s = s.dropLast() }; return String(s) }
  var pl: [(V3,Float,V3)] = [], pf: Fr? = nil; let ld = ProcessInfo.processInfo.environment["LMPD"] != nil // LMPD=1：前后两帧的灯和大件逐个对账
  for i in f0..<f1 { autoreleasepool { let f = demoAt(Float(i)/fps).0; seen(i,f); if ld { lampDiff(i,pl,pf,f); pl = f.lamps+f.hlp; pf = f }; if popOn { popSee(i,f) }; if ropOn && (i-f0)%6 == 0 { ropSee(i,f) }; let D = f.dyn; if i > f0 { for (k,a) in D { guard let b = P[k] else { continue }; if a.count != b.count { let o = cnt[k] ?? (0,i,0); cnt[k] = (o.0+1,o.1,max(o.2,a.count)) } }
      var G: [String:[String]] = [:]; for k in D.keys where k.hasPrefix("gly#") { G[tag(k),default: []].append(k) }
      for (g,ks) in G { var n = 0; let old = P.keys.filter { tag($0) == g }; if old.isEmpty { continue }; for k in ks { guard let a = D[k]?.first, let b = P[k]?.first else { continue }; let (p,e) = pos(a), (q,_) = pos(b); let d = length(p-q), L = max(0.02,length(e)); if d < 0.3*L { continue }; if old.contains(where: { j in j != k && P[j]!.first.map { length(pos($0).0-p) < 0.25*d && $0.ext.x == a.ext.x } ?? false }) { n += 1 } }; if n > 0 { let o = bad[g] ?? (0,i,0); bad[g] = (o.0+1,o.1,max(o.2,n)) } } }; P = D } }
  if popOn { popEnd(fps) }; if ropOn { ropEnd(fps) }
  print("镜 \(id)：\(f1-f0) 帧"); for (k,v) in ho.sorted(by: { $0.value.0 < $1.value.0 }) { print(String(format: "  全息 %@ %d–%d（%d 帧），最大 %.0f%% 画高，在 %d（%.2f 秒）",k,v.0,v.1,v.2,v.3*100,v.4,Float(v.4)/fps)) }; for (k,v) in bad.sorted(by: { $0.key < $1.key }) { print("  错位 \(k) \(v.0) 帧，头一次在 \(v.1)，一次最多 \(v.2) 片") }; for (k,v) in cnt.sorted(by: { $0.key < $1.key }) { print("  件数变 \(k) \(v.0) 帧，头一次在 \(v.1)，最多 \(v.2) 件") }; fflush(stdout) }

/// 前后两帧对账：哪盏灯突然没了、冒出来、亮度猛变；哪个大件突然换了位置；主光和曝光有没有跳
func lampDiff(_ i: Int,_ pl: [(V3,Float,V3)],_ pf: Fr?,_ f: Fr) { guard let q = pf else { return }; let nl = f.lamps+f.hlp
  func pw(_ l: (V3,Float,V3)) -> Float { (l.2.x+l.2.y+l.2.z)*l.1*l.1 }; func s(_ v: V3) -> String { String(format: "(%.1f %.1f %.1f)",v.x,v.y,v.z) }
  func near(_ l: (V3,Float,V3),_ L: [(V3,Float,V3)]) -> Float { var b: Float = 0, d: Float = 2.5; for o in L { let e = length(o.0-l.0); if e < d { d = e; b = pw(o) } }; return b }
  for l in pl { let a = pw(l), b = near(l,nl); if a > 1 && b < a*0.7 { print("\(i) 灯变暗 \(s(l.0)) r\(l.1) \(a) → \(b) 色\(s(l.2/max(1e-6,l.2.max())))") } }
  for l in nl { let a = pw(l), b = near(l,pl); if a > 1 && b < a*0.7 { print("\(i) 灯变亮 \(s(l.0)) r\(l.1) \(b) → \(a) 色\(s(l.2/max(1e-6,l.2.max())))") } }
  if pl.count != nl.count { print("\(i) 灯数 \(pl.count) → \(nl.count)") }
  if length(f.keyc-q.keyc) > 0.02 || length(f.key-q.key) > 0.02 || abs(f.ex-q.ex) > 0.02 { print("\(i) 主光或曝光变了 \(q.keyc) \(f.keyc) \(q.ex) \(f.ex)") }
  for (k,a) in f.dyn { let b = q.dyn[k] ?? []; if a.count != b.count { print("\(i) 件数 \(k) \(b.count) → \(a.count)"); continue }; var n = 0, w = 0; for j in 0..<a.count where length(a[j].m[3].xyz3-b[j].m[3].xyz3) > 5 { n += 1; w = j }; if n > 0 { print("\(i) 跳位 \(k) \(n) 件，如 \(s(b[w].m[3].xyz3)) → \(s(a[w].m[3].xyz3))") } }
  for k in q.dyn.keys where f.dyn[k] == nil { print("\(i) 没了 \(k)") } }

// POPD=1：查凭空出现、凭空消失。上一帧没有、这一帧就占了画面一定大小的东西，列出来；从很小、很淡长出来的不算
let popOn = ProcessInfo.processInfo.environment["POPD"] != nil
nonisolated(unsafe) var popP: [String:[(V2,Float)]] = [:], popI = -1, popL: [(Int,Bool,String,Float,V2,Int)] = []
/// 一件东西在画面里的位置（-1…1）和大小（占画高几成，乘上透明度）
func popSz(_ n: String,_ x: Ins,_ c: Cam) -> (V2,Float) { let b = n.split(separator: "#").first.map(String.init) ?? n; var ctr = x.m[3].xyz3, r: Float; let a = x.m[0].xyz3, u = x.m[1].xyz3, w = x.m[2].xyz3
  if n.hasPrefix("gly#") { ctr = x.m[3].xyz3+a*0.5; r = max(length(a),max(length(u),length(w)))*0.5 } else if n.hasPrefix("lyrod") || n.hasPrefix("rod") || n.hasPrefix("cyl") || n.hasPrefix("box") { r = max(length(a),max(length(u),length(w)))*0.5 } else if let v = voxLib[b] { let cc = (v.lo+v.hi)/2; ctr = (x.m*V4(cc,1)).xyz3; r = length(v.hi-v.lo)*0.5*length(a) } else { r = max(length(a),length(u))*0.5 }
  let R = right(c), U = upv(c), th = tan(c.fov*PI/360), d = ctr-c.p, z = dot(d,c.f); if z < 0.3 { return (V2(9,9),0) }; let q = V2(dot(d,R)/(z*th*16/9),dot(d,U)/(z*th)); if abs(q.x) > 1.0 || abs(q.y) > 1.0 { return (q,0) }; let al: Float = n.hasPrefix("gly#") || n.hasPrefix("crd") || n.hasPrefix("cdq") ? x.par.y*(x.ext.z < 1.5 ? min(1,max(0,x.ext.y))*(1-x.ext.w) : 1) : 1; return (q,min(2,r/(z*th))*al) }
func popSee(_ i: Int,_ f: Fr) { var N: [String:[(V2,Float)]] = [:]; for (k,a) in f.dyn where !k.hasPrefix("@g") || k.count > 5 { N[k] = a.prefix(400).map { popSz(k,$0,f.cam) } }
  if popI == i-1 { for (k,a) in N { let b = popP[k] ?? []; for j in 0..<a.count where a[j].1 > 0.035 && (j >= b.count || (b[j].1 < a[j].1*0.35 && abs(b[j].0.x) < 0.97 && abs(b[j].0.y) < 0.97)) { popL.append((i,true,k,a[j].1,a[j].0,j)) } }; for (k,b) in popP { let a = N[k] ?? []; for j in 0..<b.count where b[j].1 > 0.035 && (j >= a.count || (a[j].1 < b[j].1*0.35 && abs(a[j].0.x) < 0.97 && abs(a[j].0.y) < 0.97)) { popL.append((i,false,k,b[j].1,b[j].0,j)) } } }; popP = N; popI = i }
func popEnd(_ fps: Float) { var G: [String:(Int,Float,V2,[String])] = [:]; var ord: [String] = []; for (i,on,k,s,p,_) in popL { let g = "\(i)|\(on)"; if var o = G[g] { o.0 += 1; if s > o.1 { o.1 = s; o.2 = p }; if o.3.count < 6 { o.3.append(k) }; G[g] = o } else { G[g] = (1,s,p,[k]); ord.append(g) } }
  for g in ord { let q = g.split(separator: "|"); let o = G[g]!; print(String(format: "  %@ 帧 %@（%.2f 秒）%d 件，最大 %.0f%%，在 (%.2f, %.2f)：%@",q[1] == "true" ? "冒出" : "消失",String(q[0]),Float(Int(q[0])!)/fps,o.0,o.1*100,o.2.x,o.2.y,o.3.joined(separator: " "))) }; popL = []; popP = [:]; popI = -1 }
// ROPD=1：查绳子和细杆有没有扎进实体。每隔六帧，把每根的中心线对到场景里真实的占格上；贴着、搭着不算，中心线进了木头才算
let ropOn = ProcessInfo.processInfo.environment["ROPD"] != nil
nonisolated(unsafe) var ropL: [String:(Int,Int,Float,V3)] = [:]
func ropSee(_ i: Int,_ f: Fr) { var sol: [(String,Occ,M4,V3,Float)] = []; for (n,a) in f.dyn { if n.hasPrefix("@g"), Int(n.dropFirst(2)) != nil { continue }; guard let o = occ[n] else { continue }; let a0 = V3(Float(o.o.x),Float(o.o.y),Float(o.o.z))*o.s, b0 = V3(Float(o.o.x+o.n.x),Float(o.o.y+o.n.y),Float(o.o.z+o.n.z))*o.s; let r0 = length(b0-a0)/2; for x in a { if abs(x.m.determinant) < 1e-12 { continue }; let I = x.m.inverse; let sc = length(V3(I[1].x,I[1].y,I[1].z)); sol.append((n,o,I,(x.m*V4((a0+b0)/2,1)).xyz3,r0/max(sc,1e-6))) } }
  for (k,a) in f.dyn where k.hasPrefix("lyrod#") { var got: [String:(Float,V3)] = [:]; for x in a { let r = length(x.m[0].xyz3), u = x.m[1].xyz3, c = x.m[3].xyz3, l = length(u); if r > 0.09 || r < 1e-3 || l < 1e-3 { continue }; let m = max(1,Int(l/0.03)); let st = l/Float(m)
      for (n,o,I,sc,sr) in sol where length(sc-c) < sr+l/2 { for j in 0...m { let p = c+u*(Float(j)/Float(m)-0.5); let q = I*V4(p,1); if o.hit(q.xyz3) { let g = got[n] ?? (0,p); got[n] = (g.0+st,g.1) } } } }
    for (n,(d,p)) in got { let g = k+" 进 "+n; if let o = ropL[g] { ropL[g] = (min(o.0,i),max(o.1,i),max(o.2,d),d > o.2 ? p : o.3) } else { ropL[g] = (i,i,d,p) } } } }
func ropEnd(_ fps: Float) { for (g,o) in ropL.sorted(by: { $0.value.2 > $1.value.2 }) where o.2 > 0.05 { let q = o.3; print(String(format: "  绳 %@：%.2f–%.2f 秒，埋进去 %.2f 米，在 (%.2f, %.2f, %.2f)",g,Float(o.0)/fps,Float(o.1)/fps,o.2,q.x,q.y,q.z)) }; ropL = [:] }
