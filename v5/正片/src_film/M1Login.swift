import Foundation
import simd
// ───────── 开场这条线的粗样：流星 → 砸中电线杆竹，电线流起彩光 → 光钻进地里，笋破土 → 登录鸟居 ─────────
func logKit() {
  vP("@lgw",V3(-0.05,-0.05,0),V3(0.05,0.05,1),0,0.025) { p in max(abs(p.x),abs(p.y)) < 0.036 ? vx(V3(1,1,1),2) : 0 }
  // 登录鸟居：两根略往里收的朱柱，黑脚，反翘的笠木，中间一块额束
  vP("@lg_t",V3(-10,-1.2,-1.4),V3(10,15.4,1.4),3) { p in let ax = abs(p.x), y = p.y, z = p.z
    let up = 0.0105*ax*ax
    if y > 12.75+up && y < 14.35+up && ax < 9.1+0.35*(y-12.75-up) { let q = y-12.75-up; if q > 0.92 { return abs(z) < 0.98-0.55*(q-0.92) ? vx(V3(0.060,0.055,0.075)*(0.8+0.4*vn3(V3(p.x*0.6,y*3,z*3)))) : 0 }; if q > 0.42 { return abs(z) < 0.72 ? wood(p,V3(0.62,0.085,0.050),0) : 0 }; return abs(z) < 0.58 && ax < 8.5 ? wood(p,V3(0.52,0.070,0.045),0) : 0 }
    if y > 9.35 && y < 10.35 && ax < 7.35 && abs(z) < 0.34 { return ax > 7.18 ? vx(mGold,4) : wood(p,V3(0.60,0.080,0.050),0) }
    if y >= 10.35 && y <= 12.8 && ax < 0.62 && abs(z) < 0.30 { return abs(z) > 0.24 && ax < 0.50 && y > 10.6 && y < 12.5 ? vx(V3(0.050,0.060,0.10)) : vx(ax > 0.50 ? mGold : V3(0.56,0.075,0.05),ax > 0.50 ? 4 : 0) }
    let cx: Float = 4.95-0.022*y; let r = length(V2(ax-cx,z)); if y < 12.9 { let R: Float = y < 1.9 ? 0.86 : 0.70-0.006*y; if r < R { return y < 1.9 ? (y > 1.74 ? vx(mGold,4) : vx(V3(0.035,0.035,0.048))) : wood(p,V3(0.60,0.078,0.048),1) }; if y > 12.35 && r < 0.95 { return vx(V3(0.05,0.05,0.07)) } }
    // 贯两侧的楔子
    if abs(y-9.85) < 0.72 && abs(ax-cx) < 0.26 && abs(z) < 0.86 && abs(z) > 0.3 { return wood(p,V3(0.45,0.06,0.04),2) }
    return 0 }
  vP("@lgb",V3(-0.5,-0.5,-0.5),V3(0.5,0.5,0.5),0,0.125) { p in length(p) < 0.42+0.16*vn3(p*3) ? vx(V3(0.16,0.12,0.09)*(0.7+0.5*vn3(p*5))) : 0 }
  // 裂开的地：几块翘起来的路面，断口里透光
  for k in 0..<9 { let a = Float(k)/9*2*PI; vP("@lgc\(k)",V3(-1.6,-0.30,-1.1),V3(1.6,0.10,1.1),0,0.05) { p in let w: Float = 0.42+0.36*(p.x+1.5)/3+0.10*vn(V2(p.x*2.2+a,3)); if p.x < -1.5+0.18*vn(V2(p.z*3,a)) || p.x > 1.35+0.2*vn(V2(p.z*2.4,a+5)) || abs(p.z) > w || p.y > 0 { return 0 }; if p.y < -0.14-0.10*vn(V2(p.x*3,p.z*3+a)) { return 0 }; let n = hash2(Int(floor(p.x/0.05))+900,Int(floor(p.z/0.05))+800+k*7); return p.y > -0.05 ? vx(V3(0.075,0.078,0.092)*(0.7+0.6*n)) : vx(V3(0.17,0.12,0.085)*(0.6+0.7*n)) } } }
func openBuild() { lvCap = 1; holoKit(); demoGlyph(); foldKit(); poleKit(); k5Kit(); logKit(); sacKit() }
func glyBill(_ f: inout Fr,_ i: Int,_ p: V3,_ z: Float,_ c: V3,_ g: Float) { let ok = glyKeys; let F = normalize(f.cam.p-p), R = normalize(cross(V3(0,1,0),F)), U = cross(F,R); f.add("@g\(ok[i%ok.count])",vin(M4(V4(R*z,0),V4(U*z,0),V4(F*z,0),V4(p,1)),c,g)) }
nonisolated(unsafe) var glyKeys: [Int] = []
/// 一道光：从 a 到 b，宽 w
func ray(_ v: inout [Ins],_ a: V3,_ b: V3,_ w: Float,_ c: V3,_ k: Float,_ wd: Float = 1,_ s: Float = 0) { let d = b-a; v.append(Ins(M4(V4(w,0,0,0),V4(d,0),V4(0,0,w,0),V4(a,1)),c,k,k: 27,y: wd,z: s)) }
func puf(_ v: inout [Ins],_ p: V3,_ r: Float,_ c: V3,_ k: Float,_ s: Float) { v.append(Ins(T4(p)*S4(V3(r,r,1)),c,k,k: 21,y: s,z: 1)) }
func glowWire(_ f: inout Fr,_ t: Float,_ a: V3,_ b: V3,_ sag: Float,_ h: Float,_ hit: Float) { let N = 26; func P(_ u: Float) -> V3 { mix(a,b,u)-V3(0,sag*4*u*(1-u),0)+V3(0,0.10*sin(u*17-t*9+h*8)*hit,0) }; for i in 0..<N { let u = Float(i)/Float(N); let p = P(u), q = P(Float(i+1)/Float(N)); let d = q-p, L = length(d), fw = d/L; let r = normalize(cross(V3(0,1,0),fw)), w = cross(fw,r); let c = mix(V3(0.75,1,1),hueC(u*0.55+h*0.23+0.52),ss(0,0.25,u)); f.add("@lgw",vin(M4(V4(r,0),V4(w,0),V4(fw*L,0),V4(p,1)),c,(1.5*exp(-u*0.8)+0.25)*hit)) }; for i in 0..<12 { let u = fr1(Float(i)/12+t*0.3+h); glyBill(&f,i*5+Int(h*40),P(u)+V3(0,0.13,0),0.21,hueC(u*0.55+h*0.23+0.52),1.1*hit) } }
/// 折线闪电：细的实心光条
func bolt(_ f: inout Fr,_ a: V3,_ b: V3,_ sd: Int,_ c: V3,_ g: Float,_ w: Float = 1) { let N = 9; var p = a; for i in 1...N { let u = Float(i)/Float(N); let j = V3(hash2(sd,i*3)-0.5,hash2(sd,i*3+1)-0.5,hash2(sd,i*3+2)-0.5)*length(b-a)*0.30*sin(PI*u); let q = mix(a,b,u)+j; let d = q-p, L = length(d), fw = d/L; let r = normalize(cross(abs(fw.y) > 0.9 ? V3(1,0,0) : V3(0,1,0),fw)), k = cross(fw,r); f.add("@lgw",vin(M4(V4(r*w,0),V4(k*w,0),V4(fw*L,0),V4(p,1)),c,g)); p = q } }
/// 火球：白芯、粉白的身、黄橙的边，尾巴往绿和青里散
func fireball(_ f: inout Fr,_ v: inout [Ins],_ P: V3,_ D: V3,_ R: Float,_ t: Float,_ g: Float) { let B = -D; let sx = normalize(cross(B,V3(0,1,0))), sy = cross(sx,B)
  puf(&v,P,R*3.4,V3(0.20,0.46,1.0),0.10*g,3); puf(&v,P+B*R*0.3,R*1.55,V3(1.0,0.42,0.22),0.34*g,1); puf(&v,P+B*R*0.15,R*1.16,V3(1.0,0.82,0.40),0.62*g,2); puf(&v,P,R*0.86,V3(1.0,0.93,0.98),1.5*g,4); puf(&v,P,R*0.5,V3(1,1,1),2.2*g,5)
  for i in 0..<64 { let u = pow((Float(i)+0.5)/64,1.25); let h = hash2(i,71), h2 = hash2(i,72); let a = h*2*PI+u*3; let rr = R*(0.72+0.35*u)*h2; let p = P+B*(R*0.4+u*R*15)+(sx*cos(a)+sy*sin(a))*rr; let edge = h2; let c = u < 0.22 ? mix(V3(1,0.94,0.88),V3(1,0.80,0.36),edge) : mix(mix(V3(1.0,0.70,0.86),V3(1.0,0.84,0.40),h),mix(V3(0.44,1.0,0.50),V3(0.24,0.80,1.0),h),ss(0.25,0.95,edge*0.6+u*0.6)); puf(&v,p,R*(0.95-0.62*u)*(0.6+0.6*h),c,(0.40*(1-u)+0.05)*g,Float(i)) }
  for i in 0..<240 { let h = hash2(i,81), h2 = hash2(i,82), h3 = hash2(i,83); let u = fr1(h+t*0.7); let a = h2*2*PI; let r = R*(0.75+1.9*u*h3); let p = P+B*(u*R*14)+(sx*cos(a)+sy*sin(a))*r-V3(0,2.0*u*u,0); glyBill(&f,i,p,max(0.0005,R*0.11*(0.6+0.8*h3)*(1-0.5*u)*min(1,g*2.2)),hueC(0.06+u*0.55+0.1*h3),1.5*(1-u)*min(1,g*1.6)) } }
/// 光丝：一串点连成一条没有接缝的光。w 半宽，a 明暗，c 颜色，都是沿线 0…1 的函数。细过一个半像素就按比例变暗，不闪
func silk(_ f: Fr,_ v: inout [Ins],_ P: [V3],_ w: (Float) -> Float,_ a: (Float) -> Float,_ c: (Float) -> V3,_ wh: Float = 0.45,_ off: Float = 0) { let n = P.count; if n < 2 { return }; let px = 2*tan(f.cam.fov*PI/360)/1080
  func tg(_ i: Int) -> V3 { let d = P[min(n-1,i+1)]-P[max(0,i-1)]; let l = length(d); return l < 1e-6 ? V3(0,1,0) : d/l }
  func at(_ i: Int) -> (Float,Float) { let u = Float(i)/Float(n-1); let w0 = max(1e-4,w(u)); let m = length(P[i]-f.cam.p)*px*3.2; let k = max(w0,m); return (k,a(u)*min(1,w0/k)) }
  var A = at(0), T = tg(0); for i in 0..<n-1 { let B = at(i+1), t1 = tg(i+1); if A.1 > 0.002 || B.1 > 0.002 { var q = Ins(M4(V4(T,0),V4(P[i+1]-P[i],0),V4(t1,0),V4(P[i]+(off > 0 ? normalize(f.cam.p-P[i])*off : .zero),1)),c((Float(i)+0.5)/Float(n-1)),1,k: 19,y: A.0,z: B.0); q.ext = V4(A.1,B.1,wh,0); v.append(q) }; A = B; T = t1 } }
func flowN(_ p: V3) -> V3 { V3(vn3(p)-0.5,vn3(p+V3(17.3,5.1,2.9))-0.5,vn3(p+V3(4.7,31.2,11.8))-0.5)*2 }
func eoK(_ x: Float,_ k: Float) -> Float { 1-pow(1-min(1,max(0,x)),k) }
let skHit: Float = 1.30
/// 流星砸中电线杆竹。t 是这一段自己的秒数，skHit 那一刻砸中
func strikeAt(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); f.t = t+3; glyKeys = glyP.keys.sorted(); (f.vs,f.vm) = ruler(0,CS,[]); let O = plO; func Q(_ x: Float,_ y: Float,_ z: Float) -> V3 { O+V3(x,y,z) }; var v: [Ins] = []; let s = t-skHit; let sp = max(0,s); let T = Q(0,11.25,0), B = normalize(V3(17,25,-15))
  let cu = ss(0.2,3.6,t); let lk = ss(0.35,1.9,t); f.cam = Cam(mix(Q(3.4,1.05,16.6),Q(1.3,1.35,13.0),cu),mix(Q(6.2,16.5,-2),Q(0.2,7.1,0),lk),mix(62,58,cu)); if let c = skCam { f.cam = c }
  for x in -4..<5 { for z in -7..<3 { let c = Q(Float(x)*8,0,Float(z)*8); f.add("@pla\(z == 0 ? 1 : abs(x*3+z*5)%3 == 1 ? 0 : 2)",vin(T4(c))) } }
  // 砸中以后的亮度：两帧亮起来，慢慢退下去，留一口气
  let E = s < 0 ? 0 : ss(0,0.05,s)*(exp(-s/0.42)+0.30*exp(-s/2.6)); let V0: Float = 17
  // 每根杆子等光沿着线跑到了才亮
  let L1 = length(plN[0].0), L2 = length(plN[1].0); let arr = [L1,L2,L1+length(plN[2].0-plN[0].0),L2+length(plN[3].0-plN[1].0),L1+length(plN[4].0-plN[0].0)].map { $0/V0 }
  poleAt(&f,f.t,O,0.6,false,0.05,0.22+(s > 0 ? 0.55*ss(0,0.5,s)+0.9*E : 0)); for (i,(p,h)) in plN.enumerated() { let a = i < 5 ? arr[i] : length(p)/V0+0.35+0.3*h; let q = s-a; poleAt(&f,f.t,O+p,h*4,false,h,0.20+0.52*ss(0,0.55,q)+(q > 0 ? 0.5*ss(0,0.12,q)*exp(-q/0.5) : 0)) }
  func ins(_ p: V3,_ w: Float,_ z: Float,_ y: Float) -> V3 { p+(YR(w)*V4(0.42,y+0.45,z,1)).xyz3 }
  for (n,(a,b,wa,wb)) in [(0,1,Float(0.6),Float(1.4)),(0,2,0.6,2.4),(1,3,1.4,3.2),(2,4,2.4,0.6),(1,5,1.4,2.0)].enumerated() { let A = a == 0 ? O : O+plN[a-1].0, C = O+plN[b-1].0; let t0 = a == 0 ? 0 : arr[a-1]; for (k,z) in [Float(-1.22),-0.55,0.55,1.22].enumerated() { let y: Float = k < 2 ? 8.95 : 9.75; let pa = ins(A,wa,z,y), pb = ins(C,wb,z,y); let L = length(pb-pa), sag = 0.8+0.15*Float(k); let x = (s-t0-0.03*Float(k))*V0; let N = 40
      // 波从砸中的那头推过去：线先轻轻抬一下，再慢慢静下来
      func P(_ u: Float) -> V3 { let d = x-u*L; let lift = d > 0 ? 0.22*ss(0,1.6,d)*exp(-d/9)*sin(d*0.85) : 0; return mix(pa,pb,u)+V3(0,-sag*4*u*(1-u)+lift*sin(PI*u),0) }
      let ps = (0...N).map { P(Float($0)/Float(N)) }; for i in 0..<N { let d = ps[i+1]-ps[i], l = length(d), fw = d/l; let r = normalize(cross(V3(0,1,0),fw)), w = cross(fw,r); f.add("@plw",vin(M4(V4(r,0),V4(w,0),V4(fw*l,0),V4(ps[i],1)))) }
      if x > 0 { silk(f,&v,ps,{ u in 0.17+0.20*exp(-pow((x-u*L)/1.6,2)) },{ u in let d = x-u*L; return d < 0 ? 0 : ss(0,0.7,d)*(0.30+0.10*sin(u*L*0.7-t*5.2+Float(k))+2.4*exp(-d/2.2)+0.5*exp(-d/9)) },{ u in hueC(u*0.42+Float(k)*0.085+Float(n)*0.21-t*0.16+0.45) },0.25,0.16) } } }
  // ── 砸中之前：流星 ──
  if s < 0.7 { let P = T+B*max(0,-s*62); let k = ss(0,0.3,t)*(s > 0 ? exp(-s/0.13)*(1-ss(0.45,0.7,s)) : 1); fireball(&f,&v,P,-B,1.9,t,k); f.lamps.append(lmp(P-B*min(7,max(0,-s*30)+0.5)+V3(0,0.6,0),1.2,V3(1.0,0.80,0.66),1700*k)) }
  // 尾迹：七缕绞在一起，钉在天上不动。流星砸中以后头停住，后面的光继续往杆子里流，从远端往回收
  do { let d0 = max(0,-s*62), eat = 62*0.50*sp; let k = ss(0,0.3,t); let sx = normalize(cross(B,V3(0,1,0))), sy = cross(sx,B); for j in 0..<7 { let ph = Float(j)*0.9; let pts = (0...70).map { i -> V3 in let u = Float(i)/70; let d = d0+0.2+u*50; let a = ph+d*0.115-t*0.7; let r = (0.30+0.35*vn(V2(d*0.10,ph*5))+1.7*u*u)*(1+0.55*sp)*ss(0,0.05,u+0.012*Float(j%2)); return T+B*d+(sx*cos(a)+sy*sin(a))*r }; silk(f,&v,pts,{ u in 0.62*(1-0.72*u)*exp(-sp*0.35) },{ u in let x = (u*50+eat)/50; return x > 1 ? 0 : k*1.25*pow(1-x,1.4)*exp(-sp*0.55) },{ u in mix(V3(1.0,0.90,0.76),hueC(Float(j)*0.143+u*0.25+0.08),ss(0.02,0.30,u+0.35*sp)) },0.40) } }
  if s >= 0 {
    // 光绸：六缕绕着杆子流到地面，再贴着湿地滑开
    let fr = eoK(s/0.62,2.4); for j in 0..<6 { let ph = Float(j)/6*2*PI; let hu = Float(j)*0.155; let wn = 1.15+0.5*hash2(j,141); let N = 84; let gl: Float = 0.70
      let pts = (0...N).map { i -> V3 in let u = Float(i)/Float(N); if u < gl { let h = u/gl; let y = 11.2*(1-h)+0.05; let a = ph+h*2*PI*wn+t*0.9; let r = plRad(y)+0.13+0.62*sin(PI*min(1,h*1.02))*pow(vn(V2(h*2.6-t*1.0,ph*3)),1.4)+0.10*h; return Q(r*cos(a),y,r*sin(a)) }; let g = (u-gl)/(1-gl); let a = ph+2*PI*wn+t*0.9*(1-g)+0.9*g*(vn(V2(g*2+ph,t*0.5))-0.2); let r = plRad(0)+0.23+6.5*g; return Q(r*cos(a),0.05+0.05*(1-g),r*sin(a)) }
      let life = 0.75*exp(-s/1.7)+1.4*exp(-s/0.35); silk(f,&v,pts,{ u in (u < gl ? 0.29 : 0.29*(1-(u-gl)/(1-gl))+0.02)*(0.75+0.5*vn(V2(u*6-t*1.6,ph))) },{ u in life*ss(0,0.10,fr*1.08-u)*(0.55+0.45*sin(u*19-t*8.5+ph*2))*(1-ss(0.86,1,u)) },{ u in mix(V3(0.80,0.97,1),hueC(hu+u*0.30-t*0.12),0.55+0.45*ss(0,0.35,s+u*0.4)) },0.35) }
    // 冠上甩出去的细丝：长出去，打个弯，从根上开始散
    for j in 0..<11 { let h = hash2(j,151), h2 = hash2(j,152), h3 = hash2(j,153); let a = Float(j)*2.399+0.6, el = 0.95*h-0.22; let d = V3(cos(a)*cos(el),sin(el),sin(a)*cos(el)); let L = 3.2+4.6*h2; let g = eoK((s-0.03*h3)/0.55,2.6); let sd = V3(h*9,h2*7,h3*8); let side = normalize(cross(d,V3(0.2,1,0.1)))
      let pts = (0...44).map { i -> V3 in let u = Float(i)/44; let q = u*g; return T+V3(0,-0.35,0)+d*(L*q)+side*(1.5*sin(q*3.4+h*6)*q)+flowN(sd+V3(q*1.5,t*0.45,0))*(1.7*q*q)-V3(0,1.1*q*q,0) }
      silk(f,&v,pts,{ u in 0.25*(1-u)*(1-u*0.4)+0.010 },{ u in (1.7*exp(-s/0.38)+0.42*exp(-s/1.2))*ss(0,0.05,s)*(1-u*0.55)*ss(0,0.22,u-1.25*ss(0.5,2.2,s)+0.22)*(0.75+0.25*sin(u*11-t*7+h*9)) },{ u in mix(V3(0.84,0.97,1),hueC(h3+u*0.22),0.45+0.55*ss(0.0,0.4,u+s*0.5)) },0.35) }
    puf(&v,T,8.5,V3(0.16,0.62,0.92),0.16*E,3); puf(&v,T,3.2,V3(0.66,0.95,1.0),0.62*E,4); puf(&v,T,1.3,V3(1,1,1),1.7*E,5); puf(&v,Q(0,0.4,0),3.4,V3(0.42,0.86,1.0),0.20*E*ss(0.18,0.5,s)*1.6,6)
    // 地上一圈推开的光
    for j in 0..<2 { let q = s-0.34-0.26*Float(j); if q > 0 && q < 1.8 { let R = 0.8+7.5*eoK(q/1.8,2.2); silk(f,&v,(0...96).map { i in let a = Float(i)/96*2*PI; return Q(R*cos(a),0.05,R*sin(a)) },{ _ in 0.16 },{ u in 0.55*(1-Float(j)*0.4)*pow(1-q/1.8,1.8)*ss(0,0.08,q)*(0.6+0.4*sin(u*4*PI+t*1.5)) },{ u in mix(V3(0.7,0.95,1),hueC(u+t*0.1),0.55) }) } }
    // 小字的火星：甩出去、被空气拖住、往下飘
    for k in 0..<150 { let h = hash2(k,93), h2 = hash2(k,94), h3 = hash2(k,95), h4 = hash2(k,96); let a = h2*2*PI, el = (h3-0.22)*2.1; let d = V3(cos(a)*cos(el),sin(el),sin(a)*cos(el)); let v0 = 7+13*h; let q = max(0,s-0.10*h4); let dg: Float = 1.9; let p = T+d*(v0/dg*(1-exp(-dg*q)))-V3(0,0.75*(q-(1-exp(-dg*q))/dg),0)*2.4+flowN(V3(h*8,t*0.5,h2*9))*0.35*q; let lf = 0.8+2.0*h4; let al = ss(0,0.06,q)*(1-ss(lf*0.45,lf,q)); glyBill(&f,k,p,max(0.0005,0.13*(0.55+0.6*h3)*al),hueC(h*0.75+0.35),0.45+1.3*exp(-q*1.8)) }
    f.lamps.append(lmp(T+V3(0,1.2,1.8),0.8,V3(0.55,0.90,1.0),2700*E+60)); f.lamps.append(lmp(Q(0,1.1,1.6),0.3,V3(0.60,0.90,1.0),120*E*ss(0.12,0.4,s)+6)); for k in 0..<5 { let a = Float(k)*1.25+t*0.9; let r = plRad(1)+0.75; let y = 10-Float(k)*2.1; f.lamps.append(lmp(Q(r*cos(a),y,r*sin(a)),0.18,mix(V3(0.7,0.96,1),hueC(Float(k)*0.2),0.6),75*E*ss(0,0.2,s-Float(k)*0.09)+5)) } }
  f.tra.append(("puff+",v)); f.focus = length(f.cam.p-Q(0,7,0)); f.ap = apPx(1.4,f.focus,f.cam.fov); f.moon = V4(normalize(V3(0.32,0.42,-0.85)),0.0001); f.key = normalize(V3(0.32,0.55,-0.75)); f.keyc = V3(0.50,0.72,1.0); f.top = V3(0.0040,0.020,0.048); f.hor = V3(0.016,0.060,0.105); f.fog = V4(0.018,0.10,8,0); e.range = 26; e.cell = 2.2; e.wet = V4(1.7,0,0,0); e.keyK = 1.1; openEnv(&f,&e); return (f,e) }
func openEnv(_ f: inout Fr,_ e: inout Env) { f.near = 0.05; f.stars = 2; f.misc = V4(1.10,0.42,1,0); e.soft = 0.03; e.cast = 1.8; e.bloom = 0.080; e.vig = 0.5; e.fmin = 0.3; e.band = V4(0.21,0.118,0.105,0.050); e.bandA = 1.8; e.cine = 1; e.ray = V4(0.5,1,0.82,0.76); e.shut = 0.28 }
