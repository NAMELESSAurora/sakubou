import Foundation
import simd
// ───────── 月读的街道：棋盘格。河两岸是散步道，往外三排街坊、两条大路；临街是低的铺面，街坊中间才立高楼 ─────────
let cgA: [(Float,Float)] = (0..<9).map { (10.4+Float($0)*15.8,21.6+Float($0)*15.8) }, cgV: [Float] = (0..<8).map { 23.9+Float($0)*15.8 }, cgL: Float = 16.8, cgP: Float = 21.4
nonisolated(unsafe) var crowd: [(k: Int,s: Float,d: Float,v: Float,h: Float)] = []
func rvYaw(_ s: Float) -> Float { -atan((rvZ(s+1)-rvZ(s-1))/2) }
func cityGrid(_ g: inout RNG,_ big: inout [(Float,Float,Float)]) { crowd = []; let bg = big
  func free(_ s: Float,_ z: Float,_ r: Float) -> Bool { abs(z) < shW-13.2+min(r,1)*0 && s > shA+9 && s < shB-8.5 && kinAll(s,z) > r*0.8+0.3 && !inMt(s,z,r+0.6) && !bg.contains { abs($0.0-s) < $0.2+r && abs($0.1-z) < $0.2+r } }
  @discardableResult func put(_ n: String,_ s: Float,_ sd: Float,_ d: Float,_ yaw: Float,_ r: Float) -> Bool { let z = rvZ(s)+sd*d; if !free(s,z,r) { return false }; lots.append(Lot(n: n,s: s,z: z,h: 0,w: yaw+rvYaw(s))); return true }
  let shop = ["@mc0","@mc1","@mc2","@mc3","@mcA","@mcB"], low = ["@mc0","@mc1","@mc2","@mc3","@mc4","@mc6","@mcA","@mcB"], mid = ["@mc7","@mc8","@mc9"], tr = ["@mtt1","@mtt3","@mtt0","@mtt2","@mtt4"]; var last = ""
  func toR(_ sd: Float) -> Float { sd > 0 ? PI : 0 }; func away(_ sd: Float) -> Float { sd > 0 ? 0 : PI }
  /// 一排铺面，肩并肩，一家挨一家
  func row(_ s0: Float,_ s1: Float,_ sd: Float,_ d0: Float,_ inn: Float,_ yaw: Float,_ set: [String]) { var c = s0; while c < s1-1.8 { var n = set[Int(g.f()*(Float(set.count)-0.01))]; if n == last { n = set[(set.firstIndex(of: n)!+1)%set.count] }; var w = tHW[n]!; if c+2*w.0 > s1+0.25 { n = "@mc3"; w = tHW[n]!; if c+2*w.0 > s1+0.25 { put(tr[Int(g.f()*4.99)],(c+s1)/2,sd,d0+inn*1.5,g.r(0,6.2),0.9); break } }; last = n; put(n,c+w.0,sd,d0+inn*w.1,yaw,min(w.0,w.1)); c += 2*w.0+0.02+0.16*g.f() } }
  var a = shA+10.4, bi = 0; while a < shB-14 { let b = min(a+cgL,shB-9); let sm = (a+b)/2
    for sd in [Float(-1),1] { for (r,(d0,d1)) in cgA.enumerated() { let zm = rvZ(sm)+sd*(d0+d1)/2; if abs(zm) > shW-9 { continue }; let dc = (d0+d1)/2
      row(a,b,sd,d0,1,toR(sd),r == 0 ? shop : low); row(a,b,sd,d1,-1,away(sd),r == 2 ? low : shop)
      // 两头朝横街
      for (e,yw) in [(a,-PI/2),(b,PI/2)] { let n = shop[Int(g.f()*5.99)]; let w = tHW[n]!; put(n,e+(e == a ? 1 : -1)*w.1,sd,dc+g.r(-0.5,0.5),Float(yw),w.1) }
      // 中间：高的成片，不撒开
      let tall = fb(V2(sm,zm)*0.021+V2(3,8),2) > (r == 0 ? 0.52 : 0.40); if tall && g.f() < 0.80 { let k = r == 0 ? 1 : 2; for q in 0..<k { let s = k == 1 ? sm+g.r(-1,1) : sm+(q == 0 ? -2.7 : 2.7); let z = rvZ(s)+sd*dc; if free(s,z,2.3) { let n = Int(g.r(9,r == 0 ? 16 : 29)); let yw = rvYaw(s); for (nm,y,yr) in tower(1,n,Int(g.f()*2.99),bi*7+q*3+r) { lots.append(Lot(n: nm,s: s,z: z,h: y,w: yw+yr)) } } } } else { var s = a+4.6; while s < b-4.4 { let q = g.f(); if q < 0.42 { put(mid[Int(g.f()*2.99)],s,sd,dc,g.f() < 0.5 ? toR(sd) : away(sd),1.35) } else if q < 0.50 { put("@mc5",s,sd,dc,0,1.5) } else if q < 0.68 { put("@mc6",s,sd,dc,PI/2,1.3) } else { put(tr[Int(g.f()*4.99)],s,sd,dc+g.r(-0.4,0.4),g.r(0,6.2),1.0) }; s += 3.5 } } }
      // 大路：灯柱错开立，灯串和花布一道道横过去，一边摆摊
      for (r,dc) in cgV.enumerated() { var s = a+1.2, k = 0; while s < b { put("@mlp",s,sd,dc+(k%2 == 0 ? 1.95 : -1.95),PI/2,0.35); let u = s+1.4; if k%2 == 0 { put(["@gl0","@gl1","@cl\((bi+k/2+r)%3)"][(k/2+bi)%3],u,sd,dc,PI/2,0.3) }; let q = g.f(), v = s+2.5; if q < 0.50 { put("@st\(Int(g.f()*3.99))",v,sd,dc-1.55,away(sd),0.6) } else if q < 0.66 { put("@um\(Int(g.f()*1.99))",v,sd,dc-1.45,away(sd),0.6) }; s += 3.6; k += 1 }
        for e in [a-0.35,b+0.35] where g.f() < 0.62 { put("@ne\(Int(g.f()*9.99))",e,sd,dc+(g.f() < 0.5 ? 1 : -1)*3.1,PI/2,0.4) } }
      // 横街：灯串，街角立霓虹
      let xs = b+(cgP-cgL)/2; for (r,(d0,d1)) in cgA.enumerated() { for (k,d) in [d0+1.4,(d0+d1)/2,d1-1.4].enumerated() { put(k == 1 ? "@cl\((bi+r)%3)" : "@gl\((bi+k)%2)",xs,sd,d,0,0.3) }; if r == 0 { put("@ne\((bi*3+(sd > 0 ? 5 : 0))%10)",xs+2.35*(g.f() < 0.5 ? 1 : -1),sd,d0-0.45,toR(sd),0.3) }; put("@mlp",xs+2.0,sd,d0+3.4,0,0.3); put("@mlp",xs-2.0,sd,d1-3.4,0,0.3) } }
    a += cgP; bi += 1 }
  // 散步道：水边一行树和灯，里侧是摊子和纸伞；河上的灯绳
  func rv(_ s: Float,_ p: Float) -> Bool { abs(s-lgS) < 28 || abs(s-ringS) < 5.5 || fdMT.contains { abs($0-s) < 5 } || (fdGate+fdTori).contains { abs($0-s) < p } || fdBrg.contains { abs($0-s) < 2.1 } }
  var s = shA+12, k = 0; while s < shB-10 { if !(fdGate+fdTori+fdBrg).contains(where: { abs($0-s) < 5 }) && abs(s-lgS) > 28 && abs(s-ringS) > 6 && abs(s-186) > 6 { strs.append((k,s)); k += 1; for sd in [Float(-1),1] { put("@pst",s,sd,6.6,0,0.2) } }; s += 11.5 }
  s = shA+10; k = 0; while s < shB-10 { if !rv(s,2.4) { for sd in [Float(-1),1] { if k%3 == 1 { put("@mlp",s,sd,5.3,PI/2,0.3) } else if g.f() < 0.80 { put(g.f() < 0.74 ? (g.f() < 0.5 ? "@mtt1" : "@mtt3") : tr[2+Int(g.f()*2.99)],s,sd,5.7,g.r(0,6.2),0.8) } } }; s += 2.5; k += 1 }
  s = shA+11; k = 0; while s < shB-10 { if !rv(s,3.0) && !strs.contains(where: { abs($0.s-s) < 1.0 }) { for sd in [Float(-1),1] { let q = g.f(); if q < 0.42 { put("@st\(Int(g.f()*3.99))",s,sd,7.35,away(sd),0.6) } else if q < 0.58 { put("@um\(Int(g.f()*1.99))",s,sd,7.4,away(sd),0.6) } } }; s += 2.3; k += 1 }
  // 人：散步道上最多，大路上三三两两；走得慢，成对的并肩
  func walk(_ n: Int,_ d0: Float,_ d1: Float) { var i = 0, tr = 0; while i < n && tr < n*6 { tr += 1; let s = g.r(shA+14,shB-14), sd: Float = g.f() < 0.5 ? 1 : -1; let d = g.r(d0,d1), v = (g.f() < 0.5 ? 1 : -1)*g.r(0.22,0.46); var ok = true; for u in stride(from: Float(-14),through: 14,by: 3.5) { let x = s+v*u; if !free(x,rvZ(x)+sd*d,0.3) || rv(x,1) && d < 9 { ok = false; break } }; if !ok { continue }; crowd.append((Int(g.f()*9.99),s,sd*d,v,g.f())); i += 1; if g.f() < 0.46 { crowd.append((Int(g.f()*9.99),s+g.r(-0.12,0.12),sd*(d+0.42),v,g.f())); i += 1 } } }
  walk(720,8.3,9.7); walk(460,cgV[0]-0.5,cgV[0]+1.3); walk(200,cgV[1]-0.5,cgV[1]+1.3); for q in 2..<6 { walk(130,cgV[q]-0.5,cgV[q]+1.3) } }
/// 人一步一步往前走：身子随步子轻轻起落、左右摇一点
/// 快切的那几格里，站在镜头路线上的人整格都不出场，免得从画面底边擦过去
func crowdAt(_ f: inout Fr,_ t: Float,_ S: Sht) { let cut = !wfOn && t >= flashA-1e-4 && t < flashB; let t0 = cut ? flashA+Float(flI(t))*flashD : 0; let e0 = cut ? flash(t0+0.001,S).p : V3(), e1 = cut ? flash(t0+flashD-0.004,S).p : V3(); let dd = V2(e1.x-e0.x,e1.z-e0.z)
  func inWay(_ s: Float,_ d: Float) -> Bool { let p = S.pt(s,rvZ(s)+d,0); let q = V2(p.x-e0.x,p.z-e0.z); let u = max(0,min(1,dot(q,dd)/max(1e-4,dot(dd,dd)))); return abs(p.y-e0.y) < 4 && length(q-dd*u) < 2.7 }
  for m in crowd { if cut { let xm = m.s+m.v*(t0+flashD/2-72); if inWay(xm,m.d) { hide(&f,"@pp\(m.k)",S.pt(xm,rvZ(xm)+m.d,0)); continue } }; let x = m.s+m.v*(t-72); let ph = t*abs(m.v)*17+m.h*6.28; let q = rvZ(x)+m.d; let A: M4 = S.at(x,q,0.015+0.018*abs(sin(ph)),rvYaw(x)+(m.v > 0 ? PI/2 : -PI/2)); f.add("@pp\(m.k)",vin(A*R4(0.035*sin(ph),V3(0,0,1)))) } }

nonisolated(unsafe) var farK: Float = 0
nonisolated(unsafe) var glo: [(s: Float,z: Float,h: Float,r: Float,c: V3)] = []
func gloBuild() { glo = []; func near(_ s: Float,_ z: Float) -> Float { var w: Float = 0; for h in his { w = max(w,1-length(V2(s-h.s,z-h.z))/20) }; return w }
  for sd in [Float(-1),1] { for (q,d) in ([Float(8.6)]+cgV).enumerated() { var s = shA+12+Float(q)*2.4, i = 0; while s < shB-10 { let z = rvZ(s)+sd*d; if abs(z) < shW-13 && !inMt(s,z,0.5) { let n = vn(V2(s*0.028+3,z*0.03+7)); let a = mix(V3(1.0,0.60,0.42),V3(1.0,0.48,0.46),ss(0.45,0.75,n)); let w = ss(0.0,0.6,near(s,z)); glo.append((s,z,2.6,q == 0 ? 0.8 : 1,mix(a,V3(0.92,0.78,0.42),w))) }; s += 7.2; i += 1 } } } }
/// 城山和高楼脚下的光：一圈往上打的暖灯；光雾从街上漫起来，越高越淡
nonisolated(unsafe) var glH: [(s: Float,z: Float,h: Float,r: Float,a: Float,c: V3)] = [], glL: [(s: Float,z: Float,h: Float,e: Float,c: V3)] = []
func gloHigh() { glH = []; glL = []; let pk = V3(1.0,0.46,0.42), am = V3(1.0,0.68,0.40), lime = V3(0.86,0.84,0.46)
  for (i,m) in mts.enumerated() { let n = 10; for k in 0..<n { let a = Float(k)/Float(n)*2*PI; let c = k%2 == 0 ? pk : am; glL.append((m.s+cos(a)*(m.a*1.09+3.4),m.z+sin(a)*(m.b*1.09+3.4),2.6,430,c)); if k%2 == 0 { glH.append((m.s+cos(a)*(m.a+5),m.z+sin(a)*(m.b+5),3.5,9,0.055,c)) } }
    var y: Float = 0; for (k,q) in m.lv.enumerated().dropLast() { y += Float(q)*5; let r0 = Float(k+1)*m.st-1.6; for j in 0..<7 { let a = (Float(j)+0.5*Float(k%2)+hash2(i,k))/7*2*PI; glL.append((m.s+cos(a)*(m.a-r0+0.6),m.z+sin(a)*(m.b-r0+0.6),y+2.2,190,mix(am,pk,Float(j%2)*0.6))); if j%2 == 0 { glH.append((m.s+cos(a)*(m.a-r0+2),m.z+sin(a)*(m.b-r0+2),y+2,6.5,0.040,mix(pk,V3(0.72,0.46,0.80),Float(k)*0.4))) } } } }
  for (i,h) in his.enumerated() { let c = i%3 == 0 ? lime : i%3 == 1 ? pk : am; for (dx,dz) in [(Float(5),Float(0)),(-5,0),(0,5),(0,-5)] { glL.append((h.s+dx,h.z+dz,3.4,360,mix(c,am,0.4))) }; for (y,a) in [(Float(3),Float(0.075)),(9,0.052),(16,0.030)] { glH.append((h.s,h.z,y,10,a,c)) } } }
func gloAt(_ f: inout Fr,_ t: Float,_ S: Sht) { let c = f.cam; let on = 1-0.75*ss(65.0,65.9,t)*(1-ss(67.8,69.0,t)); let far = max(farK,ss(75.9,77.2,t)*(1-ss(83.5,85.2,t))); var v: [Ins] = []; for (i,g) in glo.enumerated() { f.lamps.append(lmp(S.pt(g.s,g.z,g.h),0.9,g.c,(300+260*far)*g.r)); for q in 0..<2 { let h = hash2(i,q+5); let R: Float = q == 0 ? 5.2 : 8.5; let p = S.pt(g.s+(q == 0 ? 0 : 3.6),g.z+(h-0.5)*2,q == 0 ? 1.6 : 3.6); let d = length(p-c.p); let a = (q == 0 ? 0.050 : 0.032)*(1+0.8*far)*g.r*on*ss(5,20,d); if a < 0.002 { continue }; v.append(Ins(T4(p)*S4(V3(R*1.5,R*0.9,1)),g.c,a,k: 21,y: h*40,z: 1)) } }; for (i,g) in glH.enumerated() { let p = S.pt(g.s,g.z,g.h); let d = length(p-c.p); let a = g.a*on*ss(8,30,d); if a > 0.002 { v.append(Ins(T4(p)*S4(V3(g.r*1.5,g.r*0.95,1)),g.c,a,k: 21,y: Float(i)*1.7,z: 1)) } }; for g in glL { f.lamps.append(lmp(S.pt(g.s,g.z,g.h),1.1,g.c,g.e)) }; if !v.isEmpty { f.tra.append(("puff+",v)) } }
