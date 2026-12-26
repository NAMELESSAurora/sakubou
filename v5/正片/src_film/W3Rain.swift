import Foundation
import simd
// ───────── 天气：外面一朵浪花，落进画卷就是一场雨 ─────────
/// 近处的雨丝：绕着镜头三米以外，每一根自己落到底再从头来；被霓虹染一点颜色。离镜头三米以内一根也没有
func rainAt(_ f: inout Fr,_ t: Float,_ k: Float,_ n: Int = 9000) { if k < 0.01 { return }; let c = f.cam; var v: [Ins] = []; let B: Float = 46, H: Float = 30; let vel = V3(-1.9,-10.5,0.7), vd = normalize(vel); let o = c.p+V3(c.f.x,0,c.f.z)*18; for i in 0..<Int(Float(n)*k) { let a = hash2(i,701), b = hash2(i,702), h = hash2(i,703), g = hash2(i,704); func wr(_ x: Float,_ m: Float,_ L: Float) -> Float { m-L/2+(x-m+L/2)-L*floor((x-m+L/2)/L) }
    let y = wr(h*H+vel.y*t,c.p.y+2,H); if y < 0.2 { continue }; let u = t; let p = V3(wr(a*B+vel.x*u,o.x,B),y,wr(b*B+vel.z*u,o.z,B)); let d = length(p-c.p); if d < 3.2 || dot(p-c.p,c.f) < 1 { continue }; let q = vn(V2(p.x*0.07+3,p.z*0.07)); let col = mix(mix(V3(1.0,0.62,0.44),V3(0.62,0.82,1.0),ss(0.35,0.55,q)),V3(1.0,0.46,0.70),ss(0.62,0.80,q)); let w = max(0.012,d*0.0010); let al = 0.62*(0.35+0.9*g)*ss(3.2,7,d)*ss(23,17,d); if al < 0.004 { continue }; v.append(Ins(M4(V4(w,0,0,0),V4(vd*(0.55+0.4*g),0),V4(0,0,w,0),V4(p,1)),col,al,k: 27,y: 1.0,z: g)) }; if !v.isEmpty { f.tra.append(("puff+",v)) } }
/// 雨幕：远远看过去，城上空一片斜斜垂下来的灰亮的帘子；外加从浪尖飘到城上的水雾
func veilAt(_ f: inout Fr,_ t: Float,_ k: Float) { if k < 0.01 { return }; var v: [Ins] = []; for i in 0..<150 { let a = hash2(i,711), b = hash2(i,712), h = hash2(i,713); let s = -120+a*520+6*sin(t*0.2+h*9), z = (b-0.5)*270; let H = 150+60*h; let w = 7+9*h; v.append(Ins(M4(V4(w,0,0,0),V4(V3(-0.17,-1,0.06)*H,0),V4(0,0,w,0),V4(V3(s,H+6,z),1)),mix(V3(0.62,0.74,1.0),V3(1.0,0.66,0.60),h*0.5),0.030*k,k: 27,y: 0.7,z: h)) }
  for i in 0..<120 { let h = hash2(i,721), h2 = hash2(i,722), h3 = hash2(i,723); let u = fr1(h+t*0.012); let x0 = V3(590,6,(h2-0.5)*150); let p = V3(mix(x0.x,-60,u),6+230*pow(u,0.55)-55*u*u+18*(h3-0.5),x0.z*(1+0.9*u)+14*sin(t*0.1+h*20)); let R = 12+62*u; v.append(Ins(T4(p)*S4(V3(R*1.4,R*0.8,1)),mix(V3(1.0,0.62,0.56),V3(0.62,0.74,1.0),ss(0.05,0.45,u)),0.085*k*ss(0,0.06,u)*(1-ss(0.7,1,u)),k: 21,y: h*40,z: 1)) }; f.tra.append(("puff+",v)) }
/// 一颗小水珠：椭球，a 是长轴、s 是拉长几倍（体积不变）；影子不往城上落
func drpI(_ p: V3,_ R: Float,_ a: V3,_ s: Float) -> Ins { let x = normalize(a); let y = normalize(cross(abs(x.y) < 0.9 ? V3(0,1,0) : V3(1,0,0),x)), z = cross(x,y); let w = 2*R/sqrt(s); var i = Ins(M4(V4(x*(2*R*s),0),V4(y*w,0),V4(z*w,0),V4(p,1)),x*s,1,k: 63); i.ext.y = 2; return i }
/// 浪撞上柱脚，甩出来的水：刚离开时顺着飞的方向拉长，越飞越圆，圆了还在颤；划一道弧落下去
func dropAt(_ f: inout Fr,_ t: Float,_ O: V3,_ D: V3,_ n: Int = 170,_ k: Float = 1) { let T: Float = 7.5; for i in 0..<n { let h = hash2(i,731), h2 = hash2(i,732), h3 = hash2(i,733), h4 = hash2(i,734); let u = fr1(t/T+h4)*T; let sp = 0.45+0.75*h; let v0 = V3(D.x*sp+13*(h2-0.5),(24+20*h)*(0.7+0.5*h3),D.z*sp+26*(h3-0.5)); let p = O+V3(4*(h2-0.5),0,60*(h-0.5))+v0*u+V3(0,-4.7*u*u,0); let R = (0.25+2.1*pow(h3,3.2))*k*ss(0,0.25,u); if p.y < 1 || length(p-f.cam.p) < 12 || R < 0.02 { hide(&f,"drop",p); continue }; let v = v0+V3(0,-9.4*u,0); let w = min(14,6/pow(R,0.75)); let s = 1+0.55*exp(-u*1.6)+0.14*exp(-u*0.5)*sin(w*u+h*20); f.add("drop",drpI(p,R,v,s)) } }
// ── 主角那一团水：从河面跃起来，后面拽着一条水丝；水丝自己断成一颗颗，近的两颗被吸回去；半空里一颗小的追上来并进去，水面一荡 ──
let bdT0: Float = 72.55
/// 沿着飞过的路往回退 s 米，是哪儿
func bdBk(_ t: Float,_ s: Float) -> V3 { let v = max(20,length(bdP(t+0.02)-bdP(t-0.02))/0.04); let q = t-s/v; return q >= bdT0 ? bdP(q) : bdP(bdT0)-(bdP(bdT0+0.03)-bdP(bdT0))/0.03*(bdT0-q) }
func beadAt(_ f: inout Fr,_ t: Float,_ R: Float) { let u = t-bdT0; let P = bdP(t); let ax = normalize(bdP(t+0.05)-bdP(t-0.05)+V3(0,0.01,0)); let tc = normalize(f.cam.p-P); let sx = normalize(cross(ax,tc)), sy = cross(sx,ax)
  // 几下外力：离水、并进一颗、翻过顶、又并进一颗；每一下荡开再慢慢静下来
  func ring(_ t1: Float,_ A: Float,_ w: Float,_ d: Float,_ ph: Float = 0) -> Float { let q = t-t1; return q <= 0 ? 0 : A*exp(-q*d)*sin(w*q+ph) }
  let a2 = 0.045+0.17*exp(-u*2.2)+ring(bdT0+0.05,0.10,8.2,1.2)+ring(75.02,-0.085,8.2,1.3)+ring(76.05,-0.07,8.2,1.2)+ring(76.62,0.05,8.2,1.4)
  let a3 = ring(bdT0+0.05,0.055,15.9,1.6,1)+ring(75.02,0.050,15.9,1.8)+ring(76.62,-0.035,15.9,1.8), b2 = 0.05*sin(u*2.3+0.6)+ring(75.02,0.06,8.2,1.4,0.7)
  let rp = 0.006+0.016*exp(-u*1.4)+0.020*exp(-max(0,t-75.02)*2.2)*(t > 75.02 ? 1 : 0)+0.012*exp(-max(0,t-76.62)*2.4)*(t > 76.62 ? 1 : 0)
  var B: [V4] = [V4(P,R)]
  // 拖在后面的水丝：越靠后越细，断开以后各自收圆、慢慢落下来
  let tl: [(Float,Float,Float)] = [(1.12,0.215,0.0),(1.46,0.155,0.4),(1.76,0.125,1.3),(2.05,0.105,2.2),(2.36,0.120,3.4)]
  for (i,q) in tl.enumerated() { let back = i < 2 ? q.0*(1-0.75*ss(0.7+0.5*Float(i),1.9+0.5*Float(i),u)) : q.0+0.55*Float(i-1)*pow(max(0,u-0.35),1.25); let r = q.1*(i < 2 ? 1-0.85*ss(1.0+0.5*Float(i),1.9+0.5*Float(i),u) : 1-0.10*ss(0.5,2.5,u)); let lat = R*0.16*Float(i+1)*0.5*(1+0.35*u); let p = bdBk(t,R*back)+sx*(lat*sin(q.2+u*1.1))+sy*(-abs(lat)*0.5*sin(q.2*1.7+u*0.8)); B.append(V4(p,max(0,R*r*ss(0.02+0.05*Float(i),0.25+0.07*Float(i),u)))) }
  // 追上来并进去的两颗：贴着飞、越靠越近，碰上那一下最后一点是被水面张力拉过去的
  for (t1,r,a,z) in [(Float(75.02),Float(0.40),Float(0.7),Float(0.35)),(76.62,0.30,2.6,-0.30)] { let q = t1-t; let gap: Float = q > 0 ? 1.28+r*0.4+2.6*pow(q,1.35) : mix(1.28+r*0.4,0.55,ss(0,0.26,-q)); let on = ss(1.9,1.4,q)*(1-ss(0.10,0.50,-q)); let d = normalize(sx*cos(a+0.25*q)+sy*(-0.45*abs(sin(a)))+ax*(z-0.25*max(0,q))); B.append(V4(P+d*(R*gap),R*r*on)) }
  var c = V3.zero, w: Float = 0; for b in B where b.w > 0.01 { c += b.xyz3*b.w; w += b.w }; c /= max(w,1e-4); var rad: Float = 0; for (i,b) in B.enumerated() where b.w > 0.01 { rad = max(rad,length(b.xyz3-c)+b.w*(i == 0 ? 1.32 : 1.05)) }; rad += 0.06*R
  while B.count < 9 { B.append(.zero) }; f.drp = [V4(9,a2,a3,0),V4(ax,b2),V4(sx,rp)]+B.prefix(9)+[V4(c,rad)]; var I = Ins(T4(c)*S4(V3(repeating: 2.03*rad)),V3(1,1,1),1,k: 63,y: 1); I.ext.y = 2; f.add("drop",I)
  // 一路甩出来的细珠：跟在后头，越落越远；大的少、小的多，不挡在镜头和它中间
  for i in 0..<26 { let h = hash2(i,741), h2 = hash2(i,742), h3 = hash2(i,743), h4 = hash2(i,744); let born = 0.06+0.9*h4*h4; let q = u-born; if q <= 0.01 { hide(&f,"drop",P); continue }; let r = R*(0.022+0.17*pow(h,3.6)); let an = h2*2*PI+0.25*(h3-0.5)*q; var o = sx*cos(an)+sy*sin(an); let k = dot(o,tc); if k > -0.2 { o -= tc*(k+0.2) }; let sd = R*(1.15+(0.5+1.7*h3)*pow(q,0.75)); let bk = R*(-0.9+(0.6+2.6*h)*pow(q,0.8)+1.6*h3); let p = bdBk(t,bk)+o*sd; let cl = ss(R*2.2,R*4.2,length(p-f.cam.p)); let wv = min(16,7/pow(max(r,0.05),0.6)); let s = 1+(0.10+0.35*exp(-q*2.4))*sin(wv*q+h*30)*exp(-q*0.35)+0.30*exp(-q*3); f.add("drop",drpI(p,max(0.001,r*ss(0,0.12,q)*cl),normalize(ax*(0.7+h2)+sx*(h3-0.5)+sy*(h-0.5)),max(0.6,s))) } }
