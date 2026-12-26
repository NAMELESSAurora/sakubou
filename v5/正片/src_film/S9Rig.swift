import Foundation
import simd
// ───────── 第九稿：掌镜的人 ─────────
// 分镜里写的机位是“想去的地方”。真拿着机器的人先看人：人跳起来，镜头晚一点才抬；人停了，镜头冲过头一点再收回来；转弯时机身自己侧过去。
// 每一镜先不带画面演一遍，记下人每一刻在哪（track），再从开头前一秒起按弹簧一步步追过去。哪一帧接着渲都一样。全程是慢的、连续的，没有抖。
struct Op { var fe: Float = 1.35, ze: Float = 0.62 /* 机身：多快、多稳 */, ff: Float = 1.7, zf: Float = 0.56 /* 眼睛盯人 */, le: Float = 0.9, lf: Float = 0.6 /* 预判多少，1 匀速时正好跟上 */, g: Float = 0.50, ge: Float = 0.28 /* 人动了，眼睛和机身各跟多少 */, bank: Float = 0.012, sway: Float = 1 /* 呼吸似的慢漂 */, beat: Float = 0 /* 绕的快慢跟着鼓点松紧 */, on = true }
/// 直接照分镜走的：正俯拍的圆、匹配剪辑、片尾
let op9: [Int:Op] = { var o: [Int:Op] = [:]; for i in [1,34,35,36] { o[i] = Op(on: false) }; for i in [61,64,80,81] { o[i] = Op(fe: 3.0,ze: 0.72,ff: 2.4,zf: 0.62,le: 1,lf: 0.8,g: 0,ge: 0,bank: 0.004,sway: 0.5,beat: 0.12) }
  for i in [19,20,21,53,54] { o[i] = Op(fe: 2.5,ze: 0.56,ff: 2.6,zf: 0.52,le: 0.8,lf: 0.5,g: 0.55,ge: 0.25,bank: 0.007) }
  for i in [8,16,57] { o[i] = Op(fe: 1.1,ze: 0.56,ff: 1.5,zf: 0.52,le: 0.6,lf: 0.35,g: 0.45,ge: 0.25,bank: 0.014) }; for i in [62,63] { o[i] = Op(fe: 1.5,ze: 0.56,ff: 1.7,zf: 0.52,le: 0.7,lf: 0.4,g: 0.45,ge: 0.25,bank: 0.010,beat: 0.25) }
  for i in [2,3,6,7,9,10,14,15,22,31,32,33,82] { o[i] = Op(fe: 1.2,ze: 0.70,ff: 1.4,zf: 0.62,le: 0.9,lf: 0.7,g: 0.30,ge: 0.10,bank: 0.003,sway: 0.8) }; for i in [4,5,11,12,13,52,55,56] { o[i] = Op(beat: 0.32) }
  // 竹筒告别：路线都在分镜里写好了，这里只加一点惯性
  o[100] = Op(fe: 2.4,ze: 0.72,ff: 2.8,zf: 0.66,le: 1,lf: 1,g: 0,ge: 0,bank: 0.004,sway: 0.7); for i in [101,102,104] { o[i] = Op(fe: 2.6,ze: 0.72,ff: 3.0,zf: 0.68,le: 1,lf: 1,g: 0,ge: 0,bank: 0.003,sway: 0.6) }; for i in [103,105] { o[i] = Op(fe: 1.8,ze: 0.76,ff: 2.0,zf: 0.72,le: 1,lf: 1,g: 0,ge: 0,bank: 0,sway: 0.9) }
  for i in 140...143 { o[i] = Op(fe: 2.0,ze: 0.58,ff: 2.3,zf: 0.54,le: 0.8,lf: 0.5) }; return o }()
nonisolated(unsafe) var rigPre = false, noCloth = false
final class Rig9 { let id: Int, c: (Float) -> Cam, o: Op; static let u0: Float = -0.9, h: Float = 1/240; var e = V3.zero, ve = V3.zero, q = V3.zero, vq = V3.zero, up = V3.zero, vu = V3.zero, z: Float = 0, vz: Float = 0, bk: Float = 0; var S: [Cam] = []; var n = 0; let far: Bool; var tr: [V3] = [] /* 人相对分镜盯的那一点挪了多少，60 格一秒 */, hd: [V3] = []
  init(_ i: Int,_ c: @escaping (Float) -> Cam) { id = i; self.c = c; o = op9[i] ?? Op(); let k = c(0.1).d; far = k < 1.5 || k > 400 }
  /// 盯着的那一点；没写距离的只管方向
  func aim(_ k: Cam) -> V3 { far ? normalize(k.f)*8 : normalize(k.f)*k.d+k.p }
  func at(_ u: Float) -> Cam { if !o.on || rigPre || u <= Rig9.u0 { return c(u) }; if S.isEmpty { track() }; let x = (u-Rig9.u0)*120; let i = Int(x); while S.count < i+2 { tick() }; let a = S[i], b = S[i+1], w = x-Float(i); var r = a; r.p = mix(a.p,b.p,w); r.f = normalize(mix(a.f,b.f,w)); r.u = normalize(mix(a.u,b.u,w)); r.fov = a.fov+(b.fov-a.fov)*w; return r }
  /// 不带画面演一遍，记下画面里的人在哪
  func track() { guard o.g > 0 || o.ge > 0, let s = sb[id], !far else { return }; let k = cut9.firstIndex { $0.0 == id }!; let T = (k+1 < cut9.count ? cut9[k+1].1 : 244.1)-cut9[k].1+0.7; let N = Int((T-Rig9.u0)*60)+2; let sv = (acts9,sbNow,actA0,Chibi.tint); rigPre = true; noCloth = true; acts9 = [:]; sbNow = id; actA0 = s.a; defer { (acts9,sbNow,actA0,Chibi.tint) = sv; rigPre = false; noCloth = false }
    var P: [String:[V3]] = [:]; for j in 0..<N { let u = Rig9.u0+Float(j)/60; var f = Fr(), e = Env(); f.cam = c(u); s.put(&f,&e,u); for (k,a) in acts9 where a.role.u0 < 0 { let w = a.O+(a.XF[BN.head].at(a.R.neck+V3(0,16,0))*0.6+a.XF[BN.hip].at(V3(0,a.R.yR,0))*0.4)/a.U; P[k,default: []].append(w) } }
    // 离画面中间近、离镜头近的，才算镜头在看的人
    var D = [V3](repeating: .zero,count: N); var sum: Float = 0; for (_,L) in P where L.count == N { var g: Float = 0; for j in stride(from: 54,to: N,by: 10) { let k = c(Rig9.u0+Float(j)/60); let d = L[j]-k.p; let F = normalize(k.f); let z = dot(d,F); if z < 0.2 { continue }; let t = tan(k.fov*PI/360); let x = dot(d,right(k))/z/t, y = dot(d,upv(k))/z/t; g += exp(-(x*x+y*y)*1.2)*min(3,k.d/z) }; if g < 0.05 { continue }; sum += g; for j in 0..<N { D[j] += L[j]*g } }; if sum <= 0 { return }; hd = D.map { $0/sum }
    let R = (0..<N).map { hd[$0]-aim(c(Rig9.u0+Float($0)/60)) }; var m = V3.zero; for j in 40..<N-20 { m += R[j] }; m /= Float(N-60); tr = R.map { $0-m } }
  func shift(_ u: Float) -> V3 { if tr.isEmpty { return .zero }; let x = min(Float(tr.count-1)-0.01,max(0,(u-Rig9.u0)*60)); let i = Int(x); let k = c(u); let v = mix(tr[i],tr[i+1],x-Float(i)); let mx = 0.34*k.d*tan(k.fov*PI/360); let l = length(v); return l < 1e-5 ? .zero : v*(mx*tanh(l/mx)/l) }
  /// 快慢跟着鼓点：每两拍一松一紧，鼓点过后最快
  func warp(_ u: Float) -> Float { if o.beat <= 0 { return u }; let B: Float = 2*60/93, p = 0.10-B/2; return u-o.beat*B/(2*PI)*(sin(2*PI*(u-p)/B)) }
  func tick() { if S.isEmpty { let k = c(Rig9.u0), k1 = c(Rig9.u0+0.02); e = k.p; ve = (k1.p-k.p)/0.02; q = aim(k); vq = (aim(k1)-q)/0.02; up = k.u; vu = (k1.u-k.u)/0.02; z = k.fov } else { for _ in 0..<2 { n += 1; let u = Rig9.u0+Float(n)*Rig9.h; let we = 2*PI*o.fe, wf = 2*PI*o.ff; let A = c(warp(u+o.le*2*o.ze/we)), B = c(warp(u+o.lf*2*o.zf/wf)), D = c(warp(u+2*0.75/(2*PI*1.7))); let d = shift(u)
        let ae = (A.p+d*o.ge-e)*(we*we)-ve*(2*o.ze*we); ve += ae*Rig9.h; e += ve*Rig9.h; vq += ((aim(B)+d*o.g-q)*(wf*wf)-vq*(2*o.zf*wf))*Rig9.h; q += vq*Rig9.h; let wu = 2*PI*Float(1.7); vu += ((D.u-up)*(wu*wu)-vu*(2*0.75*wu))*Rig9.h; up += vu*Rig9.h; vz += ((D.fov-z)*(wu*wu)-vz*(2*0.75*wu))*Rig9.h; z += vz*Rig9.h
        let F = normalize(far ? q : q-e); let R = normalize(cross(F,up)); let t = simd_clamp(dot(ae,R)*o.bank,-0.17,0.17); bk += (t-bk)*Rig9.h*5 } }
    let u = Rig9.u0+Float(n)*Rig9.h; var F = normalize(far ? q : q-e); let R0 = normalize(cross(F,up)), U0 = cross(R0,F); let m = tan(z*PI/360)*0.030*o.sway; let s = Float(id%17)*1.3; F = normalize(F+R0*(m*(0.7*sin(u*1.15+s)+0.3*sin(u*2.3+s*2)))+U0*(m*0.8*(0.7*sin(u*0.95+s*1.7)+0.3*sin(u*2.0+s)))); let R = normalize(cross(F,U0)), U = cross(R,F); let r = bk+0.008*o.sway*sin(u*0.8+s); S.append(Cam(p: e,f: F,u: U*cos(r)+R*sin(r),fov: z)) }
  /// 人在画面里走过的范围（横、竖，1 是画框边）
  func box(_ cam: (Float) -> Cam,_ T: Float) -> (V2,V2) { var a = V2(9,9), b = V2(-9,-9); if hd.isEmpty { return (V2(0,0),V2(0,0)) }; for j in 54..<min(hd.count,54+Int(T*60)) { let k = cam(Rig9.u0+Float(j)/60); let d = hd[j]-k.p; let z = max(0.05,dot(d,normalize(k.f))), t = tan(k.fov*PI/360); let x = V2(dot(d,right(k))/z/t/(16.0/9),dot(d,upv(k))/z/t); a = min(a,x); b = max(b,x) }; return (a,b) } }
nonisolated(unsafe) var rigs9: [Int:Rig9] = [:], rigOff = ProcessInfo.processInfo.environment["NORIG"] != nil
/// 只给检查用：SIDE=1 时圆台上的彩葉从正侧面拍（和 NORIG=1 一起用），看步子
let sideV = ProcessInfo.processInfo.environment["SIDE"] != nil
func rig9(_ i: Int,_ c: @escaping (Float) -> Cam) -> (Float) -> Cam { if rigOff { return c }; let r = Rig9(i,c); rigs9[i] = r; return { r.at($0) } }
/// 踩着鼓点往前蹿一下，再慢慢落回来：x 离这一下多久
func kick9(_ x: Float,_ up: Float = 0.12,_ dn: Float = 0.62) -> Float { x <= 0 ? 0 : pow(1-exp(-x/up),3)*exp(-x/dn)*1.75 }
/// 朝向表：跑起来朝着跑的方向，停下来朝着 fa。角度一路接着算，绕过半圈也不会突然翻面；60 格一秒，从 u0 起
func yawT(_ T: Float,_ u0: Float = -1.45,_ fa: (Float) -> Float,_ p: (Float) -> V3) -> (Float) -> Float { let N = Int((T-u0+1)*60); var o: [Float] = [], y: Float = 0, w: Float = 0
  // 朝哪走身子就朝哪，停下来才转向 fa；转身带惯性，永远走近的那一边，不会多转一整圈
  func want(_ u: Float) -> Float { let a = fa(u), d = p(u+0.06)-p(u-0.06); let l = length(V2(d.x,d.z)), k = ss(0.018,0.085,l); let q = V2(sin(a),cos(a))*(1-k)+(l > 1e-4 ? V2(d.x,d.z)/l : .zero)*k; return length(q) < 0.05 ? a : atan2(q.x,q.y) }
  y = want(u0); for j in 0..<N { let u = u0+Float(j)/60; for h in 0..<4 { let t = want(u+0.09+Float(h)/240); var d = t-y; d -= 2*PI*(d/(2*PI)).rounded(); if abs(d) > 2.5 && abs(w) > 1 && d*w < 0 { d += w > 0 ? 2*PI : -2*PI }; w += (d*150-w*22)/240; w = simd_clamp(w,-11,11); y += w/240 }; o.append(y) }
  let r = o; return { u in let s = max(0,min(Float(N)-1.01,(u-u0)*60)); let i = Int(s); return r[i]+(r[i+1]-r[i])*(s-Float(i)) } }
/// 镜头的快慢：先慢，中间甩过去，再慢下来。w 0 匀速，1 全在中间
func ramp9(_ s: Float,_ a: Float,_ b: Float,_ w: Float) -> Float { mix(s,s5((s-a)/(b-a)),w) }
/// 往哪边使劲就往哪边倒：给飞着的人
func leanV(_ p: (Float) -> V3,_ u: Float,_ g: Float,_ mx: Float) -> simd_quatf { let h: Float = 0.09; let v = (p(u+h)-p(u-h))/(2*h), a = (p(u+h)-p(u)*2+p(u-h))/(h*h); let w = V3(v.x*0.6+a.x*0.10,0,v.z*0.6+a.z*0.10)*g; let l = length(w); return l < 1e-4 ? simd_quatf(angle: 0,axis: V3(0,1,0)) : simd_quatf(angle: mx*tanh(l/mx),axis: normalize(cross(V3(0,1,0),w/l))) }
