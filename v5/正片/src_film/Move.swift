import Foundation
import simd
// ───────── 正片的动作底座：先有力，后有动。轨迹都是按重量、阻力、韧劲一步步算出来的，取的时候只查表 ─────────
/// 一条算好的轨迹：三个数一组，六十分之一秒一格
struct Trk { var t0: Float; var p: [V3]; let dt: Float = 1/60
  func at(_ t: Float) -> V3 { if p.isEmpty { return .zero }; let x = min(max((t-t0)/dt,0),Float(p.count)-1.001); if p.count < 2 { return p[0] }; let i = Int(x), f = x-Float(i); let a = p[max(0,i-1)], b = p[i], c = p[i+1], d = p[min(p.count-1,i+2)]; let f2 = f*f, f3 = f2*f; let e = b*2+(c-a)*f+(a*2-b*5+c*4-d)*f2+(b*3-a-c*3+d)*f3; return e*0.5 }
  func vel(_ t: Float) -> V3 { (at(t+0.02)-at(t-0.02))/0.04 } }
/// 一步步往前算。acc 给出此刻的加速度；lim 可以在每一步之后修正（落地、顶住）
func sim(_ t0: Float,_ t1: Float,_ x0: V3,_ v0: V3,_ acc: (Float,V3,V3) -> V3,_ lim: ((Float,inout V3,inout V3) -> Void)? = nil) -> Trk { var x = x0, v = v0; var o: [V3] = [x0]; let n = Int(ceil((t1-t0)*60)); let h: Float = 1/480; for i in 0..<n { for k in 0..<8 { let t = t0+(Float(i)+Float(k)/8)/60; v += acc(t,x,v)*h; x += v*h; lim?(t+h,&x,&v) }; o.append(x) }; return Trk(t0: t0,p: o) }
/// 会弯的东西：w 是自己晃一下的快慢（弧度每秒），z 是阻尼，f 是风给的力（换算成静止时会弯多少）
func bendy(_ t0: Float,_ t1: Float,_ w: Float,_ z: Float,_ f: (Float) -> V3) -> Trk { let a = f(t0); return sim(t0-3,t1,a,.zero) { t,x,v in (f(t)-x)*(w*w)-v*(2*z*w) } }
// ── 风 ──
/// 风是一阵一阵从上风头走过来的：同一阵风先碰到近处，再碰到远处。返回风速，单位随用的地方定
struct Wind { var d: V3; var c: Float; var L: Float; var sd: Float; var base: Float = 0.25, top: Float = 1
  func k(_ p: V3,_ t: Float) -> Float { let x = dot(p,d)-c*t; let s = dot(p,V3(-d.z,0,d.x)); let a = vn(V2(x/L+sd*17.3,s/(L*2.6)+sd*3.1)), b = vn(V2(x/(L*0.31)+sd*5.7,s/(L*0.8)+sd*9.3)), e = vn(V2(x/(L*0.11)+sd*2.9,s/(L*0.3)+p.y/(L*0.5)+sd)); return base+(top-base)*ss(0.34,0.78,a)*(0.72+0.56*b)+0.16*(e-0.5)*top }
  func v(_ p: V3,_ t: Float) -> V3 { let s = k(p,t); let q = vn(V2(t*0.7+sd,dot(p,d)/L*3+sd*4))-0.5; return d*s+V3(-d.z,0.35,d.x)*(q*0.5*s) } }
/// 一根竿：根不动，越往上弯得越多。b 是梢头偏出去的角度，m 是中段反着甩的那一下
func culmAt(_ B: M4,_ L: Float,_ n: Int,_ H: Float,_ b: V3,_ m: V3) -> [M4] { var o: [M4] = []; o.reserveCapacity(n); var p = V3.zero; for j in 0..<n { let u = (Float(j)+0.5)*L/H; let a = b*pow(u,1.35)+m*(sin(u*PI*1.5)*min(1,u*1.6)); let ax = V3(a.z,0,-a.x); let l = length(ax); let R = l > 1e-6 ? R4(l,ax/l) : matrix_identity_float4x4; o.append(B*T4(p)*R); let d = R*V4(0,1,0,0); p += V3(d.x,d.y,d.z)*L }; return o }
// ── 薄片落下来：叶子、箨片。风从哪边来、片子怎么斜，决定它滑出去还是翻过来 ──
struct Fly { var t0: Float; var p: [V3]; var q: [simd_quatf]
  func at(_ t: Float) -> M4 { let x = min(max((t-t0)*60,0),Float(p.count)-1.001); let i = Int(x), f = x-Float(i); let r = simd_slerp(q[i],q[i+1],f); return T4(mix(p[i],p[i+1],f))*M4(r) }
  func pos(_ t: Float) -> V3 { let x = min(max((t-t0)*60,0),Float(p.count)-1.001); let i = Int(x); return mix(p[i],p[i+1],x-Float(i)) } }
/// vt：平着落时的末速；L：片长；g：重力；up：片子自己坐标里的法线；rest：地面，落上去就趴下不动
func flutter(_ t0: Float,_ t1: Float,_ p0: V3,_ v0: V3,_ q0: simd_quatf,_ w0: V3,vt: Float,L: Float,g: Float = 9.8,nl: V3 = V3(0,1,0),_ wind: (V3,Float) -> V3,_ rest: ((V3) -> (Float,V3))? = nil) -> Fly { var p = p0, v = v0, q = q0, w = w0; var P = [p0], Q = [q0]; let n = max(2,Int(ceil((t1-t0)*60))); let h: Float = 1/480; let kn = g/(vt*vt); var down = false
  for i in 0..<n { if !down { for k in 0..<8 { let t = t0+(Float(i)+Float(k)/8)/60; let nn = q.act(nl); let u = wind(p,t)-v; let un = dot(u,nn); let ut = u-nn*un; let sp = length(u)+1e-4; let an = nn*(kn*sp*un); let at = ut*(kn*0.05*sp); v += (V3(0,-g,0)+an+at)*h
        // 压力中心偏向迎风的那一边：片子因此会抬头、摆、翻
        let ld = length(ut) > 1e-4 ? ut/length(ut) : .zero; let sl = length(ut)/sp; let tq = cross(-ld*(L*0.20*sl),an)*(9/(L*L)); w += (tq-w*(1.9*kn*sp*0.55+0.4))*h; let wl = length(w); if wl > 1e-5 { q = simd_normalize(simd_quatf(angle: wl*h,axis: w/wl)*q) }; p += v*h
        if let r = rest { let (y,gn) = r(p); if p.y < y { p.y = y; v *= 0; let c = q.act(nl); let tg = dot(c,gn) < 0 ? -gn : gn; let fix = simd_quatf(from: c,to: tg); let fl = simd_normalize(simd_slerp(simd_quatf(angle: 0,axis: V3(0,1,0)),fix,0.10)); q = simd_normalize(fl*q); w *= 0.86; if dot(q.act(nl),tg) > 0.995 { down = true; break } } } } }; P.append(p); Q.append(q) }; return Fly(t0: t0,p: P,q: Q) }
/// 一团硬东西（土、石子）：抛出去、落地磕一下、滚两下停住
func tumble(_ t0: Float,_ t1: Float,_ p0: V3,_ v0: V3,_ w0: V3,r: Float,g: Float = 9.8,e: Float = 0.18,_ gr: (Float,Float) -> Float) -> Fly { var p = p0, v = v0, w = w0, q = simd_quatf(angle: length(w0)*0.37,axis: normalize(w0+V3(0.001,0.001,0))); var P = [p], Q = [q]; let n = max(2,Int(ceil((t1-t0)*60))); let h: Float = 1/480; var still = false
  for _ in 0..<n { if !still { for _ in 0..<8 { v.y -= g*h; p += v*h; let y = gr(p.x,p.z)+r; if p.y < y { let d: Float = r+0.004; let nn = normalize(V3(gr(p.x-d,p.z)-gr(p.x+d,p.z),2*d,gr(p.x,p.z-d)-gr(p.x,p.z+d))); p.y = y; let vn = dot(v,nn); if vn < 0 { let vt = v-nn*vn; let hit = -vn > g*0.03; v = vt*(hit ? 0.62 : 1-6*h)+nn*(hit ? -vn*e : 0); w = cross(nn,v)/max(r,1e-4)*0.8 }; if length(v) < 0.02*sqrt(g/9.8)+g*0.0012 { v = .zero; w = .zero; still = true; break } }; let wl = length(w); if wl > 1e-5 { q = simd_normalize(simd_quatf(angle: wl*h,axis: w/wl)*q) } } }; P.append(p); Q.append(q) }; return Fly(t0: t0,p: P,q: Q) }
/// 重东西绕着一条边倒：过了重心自己倒下去，磕地停住。con：这一刻被顶到的角度；A：躺平的角度
func topple(_ t0: Float,_ t1: Float,_ L: Float,_ A: Float,_ bal: Float,_ con: @escaping (Float) -> Float) -> Trk { var last: Float = 0; return sim(t0,t1,.zero,.zero,{ _,x,v in V3((x.x > 0.002 ? 1 : 0)*1.5*9.8/L*sin(x.x-bal)-v.x*0.9,0,0) }) { t,x,v in let c = con(t); let dc = max(0,(c-last)*480); last = c; if x.x < c { x.x = c; v.x = max(v.x,min(dc,6)) }; if x.x > A { x.x = A; v.x = v.x > 0.5 ? -0.16*v.x : 0 } } }
// ───────── 正片的一镜：自己的时间段、自己的场景 ─────────
struct Act { var a: Float, b: Float; var lim: Float; var build: () -> Void; var at: (Float) -> (Fr,Env); var cuts: [Float] = [] }
nonisolated(unsafe) var acts: [String:Act] = [:]
/// 手里的机器：慢的是呼吸，快的是脚下，幅度按角度给
func held(_ c: Cam,_ t: Float,_ a: Float,_ sd: Float = 0) -> Cam { let r = right(c), u = upv(c); var f = c.f+r*(n1(t*0.62,sd+1)*a)+u*(n1(t*0.55+9,sd+2)*a*0.8); f = normalize(f); return Cam(p: c.p,f: f,u: rot(c.u,c.f,n1(t*0.43+4,sd+3)*a*0.6),fov: c.fov) }
/// 过几个点的机位：位置、看哪里、视角、侧倾，各自连成一条顺的线
struct Rail { var k: [(t: Float,p: V3,l: V3,fov: Float,ro: Float)]; func at(_ t: Float) -> Cam { let p = spl(k.map { ($0.t,$0.p) },t), l = spl(k.map { ($0.t,$0.l) },t), q = spl(k.map { ($0.t,V3($0.fov,$0.ro,0)) },t); return Cam(p,l,q.x,q.y) } }
