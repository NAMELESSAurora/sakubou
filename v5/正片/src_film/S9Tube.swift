import Foundation
import simd
// ───────── 第九稿：竹筒、竹林、闪回、重逢 ─────────
/// 竹筒里的人：身量缩一点，井才显得深
let kT: Float = 1.5
func sbNineB() { func S(_ i: Int,_ bg: Float,_ cam: @escaping (Float) -> Cam,_ put: @escaping (inout Fr,inout Env,Float) -> Void) { let (a0,b0) = span9(i); sb[i] = S8(a: a0,b: b0,bg: bg,cam: rig9(i,cam),put: put) }
  let cP = sbP, K = sbK; let nite = V3(0.62,0.74,1.0), warmL = V3(1.0,0.80,0.56), pink = V3(1.0,0.52,0.66); let Q = Chibi.Q; let b1: Float = 60/93
  func noG(_ f: inout Fr) { f.dyn = f.dyn.filter { !($0.key.hasPrefix("@g") && $0.key.dropFirst(2).allSatisfy { $0.isNumber }) } }
  /// 筒子中轴上的大灯离人近的收掉，免得一下打白
  func own(_ f: inout Fr,_ h: V3) { f.lamps = f.lamps.map { q in let d = length(q.0-h); return (q.0,q.1,q.2*(q.1 > 1.5 ? ss(5,25,d) : q.1 > 0.7 ? ss(3,14,d) : 1)) } }
  func pol(_ a: Float,_ r: Float,_ y: Float) -> V3 { V3(cos(a)*r,y,sin(a)*r) }
  // ── 六、走：她往上，她往下。一小节一切，半小节一切，一拍一切 ──
  // 井壁上的屋顶伸到离轴线三米多，镜头、人和圆台都收在这个圈里
  func air(_ f: inout Fr,_ c: V3,_ g: Float) { for (y,k,col) in [(Float(12),Float(1),V3(1.0,0.86,0.68)),(-12,0.8,V3(0.62,0.78,1.0)),(27,1.3,V3(1.0,0.80,0.58)),(-28,1.2,V3(0.60,0.76,1.0))] { f.lamps.append(lmp(V3(0,c.y+y,0),1.2,col,1500*k*g)) } }
  // 分别。不演表情，只有一件事：彩葉攥着羽衣的一头，かぐや被往上带，料子从她手里一点点滑走，滑到头，松了。
  // 六镜：同框滑脱 → 彩葉背后往上看 → 追上去绕她一圈 → 从她肩后往下看 → 从彩葉身后一路拔高 → 月亮，镜头停住，她接着走
  let D9 = V3(cos(Float(5.55)),0,sin(Float(5.55))), N9 = V3(-D9.z,0,D9.x), yI = atan2(D9.x,D9.z), yK = yI+PI // 彩葉朝着 D9，她朝着彩葉
  func sp9(_ k: [(Float,Float)],_ u: Float) -> Float { let n = k.count; if u <= k[0].0 { return k[0].1 }; if u >= k[n-1].0 { return k[n-1].1 }; var i = 0; while u > k[i+1].0 { i += 1 }; func m(_ j: Int) -> Float { j == 0 || j == n-1 ? 0 : (k[j+1].1-k[j-1].1)/(k[j+1].0-k[j-1].0) }; let h = k[i+1].0-k[i].0, t = (u-k[i].0)/h; let a = (1+2*t)*(1-t)*(1-t)*k[i].1+t*(1-t)*(1-t)*h*m(i); return a+t*t*(3-2*t)*k[i+1].1+t*t*(t-1)*h*m(i+1) }
  /// 右边那根轴钉死的机位：正着往上、往下看也不会打转
  func camR(_ e: V3,_ l: V3,_ fov: Float,_ rt: V3,_ roll: Float) -> Cam { let f = normalize(l-e); let r = normalize(rt-f*dot(rt,f)), q = cross(r,f); var c = Cam(p: e,f: f,u: q*cos(roll)+r*sin(roll),fov: fov); c.d = length(l-e); return c }
  /// 她：背朝上、脸朝下，被从背上提着走。M 是腰的位置
  func kR(_ M: V3,_ y: Float,_ pitch: Float,_ roll: Float) -> Rt { let q = Q(y,0,1,0)*Q(pitch,1,0,0)*Q(roll,0,0,1); return Rt(M-q.act(V3(0,0.9,0)),q: q) }
  let pI = pol(2.5,0.18,0.07), rI = normalize(cross(D9,V3(0,1,0))) // rI：顺着她的眼睛看，右手边
  for (i,q) in tb9.enumerated() { let id = 100+i, T = (i+1 < tb9.count ? tb9[i+1].a : B(73))-q.a; let v = q.v
    /// 手脚都往下坠，不使劲
    func limp(_ u: Float) -> Mo { pose { $0.hL = V3(10+1.5*sin(u*1.3),-9+1.5*sin(u*1.1+1),27); $0.hR = V3(-14+1.5*sin(u*1.2+2),-15+1.5*sin(u*0.9),21); $0.eL = V3(0.8,-0.6,-0.2); $0.eR = V3(-0.8,-0.6,-0.2); $0.wL.x = 0.25; $0.wR.x = 0.35; $0.cr.x = -0.12; $0.nr = V3(0.06*sin(u*0.8),0,0.06); $0.fL = V3(1,3+1.2*sin(u*1.4),11); $0.fR = V3(-1,1+1.2*sin(u*1.2+1.5),5); $0.gL.x = 0.8; $0.gR.x = 0.9 } }
    func her(_ f: inout Fr,_ u: Float,_ R: @escaping (Float) -> Rt,_ mo: @escaping (Float) -> Mo,_ hago: Float = 185,_ wd: Float = 420,eye: Int? = 0) { go(&f,0,u,kT,R,mo,eye: eye,m: 3) { $0.robe = true; $0.hago = hago; $0.wind = V3(0,-wd,0); $0.hz = 0.8 } }
    func disk(_ f: inout Fr,_ dy: Float,_ w: Float) { f.add("@sb_fl",vin(T4(V3(0,dy,0))*S4(V3(repeating: 0.62)),V3(1,1,1),0.9)); f.lamps.append(lmp(V3(0,dy+5.6,0)+N9*2.7-D9*0.5,0.7,V3(0.86,0.92,1.0),w)) }
    /// 跟着她升的灯扫过圆台时收掉
    func sweep(_ f: inout Fr,_ my: Float) { for i in f.lamps.indices { let p: V3 = f.lamps[i].0, r: Float = f.lamps[i].1; if abs(r-1.2) > 0.01 || p.x != 0 || p.y > my { continue }; let g: Float = ss(5,10,abs(p.y-1)); f.lamps[i].2 *= g } }
    func rimK(_ f: inout Fr,_ M: V3,_ g: Float) { let a = atan2(f.cam.p.x-M.x,f.cam.p.z-M.z); f.lamps.append(lmp(M+V3(sin(a+0.8)*2.0,0.5,cos(a+0.8)*2.0),0.35,V3(1,0.93,0.86),24*g)); f.lamps.append(lmp(M+V3(sin(a+PI-0.4)*1.9,2.2,cos(a+PI-0.4)*1.9),0.3,V3(0.72,0.86,1.0),44*g)) }
    switch v {
    case 0: // 同框，一镜到底。滑脱以前镜头几乎不动，一松手就跟着她拔上去，回头往下看
      cutBg9[id] = { -0.12*$0 }
      func M(_ u: Float) -> V3 { let w = max(0,u+0.4), x = max(0,u-2.85); return D9*mix(1.22,0.30,ss(2.7,4.8,u))+N9*0.10*sin(u*1.1)+V3(0,1.90+0.20*w+0.108*w*w+1.75*x*x,0) }
      func R(_ u: Float) -> Rt { kR(M(u),yK+0.12*sin(u*0.9)+0.5*ss(2.9,5.0,u),mix(1.0,1.18,ss(0,2.6,u))-0.30*ss(2.7,3.3,u),0.10*sin(u*1.0+0.5)) }
      func I(_ u: Float) -> V3 { pI+D9*0.20*ss(1.55,2.0,u) }
      func arm(_ u: Float) -> V3 { let W = M(min(u,2.85))+V3(0,0.05,0)-D9*0.45, S = I(u)+V3(0,1.08,0)+rI*0.20; let d = normalize(W-S); let l = V3(-dot(d,rI),d.y,dot(d,D9)); return normalize(V3(l.x-0.42,l.y*0.80-0.16,l.z+0.22))*29.8 }
      func act(_ u: Float) -> Mo { let pull = ss(1.2,2.75,u)*(1-ss(2.78,3.05,u)); return pose { $0.hR = arm(u); $0.eR = V3(-1,-0.5,-0.2); $0.hL = V3(13,-19,3); $0.nr = V3(mix(-0.36,-0.66,ss(0.4,2.9,u)),0,0); $0.cr = V3(-0.03-0.05*pull,0.22,-0.05); $0.hr = V3(0.06*pull,0.05,0); $0.h = V3(0,1.6*pull,2.0*pull); $0.gL.x = 0.55*pull; $0.gR.x = 0.55*pull } }
      func eye(_ u: Float) -> Cam { let m = M(u); let al = sp9([(-0.9,1.62),(1.4,1.80),(2.8,1.98),(3.7,2.45),(5.4,3.75)],u), rr = sp9([(-0.9,2.25),(1.4,2.45),(2.8,2.70),(3.7,2.40),(5.4,1.45)],u); let ax = D9*0.45; let ey = sp9([(-0.9,1.75),(1.4,1.85),(2.8,2.25)],u)+(u > 2.8 ? (m.y-M(2.8).y)*mix(1,1.16,ss(2.8,4.6,u))+1.5*ss(2.8,4.3,u) : 0); let ly = sp9([(-0.9,1.86),(1.4,2.06),(2.8,2.55)],u); let e = ax*(1-ss(3,5,u))+(D9*cos(al)+N9*sin(al))*rr+V3(0,ey,0); let l = mix(D9*0.50+V3(0,ly,0),m+V3(0,mix(0.1,-2.2,ss(3.5,5.0,u)),0),ss(2.92,3.65,u)); return Cam(e,l,sp9([(-0.9,45),(1.4,51),(2.8,70),(3.7,68),(5.4,58)],u),0.06*sin(u*0.7)) }
      S(id,170.0,eye) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; disk(&f,0,mix(130,70,ss(3,4.6,u)))
        go(&f,1,u,kT,{ u in Rt(I(u),yI) },act,eye: 0,m: 3) { $0.wind = V3(0,130,0); $0.gait = 0; $0.hz = 0.85; $0.rec = true }
        let iro = acts9["s\(sbNow)/1/0/\(actA0)"]; grip9 = { iro?.palmAt($0) }; her(&f,u,R,{ u in let w = ss(2.9,4.2,u); return pose(limp(u)) { $0.hL = mix(V3(9+1.2*sin(u*1.1),-1,29),$0.hL,w); $0.hR = mix(V3(-19,-19+1.5*sin(u*0.9),-3),$0.hR,w); $0.wL.x = mix(-0.10,0.25,w) } },132,300); grip9 = nil
        let m = M(u); own(&f,m); air(&f,m,0.9); sweep(&f,m.y); hago9(&f,u,1.35); lit(&f,I(u),kT,yI+1.2,V3(0.80,0.92,1.0),12,yI-1.4,pink,12); rimK(&f,m,1); foc(&f,mix(V3(0,1.7,0)+D9*0.4,m,ss(2.7,3.6,u)),2.5); e.shut = 0.45 }
    case 1: // 彩葉的背影。那只手还举着，慢慢落下来；镜头从她耳边过去，追上去
      cutBg9[id] = { -0.18*$0 }
      func k(_ u: Float) -> V3 { D9*0.55+V3(0,5.0+2.5*max(-0.3,u)+1.9*max(0,u)*max(0,u),0)+N9*0.2*sin(u*1.2) }
      let p1 = pI+D9*0.20
      S(id,B(67),{ u in let g = pow(max(0,(u-1.0)/1.6),2.6); let e = p1-D9*mix(2.35,0.35,ss(0.8,2.4,u))+rI*mix(1.05,0.55,ss(0.6,2.2,u))+V3(0,0.80+0.10*u+7.0*g,0); return camR(e,mix(p1+D9*0.6-rI*0.10+V3(0,3.30,0),k(u),ss(0.25,1.7,u)),mix(68,72,ss(0.8,2.4,u)),rI,0.05-0.10*u) }) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; disk(&f,0,130)
        go(&f,1,u,kT,{ _ in Rt(p1,yI) },{ u in seq(u,[(-2,pose { $0.hR = V3(-20,21,7); $0.nr.x = -0.70; $0.cr = V3(-0.08,0.15,-0.04); $0.hL = V3(13,-19,3) }),(0.25,pose { $0.hR = V3(-14,2,23); $0.nr.x = -0.72; $0.cr = V3(-0.06,0.06,0); $0.hL = V3(13,-20,3) })],1.7) },eye: 0,m: 3) { $0.wind = V3(0,130,0); $0.gait = 0; $0.hz = 0.7 }
        her(&f,u,{ u in kR(k(u),yK+0.5+0.25*u,1.15,0.1*sin(u)) },limp,185,520); let c = k(u); own(&f,p1); air(&f,c,0.8); hago9(&f,u); lit(&f,p1,kT,yI+PI+0.9,V3(0.72,0.86,1.0),8,yI-0.5,V3(1,0.86,0.66),20); rimK(&f,c,1.6); foc(&f,mix(p1+V3(0,1.4,0),c,ss(0.6,1.8,u)),3); e.shut = 0.45 }
    case 2: // 追上了，绕着她转大半圈，从下面转到上面。她先是垂着，后来自己抬起头
      cutBg9[id] = { 1.5*$0 }
      func M(_ u: Float) -> V3 { V3(0.22*sin(u*1.1+0.5),0.25*sin(u*1.4),0.22*cos(u*0.9)) }
      S(id,B(68),{ u in let g = ramp9(u/T,0.0,0.92,0.70); let a = mix(PI-1.40,PI+1.75,g); let m = M(u); let e = m+(D9*cos(a)+N9*sin(a))*(2.65-0.55*sin(PI*simd_clamp(g,0,1)))+V3(0,mix(-0.45,1.55,ss(0.1,1.0,g)),0); return Cam(e,m+V3(0,0.10,0),mix(60,54,g),0.28*sin(PI*simd_clamp(g,0,1))-0.05) }) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; let m = M(u)
        her(&f,u,{ u in kR(M(u),yK-0.30*u,mix(1.10,0.80,ss(1.0,2.4,u)),0.14*sin(u*1.2)) },{ u in seq(u,[(-2,limp(u)),(1.15,pose(limp(u)) { $0.nr = V3(-0.62,0.10,0); $0.cr.x = -0.22 })],1.1) },185,760); own(&f,m); air(&f,m,0.9); hago9(&f,u); rimK(&f,m,1.15); foc(&f,m,3.5); e.shut = 0.5 }
    case 3: // 从她肩后往下看。底下的灯一圈圈灭上来，只剩圆台
      cutBg9[id] = { 0.30*$0 }
      let up = V3(0,60,0)
      func M(_ u: Float) -> V3 { up+rI*(0.95+0.20*u)-D9*(0.42+0.05*u)+V3(0,0.12*sin(u*1.3),0) }
      let dy = { (u: Float) -> Float in 49.5-4.5*u-1.6*max(0,u)*max(0,u) }
      S(id,182.55,{ u in camR(up+V3(0,1.75+0.10*u,0)-rI*0.35,up+V3(0,-8,0)+rI*0.25,mix(58,50,ss(0,2.6,u)),rI,-0.25+0.20*u) }) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; let m = M(u), y = dy(u); disk(&f,y,120); f.lamps.append(lmp(pI+D9*0.6+V3(0,y+2.6,0),0.35,V3(1,0.90,0.74),26))
        go(&f,1,u,kT,{ u in Rt(pI+D9*0.20+V3(0,dy(u),0),q: Q(yI,0,1,0)) },{ _ in pose { $0.hR = V3(-14,2,23); $0.nr.x = -0.75; $0.cr.x = -0.12 } },eye: 0,m: 3) { $0.gait = 0; $0.wind = V3(0,130,0) }
        her(&f,u,{ u in kR(M(u),yI+0.85+0.10*u,1.02,0.10*sin(u*1.1)) },limp,185,620); own(&f,m); air(&f,m,0.35); f.lamps.removeAll { abs($0.1-1.2) < 0.01 && $0.0.y < m.y && $0.0.x == 0 }; hago9(&f,u); rimK(&f,m,0.7); foc(&f,mix(m,V3(0,y,0),ss(0.2,1.4,u)),2.5); e.shut = 0.45 }
    case 4: // 从彩葉身后开始，一口气往上拔，到只剩一个亮着的圆
      cutBg9[id] = { -0.05*$0 }
      let p1 = pI+D9*0.20
      S(id,184.4,{ u in let g = exp(1.75*max(0,u-0.45))-1; let e = p1-D9*mix(2.25,0.35,ss(0.25,1.6,u))-rI*mix(0.85,0.1,ss(0.3,1.7,u))+V3(0,1.25+0.10*u+1.05*g,0); return camR(e,p1+D9*mix(0.9,0.0,ss(0.2,1.5,u))+V3(0,mix(1.50,0.2,ss(0.3,1.5,u)),0),mix(56,46,ss(0,2.4,u)),rI,0.10+0.42*u) }) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; disk(&f,0,110)
        go(&f,1,u,kT,{ _ in Rt(p1,yI) },{ u in seq(u,[(-2,pose { $0.hR = V3(-14,2,23); $0.nr.x = -0.72; $0.cr.x = -0.08 }),(0.0,pose { $0.hR = V3(-15,-19,8); $0.nr.x = -0.72; $0.cr.x = -0.08 })],1.5) },eye: 0,m: 3) { $0.wind = V3(0,130,0); $0.gait = 0; $0.hz = 0.7 }
        own(&f,p1); air(&f,p1,0.10); e.win *= 0.35; lit(&f,p1,kT,yI+PI+0.8,V3(0.72,0.86,1.0),8,yI-0.4,V3(1,0.86,0.66),14); foc(&f,p1+V3(0,1.2,0),2); e.shut = 0.45 }
    default: // 月亮。跟了一段，镜头停住，她接着往上走
      cutBg9[id] = { $0 }
      func M(_ u: Float) -> V3 { V3(0.10,4.6,0.05)+V3(0.25*sin(u*0.7),0.15*sin(u*1.1)+1.55*pow(max(0,u-1.9),2),0.25*cos(u*0.6)) }
      S(id,B(71),{ u in camR(V3(0.55,0,-0.35),V3(0.05,12,0.0),mix(50,44,ss(0,4.5,u)),rI,0.42-0.10*u) }) { f,e,u in noG(&f); f.holo = []; f.lamps.removeAll { $0.1 > 4.9 }; f.tra.removeAll { $0.0 == "puff+" }; let m = M(u); let my = sp9([(-0.5,96),(0,92),(2.2,58),(4.0,33),(5.3,21)],u); f.dyn["@far"] = nil; f.add("@far",vin(T4(V3(0,my,0))*S4(V3(1.9,1,1.9)),V3(0.90,0.95,1.06),mix(0.16,0.30,ss(0,4.5,u)))); f.lamps.append(lmp(V3(0,my-9,0),3,V3(0.80,0.88,1.0),260)); var pv: [Ins] = []; puf(&pv,V3(0,my-2,0),11,V3(0.80,0.89,1.0),0.09,3); f.tra.append(("puff+",pv)); e.win *= 0.45
        her(&f,u,{ u in kR(M(u),yK+0.4+0.16*u,mix(1.25,0.95,ss(1.6,3.4,u)),0.24*cos(u*0.8)) },{ u in seq(u,[(-2,pose(limp(u)) { $0.hR = V3(-5,-3,29); $0.hL = V3(16,-17,8); $0.wR.x = -0.15; $0.nr = V3(-0.10,0,0.08) }),(1.5,pose(limp(u)) { $0.nr = V3(-0.70,0.05,0); $0.cr.x = -0.24; $0.hL = V3(12,-17,16); $0.hR = V3(-14,-18,12) })],1.6) },185,560); own(&f,m); air(&f,m,0.06); hago9(&f,u); f.lamps.append(lmp(m+V3(0.6,3.0,0.4),0.5,V3(0.88,0.94,1.0),mix(46,26,ss(1.5,3.5,u)))); f.lamps.append(lmp(m+V3(-1.2,-1.8,1.0),0.4,V3(0.6,0.74,1.0),3)); foc(&f,m,2); e.shut = 0.45; f.fade = V4(1.0,0.97,0.90,pow(ss(T-0.75,T-0.04,u),1.5)) }
    } }
  // ── 七、八千年 ──
  func gG(_ f: inout Fr) { f.dyn = f.dyn.filter { !$0.key.hasPrefix("@g") } }
  // 31 忽然没声音了：月亮底下一根竹，一粒光慢慢落
  S(31,191.4,{ u in let q = gE(u,2.58,0.4); return Cam(V3(mix(-450,-404,q),mix(70,64,q),mix(66,54,q)),V3(0,mix(96,91,q),0),26) }) { f,e,u in gG(&f); f.tra = []; f.dyn["@orb"] = nil; moonTo(&f,V3(0,132,0),0.115); let q = V3(-14,mix(205,96,gE(u,2.58,-0.9)),4); grain(&f,q,2.2,2600,V3(0,1,0),40); f.focus = 420; f.ap = 0; f.fade = V4(1.0,0.97,0.90,1-ss(0,0.8,u)) }
  cutBg9[31] = { 0.38*$0 }
  // 80 鼓一进来，跟着那粒光一头扎下去
  let m31 = normalize(V3(0,132,0)-V3(-404,64,54)); S(80,B(74),{ u in let q = max(-0.2,u/1.29); let k1 = pow(max(0,q),2.1); let k = k1 < 1 ? k1 : 1+0.036*(1-exp(-(k1-1)/0.036)) /* 贴到竹身跟前就缓住，不钻进去：以前切过去以后圆孔外头会黑两帧 */; return Cam(V3(mix(-404,-40,k),mix(64,33,k)+20*sin(PI*min(1,k)),mix(54,12,k)),V3(0,mix(91,29,ss(0,0.92,q)),0),mix(26,60,k),0.30*sin(PI*min(1,max(0,q)))) }) { f,e,u in gG(&f); f.dyn["@orb"] = nil; f.tra = []; f.moon = V4(m31,0.115); f.key = m31; let q = max(0,u/1.29); let g = V3(-13,mix(96,29.5,min(1,pow(q,1.7))),3); grain(&f,g,mix(1.6,0.30,min(1,q)),mix(2600,300,min(1,q)),V3(0,1,0),mix(50,16,min(1,q))); f.focus = max(4,length(f.cam.p-g)); f.ap = 0; e.shut = 0.5 }
  cutBg9[80] = { 0.74+0.42*min($0,1.27) }
  // 32 竹身亮起来，那一句刻在上面；镜头绕着它转
  S(32,195.6,{ u in let q = gE(u,2.58,1.2); let a = mix(-0.85,0.42,q)+atan2(8,-27), r = mix(40,26.0,q); return Cam(V3(cos(a)*r,mix(24.6,30.2,q),sin(a)*r),V3(0,mix(29.6,28.2,q),0),mix(50,44,q),mix(0.16,-0.03,q)) }) { f,e,u in gG(&f); f.holo = []; f.lamps.append(lmp(V3(-22,30,8),2,V3(1,0.90,0.70),1400*exp(-max(0,u)*3))); foc(&f,V3(-10,29,2),3) }
  cutBg9[32] = { 0.6*$0 }
  // 81 在竹子中间穿：竹子一根根跟着亮
  func fl(_ u: Float) -> Float { 195.7+2.55*u+0.17*u*u }
  S(81,0,{ u in let a = fl(u); let c = gvRail.at(a), n = gvRail.at(a+0.5), m = gvRail.at(a-0.5); let ac = (n.p-c.p*2+m.p)/0.25; let R = right(c); return Cam(p: c.p,f: normalize(mix(c.f,normalize(n.p-m.p),0.45)),u: rot(c.u,c.f,simd_clamp(dot(ac,R)*0.06,-0.5,0.5)),fov: 76) }) { f,e,u in gG(&f); f.holo = []; let P = gvRail.at(fl(u)+0.42).p, P2 = gvRail.at(fl(u)+0.30).p; let c = f.cam; let q = P+upv(c)*(-2.2+1.4*sin(u*3))+right(c)*(2.6*cos(u*2.6)); grain(&f,q,0.42,700,normalize(P2-P),16); f.ap = 0; e.shut = 0.5 }
  cutBg9[81] = { fl($0) }
  // 33 冲上云海，绕着两张大全息转半圈
  func f3(_ u: Float) -> Float { 206.6+0.90*u }
  S(33,205.3,{ u in let c = gvRail.at(f3(u)); let q = gE(u,5.16,0.4); let l = V3(mix(196,150,q),mix(100,128,q),352); return Cam(p: c.p,f: normalize(l-c.p),u: rot(V3(0,1,0),normalize(l-c.p),mix(0.30,-0.10,q)),fov: mix(68,56,q)) |> { Cam($0.p,$0.p+$0.f,$0.fov,mix(0.30,-0.10,q)) } }) { f,e,u in gG(&f); f.holo = []; let q = V3(168,-6,352); let w = ss(1.2,3.6,u); wfBig(&f,"kg",q+V3(78,22+2*sin(u*0.7),10),205,0.90*ss(-0.2,0.5,u)*(1-0.55*w),0.10+0.34*w,V3(1.0,0.68,0.58),4e4,tilt: 0.3,lift: 0.62,g: 1.2); wfBig(&f,"ya",q+V3(-34,2*sin(u*0.6+1),-4),215,0.95*w,0.05+0.5*(1-w),V3(0.74,0.66,1.0),6e4,tilt: 0.3,lift: 0.10,g: 1.25); let g = ss(0.6,2.6,u)*(1-ss(4.4,5.4,u)); if g > 0.01 { var v: [Ins] = []; let A = q+V3(78,120,-14), Z = q+V3(-34,128,-30); for k in 0..<3 { let o = Float(k); let pts = (0...60).map { j -> V3 in let s = Float(j)/60; let p = mix(A,Z,s); return p+V3(0,34*sin(PI*s)*(1-0.24*o)+4*sin(s*9-u*1.6+o),14*sin(s*6.3+u*0.9+o*1.4)) }; silk(f,&v,pts,{ s in (2.6-0.6*o)*sin(PI*s) },{ s in 0.55*g*exp(-pow((s-ss(0.6,3.0,u)*1.25+0.08)/0.34,2)) },{ s in mix(V3(1,0.74,0.52),V3(0.74,0.72,1.0),s) },0.4) }; f.tra.append(("puff+",v)) } }
  cutBg9[33] = { 0.6*$0 }
  // 34 从天上打着转坠回去，竹口就是圆池
  S(34,209.6,{ u in let q = max(-0.1,u/2.58); let e = 1-pow(1-min(1,max(0,q)),2.6); let a = 2.6*pow(1-min(1,max(0,q)),2); return Cam(p: V3(0,mix(620,cutY1,e)+(q > 1 ? -20*(q-1) : 0),0),f: V3(0,-1,0),u: V3(sin(a),0,cos(a)),fov: 50) }) { f,e,u in gG(&f); f.holo = []; f.lamps.append(lmp(V3(0,118,0),3,V3(1,0.36,0.24),9e3)); f.focus = f.cam.p.y-132; f.ap = 0 }
  cutBg9[34] = { 0.5*$0 }
  // 82 城从圆心一圈圈长出来，镜头从高处打着旋扎下去
  S(82,112.2,{ u in let q = max(0,u/2.58); let w = min(1,q); let k = pow(1-w,1.7), a = PI+2.1*pow(1-w,1.25)-0.05*max(0,q-1); let r = 13+61*k; return Cam(cP+V3(cos(a)*r,31+54*k-3*max(0,q-1),sin(a)*r),cP+V3(3*w,1.5,0),mix(48,58,w),mix(0.16,-0.04,w)) } /* 斜着旋进来，楼一圈圈长起来，最后停在圆池正上方 */) { f,e,u in noG(&f); f.holo = []; growCity(&f,cP,24+250*pow(ss(-0.3,2.0,u),1.3)); f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") && !$0.key.hasPrefix("@dr_") /* 梦幻舞台的看台正挡在机位上 */ }; f.focus = 40; f.ap = 0; e.shut = 0.45 }
  // 140–143 她记着的几下：转伞、奔跑、舞台、牵手。借前面的几镜换个角度再看一眼
  func mem(_ i: Int,_ src: Int,_ off: Float,_ cam: @escaping (Float) -> Cam) { let s = sb[src]!; S(i,s.bg+off,cam) { f,e,u in s.put(&f,&e,u+off) } }
  mem(140,4,0.68) { u in let s = u/b1; return hc(cP,PI/2,K,0.9-1.3*s,-0.04,3.3-0.4*s,40,0.78,0.2,0.24-0.4*s) }
  mem(141,8,1.1) { u in let h = V3(38.6-run8*(u+1.1),0,0); let p = V3(h.x,cgV[0]+0.15,rvZ(h.x)+0)+V3(0,0,0); let s = u/b1; return Cam(V3(p.x-2.2+0.5*s,0.42,rvZ(h.x)+cgV[0]+0.15+1.5-0.8*s),V3(p.x,0.52,rvZ(h.x)+cgV[0]+0.15),46,-0.18+0.3*s) }
  mem(142,22,0.75) { u in let s = u/b1; return Cam(soW(-10.5+1.6*s,1.3,-6.5+4.2*s),soW(-0.5,3.0,0),50,0.22-0.34*s) }
  mem(143,63,1.35) { u in let m = V3(uX,1.45,0.6); let a = 1.2-1.9*u/b1; return Cam(m+V3(cos(a)*6.0,2.9,sin(a)*6.0),m+V3(0,1.6,0),44,0.2-0.3*u) }
  // ── 八、找到：伞底下多了一把蓝伞 ──
  S(35,112.2,{ u in let y = 9.6+5.2*exp(-max(-0.3,u)/0.55)+0.07*u+9*pow(ss(4.0,6.2,u),1.6); let a = -0.9*exp(-max(-0.3,u)/0.6)-0.016*u; return Cam(p: cP+V3(0,y,0),f: V3(0,-1,0),u: normalize(V3(sin(a),0,cos(a))),fov: 58) }) { f,e,u in f.dyn["@u_top"] = nil; f.dyn["@u_tie"] = nil; f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") }; e.dusk = V4(cP,0.45); e.duskB = V4(-40,0,0,0); let un = Chibi.S*K, o = V3(-24,0,17)*un
    // 彩葉举着蓝伞跑进来，刹住，两把伞碰一下，然后一起慢慢转
    let D = normalize(V3(-0.94,0,-0.34)); func g(_ u: Float) -> Float { mix(11.5,2.02,eoK((u-0.05)/2.7,2.3)) }; let tu: Float = 2.35; let hub = cP+V3(0.35,0,0.12); func swing(_ u: Float) -> Float { 0.55*ss(3.0,6.5,u) }
    func C(_ a: Float,_ q: V3) -> V3 { let m = cP+(D*2.02+V3(0.35,0,0.12))*0.5; return m+YR(a).act(q-m) }
    go(&f,2,u,K,{ u in let y = -PI/2-0.35+swing(u); let c = C(swing(u),hub); return Rt(c-YR(y).act(o),y,j: hop(u,tu+0.05,12)) },{ u in var m = MV.umb(2); m.nr.y = -0.5*ss(1.2,2.0,u); m.h.y = hopSq(u,tu+0.05,12); return m }) { $0.prop = 2; $0.pp = MV.ub; $0.pq = MV.umbQ(0,0.35*u+1.4*ss(tu,tu+0.9,u)) }
    go(&f,1,u,K,{ u in let y = PI/2-0.35+swing(u); let c = C(swing(u),cP+D*g(u)); return Rt(c-YR(y).act(o),y,j: hop(u,tu+0.35,10)) },{ u in var m = MV.umb(1); m.h.y = hopSq(u,tu+0.35,10); return m }) { $0.prop = 2; $0.pp = MV.ub; $0.pq = MV.umbQ(0,-0.4*u-1.6*ss(tu,tu+1.0,u)) }
    f.lamps.append(lmp(cP+V3(4,8,3),1.4,V3(1,0.90,0.76),330)); f.lamps.append(lmp(cP+V3(-4,7,-3),1.2,V3(0.66,0.84,1.0),230)); foc(&f,cP+V3(0,1.6,0),1); f.fade = V4(0,0,0,ss(4.70,5.14,u)) }
  S(36,B(84),{ u in edCam(B(84)+u) }) { f,e,u in }
  _ = (nite,warmL) }
infix operator |> : AdditionPrecedence
func |> (_ a: Cam,_ f: (Cam) -> Cam) -> Cam { f(a) }
extension M4 { func act(_ v: V3) -> V3 { (self*V4(v,0)).xyz3 } }
