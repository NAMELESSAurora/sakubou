import Foundation
import simd
// ───────── 第十一稿的镜头 ─────────
func sbEleven() { if ProcessInfo.processInfo.environment["OLD9"] != nil { return }
  func S(_ i: Int,_ bg: Float,_ cam: @escaping (Float) -> Cam,_ put: @escaping (inout Fr,inout Env,Float) -> Void) { let (a0,b0) = span9(i); sb[i] = S8(a: a0,b: b0,bg: bg,cam: cam,put: put); rigs9[i] = nil }
  let mz: Float = atan2(0.070,0.984), mo = V3(cos(mz),0,sin(mz)); let cP = sbP, K = sbK, zc = V3(uX,1.45,0); let nite = V3(0.62,0.74,1.0), warmL = V3(1.0,0.80,0.56), gold = V3(1.0,0.78,0.46), cyan = V3(0.46,0.92,1.0); let Q = Chibi.Q; let b1: Float = 60/93
  func dark(_ e: inout Env,_ O: V3,_ w: Float,_ R: Float = -40) { e.dusk = V4(O,w); e.duskB = V4(R,0,0,0) }
  func noG(_ f: inout Fr) { f.dyn = f.dyn.filter { !($0.key.hasPrefix("@g") && $0.key.dropFirst(2).allSatisfy { $0.isNumber }) } }
  func noPP(_ f: inout Fr) { f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") } }
  func orb(_ c: V3,_ a: Float,_ r: Float,_ h: Float,_ l: V3,_ fov: Float,_ ro: Float = 0) -> Cam { Cam(c+V3(cos(a)*r,h,sin(a)*r),c+l,fov,ro) }
  func calm(_ u: Float,_ s: Float) -> Mo { pose { $0.hL = V3(12,-19,8); $0.hR = V3(-12,-19,8); $0.eL = V3(0.7,-0.9,-0.2); $0.eR = V3(-0.7,-0.9,-0.2); $0.nr = V3(0.02,0.08*sin(u*0.7+s),0.05*sin(u*0.9+s*2)); $0.hr.z = 0.02*sin(u*0.8+s) } }
  func open(_ u: Float) -> Mo { pose { $0.hL = V3(24,-9+1.5*sin(u*1.6),7); $0.hR = V3(-24,-9-1.5*sin(u*1.6),7); $0.nr = V3(-0.08,0,0.06*sin(u*1.3)); $0.hr.z = 0.03*sin(u*1.3) } }
  /// 水面上那几片发光的浮板，近看是硬边的色块，不要
  func noFl(_ f: inout Fr) { for k in ["@u_f0","@u_f1","@u_f2"] { f.dyn[k] = nil } }
  func up(_ u: Float) -> Mo { pose { $0.hL = V3(12,-18,8); $0.hR = V3(-11,5,22); $0.eR = V3(-1,-0.4,-0.1); $0.nr = V3(-0.26,0,0.04); $0.cr.x = -0.04 } }
  func brolly(_ f: inout Fr,_ u: Float,_ p: @escaping (Float) -> V3,_ y: @escaping (Float) -> Float,_ mo: @escaping (Float) -> Mo = { u in pose(MV.umb(2)) { $0.nr = V3(-0.04,0.08*sin(u*0.7),0.04*sin(u*0.9)); $0.hL = V3(11,-19,9) } }) { go(&f,2,u,K,{ u in Rt(p(u),y(u)) },mo) { $0.prop = 2; $0.pp = MV.ub; $0.pq = MV.umbQ(0.02,0.35*u) } }
  /// 镜头和被拍的东西之间收掉小件；贴着镜头的也收
  func clean(_ f: inout Fr,_ to: V3,_ r: Float) { openWay(&f,f.cam.p,to,r,["@pp","@gl","@cl","@ne","@um","@ml","@pst","@st","@lp"]) }

  // ── 201 八音盒。先在伞的正上方，伞转、镜头也转；转着转着翻下来，从大鸟居两根柱子中间退出去，城一圈圈长到镜头跟前 ──
  do { let bk = -mo; let yB = atan2(-mo.x,-mo.z)
    /// 仰角、离得多远
    func el(_ u: Float) -> Float { mix(PI/2,0.30,shove(u-3.3,1.05)) }; func rr(_ u: Float) -> Float { 4.0+5.0*(1-exp(-max(-0.5,u)/1.7))+0.12*u+58*pow(shove(u-3.5,0.72),1.35) }
    func spin(_ u: Float) -> Float { -0.95*exp(-max(-0.6,u)/1.1)-0.62*(1-shove(u-1.5,0.62)) }
    S(201,112.2,{ u in let th = el(u), r = rr(u), q = 1-(th-0.30)/(PI/2-0.30); let b = YR(spin(u)).act(bk); let c = cos(th), s = sin(th); let p = cP+b*(r*c)+V3(0,r*s,0); let l = cP+V3(0,6.4*q*q,0)+mo*(7*q*q); let F = normalize(l-p); let U0 = V3(0,c,0)-b*s; let R = normalize(cross(F,U0)); return Cam(p: p,f: F,u: cross(R,F),fov: mix(58,40,s5(q))) }) { f,e,u in let q = 1-(el(u)-0.30)/(PI/2-0.30); noG(&f); noPP(&f); f.dyn["@u_fs"] = nil; let R = 230*pow(ss(3.6,9.8,u),1.25); growCity(&f,cP,R); dark(&e,cP,mix(0.90,0.12,ss(3.2,7.6,u)),max(R,1))
      let on = ss(0.25,1.3,u); for j in (f.dyn["@u_is"] ?? []).indices { f.dyn["@u_is"]![j].col = V4(V3(4.6,4.9,5.6)*on+V3(0.2,0.2,0.3),0.10*on) }; /* 横梁从头到尾原大：镜头一直在它底下，退出去的时候自然从画面上沿露出来。原来是从池心缩着长出来的，正好从镜头跟前穿上来 */
      func y1(_ u: Float) -> Float { yB+0.5+1.5*exp(-max(-0.6,u)/1.6)-0.16*u }; let o1 = V3(-24,0,17)*(Chibi.S*K); brolly(&f,u,{ u in cP-YR(y1(u)).act(o1)*(1-ss(4.0,7.5,u)) },y1) { u in pose(MV.umb(2)) { $0.hL = V3(11,-19,9); $0.nr = V3(-0.10*ss(4,6,u),0.10*sin(u*0.7),0.04) } }
      f.moon = q > 0.4 ? V4(normalize(mo+V3(0,0.245,0.02)),0.085) : f.moon; f.lamps.append(lmp(cP+V3(5,9,3),1.6,V3(0.80,0.88,1.0),mix(820,0,ss(3.4,5.4,u)))); lit(&f,cP,K,yB+0.7,nite,16*ss(3,5,u),yB+PI-0.5,V3(1,0.86,0.66),30*ss(3,5,u)+2)
      flakes(&f,cP,12,10,150,0.055,V3(1.0,0.86,0.92),u+20,0.85); /* 全片第一次变成小模型：镜头刚开始往下翻就慢慢来，城长出来的时候正好化开 */ toy(&f,&e,cP+V3(0,1.6,0),toyK([(1.6,0.10),(8.2,1)],u)) } }

  // ── 202 从高处俯冲：越过河上的鸟居、穿进金月轮，慢下来，停在她面前 ──
  do { let G = Glide([(-0.2,V3(186,92,30),V3(70,20,4),58),(1.1,V3(140,56,14),V3(48,16,4),60),(2.2,V3(98,28,1),V3(14,17,5),60),(3.2,V3(56,17,3.5),V3(0,14,2),58),(4.2,V3(16,14.5,5.2),V3(-40,8,-4),52),(5.3,V3(-9,12.5,1.5),cP+V3(0,4.2,0),42),(6.8,V3(-24,10.4,-4),cP+V3(0,2.9,0),35),(8.6,V3(-30,9.3,-8),cP+V3(0,2.6,0),31),(10.4,V3(-31.5,8.7,-13),cP+V3(0,2.5,0),29)],0.30,bank: 0.07,cap: 0.26)
    S(202,112.6,{ u in G.cam(u) }) { f,e,u in f.holo = []; /* 海上的大全息被红碗切掉上半身，1:42 看着像穿模，收掉 */ noG(&f); noPP(&f); clean(&f,f.cam.p+f.cam.f*22,5); dark(&e,cP,0.18*ss(4,6,u)); let y = PI/2-0.3; brolly(&f,u,{ _ in cP },{ u in y+0.35*sin(u*0.45) }) { u in pose(MV.umb(2)) { $0.hL = mix(V3(11,-19,9),V3(17,0,18),ss(6.6,8.2,u)); $0.nr = V3(-0.14*ss(6.4,7.8,u),0.05,0.05) } }
      lit(&f,cP,K,y-0.6,V3(1,0.92,0.84),30,y+PI-0.4,nite,40); flakes(&f,cP,10,10,120,0.06,V3(1.0,0.74,0.84),u+50,0.9*ss(3,5,u)); let k = ss(4.4,7.0,u); let L = length(cP-f.cam.p); toy(&f,&e,cP+V3(0,1.6,0),toyK([(0,1),(1.5,0.42),(3.2,0.42),(7.4,1.10)],u),fd: 1/mix(1/max(26,L*0.58),1/L,ss(3.0,5.8,u))); e.shut = mix(0.50,0.35,k) } }

  // ── 203 小船载着她进城：船迎面来，从镜头旁边过去，镜头转过身、升起来，整座城在她前头 ──
  let kI: Float = 0.80
  func boatAt(_ s: Float,_ u: Float) -> V3 { V3(s,0.22+0.02*sin(u*1.7),rvC(s)) }
  func boatYw(_ s: Float) -> Float { -atan((rvC(s+1)-rvC(s-1))/2) }
  func boat(_ f: inout Fr,_ s: Float,_ u: Float,_ fw: Float) { f.dyn["@bt"] = f.dyn["@bt"]?.map { let p = $0.m[3]; return gone($0,p.x > 128 ? 1 : 1-ss(36,44,p.x)) } /* 她这条船走的整段河别的船都不在，免得走近走远时整条蹦出来 */; f.add("@bt",vin(T4(boatAt(s,u))*YR(boatYw(s)+(fw < 0 ? PI : 0))*R4(0.02*sin(u*1.3),V3(1,0,0)))) }
  do { func s3(_ u: Float) -> Float { 111-2.6*u }; func rc(_ x: Float,_ y: Float,_ z: Float) -> V3 { V3(x,y,rvC(x)+z) }
    let G = Glide([(-0.2,rc(92.5,1.7,0.9),rc(110,1.9,0),36),(2.0,rc(92.8,2.0,1.6),rc(105,1.5,0),36),(4.0,rc(93.6,2.8,3.6),rc(100.8,1.1,0),40),(5.6,rc(97.5,4.0,5.4),rc(95.8,0.9,0),42),(7.2,rc(102.5,6.4,3.4),rc(90.0,1.4,0),44),(9.0,rc(104.8,10.8,1.0),rc(74,4.2,0),46),(10.5,rc(105.4,14.8,0.2),rc(56,8.0,0),48)],0.42,bank: 0.05,cap: 0.12)
    S(203,112.2,{ u in G.cam(u) }) { f,e,u in f.holo = []; noG(&f); noPP(&f); for k in Array(f.dyn.keys) where k.hasPrefix("@sg") { f.dyn[k] = f.dyn[k]!.map { $0.m[3].x > 88 && $0.m[3].x < 124 ? gone($0) : $0 } }; clean(&f,boatAt(s3(u),u)+V3(0,1,0),3.4); let s = s3(u); boat(&f,s,u,-1)
      go(&f,1,u,kI,{ u in Rt(boatAt(s3(u),u)+YR(boatYw(s3(u))).act(V3(-bow6,bowY,0)),-PI/2+boatYw(s3(u)),fly: true) },{ u in seq(u,[(-2,calm(u,1)),(5.8,pose(calm(u,1)) { $0.nr.x = -0.24; $0.hL = V3(9,-9,19); $0.hR = V3(-9,-9,19) })],1.0) }) { $0.gait = 0 }
      let b = boatAt(s,u)+V3(-bow6,bowY,0); lit(&f,b,kI,-PI/2+0.7,V3(1,0.90,0.74),20,PI/2-0.5,nite,30); flakes(&f,b,9,7,120,0.05,V3(1.0,0.78,0.86),u*1.5+9,0.9); f.lamps.append(lmp(b+V3(-1.5,1.4,0),0.25,warmL,14)); toy(&f,&e,b+V3(0,0.8,0),toyK([(0,1.05),(5.5,1.05),(9.6,0.85)],u)) } }

  // ── 204–206 绕着小台匀速走，每过一根近处的柱子翻一页：两个人 → 只剩かぐや → 城里的圆池和ヤチヨ。构图不动，只有人和世界在换 ──
  do { let T0 = B(45), c0 = zc+V3(-2,0,0.4), pE = V3(-322.4,1.45,0.4)
    func ang(_ g: Float) -> Float { PI+0.62-0.095*g }; let kr: Float = 34
    func cm(_ c: V3,_ g: Float) -> Cam { orb(c,ang(g),kr,mix(12.5,17.5,ss(-1,14,g)),V3(0,3.5,0),25,0.03*sin(g*0.5)) }
    /// 翻页的柱子立在镜头圈里一点点，镜头自己走过去就把它带过画面
    func post(_ f: inout Fr,_ c: V3,_ gc: Float) { let k = cm(c,gc); f.add("@p_pl",vin(T4(k.p+k.f*2.6)*YR(atan2(k.f.x,k.f.z))*S4(V3(0.36,0.29,0.31)),V3(1,1,1),1)) }
    /// 门柱离镜头近，压暗一点，字才看得清
    func dimP(_ f: inout Fr,_ g: Float) { for k in f.dyn.keys where ["@u_pil","@u_sid","@u_tie"].contains(where: { k.hasPrefix($0) }) { for j in f.dyn[k]!.indices { let c = f.dyn[k]![j].col; f.dyn[k]![j].col = V4(c.xyz3*g,c.w*g) } } }
    let g1 = B(46,3)-T0, g2 = B(48)-T0
    S(204,112.9,{ u in cm(c0,u) }) { f,e,u in f.holo = []; noFl(&f); f.dyn["@u_st"] = nil; let a = zc+V3(0.8,0,1.9), b = zc+V3(0.8,0,-1.7)
      go(&f,1,u,K,{ u in Rt(a,-PI/2-0.75) },{ u in seq(u,[(-2,calm(u,1)),(1.7,pose(calm(u,1)) { $0.hR = V3(-14,-8,18); $0.nr.z = 0.06 })],0.8) }); go(&f,0,u,K,{ u in Rt(b,-PI/2+0.75) },{ u in seq(u,[(-2,calm(u,0)),(2.6,pose { $0.hL = V3(14,-13,16); $0.hR = V3(-14,-13,16) })],0.8) })
      lit(&f,a,K,-PI/2-0.4,V3(0.70,0.90,1.0),20,1.2,warmL,30); lit(&f,b,K,-PI/2+0.4,warmL,18,1.3,nite,28); post(&f,c0,g1); dimP(&f,0.22); toy(&f,&e,zc+V3(1,1.4,0),1) }
    S(205,119.6,{ u in cm(c0,u+g1) }) { f,e,u in f.holo = []; noFl(&f); f.dyn["@u_st"] = nil; go(&f,0,u,K,{ u in MV.soloRt(u/b1,pE,-PI/2,short: true) },{ u in MV.solo(u/b1,short: true) },eye: MV.soloEye(u/b1,short: true),m: MV.stageLip(B(46,3)+u,u/b1,0)) { MV.soloRole(&$0) }; lit(&f,pE,K,-1.6,V3(1,0.90,0.78),24,1.3,nite,30); post(&f,c0,g1); post(&f,c0,g2); dimP(&f,0.22); toy(&f,&e,pE+V3(0,1.4,0),1) }
    S(206,112.7,{ u in cm(cP,u+g2) }) { f,e,u in noG(&f); noPP(&f); dark(&e,cP,0.2); brolly(&f,u,{ _ in cP },{ u in -1.9+0.30*u }) { u in pose(MV.umb(2)) { $0.hL = mix(V3(20,-13,7),V3(12,-16,12),ss(1.2,2.6,u)); $0.nr = V3(-0.04,0,0.05) } }; clean(&f,cP+V3(0,2,0),4); lit(&f,cP,K,-1.6,V3(1,0.92,0.84),22,1.2,nite,30); post(&f,cP,g2); flakes(&f,cP,10,10,110,0.06,V3(1.0,0.74,0.84),u+44,0.9); toy(&f,&e,cP+V3(0,1.4,0),1) } }

  // ── 207 三人 live：第一级贴近一些、看满一小节半，让人看清她们唱跳；再往外推两级。人 → 大盃 → 整座城。推的那一下有劲，后面一直滑 ──
  do { let kP = soW(-3.4,0.02,0), iP = soW(0.6,0.02,5.0), yP = soW(0.6,0.02,-5.0); let T = 6*b1, T2 = 9*b1
    func lr(_ u: Float) -> Float { log(16.5)-0.010*u+(log(104.0)-log(16.5))*shove(u-T+0.10,3.4)+(log(250.0)-log(104.0))*shove(u-T2+0.10,3.4) }
    S(207,149.2,{ u in let r = exp(lr(u)); let s1 = shove(u-T+0.1,3.4), s2 = shove(u-T2+0.1,3.4); let az = PI+0.50-0.045*u+0.30*s1-0.62*s2, el = 0.23+0.27*s1-0.16*s2; return Cam(soW(cos(az)*cos(el)*r,2+sin(el)*r,sin(az)*cos(el)*r),soW(2+30*s2,3.5-7.4*s1-8*s2,-20*s2),mix(mix(40,40,s1),44,s2),0.10*(s1*(1-s1)+s2*(1-s2))) }) { f,e,u in noG(&f); f.tra = []; let c0 = f.cam.p; let cn = V2(-0.93,-0.36); /* 镜头这半边的吊件整镜都收掉，不按远近缩放：以前灯箱和笋会当着镜头长出来 */ f.dyn["@w_sh"] = f.dyn["@w_sh"]?.map { dot(normalize(V2($0.m[3].x-sX,$0.m[3].z-sZ)),normalize(cn)) > 0.80 ? gone($0) : $0 }; for k in ["@v_rod","@v_mst","@v_sp","@v_h0","@v_h1"] { f.dyn[k] = f.dyn[k]?.map { dot(V2($0.m[3].x-sX,$0.m[3].z-sZ),cn) > 0 ? gone($0) : $0 } }
      /* 第一级人看得最清楚：台面压暗，场子里的粉灯收弱、偏白，小人才留得住自己的颜色；往外推时再满场粉光 */ do { let w1 = 1-shove(u-T+0.1,3.4), kf = mix(1,kn("st_fl",0.20),w1), kl = mix(1,kn("st_lp",0.34),w1), ds = kn("st_ds",0.70)*w1; for k in ["@v_fc","@v_fl"] { f.dyn[k] = f.dyn[k]?.map { var o = $0; o.col.w *= kf; return o } }; f.lamps = f.lamps.map { let l = dot($0.2,V3(0.30,0.59,0.11)); return ($0.0,$0.1,mix($0.2,V3(1.0,0.94,1.04)*l*1.15,ds)*kl) } }
      for (w,p) in [(0,kP),(1,iP),(2,yP)] { go(&f,w,u,K,{ u in MV.stageRt(u/b1,w,p,-PI/2) },{ u in MV.stage(u/b1,w) },eye: MV.stageEye(u/b1,w),m: MV.stageLip(B(50)+u,u/b1,w)) { MV.stageRole(&$0,w) }; lit(&f,p,K,-PI/2,V3(1,0.94,0.90),kn("st_key",34),PI/2,[V3(1,0.80,0.56),V3(0.4,0.9,1),V3(0.7,0.6,1)][w],20) }
      let s1 = shove(u-T+0.1,3.4), s2 = shove(u-T2+0.1,3.4); f.fog.x *= mix(1,0.35,s2); f.fog.y *= mix(1,0.5,s2); let k5 = mix(1,3.6,s2); for k in f.dyn.keys where ["@tw","@mc","@pg","@tn","@na","@ne","@gl","@cl","@ml","@st","@mt","@mr","@rg"].contains(where: { k.hasPrefix($0) }) { for j in f.dyn[k]!.indices { f.dyn[k]![j].col.w *= k5 } }; /* 大全息只在第一级放：机位低，看得见全身；镜头一升起来就收，不然只剩一片白裙子。角上那几串灯挡在人前头的也收掉 */ let hq = 1-ss(T-0.25,T+0.30,u); f.holo = []; /* 第十三稿：镜头近了，全息退到台后面去，整个人都在画面里，虚着当背景；字牌挂在人和全息中间 */ if hq > 0.01 { let F = V3(0.909,0,0.417), R = V3(-0.417,0,0.909); for (n,o,c,g) in [("ya_live",Float(-11.5),V3(0.70,0.66,1.0),Float(1.5)),("kg_live",Float(0),V3(1.0,0.62,0.66),Float(1.5)),("ir_live",Float(11.5),V3(0.40,0.86,1.0),Float(1.5))] { let q = soW(2,2.2+0.12*sin(u*1.4+o),0)+F*(o == 0 ? 21 : 18.5)+R*o; wfBig(&f,n,q,9.4,hq,0.04,c,260,tilt: 0.2,g: g,col: n == "ya_live" ? V3(0.94,0.88,1.0) : n == "kg_live" ? V3(1.0,0.88,0.94) : V3(0.92,0.90,1.0)) } }; let cd = normalize(V2(c0.x-sX,c0.z-sZ)); for k in ["@v_c1","@v_c2"] { f.dyn[k] = f.dyn[k]?.map { gone($0,1-ss(0.35,0.72,dot(normalize(V2($0.m[3].x-sX,$0.m[3].z-sZ)),cd))) } }; /* 正后方那一串正好挡在中间那张全息前头：第一级先吊高在画外，镜头往外推的时候跟着落下来 */ let upC = 24*(1-s5((u-T-0.1)/1.7)); if upC > 0.01 { for k in ["@v_c1","@v_c2"] { f.dyn[k] = f.dyn[k]?.map { var o = $0; if dot(normalize(V2(o.m[3].x-sX,o.m[3].z-sZ)),cn) < -0.6 { o.m[3].y += upC }; return o } } }; toy(&f,&e,mix(kP+V3(3.0,1.5,0),soW(0.6,1.5,0),max(s1,s2)),mix(1,0.85,s1),15,mix(0.15,0.19,s1)); e.shut = 0.45 } }

  // ── 208 她一松手，镜头就骑着那支光：掠海、过山门、穿鸟居、贴河、钻月轮，一直上到月亮跟前 ──
  do { let D = normalize(V3(0.94,0.225,-0.235)), t0: Float = 4*b1; func rz(_ x: Float,_ y: Float) -> V3 { V3(x,y,rvZ(x)) }
    let pt: [(Float,V3,Float)] = [(-0.2,zc+V3(-33,5.4,10.5),42),(1.4,zc+V3(-32.4,5.7,9.2),42),(2.5,zc+V3(-30,6.0,6.8),43),(3.4,zc+V3(-15,6.8,2.4),50),(4.1,zc+V3(8,7.0,0.2),58),(4.9,V3(-278,5.2,0),62),(5.7,V3(-226,6.4,0),64),(6.35,V3(-180,10.6,0),64),(6.95,V3(-140,12,0.6),64),(7.6,V3(-97,11.4,-4.6),64),(8.2,V3(-60,10.8,-7.0),62),(8.8,rz(-24,11.8),62),(9.45,V3(14,15.5,5.0),60),(10.1,V3(44,30,8.0),58),(10.9,V3(74,68,1),54),(11.9,V3(118,122,-12),48),(13.0,V3(176,172,-28),42)]
    let P = Glide(pt.map { ($0.0,$0.1,$0.1,50) },0.20); func pos(_ u: Float) -> V3 { P.at(u).p }
    let G = Glide(pt.map { q in let a = q.0; let ah = pos(a+0.55); let w = ss(9.9,11.2,a), w0 = 1-ss(2.4,3.6,a); let l = mix(ah,q.1+D*60,w); return (a,q.1,w0 > 0 ? mix(l,q.1+V3(38,3.8,-8.0),w0) : l,q.2) },0.22,bank: 0.09,cap: 0.34)
    let h0 = zc+V3(2.2,2.7,0)
    /// 光箭：从弦上出去，跑到镜头前头，绕着镜头要走的路打转
    func arw(_ u: Float) -> V3 { let w = ss(t0,t0+1.5,u); let c = G.cam(u); let q = pos(u+mix(0.36,0.40,w))+right(c)*(1.7*sin(u*2.4)*w)+upv(c)*((0.9*cos(u*1.9)-0.5)*w); let x = max(0,u-t0); let s = h0+D*(26*x+70*x*x); return mix(s,q,ss(t0+0.15,t0+1.25,u)) }
    S(208,112.9,{ u in G.cam(u) }) { f,e,u in f.holo = []; noFl(&f); noG(&f); noPP(&f); clean(&f,f.cam.p+f.cam.f*26,4.5); f.dyn["@u_st"] = nil; let p = zc+V3(1.0,0,0); f.moon = V4(D,0.105+0.42*pow(ss(10.2,13.1,u),1.6)); f.key = D
      if u < 5.2 { go(&f,1,u,K,{ u in Rt(p,PI/2) },{ u in seq(u,[(-2,pose { $0.hL = V3(12,2,24); $0.hR = V3(-8,0,20); $0.eR = V3(-1,0.1,-0.5); $0.nr = V3(-0.22,0,0); $0.cr = V3(-0.06,-0.25,0) }),(0.7,pose { $0.hL = V3(11,6,25); $0.hR = V3(-21,3,6); $0.eR = V3(-0.9,0.2,-0.7); $0.nr = V3(-0.26,0,0); $0.cr = V3(-0.08,-0.35,0) }),(t0-0.03,pose { $0.hL = V3(12,5,24); $0.hR = V3(-22,1,2); $0.nr = V3(-0.28,0,0); $0.cr = V3(-0.06,-0.30,0) }),(t0+1.0,pose { $0.hL = V3(12,-17,9); $0.hR = V3(-12,-17,9); $0.nr = V3(-0.30,0,0) })],u < t0-0.1 ? 1.3 : 0.18) }) { $0.gait = 0 }; lit(&f,p,K,-PI/2+0.5,V3(1,0.86,0.62),22,PI/2,V3(0.52,0.84,1.0),34) }
      if u > 0.8 && u < t0 { let k = ss(0.8,t0,u); grain(&f,h0,0.05+0.12*k,10*k+1,D,0) }
      if u >= t0 { let q = arw(u); grain(&f,q,mix(0.30,0.62,ss(t0,t0+1.2,u)),160,normalize(arw(u-0.03)-q),0); var v: [Ins] = []; let pts = (0...70).map { arw(max(t0,u-0.42*Float($0)/70)) }; let cm = f.cam; /* 彗尾：靠近镜头就淡掉，不许从镜头跟前扫过去 */ func fd(_ P: [V3],_ x: Float) -> Float { ss(5,15,dot(P[min(70,max(0,Int(x*70+0.5)))]-cm.p,normalize(cm.f))) }; silk(f,&v,pts,{ x in 0.46*(1-x) },{ x in 1.5*pow(1-x,1.4)*fd(pts,x) },{ x in mix(V3(1,0.94,0.76),V3(0.52,0.86,1.0),x) },0.4); for i in 0..<3 { let ph = Float(i)*2.1; let ps = (0...70).map { j -> V3 in let a = max(t0,u-0.62*Float(j)/70); let c = G.cam(a); let r = 0.5+0.9*Float(j)/70; return arw(a)+right(c)*(r*cos(a*7+ph))+upv(c)*(r*sin(a*7+ph)) }; silk(f,&v,ps,{ x in 0.09*(1-x) },{ x in 1.0*(1-x)*fd(ps,x) },{ _ in i == 0 ? V3(1,0.8,0.5) : V3(0.6,0.9,1) },0.3) }; f.tra.append(("puff+",v)); f.lamps.append(lmp(q,0.4,V3(1,0.86,0.62),90)) }
      let k = ss(2.7,4.2,u); toy(&f,&e,p+V3(0,1.4,0),toyK([(1.6,0.85),(4.0,0.16),(9.6,0.16),(12.6,0.45)],u),fd: 1/mix(1/max(2,dot(p-f.cam.p,f.cam.f)),1/48,ss(2.5,3.5,u))); e.shut = mix(0.35,0.55,k); f.fade = V4(mix(V3(0.84,0.95,1.0),paperC,ss(12.2,12.75,u)),pow(ss(12.2,12.86,u),2)) } }

  // ── 210–212 告别 live。海上的阶梯金字塔 ──
  func sea9(_ f: inout Fr,_ e: inout Env) { noG(&f); noPP(&f); f.tra = []; f.holo = []; for k in ["@u_is","@u_ib"] { f.dyn[k] = nil }; f.moon = .zero; f.key = normalize(V3(-0.42,0.72,0.34)); f.keyc = V3(0.60,0.72,1.0); e.bow = .zero; e.wet = .zero }
  func beam(_ f: inout Fr,_ t: Float,_ g: Float) { var v: [Ins] = []; for (i,c) in [V3(0.24,1.0,0.78),V3(1.0,0.62,0.32),V3(0.24,1.0,0.78),V3(1.0,0.62,0.32)].enumerated() { let s: Float = i < 2 ? -1 : 1; let a = pyO+V3(30,2,s*(46+20*Float(i%2))); let d = normalize(V3(0.10,1,s*(0.20+0.14*Float(i%2))+0.05*sin(t*0.5+Float(i)))); silk(f,&v,(0...20).map { a+d*(Float($0)*8.4) },{ _ in 1.6 },{ q in 0.26*g*(1-q)*(1-q) },{ _ in c },0.8) }; f.tra.append(("puff+",v)) }
  let kD = pyO+V3(-5.0,pyTop+0.03,0)
  do { let G = Glide([(-0.2,pyO+V3(-262,4.6,-26),pyO+V3(0,22,1),40),(1.6,pyO+V3(-218,5.0,-13),pyO+V3(0,24,0),42),(3.4,pyO+V3(-170,6.4,-3.5),pyO+V3(0,28,0),44),(5.3,pyO+V3(-134,11,-1),pyO+V3(0,32.5,0),44)],0.40,bank: 0.05,cap: 0.10)
    S(210,112.9,{ u in G.cam(u) }) { f,e,u in sea9(&f,&e); e.sea.x = 1.25; e.sea.z = 0; let on: (Int) -> Float = { i in let t = b1*(0.8+0.74*Float(i)); return ss(t-0.05,t+0.45,u)*(1+0.7*exp(-max(0,u-t-0.1)*3)) }; let lm = ss(b1*6.3,b1*7.7,u); pyAt(&f,u,on,lm); pyLan(&f,u,ss(0,3.4,u)); beam(&f,u,ss(3.2,4.6,u))
      go(&f,0,u,K,{ u in MV.soloRt(u/b1,kD,-PI/2) },{ u in MV.solo(u/b1) },eye: MV.soloEye(u/b1),m: MV.stageLip(B(58)+u,u/b1,0)) { MV.soloRole(&$0) }; lit(&f,kD,K,-PI/2+0.4,V3(1,0.88,0.76),20*on(6),PI/2,cyan,24*lm); toy(&f,&e,pyO+V3(0,14,0),0.60,15,0.20) } }
  // 211 月亮上往下看。塔是一张方的曼荼罗，金光一圈圈往外推，紫伞一圈比一圈近
  do { let pu = V3(0.70,0.62,1.0); _ = pu
    S(211,112.9,{ u in let a = 0.10+0.085*u; let h = pyTop+146-9.5*u-26*shove(u-5.6,1.2); let p = pyO+V3(-15+0.9*u,h,0); let U = V3(cos(a),0,sin(a)); let F = normalize(pyO+V3(-1.5,pyTop,0)-p); let R = normalize(cross(F,U)); return Cam(p: p,f: F,u: cross(R,F),fov: 42) }) { f,e,u in sea9(&f,&e); f.keyc *= 1.7; e.sea.z = 0; e.sea.x = 0.75; let bt = u/b1
      // 光浪：每两拍一道，五道。头四道一道比一道大，月盘从一弯细月长到满月；第五道是满月，浪走到伞阵跟前就散了
      func wr(_ x: Float) -> Float { 5+kn("w_r1",62)*(1-exp(-kn("w_r2",1.35)*x))+kn("w_r3",9.0)*x } /* 冲出去，过了伞阵就慢下来，让纹样看得清 */; func wx(_ r: Float) -> Float { var a: Float = 0, b: Float = 12; for _ in 0..<24 { let m = (a+b)/2; if wr(m) < r { a = m } else { b = m } }; return (a+b)/2 }
      var wv: [(Float,V3,Float)] = [], pw = [V4](repeating: .zero,count: 6); pw[0] = V4(pyO.x,pyO.z,pyR(0),1); var ph: Float = 0.17, inh: (Float,Float) = (0,0)
      for k in 0..<5 { let x = bt-1-2*Float(k); let kf = Float(k); ph = mix(ph,[Float(0.34),0.50,0.66,0.83,1.0][k],ss(-0.10,0.55,x)); if x > -0.72 && x < 0 { let q = -x/0.72; inh = (mix(7,34,pow(q,1.5)),ss(1,0.55,q)*ss(0,0.12,q)) }
        if x < 0 { continue }; let r = k == 4 ? 5+kn("w_r5",23)*(1-exp(-1.9*x)) : wr(x); let g = ss(0,0.12,x)*(k == 4 ? 1-ss(2.0,2.5,x) : 1-ss(2.9,3.6,x)); pw[k+1] = V4(r,g*(0.92+0.05*kf),kf,x); if r < 92 { wv.append((r,k == 4 ? V3(0.80,0.86,1.0) : k%2 == 0 ? gold : cyan,g*(k == 4 ? 0.5*(1-ss(0.5,1.2,x)) : 1-ss(62,92,r)))) } }
      pw.append(V4(ph,inh.0,inh.1,8.4)); do { let R = cross(f.cam.f,f.cam.u); pw.append(V4(pyTop,pyM,pyH,atan2(R.z,R.x))) }; e.pw = pw
      e.slamA = V4(pyO.x,pyO.z,pyR(0)+3,(bt-1-wx(pyR(0)+3))*b1); e.slamB = V4(kn("w_a",1.25),kn("w_v",70)*0.558,13,-100)
      for q in wv where q.2 > 0.02 { for j in 0..<16 { let a = Float(j)*PI/8+0.2; let d = V3(cos(a),0,sin(a)); let m = max(abs(d.x),abs(d.z)); let y = max(0,min(pyTop,(pyR(0)-q.0*m)/pyM*pyH+pyH)); f.lamps.append(lmp(pyO+d*q.0+V3(0,y+4.0,0),1.0,q.1,kn("w_l",620)*q.2)) } }
      // 塔开头是暗的，每过一道浪就多亮起一截
      let lvl = 0.42+0.13*(0..<4).reduce(Float(0)) { $0+ss(0.2,1.4,bt-1-2*Float($1)) }; pyAt(&f,u+6,{ _ in lvl },1,wv.map { ($0.0,$0.1,$0.2*kn("w_m",0.42)) },flat: 1)
      // 伞阵：第 k 圈走进来，站一拍，被浪头掀起来，打着旋朝四面飞出画面；下一圈站得更近。最后一圈，浪没推动
      for k in 0..<5 { let rs = pyR(k)-4.3; let x = bt-2*Float(k); let x0: Float = k == 0 ? 0.9 : 0.52; if x < -x0 { continue }; let q = 1-shove((x+x0)*b1,k == 0 ? 3.6 : 4.3); var r = rs+(114-1.5*Float(k)-rs)*q; if k > 0 { let rw = wr(x+1); r += 11*exp(-pow((rw-r-2)/10,2)) } /* 从画外飘进来；上一道浪迎面撞上，先被顶得往后一荡，浪过去了再逼上来 */; if k == 4 { pyRing(&f,u,r,11-k,{ _ in 0 },k+3,8.5*ss(0.01,0.20,q)); continue }; let own: (Float) -> Float = { d in (x-1-wx(d*(rs/max(rs,r))-1.5))*b1 } /* 浪头是圆的：每边正中那几把先飞，四角的后飞 */; if x < 0.9 { pyRing(&f,u,r,11-k,{ _ in 0 },k+3,8.5*ss(0.01,0.20,q)) } else { pyRing(&f,u,r,11-k,{ _ in 0 },k+3,8.5*ss(0.01,0.20,q),own); pyBlow(&f,u,rs,11-k,own,k+3) } }
      go(&f,0,u,K,{ u in Rt(kD,-PI/2) },{ u in open(u) }); go(&f,1,u,K,{ u in Rt(pyO+V3(-pyLd(5),pyY(5)+0.02,-3.4),-PI/2) },{ u in calm(u,1) }); f.lamps.append(lmp(kD+V3(0,5,0),0.7,V3(1,0.90,0.74),240)); toy(&f,&e,kD,0.62,15,0.22) } }
  // 212 伞往两边让开。沿着台阶升上去，她进了圆里
  do { let G = Glide([(-0.2,pyO+V3(-94,7.5,-13),pyO+V3(0,26,0),46),(1.3,pyO+V3(-80,15,-9),pyO+V3(0,32,0),45),(2.8,pyO+V3(-65,31,-4.5),pyO+V3(0,42,0),42),(4.2,pyO+V3(-52,45,-1.2),pyO+V3(0,49,0),38),(5.3,pyO+V3(-45,49.6,-0.2),pyO+V3(0,pyTop+pyMoonY,0),36)],0.42,bank: 0.04,cap: 0.08); let iD = pyO+V3(-pyLd(5),pyY(5)+0.02,0)
    func rise(_ u: Float) -> V3 { kD+V3(3.0*ss(1.0,3.4,u),10.0*pow(ss(0.6,5.6,u),1.15),0) }
    S(212,112.9,{ u in G.cam(u) }) { f,e,u in sea9(&f,&e); e.sea.x = 1.25; e.sea.z = 0; pyAt(&f,u+14,{ _ in 0.62 },1.0+0.25*ss(2,5,u)); pyLan(&f,u+20,1); beam(&f,u+9,0.8)
      let mk = ss(1.4,4.0,u), ml = mix(1,kn("mn_l2",0.15),mk); f.lamps = f.lamps.map { ($0.0,$0.1,$0.2*(length($0.0-(pyO+V3(0,pyTop+pyMoonY,0))) < 16 ? ml : 1)) } /* 跟 221 一样：越推近，照在月盘上的灯越收，她才从光里显出来 */
      for i in 0..<6 { for s in [Float(-1),1] { for j in 0..<2 { let w = shove(u-0.15-0.16*Float(i)-0.08*Float(j),3.0); let z = s*mix(1.9+3.65*Float(j),4.3+3.7*Float(j),w); let x = -pyLd(i); if i == 5 && j == 0 { continue }; let h = hash2(i*7+j,s > 0 ? 3 : 9); f.add("@p_um",vin(T4(pyO+V3(x,pyY(i)+0.02+0.05*abs(sin(u*4.8+h*6))*(1-w),z))*YR(PI+s*(0.15+0.85*w)+0.12*(h-0.5))*R4(0.10*w,V3(0,0,1))*S4(V3(repeating: 1.0)),V3(1,1,1),0.40)) } } }
      go(&f,0,u,K,{ u in Rt(rise(u),-PI/2+0.25*sin(u*0.8),fly: u > 0.7) },{ u in seq(u,[(-2,calm(u,0)),(0.8,pose { $0.hL = V3(21,-8,9); $0.hR = V3(-21,-8,9); $0.nr = V3(-0.10,0,0.04); $0.gL.x = 0.7; $0.gR.x = 0.7 })],1.0) }) { $0.robe = true; $0.gait = 0; $0.hago = 150; $0.wind = V3(0,-90,0) }; hago9(&f,u,ss(0.3,1.6,u)); go(&f,1,u,K,{ _ in Rt(iD,PI/2) },{ u in seq(u,[(-2,calm(u,1)),(1.4,up(u))],0.9) }) { $0.gait = 0 }
      lit(&f,iD,K,-PI/2,V3(0.7,0.95,1),16,PI/2,V3(1,0.84,0.62),18); let p = rise(u); lit(&f,p,K,-PI/2+0.5,V3(1,0.92,0.84),mix(20,10,mk),PI/2,cyan,mix(24,18,mk)); flakes(&f,p-V3(0,3,0),9,12,140,0.07,V3(0.92,0.98,1.0),-u*4+40,1.0); toy(&f,&e,p+V3(0,1.2,0),0.70,15,0.17) } }
  sbElevenB() }

/// 竹筒、竹林、圆套圆
func sbElevenB() { func S(_ i: Int,_ bg: Float,_ cam: @escaping (Float) -> Cam,_ put: @escaping (inout Fr,inout Env,Float) -> Void) { let (a0,b0) = span9(i); sb[i] = S8(a: a0,b: b0,bg: bg,cam: cam,put: put); rigs9[i] = nil }
  let cP = sbP, K = sbK; let Q = Chibi.Q; let b1: Float = 60/93; let pink = V3(1.0,0.52,0.66), nite = V3(0.62,0.74,1.0), warmL = V3(1.0,0.80,0.56); let kk: Float = 0.46
  func noG(_ f: inout Fr) { f.dyn = f.dyn.filter { !($0.key.hasPrefix("@g") && $0.key.dropFirst(2).allSatisfy { $0.isNumber }) } }
  func gG(_ f: inout Fr) { f.dyn = f.dyn.filter { !$0.key.hasPrefix("@g") } }
  let D9 = V3(cos(Float(5.55)),0,sin(Float(5.55))), yI = atan2(D9.x,D9.z), yK = yI+PI, rI = normalize(cross(D9,V3(0,1,0)))
  func camR(_ e: V3,_ l: V3,_ fov: Float,_ rt: V3,_ roll: Float) -> Cam { let f = normalize(l-e); let r = normalize(rt-f*dot(rt,f)), q = cross(r,f); var c = Cam(p: e,f: f,u: q*cos(roll)+r*sin(roll),fov: fov); c.d = length(l-e); return c }
  func kR(_ M: V3,_ y: Float,_ pitch: Float,_ roll: Float) -> Rt { let q = Q(y,0,1,0)*Q(pitch,1,0,0)*Q(roll,0,0,1); return Rt(M-q.act(V3(0,0.6*kk,0)),q: q) }
  func limp(_ u: Float) -> Mo { pose { $0.hL = V3(12+1.2*sin(u*1.1),-13,20); $0.hR = V3(-14+1.2*sin(u*1.0+2),-16,17); $0.eL = V3(0.8,-0.6,-0.2); $0.eR = V3(-0.8,-0.6,-0.2); $0.cr.x = -0.08; $0.nr = V3(0,0,0.04); $0.fL = V3(1,2.5+sin(u*1.2),8); $0.fR = V3(-1,1+sin(u*1.0+1.5),4); $0.gL.x = 0.8; $0.gR.x = 0.9 } }
  func her(_ f: inout Fr,_ u: Float,_ R: @escaping (Float) -> Rt,_ mo: @escaping (Float) -> Mo,_ hago: Float,_ wd: Float) { go(&f,0,u,kk,R,mo,eye: 0,m: 3) { $0.robe = true; $0.hago = hago; $0.wind = V3(0,-wd,0); $0.hz = 0.8 } }
  /// 灯从底下往上一圈圈灭：y0 以下全灭，往上 w 米渐亮
  func out(_ f: inout Fr,_ y0: Float,_ w: Float,_ lo: Float) { for k in Array(f.dyn.keys) where k != "@far" { f.dyn[k] = f.dyn[k]!.map { var o = $0; let g = mix(lo,1,ss(y0,y0+w,o.m[3].y)); o.col.w *= g; return o } }; f.lamps = f.lamps.map { ($0.0,$0.1,$0.2*mix(lo*0.5,1,ss(y0,y0+w,$0.0.y))) } }
  /// 给井壁补光：一层三盏，暖的冷的隔着来。y0 圆台那儿让开
  func well(_ f: inout Fr,_ y0: Float,_ a: Float,_ b: Float,_ g: Float) { var y = a, k = 0; while y < b { for q in 0..<3 { let th = Float(q)*2*PI/3+Float(k)*1.1; let p = V3(cos(th)*4.4,y+Float(q)*2.4,sin(th)*4.4); let d = length(p-V3(0,y0,0)); f.lamps.append(lmp(p,0.5,[V3(1.0,0.80,0.56),V3(0.66,0.78,1.0),V3(1.0,0.72,0.62)][(k+q)%3],330*g*ss(3.5,12,d)*ss(3,10,length(p-f.cam.p)))) }; y += 11; k += 1 } }
  let N0 = tbN(170.0)
  // 213 往下看。十秒一镜：圆台上小小的两个人，羽衣牵着两头；松脱；圆台沉下去，沉成一枚硬币，灯跟着一圈圈灭
  func fall(_ u: Float) -> Float { let x = max(0,u-2.85); return 0.10*max(0,u)+0.40*x*x+0.235*x*x*x }
  do { let cnT = B(69)-B(65); cutBg9[213] = { u in tbT(N0+fall(u)/DL)-170.0 }; let q3: Float = kk/1.5; let y0: Float = -8.6
    func dk(_ u: Float) -> Float { y0-fall(u) }
    /// 她离圆台多高（没松手以前），跟第十稿那套牵着羽衣的动作一个比例
    func M0(_ u: Float) -> V3 { let w = max(0,u+0.4); return D9*(1.22*q3)+V3(0,(1.90+0.20*w+0.108*w*w)*q3,0) }
    func M(_ u: Float) -> V3 { let s = V3(0,dk(u),0)+M0(min(u,2.85)); if u <= 2.85 { return s }; let x = u-2.85; let e = V3(0,dk(2.85),0)+M0(2.85); return mix(e,V3(0.35*sin(u*0.5),-5.6+0.25*sin(u*0.8),0.35*cos(u*0.45)),shove(x,0.9)) }
    let pI = V3(cos(Float(2.5))*0.18,0.07,sin(Float(2.5))*0.18)*q3
    func I(_ u: Float) -> V3 { V3(0,dk(u),0)+pI+D9*(0.20*q3*ss(1.55,2.0,u)) }
    func arm(_ u: Float) -> V3 { let v = min(u,2.85); let W = M0(v)+V3(0,0.05*q3,0)-D9*(0.45*q3), S = pI+D9*(0.20*q3*ss(1.55,2.0,v))+V3(0,1.08*q3,0)+rI*(0.20*q3); let d = normalize(W-S); let l = V3(-dot(d,rI),d.y,dot(d,D9)); return normalize(V3(l.x-0.42,l.y*0.80-0.16,l.z+0.22))*29.8 }
    func R(_ u: Float) -> Rt { kR(M(u),yK+0.12*sin(u*0.9)+0.5*ss(2.9,6.0,u),mix(0.34,0.46,ss(0,2.6,u))-1.62*ss(2.95,6.6,u),0.05*sin(u*1.0+0.5)) }
    S(213,170.0,{ u in camR(V3(0,0,0)-D9*mix(1.5,0.4,ss(1.5,6,u))+rI*mix(0.5,0.1,ss(0,6,u)),V3(0,-6.4,0)+D9*0.10,mix(58,74,s5(simd_clamp((u-2.2)/5.5,0,1))),rI,-0.16+0.030*u+0.30*shove(u-2.85,0.45)) }) { f,e,u in noG(&f); f.holo = []; f.dyn["@far"] = nil; f.tra = []
      // 往下看：把头顶上用不着的几节挪到脚底下
      for k in Array(f.dyn.keys) { f.dyn[k] = f.dyn[k]!.map { var o = $0; if o.m[3].y > 60 { o.m[3].y -= 10*DL }; return o } }; f.lamps = f.lamps.map { let y = $0.0.y; return y > 60 ? (V3($0.0.x,y-10*DL,$0.0.z),$0.1,$0.2*ss(60,78,y)) : ($0.0,$0.1,$0.2*(1-ss(42,60,y))) } /* 换到脚底下的那一刻灯是暗的，圆台不会一帧变色 */
      let y = dk(u); f.lamps = f.lamps.map { q in let d = min(length(q.0-V3(0,y,0)),length(q.0-M(u))); return (q.0,q.1,q.2*(q.1 > 1.5 ? ss(6,26,d)*ss(4,16,length(q.0)) : q.1 > 0.7 ? ss(4,14,d) : 1)) }; well(&f,y,-150,14,1.0); out(&f,mix(-420,-26,pow(ss(5.0,10.8,u),0.8))+66*ss(cnT-1.5,cnT-0.25,u),60,0.015)
      f.add("@sb_fl",vin(T4(V3(0,y,0))*S4(V3(repeating: 0.62*q3*1.5)),V3(1,1,1),1.3)); do { let (q0,h0) = proj(f.cam,V3(0,y,0)); fgCoin(&f,e,u-cnT,(q0,5*0.62*q3*1.5/h0),nil) }; f.lamps.append(lmp(V3(0,y+2.0,0)+rI*0.9,0.3,V3(0.86,0.92,1.0),mix(16,60,ss(4,8,u)))); f.lamps.append(lmp(V3(0,-1.0,0),0.8,V3(0.70,0.82,1.0),120))
      e.cell = 8; e.gBot = -112 /* 灯光网格罩住整口井：以前底边在 -10，圆台一落过去灯全没了，一帧变色 */; if u < 7.5 { go(&f,1,u,kk,{ u in Rt(I(u),yI) },{ u in let pull = ss(1.2,2.75,u)*(1-ss(2.78,3.05,u)); return pose { $0.hR = mix(arm(u),V3(-13,-2,22),ss(3.6,5.4,u)); $0.eR = V3(-1,-0.5,-0.2); $0.hL = V3(13,-19,3); $0.nr = V3(mix(-0.36,-0.60,ss(0.4,2.9,u)),0,0); $0.cr = V3(-0.03-0.05*pull,0.18,-0.04); $0.h = V3(0,1.2*pull,1.5*pull) } },eye: 0,m: 3) { $0.wind = V3(0,130,0); $0.gait = 0; $0.hz = 0.85; $0.rec = true } }
      let iro = acts9["s\(sbNow)/1/0/\(actA0)"]; grip9 = u < 7.5 ? { iro?.palmAt($0) } : nil; her(&f,u,R,{ u in let w = ss(2.9,4.6,u); return pose(limp(u)) { $0.hL = mix(V3(9+1.2*sin(u*1.1),-1,29),$0.hL,w); $0.hR = mix(V3(-17,-18,-2),$0.hR,w); $0.nr.x = -0.12*ss(5,7,u) } },132,300); grip9 = nil
      hago9(&f,u,1.35); let m = M(u); let a = atan2(f.cam.p.x-m.x,f.cam.p.z-m.z); lit(&f,I(u),kk,yI+1.2,V3(0.80,0.92,1.0),16,yI-1.4,pink,14); f.lamps.append(lmp(m+V3(sin(a+0.8)*0.9,1.0,cos(a+0.8)*0.9),0.16,V3(1,0.93,0.86),6)); f.lamps.append(lmp(m+V3(sin(a+PI)*0.8,0.9,cos(a+PI)*0.8),0.14,V3(0.72,0.86,1.0),8)); toy(&f,&e,m,0.52,15,0.20); e.shut = 0.45 } }
  // 214 往上看。整口井往下退，她一直往上，小成月亮里的一点
  do { let N1 = N0+fall(B(69)-B(65))/DL; func run(_ u: Float) -> Float { 21*u-0.55*u*u }; cutBg9[214] = { u in tbT(N1+run(u)/DL)-170.0 }; let T = B(73)-B(69)
    func M(_ u: Float) -> V3 { let x = max(-0.6,u); return V3(0.30*sin(u*0.6),4.6+0.50*x+0.055*max(0,x)*max(0,x),0.30*cos(u*0.5)) }; func my(_ u: Float) -> Float { 62-38*pow(ss(-0.5,T+0.3,u),0.9) }
    S(214,170.0,{ u in camR(V3(0.55,0,-0.35)-D9*0.5,V3(0.05,12,0.0),mix(60,46,s5(simd_clamp(u/9,0,1))),rI,0.62-0.075*u) }) { f,e,u in noG(&f); f.holo = []; f.tra = []; let m = M(u), y = max(my(u),m.y+3); f.lamps.removeAll { $0.1 > 4.9 }; well(&f,-30,8,190,0.9); f.lamps = f.lamps.map { q in let d = length(q.0-m); return (q.0,q.1,q.2*(q.1 > 1.5 ? ss(5,24,d) : q.1 > 0.7 ? ss(3,12,d) : 1)) }; out(&f,u < 1.5 ? mix(74,-62,ss(-0.05,1.35,u)) : mix(-60,150,ss(1.5,9.0,u)),70,u < 1.5 ? mix(0.012,0.05,ss(0.9,1.5,u)) : 0.05); let (mq,mh) = proj(f.cam,V3(0,y,0)); let ck = ss(0.75,1.45,u); let s: Float = 3.2/4.6; f.dyn["@far"] = nil; f.add("@far",vin(T4(V3(0,y,0))*S4(V3(s,1,s)),V3(0.90,0.95,1.06),mix(0.10,0.105,ss(0,8,u)))); fgCoin(&f,e,u,nil,(mq,3.2/mh,mh/tan(f.cam.fov*PI/360))); f.lamps.append(lmp(V3(0,y-2.5,0),1.6,V3(0.80,0.88,1.0),420*ck)); var pv: [Ins] = []; puf(&pv,V3(0,y-0.6,0),6.0,V3(0.80,0.89,1.0),0.07*ck,3); f.tra.append(("puff+",pv))
      her(&f,u,{ u in kR(M(u),yK+0.4+0.10*u,mix(1.20,0.90,ss(3,7,u)),0.10*cos(u*0.8)) },limp,185,480); hago9(&f,u,1.2); f.lamps.append(lmp(m+V3(0.3,1.3,0.2),0.2,V3(0.88,0.94,1.0),9)); f.lamps.append(lmp(m+V3(-0.5,-1.1,0.4),0.16,V3(1,0.92,0.84),5)); toy(&f,&e,m,0.46,15,0.22); e.shut = 0.45; f.fade = V4(1.0,0.97,0.90,pow(ss(T-0.80,T-0.04,u),1.5)) } }

  // ── 216 RGB 竹海。原来的轨每一段都在拉镜头，这里把它重新量过：速度先起后稳，方向跟着路走，侧身慢慢倒过去再慢慢回来 ──
  do { let T = B(78)-B(75,2); func fl(_ u: Float) -> Float { 195.9+1.50*u+0.062*u*u }; let G = Glide(stride(from: Float(-0.6),through: T+0.6,by: 0.30).map { u in let c = gvRail.at(fl(u)), n = gvRail.at(fl(u)+1.0); return (u,c.p,mix(mix(n.p,c.p+c.f*30,0.35),V3(0,58,0),ss(3.3,6.0,u)),mix(66,74,ss(0,3,u))-12*ss(4,6.4,u)) },0.46,bank: 0.10,cap: 0.36)
    S(216,0,{ u in G.cam(u) }) { f,e,u in gG(&f); f.holo = []; /* 主竹中间那节里头是城的影子，远看像灯灭了，换成普通的亮竹节 */ if let w = f.dyn["@wal"] { f.dyn["@wal"] = nil; for i in w { f.add("@stk0",vin(i.m,V3(0.80,0.95,1.02),1)) } }; func a(_ u: Float) -> V3 { let c = G.cam(u); return G.at(u+0.36).p+upv(c)*(-2.0+1.2*sin(u*2.1))+right(c)*(2.4*sin(u*1.7+0.6)) }; let q = a(u); grain(&f,q,0.40,420,normalize(a(u-0.03)-q),0); var v: [Ins] = []; silk(f,&v,(0...60).map { a(u-0.30*Float($0)/60) } /* 拖尾只到镜头跟前，往后又细又淡：以前 0.55 秒长、穿过镜头，近处反而更粗，像一根拉直的线 */,{ x in 0.42*pow(1-x,1.8) },{ x in 1.3*pow(1-x,2.2) },{ x in mix(V3(1,0.90,0.66),V3(0.7,0.8,1),x) },0.4); f.tra.append(("puff+",v)); f.ap = 0; e.shut = 0.5 }
    cutBg9[216] = { fl($0) } }

  // ── 圆套圆：竹口 → 伞 → 月轮 → 唱台 → 圆月 → 圆池。每一镜都按同一个倍率往圆心里钻，圆一满画面就换下一只圆 ──
  let zk: Float = 0.80
  S(217,209.6,{ u in let T = 4*b1; let d = 14.0*exp(1.10*(T-u)); let a = 0.9-0.34*u; return Cam(p: V3(0,132+d,0),f: V3(0,-1,0),u: V3(sin(a),0,cos(a)),fov: 50) }) { f,e,u in gG(&f); f.holo = []; f.lamps.append(lmp(V3(0,118,0),3,V3(1,0.86,0.62),9e3)); f.focus = f.cam.p.y-132; f.ap = 0 }
  S(218,112.2,{ u in let d = 4.7*exp(zk*(3*b1-u)); let a = -0.75-0.30*u; return Cam(p: cP+V3(0,2.4+d,0),f: V3(0,-1,0),u: V3(sin(a),0,cos(a)),fov: 50) }) { f,e,u in noG(&f); f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") }; growCity(&f,cP,0); f.dyn["@u_top"] = nil; f.dyn["@u_tie"] = nil; e.dusk = V4(cP,0.6); e.duskB = V4(-40,0,0,0); let un = Chibi.S*K, o = V3(-24,0,17)*un; func y(_ u: Float) -> Float { 0.4+0.35*u }
    go(&f,2,u,K,{ u in Rt(cP-YR(y(u)).act(o),y(u)) },{ u in pose(MV.umb(2)) { $0.hL = V3(12,-19,10) } }) { $0.prop = 2; $0.pp = MV.ub; $0.pq = MV.umbQ(0,0.4*u) }; f.lamps.append(lmp(cP+V3(4,9,3),1.6,V3(0.86,0.90,1.0),700)); flakes(&f,cP,8,8,120,0.05,V3(1,0.86,0.92),u+20,0.8); foc(&f,cP+V3(0,2.4,0),1); f.ap = 0 }
  S(219,112.6,{ u in let d = 46*exp(0.50*(3*b1-u)); return Cam(V3(14+d,17+0.13*d,5+0.02*d),V3(14,17,5),50,0.10-0.05*u) }) { f,e,u in noG(&f); f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") }; openWay(&f,f.cam.p,V3(14,15,5),9,["@gl","@cl","@ne","@um","@ml","@pst","@st","@lp"]); e.shut = 0.45; f.focus = 40; f.ap = 0 }
  S(220,149.2,{ u in let d = 50*exp(zk*(3*b1-u)); let a = 0.5+0.22*u; return Cam(p: soW(0,2+d,0),f: V3(0,-1,0),u: V3(cos(a),0,sin(a)),fov: 50) }) { f,e,u in noG(&f); f.tra = []; f.holo = []; for k in ["@v_rod","@v_mst"] { f.dyn[k] = nil }; let kP = soW(-3.4,0.02,0), iP = soW(0.6,0.02,5.0), yP = soW(0.6,0.02,-5.0); for (w,p) in [(0,kP),(1,iP),(2,yP)] { go(&f,w,u,K,{ u in Rt(p,-PI/2) },{ u in if w == 1 { return MV.keys(u/b1) }; let s = sin(PI*u/b1); return pose { $0.h = V3(2.2*s,-1.2*abs(s),0); $0.hL = V3(17,-10+3*s,14); $0.hR = V3(-17,-10-3*s,14) } }) { $0.fit = 1; $0.gait = 0; if w == 1 { MV.keyR(&$0) } }; f.lamps.append(lmp(p+V3(0,5,0),0.5,[V3(1,0.80,0.56),V3(0.4,0.9,1),V3(0.7,0.6,1)][w],120)) }; f.focus = 40; f.ap = 0; e.shut = 0.45 }
  S(221,112.9,{ u in let d = 20.8*exp(zk*(3*b1-u)); return Cam(pyO+V3(3.2-d,pyTop+pyMoonY-0.02*d,0),pyO+V3(3.6,pyTop+pyMoonY,0),50,0.06-0.03*u) }) { f,e,u in noG(&f); f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") }; f.tra = []; f.holo = []; f.moon = .zero; f.key = normalize(V3(-0.42,0.72,0.34)); f.keyc = V3(0.60,0.72,1.0); pyAt(&f,u+3,{ _ in 0.7 },1.15); /* 推近以后月盘收一点，她才从光里显出来 */ let km = mix(1,kn("mn_k",0.50),ss(0.5,1.7,u)); let kl = mix(1,kn("mn_l",0.15),ss(0.3,1.5,u)); f.lamps = f.lamps.map { ($0.0,$0.1,$0.2*(length($0.0-(pyO+V3(0,pyTop+pyMoonY,0))) < 16 ? kl : 1)) }; f.dyn["@p_mn"] = f.dyn["@p_mn"]?.map { var o = $0; o.col.w *= km; return o }; let p = pyO+V3(-1.4,pyTop+pyMoonY-1.4,0); go(&f,0,u,K,{ u in Rt(p+V3(0,0.15*sin(u),0),-PI/2+0.3,fly: true) },{ u in pose { $0.hL = V3(21,-8,9); $0.hR = V3(-21,-8,9); $0.gL.x = 0.7; $0.gR.x = 0.7 } }) { $0.robe = true; $0.gait = 0; $0.hago = 150; $0.wind = V3(0,-90,0) }; hago9(&f,u); lit(&f,p,K,-PI/2+0.5,warmL,kn("mn_w",10),PI/2,nite,18); foc(&f,p,1); f.ap = 0 } }

typealias Put11 = (Int,Int,Float,Float,Float,@escaping (Cam,Float,V3,KC) -> (V3,V3),V2,@escaping (Int) -> Bool,@escaping (inout Kj) -> Void,@escaping (Int,Int) -> (Float,Float,Float)) -> Void
/// 第十一稿的歌词位子：字跟着机位走，直排两列让开正中，人和月轮上不压字
func lyr11(_ put: Put11,_ side: @escaping (Float,Float) -> (Cam,Float,V3,KC) -> (V3,V3),_ arc: (Int,Int,V3,V3,Float,Float,Float,Float,Float) -> Void) { let no: (inout Kj) -> Void = { _ in }, all: (Int) -> Bool = { _ in true }, w0 = V2(0,0.5)
  arc(201,11,sbP+V3(0,0.10,0),V3(0,0,1),3.50,0.66,15.4*PI/180,0,3.75)
  put(201,12,7.6,5.0,10.0,side(0,-0.6),w0,all,no) { i,n in (i < 7 ? 1.50 : -1.50,0.76-0.235*Float(i < 7 ? i : i-7),0.205) }
  put(202,13,2.2,5.0,2.35,side(0.5,-0.5),w0,all,no) { i,n in (1.50,0.62-0.28*Float(i),0.24) }
  put(202,14,3.6,5.0,4.7,side(-0.6,0),w0,all,no) { i,n in (-1.50,0.62-0.28*Float(i),0.24) }
  put(202,15,8.0,5.0,10.2,side(-0.5,0.4),w0,all,no) { i,n in (i < 7 ? 1.50 : -1.50,0.76-0.235*Float(i < 7 ? i : i-7),0.205) }
  put(203,16,2.5,2.4,4.35,side(-0.1,0.9),w0,all,no) { i,n in (-1.50,0.76-0.25*Float(i),0.215) }
  put(203,17,7.0,2.4,9.4,side(0.2,-0.7),w0,all,no) { i,n in (i < 5 ? 1.50 : -1.50,0.66-0.27*Float(i < 5 ? i : i-5),0.225) }
  put(204,18,2.0,2.6,3.75,side(0,-0.6),w0,all,no) { i,n in (i < 5 ? -1.24 : -1.52,0.70-0.25*Float(i < 5 ? i : i-5),0.21) }
  put(205,19,1.5,2.6,2.6,side(-0.6,0),w0,all,no) { i,n in (1.48,0.62-0.29*Float(i),0.24) }
  put(206,20,2.0,2.6,4.0,side(0.6,0),w0,all,no) { i,n in (-1.48,0.74-0.25*Float(i),0.22) }
  put(206,21,4.4,2.6,9,side(-0.6,0),w0,{ $0 < 2 },no) { i,n in (1.48,0.62-0.29*Float(i),0.24) }
  put(207,21,0,2.6,0.08,side(-0.6,0),w0,{ $0 < 2 },{ $0.t -= 3; $0.r = rot($0.r,$0.u,0.12) }) { i,n in (1.48,0.62-0.29*Float(i),0.24) }
  put(207,21,0.6,2.6,2.1,side(-0.8,0),w0,{ $0 >= 2 },{ $0.lead = 0.3 }) { i,n in (1.42,0.62-0.30*Float(i-2),0.27) }
  put(208,22,1.4,4.0,2.75,side(1.8,-0.25),V2(-1.2,0.5),all,{ if $0.t > 139.2 { $0.t = 139.2+($0.t-139.2)*0.5 } }) { i,n in (i < 6 ? 1.50 : 1.22,0.72-0.25*Float(i < 6 ? i : i-6),0.21) } }
