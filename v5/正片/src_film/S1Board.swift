import Foundation
import simd
// ───────── 第八稿后半段的分镜台。一镜一条：什么时候、用哪套景、机位、谁在做什么。圆是在一起，竖线是分开 ─────────
nonisolated(unsafe) var camOv: Cam? = nil, sbOn = false
struct S8 { var a: Float, b: Float, bg: Float, cam: (Float) -> Cam, put: (inout Fr,inout Env,Float) -> Void }
nonisolated(unsafe) var sb: [Int:S8] = [:]
let sbP = V3(lgS,0.62,lgZ), sbU = V3(-318,1.45,0), sbK: Float = 2.2
/// 对着一个人的头取景：az 从正面往她左手边转多少，el 从平视往上抬多少，d 离头几个身位，y 看多高，sh 人往画面一侧让多少
func hc(_ p: V3,_ yaw: Float,_ k: Float,_ az: Float,_ el: Float,_ d: Float,_ fov: Float,_ y: Float = 0.96,_ sh: Float = 0,_ ro: Float = 0) -> Cam { let c = p+V3(0,y*k,0); let e = c+V3(sin(yaw+az)*cos(el),sin(el),cos(yaw+az)*cos(el))*d*k; let F = normalize(c-e), R = normalize(cross(F,V3(0,1,0))); return Cam(e,c+R*sh*k,fov,ro) }
/// 移轴：y 是人在画面里的高度（0 顶 1 底），h 清楚的半宽，px 最虚几像素。只用在俯视和中远景，脸部特写和告别 live 不用
func mini(_ f: inout Fr,_ y: Float,_ h: Float,_ px: Float,_ w: Float = 0.30) { f.tilt = V4(y,h,w,px) }
func foc(_ f: inout Fr,_ p: V3,_ px: Float) { f.focus = max(0.2,dot(p-f.cam.p,normalize(f.cam.f))); f.ap = apPx(px,f.focus,f.cam.fov) }
/// 给人的光：一盏主光、一盏逆光，都按她的大小放
func lit(_ f: inout Fr,_ p: V3,_ k: Float,_ a: Float,_ c: V3,_ w: Float,_ b: Float,_ c2: V3,_ w2: Float) { f.lamps.append(lmp(p+V3(sin(a)*1.5,1.5,cos(a)*1.5)*k,0.22*k,c,w*k*k)); f.lamps.append(lmp(p+V3(sin(b)*1.3,1.7,cos(b)*1.3)*k,0.18*k,c2,w2*k*k)) }
func sbPut(_ f: inout Fr,_ w: Int,_ P: Chibi.Pose,_ p: V3,_ yaw: Float,_ k: Float,_ t: Float) { Chibi.put(&f,w,P,T4(p)*YR(yaw)*S4(V3(repeating: k)),t) }
func mir(_ v: V3) -> V3 { V3(-v.x,v.y,v.z) }
extension Chibi {
  /// 伞撑得正正的，从头顶看是一个圆
  static func umUp(_ t: Float,_ w: Int,_ tilt: Float = 0) -> Pose { var P = stand(t,w); P.prop = 2; P.pp = V3(-24,60,17); P.pq = Q(-0.10,0,0,1)*Q(-0.05-tilt,1,0,0)*Q(t*0.35,0,1,0); P.hand = [V3(6,-18,17),P.pp-mir(rig[w].sh)]; P.pole = [V3(0.7,-1,-0.1),V3(-0.7,-1,-0.1)]; P.mo = 1; P.eye = 0; return P }
  /// 看：pit 正的低头、负的抬头，yw 往左手边转
  static func look(_ t: Float,_ w: Int,_ pit: Float,_ yw: Float) -> Pose { var P = stand(t,w); P.hq = Q(yw,0,1,0)*Q(pit,1,0,0); P.rq = Q(yw*0.25,0,1,0); P.eye = 0; P.mo = 1; P.hand = [V3(9,-19,14),V3(-9,-19,14)]; P.pole = [V3(0.7,-1,-0.1),V3(-0.7,-1,-0.1)]; return P }
  /// 跑：一步两拍；身子前倾，胳膊前后摆，头发往后带
  static func run(_ ph: Float) -> Pose { var P = Pose(); let s = sin(ph), c = cos(ph); P.root = V3(0,2.5*abs(c),0); P.rq = Q(0.26,1,0,0)*Q(0.10*s,0,1,0); P.hq = Q(-0.20,1,0,0); P.foot = [V3(0,max(0,8*c),16*s),V3(0,max(0,-8*c),-16*s)]; P.fp = [s < 0 ? 0.6 : -0.2,s > 0 ? 0.6 : -0.2]; P.hand = [V3(12,-8,-14*s),V3(-12,-8,14*s)]; P.pole = [V3(0.6,-0.4,-1),V3(-0.6,-0.4,-1)]; P.hair = V3(0.25,0,0); P.skirt = V3(0.12,0,0.05*s); P.mo = 0; return P }
  /// 抱着键盘，手没在弹：hold 1 手停在键上
  static func keysOn(_ t: Float,_ pit: Float,_ yw: Float,_ hold: Bool) -> Pose { var P = live(hold ? floor(t) : t,1); P.hq = Q(yw,0,1,0)*Q(pit,1,0,0); P.eye = 0; return P }
  /// 往上够 / 往下够：h 是手伸去的方向
  static func reach(_ t: Float,_ w: Int,_ h: V3,_ pit: Float) -> Pose { var P = stand(t,w); P.hq = Q(pit,1,0,0); P.hand = [h,V3(-10,-20,8)]; P.pole = [V3(0.8,-0.6,-0.2),V3(-0.7,-1,-0.1)]; P.eye = 0; P.mo = 0; return P }
}
/// 城一圈一圈从地里长出来：R 是长到多远。没轮到的收在地下
func growCity(_ f: inout Fr,_ O: V3,_ R: Float) { for k in Array(f.dyn.keys) where ["@mc","@mt","@tw","@pg","@tn","@to_","@hz","@kin","@mr","@na","@ne","@gl","@cl","@st","@um","@ml","@pst","@pp","@lp","@rg","@hs","@ht","@hw","@hb","@tf","@v_","@w_","@u_cw","@u_ew","@sg","@bt","@qy","@tro"].contains(where: { k.hasPrefix($0) }) { let big = k.hasPrefix("@tw") || k.hasPrefix("@pg") || k.hasPrefix("@tn") || k.hasPrefix("@na") || k.hasPrefix("@hs") || k.hasPrefix("@ht") || k.hasPrefix("@hw") || k.hasPrefix("@hb") || k.hasPrefix("@tf") || k.hasPrefix("@v_") || k.hasPrefix("@w_") || k.hasPrefix("@u_cw") || k.hasPrefix("@u_ew"); let H: Float = big ? 95 : 7; f.dyn[k] = f.dyn[k]!.map { i in var o = i; let r = length(V2(i.m[3].x-O.x,i.m[3].z-O.z)); let e = eoK(max(0,min(1,(R-r)/(big ? 26 : 7))),2.4); if i.m[3].y > 4 { return gone(o,e) } /* 悬在半空的就地长大，别从地底下升上去，会穿过镜头 */; o.m[3].y -= H*(1-e); if e <= 0 { o.m[3].y -= 400 }; return o } }; f.lamps = f.lamps.filter { let r = length(V2($0.0.x-O.x,$0.0.z-O.z)); return r < max(R-3,15) } }
/// 雪或花瓣：围着一个点慢慢落
func flakes(_ f: inout Fr,_ O: V3,_ R: Float,_ H: Float,_ n: Int,_ z: Float,_ c: V3,_ t: Float,_ g: Float) { var v: [Ins] = []; for i in 0..<n { let h = hash2(i,1101), h2 = hash2(i,1102), h3 = hash2(i,1103); let y = H*(1-fr1(h3+t*0.05*(0.7+0.6*h))); let p = O+V3((h*2-1)*R+0.3*sin(t*0.9+h3*20),y,(h2*2-1)*R+0.3*cos(t*0.7+h*30)); let d = length(p-f.cam.p); if d < 0.5 { continue }; puf(&v,p,z*(0.6+0.8*h3),c,g,h*9) }; f.tra.append(("puff+",v)) }
/// 那一粒光
func grain(_ f: inout Fr,_ p: V3,_ z: Float,_ w: Float,_ d: V3 = V3(0,1,0),_ L: Float = 0) { var v: [Ins] = []; do { let q = simd_quatf(angle: f.t*1.4,axis: normalize(V3(0.35,1,0.22))); let O = T4(p)*M4(q); let b = z*0.34; for k in [V3.zero,V3(1,0,0),V3(-1,0,0),V3(0,1,0),V3(0,-1,0),V3(0,0,1),V3(0,0,-1)] { let w: Float = k == .zero ? b : b*0.62; f.add("box",Ins(O*T4(k*(b*0.80))*S4(V3(repeating: w)),V3(1,0.92,0.70),3)) } } /* 一颗小体素星；原来借的是数字雨的字形，看着像个 U */; puf(&v,p,z*4.5,V3(1,0.82,0.52),0.75,3); puf(&v,p,z*1.6,V3(1,0.95,0.82),0.9,5); if L > 0 { let pts = (0...40).map { p+d*(L*(1-Float($0)/40)) }; silk(f,&v,pts,{ q in max(0.01,z*0.55*q) },{ q in 1.6*q*q },{ _ in V3(1,0.80,0.50) },0.4) }; f.lamps.append(lmp(p,z*0.6,V3(1,0.82,0.54),w)); f.tra.append(("puff+",v)) }
func moonTo(_ f: inout Fr,_ p: V3,_ r: Float) { f.moon = V4(normalize(p-f.cam.p),r); f.key = f.moon.xyz3 }
func sbKit() { fgKit(); if demo == "h2w" || demo == "cw" { wkKit(); pyKit() }; vP("@sb_fl",V3(-5.2,-0.5,-5.2),V3(5.2,0.1,5.2),3,0.05) { p in let r = length(V2(p.x,p.z)); let li = V3(0.56,0.46,0.90); if r > 5 || p.y > 0 { return 0 }; if p.y < -0.1 { return vx(V3(0.05,0.04,0.07)) }; if r > 4.80 { return vx(V3(0.62,0.26,0.10)) }; if r < 2.25 { let b = floor(p.x/0.30); return vx(V3(0.24,0.28,0.40)*(fr1(p.x/0.30) < 0.16 ? 0.42 : 0.80+0.35*hash2(Int(b)+60,7))) }; if r < 2.42 { return vx(V3(0.62,1.0,0.96),2) }
    let u = p.z/1.9, w = p.x/0.95; let j = floor(w); var on = false; for d in 0..<2 { let jj = j+Float(d); let c = (floor(u+0.5*jj)+0.5)-0.5*jj; let q = V2((u-c)*1.9,(w-jj)*0.95); let rr = length(q); if q.y <= 0 && rr < 0.95 { on = abs(rr-0.88) < 0.035; break } }; return vx(on ? li*0.72 : li*0.42,2) }; sbInit(); sbNine(); smWrap(); lyr13() }
func sbAt(_ t: Float) -> (Fr,Env) { let i = Int(t.rounded(.down)); guard let s = sb[i] else { return (Fr(),Env()) }; let u = fr1(t) < 0.005 ? (s.b-s.a)*0.5 : fr1(t)*(s.b-s.a); actA0 = s.a; sbNow = i; return sbGo(i,u) }
/// 第 i 镜走到第 u 秒。分镜台和正片都走这里
func sbGo(_ i: Int,_ u: Float) -> (Fr,Env) { let s = sb[i]!; sbOn = true; let c = s.cam(u); camOv = c; let bg = s.bg+(cutBg9[i]?(u) ?? cutBg[i]?(u) ?? u); var (f,e) = demo == "h2w" || demo == "cw" ? wfAt(bg) : demo == "h2a" || demo == "ca" ? ascAt(bg) : edAt(bg); f.cam = c; f.fade = .zero; Chibi.tint = V3(1,1,1); s.put(&f,&e,u); fgPut(&f,&e,i,u); if let d = ProcessInfo.processInfo.environment["KEYDROP"] { for q in d.split(separator: ",").map(String.init) { if q == "tra" { f.tra = [] } else if q == "holo" { f.holo = [] } else { f.dyn = f.dyn.filter { !$0.key.hasPrefix(q) } } } }; if ProcessInfo.processInfo.environment["KEYLIST"] != nil { for (k,v) in f.dyn.sorted(by: { $0.key < $1.key }) where !k.hasPrefix("@h_") { let hi = v.map { $0.m[3].y }.max() ?? 0, d = v.map { length($0.m[3].xyz3-sbP) }.min() ?? 0; print("KEY",k,v.count,Int(hi),Int(d)) } }; return (f,e) }
