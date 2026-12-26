import Foundation
import simd
// 金阁前的老黑松：曲干、露根、树瘤；树皮是龟甲状的厚片，片与片之间是几颗方块深的裂缝。
// 主干和枝条一个部件（粗一点的方块），松针另一个部件（更细的方块）。
func spline(_ P: [V3], _ n: Int) -> [V3] { (0...n).map { i in let x = Float(i)/Float(n)*Float(P.count-1); let k = min(P.count-2,Int(x)), f = x-Float(k); let a = P[max(0,k-1)], b = P[k], c = P[k+1], d = P[min(P.count-1,k+2)]
  let q0 = b*2, q1 = (c-a)*f, q2 = (a*2-b*5+c*4-d)*(f*f), q3 = (b*3-a-c*3+d)*(f*f*f); return (q0+q1+q2+q3)*0.5 } }
func lp(_ a: V3,_ b: V3,_ t: Float) -> V3 { a+(b-a)*t }
/// 龟甲：u 绕一圈 nc 片，v 沿长度；返回（离裂缝的距离，这一片的随机数）
func plate(_ u: Float, _ v: Float, _ nc: Int, _ sd: Int) -> (Float, Float) { let i0 = Int(floor(u)), j0 = Int(floor(v)); var f1: Float = 9, f2: Float = 9, id: Float = 0
  for j in j0-1...j0+1 { for i in i0-1...i0+1 { let w = ((i%nc)+nc)%nc; let x = Float(i)+0.5+(hh(w,j,sd)-0.5)*0.76+(j&1 == 0 ? 0.25 : -0.25), y = Float(j)+0.5+(hh(w,j,sd+7)-0.5)*0.72; let d = hypot(x-u,y-v); if d < f1 { f2 = f1; f1 = d; id = hh(w,j,sd+13) } else if d < f2 { f2 = d } } }; return (f2-f1,id) }
/// 带树皮的管子。r：半径随 t；knots：(t, 角度, 大小, 鼓起)，负数是疤洞
func barkTube(_ m: Mesh, _ P: [V3], _ r: (Float) -> Float, nc: Int, sd: Int, res: Float, amp: Float = 0.17, flute: Float = 0, twist: Float = 0.5, knots: [(Float,Float,Float,Float)] = []) {
  var len: Float = 0; let c0 = spline(P,64); for i in 1..<c0.count { len += length(c0[i]-c0[i-1]) }; let n = max(6,Int(len/res)); let C = spline(P,n); let rm = (0...20).map { r(Float($0)/20) }.max()!; let K = max(8,Int(2 * .pi*rm*1.15/res))
  var A = normalize(cross(C[1]-C[0],V3(0.31,0.2,1))), V: Float = 0, S: Float = 0; var ring: [[(V3,Float,Float)]] = []
  for i in 0...n { let t = Float(i)/Float(n); let d = normalize(C[min(n,i+1)]-C[max(0,i-1)]); A = normalize(A-d*dot(A,d)); let B = cross(d,A); let R = r(t); let ds = i > 0 ? length(C[i]-C[i-1]) : 0; S += ds; V += ds/(2 * .pi*max(R,0.02)/Float(nc)*3.1)
    ring.append((0..<K).map { k in let a = Float(k)/Float(K)*2 * .pi; var q = 1+0.09*sin(a*2+S*1.7+Float(sd))+0.06*sin(a*3-S*2.6); q += flute*exp(-S/(rm*1.5))*(0.5+0.5*cos(a*5+0.6)); var add: Float = 0
      for (kt,ka,ks,kh) in knots { var da = abs(a-ka); da = min(da,2 * .pi-da); let e = hypot(da*R,(t-kt)*len)/ks; if e < 2.2 { add += kh*ks*(kh > 0 ? exp(-e*e*1.5)*(1+0.10*sin(e*15)) : (exp(-e*e*3.2)-1.25*exp(-pow(e-0.95,2)*7))) } }
      let u = (a/(2 * .pi)+S*twist*0.10)*Float(nc)+0.35*vn(S*3.1+Float(sd),a.isNaN ? 0 : sin(a)*2), v = V+0.30*vn(cos(a)*2.3+Float(sd),S*4); let (e,id) = plate(u,v,nc,sd); let (e2,_) = plate(u*2.6+3,v*2.2+5,nc*3,sd+31); let cw = 0.10+0.20*vn(u*0.8+3,v*0.6+Float(sd)); let h = ss(0.02,cw,e+0.10*(vn(u*3.1,v*5.3)-0.5)); let fl = floor(vn(u*1.7+id*30,v*2.6)*3.4)/3; let up = h*(0.42+0.50*id+0.34*fl)-0.22*(1-ss(0.02,0.14,e2))*h
      return (C[i]+(A*cos(a)+B*sin(a))*(R*q+add+min(R*amp,0.080)*(up-0.55)),0.10+h*(0.34+0.34*fl+0.22*ss(0.02,0.14,e2)),id) }) }
  for i in 0..<n { for k in 0..<K { let k2 = (k+1)%K; let a = ring[i][k], b = ring[i][k2], c = ring[i+1][k2], d = ring[i+1][k]; let nn = normalize(cross(b.0-a.0,d.0-a.0)); let o = dot(nn,(a.0+c.0)*0.5-C[i]) < 0 ? -nn : nn; if nn.x.isNaN { continue }; let uv = V2(100+a.2*40,min(0.999,(a.1+b.1+c.1+d.1)*0.25)); let q = [a.0,b.0,c.0,d.0].map { m.vert($0,o,uv) }; m.tri(q[0],q[1],q[2],.bark); m.tri(q[0],q[2],q[3],.bark) } } }
/// 返回（树干和枝，松针）；gy：该处礁石的高度（相对树根）
func oldPine(_ sd: Int, _ h: Float, _ gy: (Float,Float) -> Float) -> (Mesh, Mesh) { var g = RNG(sd); let T = Mesh(), N = Mesh(); func H(_ x: Float,_ y: Float,_ z: Float) -> V3 { V3(x,y,z)*h }
  let tp = [H(-0.035,-0.06,0),H(0.030,0.070,0.018),H(0.135,0.185,0.030),H(0.165,0.310,0.000),H(0.095,0.425,-0.030),H(0.105,0.545,-0.010),H(0.215,0.650,0.030),H(0.300,0.745,0.020),H(0.265,0.850,0.000),H(0.300,0.925,0.000)]
  func tr(_ t: Float) -> Float { h*(0.0105+0.041*pow(1-t,1.15)+0.034*exp(-t*13)) }; let tpts = spline(tp,200); func at(_ t: Float) -> V3 { tpts[min(200,Int(t*200))] }
  barkTube(T,tp,tr,nc: 17,sd: sd,res: 0.012,flute: 0.34,knots: [(0.24,1.2,0.20,0.62),(0.41,4.4,0.17,0.55),(0.335,2.2,0.13,-0.42),(0.15,5.2,0.16,0.50),(0.56,1.0,0.13,0.55),(0.68,3.4,0.10,0.55)])
  // 露根：贴着石头爬，越走越细，末端钻进石缝
  for k in 0..<11 { let a = Float(k)*0.571+g.r(-0.20,0.20); let fr = max(0,sin(a)); let L = h*g.r(0.13,0.23)*(1+0.55*fr); var p: [V3] = [H(-0.012,0.052,0.006)+V3(cos(a),0,sin(a))*h*0.030]; var b = a; for i in 1...6 { let f = Float(i)/6; b += g.r(-0.36,0.36); let q = V3(cos(a),0,sin(a))*h*0.045*(1-f)+V3(cos((a+b)/2),0,sin((a+b)/2))*(h*0.045+L*f); let y = gy(q.x,q.z); p.append(V3(q.x,max(-h*0.10,min(h*0.05,y))+h*((0.020+0.012*fr)*(1-f)-0.030*f*f)+g.r(-0.015,0.012),q.z)) }
    let r0 = h*g.r(0.017,0.026); barkTube(T,p,{ r0*(1-0.80*$0)+0.012 },nc: 6,sd: sd+k*5+50,res: 0.015,amp: 0.20) }
  /// 一片云：若干小圆丘，丘上插满松针束；下面看得见细枝
  func tuft(_ p: V3,_ out: V3,_ L: Float) { let id = 100+g.f()*40; let e1 = normalize(cross(out,V3(0.3,0.1,1))), e2 = cross(out,e1); let nn = 9; for q in 0..<nn { let b = Float(q)*2.399+g.r(-0.3,0.3), c = 0.10+0.92*sqrt((Float(q)+0.5)/Float(nn)); let d = normalize(out*cos(c)+(e1*cos(b)+e2*sin(b))*sin(c)); let l = L*g.r(0.82,1.12); let s = normalize(cross(d,V3(0.2,1,0.3)))*0.0022; let i = [N.vert(p-s,out,V2(id,0)),N.vert(p+s,out,V2(id,0)),N.vert(p+d*l,out,V2(id,1))]; N.tri(i[0],i[1],i[2],.willow) }
    if g.f() < 0.12 { let i = [N.vert(p-e1*0.004,out,V2(160,0)),N.vert(p+e1*0.004,out,V2(160,0)),N.vert(p+out*L*0.55,out,V2(160,1))]; N.tri(i[0],i[1],i[2],.willow) } }
  func cloud(_ c: V3,_ r: Float,_ from: V3) { let lobes = 7+Int(r/h*16); for k in 0..<lobes { let a = Float(k)*2.399+g.r(-0.3,0.3), q = k == 0 ? 0 : r*(0.42+0.20*Float(k%3)); let lr = r*(k == 0 ? 0.56 : g.r(0.36,0.52)); let lc = c+V3(cos(a)*q,(k == 0 ? 0.10 : -0.05*Float(k%3))*r+g.r(-0.03,0.03)*r,sin(a)*q*0.86)
      let j = lp(from,lc,0.45)-V3(0,r*0.10,0)+V3(g.r(-1,1),0,g.r(-1,1))*r*0.07; T.limb(spline([from,j,lc-V3(0,lr*0.16,0)],7),r*0.034,r*0.014,.bark,seg: 8)
      let nT = Int(lr*lr*165)+16; for i in 0..<nT { let f = (Float(i)+0.5)/Float(nT), b = Float(i)*2.399+Float(k); let rr = sqrt(f)*lr; let y = lr*0.46*sqrt(max(0,1-f))+g.r(-0.012,0.012); let p = lc+V3(cos(b)*rr,y,sin(b)*rr); let o = normalize(V3(cos(b)*f*0.85,1.0-0.45*f,sin(b)*f*0.85)+V3(g.r(-0.14,0.14),0,g.r(-0.14,0.14))); tuft(p,o,g.r(0.105,0.140)); if i%11 == 0 { T.limb([lc-V3(0,lr*0.10,0),lp(lc,p,0.6)-V3(0,lr*0.08,0),p],0.013,0.007,.bark,seg: 5) } } } }
  // 枝：先平出，再沉一点，折两下才到云底
  func branch(_ t: Float,_ e: V3,_ r: Float,_ w: Float,_ more: [(V3,Float)] = []) { let p = at(t); let d = e-p; let sd2 = normalize(cross(d,V3(0,1,0))); let zz: Float = g.f() < 0.5 ? 1 : -1, k1 = g.r(0.13,0.24), k2 = g.r(0.36,0.52), k3 = g.r(0.62,0.80); let P = [p,p+d*k1+V3(0,h*g.r(-0.006,0.030),0)+sd2*(h*0.012*zz),p+d*k2+V3(0,h*g.r(-0.022,0.016),0)-sd2*(h*0.024*zz),p+d*k3+V3(0,h*g.r(-0.012,0.018),0)+sd2*(h*0.018*zz),e-V3(0,r*0.12,0)]; barkTube(T,P,{ h*w*(1-0.62*$0)+h*(0.004+w*0.55)*exp(-$0*13) },nc: 9,sd: sd+Int(t*900),res: 0.013,amp: 0.11,knots: [(0.30,1.5,h*w*0.8,0.5),(0.62,4.0,h*w*0.7,0.5)]); let S = spline(P,40); cloud(e,r,S[33]); for (c,q) in more { let j0 = S.indices.min { length(S[$0]-c) < length(S[$1]-c) }!; let jd = length(S[j0]-c); var ji = j0; while ji > 3 && length(S[ji]-S[j0]) < jd*0.95 { ji -= 1 }; let j = S[ji], ax = normalize(S[min(40,ji+2)]-S[max(0,ji-2)]); let L2 = length(c-j); barkTube(T,[j,j+ax*(L2*0.26)+(c-j)*0.10+V3(0,h*0.004,0),lp(j,c,0.62)+V3(0,-h*0.006,0),c-V3(0,q*0.12,0)],{ h*w*0.56*(1-0.55*$0)+h*w*0.42*exp(-$0*9) },nc: 7,sd: sd+Int(q*991),res: 0.013,amp: 0.11); cloud(c,q,lp(j,c,0.75)) } }
  branch(0.30,H(-0.40,0.385,0.050),h*0.165,0.0190,[(H(-0.17,0.405,0.105),h*0.105)])
  branch(0.365,H(0.560,0.395,0.090),h*0.138,0.0180,[(H(0.375,0.440,0.115),h*0.092),(H(0.675,0.368,0.080),h*0.088)])
  branch(0.50,H(-0.225,0.615,-0.030),h*0.152,0.0160,[(H(-0.050,0.655,-0.075),h*0.095)])
  branch(0.63,H(0.530,0.665,0.020),h*0.138,0.0150,[(H(0.690,0.625,0.050),h*0.092)])
  branch(0.76,H(0.050,0.815,-0.045),h*0.122,0.0125,[(H(0.165,0.870,0.050),h*0.085)]); branch(0.80,H(0.490,0.825,0.010),h*0.118,0.0120)
  branch(0.56,H(0.330,0.545,-0.150),h*0.120,0.0130); branch(0.43,H(-0.085,0.500,-0.170),h*0.110,0.0130)
  cloud(H(0.285,0.960,0.000),h*0.150,at(0.985)); for i in T.vtx.indices where T.vtx[i].u < 99 { T.vtx[i].u = 100+hh(Int(T.vtx[i].px*9),Int(T.vtx[i].pz*9),3)*40; T.vtx[i].v = 0.52 }; return (T,N) }
