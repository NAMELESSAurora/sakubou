import Foundation
import simd
// ───────── 第十三稿：三人 live 的编舞 ─────────
// 12 拍一轮，首尾相接。每一拍写成“第几拍到位、用几拍走过去、摆成什么样”，中间怎么走都在这里算：
// 起手前往反方向带一点，到位冲过一点再收回来；胯先到，胸、头、手、手腕一个接一个。之后还要过一遍 Act9 的弹簧。
// 手写成（朝前多少度、抬多高多少度、伸多长），从肩膀量起：0,0 是正侧面平伸，90,0 是正前方。两手之间按角度走，手的轨迹天然是弧线，不会直着穿过脸。
// 用法：go(&f,w,u,K,{ u in MV.stageRt(u/b1,w,p,-PI/2) },{ u in MV.stage(u/b1,w) },eye: MV.stageEye(u/b1,w),m: MV.stageLip(t,u/b1,w)) { MV.stageRole(&$0,w) }
struct Cue { var a: Float /* 到位的那一拍 */, w: Float /* 走几拍 */, p: Mo; init(_ a: Float,_ w: Float,_ p: Mo) { self.a = a; self.w = w; self.p = p } }
extension MV {
  static let stN: Float = 12
  static func md(_ b: Float,_ n: Float) -> Float { b-floor(b/n)*n }
  static func q5(_ a: Float,_ b: Float,_ x: Float) -> Float { let q = min(max((x-a)/(b-a),0),1); return q*q*q*(q*(q*6-15)+10) }
  static func bp(_ a: Float,_ b: Float,_ x: Float) -> Float { if x <= a || x >= b { return 0 }; let s = sin(PI*(x-a)/(b-a)); return s*s }
  /// 起手反带 an，到位冲过 o 再收
  static func ez(_ x: Float,_ o: Float,_ an: Float) -> Float { if x <= -0.45 { return 0 }; if x >= 2 { return 1 }; return (1+o)*ss(0,1,x)-o*ss(1,1.95,x)-an*bp(-0.45,0.25,x) }
  // 每一路晚多少拍：胯、胯转、胸、头、左右手、左右腕、左右肘、脚、脚尖…
  static let lagS: [Float] = [-0.13,-0.10,-0.04,0.05,0,0,0.13,0.13,-0.02,-0.02,-0.13,-0.13,-0.10,-0.10,0,0,0]
  /// 一轮摆位连起来：n 拍一轮
  static func reel(_ b0: Float,_ n: Float,_ C: [Cue],_ o: Float,_ an: Float) -> Mo { let b = md(b0,n); var m = C[C.count-1].p; var pv = m
    for c in -1...1 { let T = Float(c)*n; for q in C { let s0 = T+q.a-q.w; if b-s0 > -1.2*q.w-0.5 { let (O,A) = (o,an); let d = q.p, e = pv; let D = d.zip(e) { _,x,y in x-y }; m = m.zip(D) { i,x,y in x+y*ez((b-lagS[i]-s0)/q.w,i == 10 || i == 11 ? 0 : O,i == 10 || i == 11 ? 0 : A) } }; pv = q.p } }; return m }
  /// 左右换过来（手还是角度写法）
  static func mir(_ a: Mo) -> Mo { var o = a.flip; o.hL = a.hR; o.hR = a.hL; o.wL = a.wR; o.wR = a.wL; return o }
  static func sph(_ v: V3) -> V3 { let r = max(1e-3,length(v)); return V3(atan2(v.z,v.x)*180/PI,asin(simd_clamp(v.y/r,-1,1))*180/PI,r) }
  static func unsph(_ a: V3) -> V3 { let z = a.x*PI/180, e = a.y*PI/180; return V3(cos(e)*cos(z),sin(e),cos(e)*sin(z))*a.z }
  /// 手腕：x 往下折，y 掌心往上翻多少，z 左右摆。换成动作系统要的转角（左手的）
  static func wri(_ a: V3,_ w: Int) -> V3 { let R = Chibi.rig[w]; let d = normalize(R.wr-R.sh); let q = simd_quatf(angle: a.y,axis: d)*eul(V3(a.x,0,a.z)); let X = q.act(V3(1,0,0)), Y = q.act(V3(0,1,0)), Z = q.act(V3(0,0,1)); return V3(atan2(-Z.y,Y.y),atan2(-X.z,X.x),asin(simd_clamp(X.y,-1,1))) }
  /// 胳膊别到头：抬到 37 度往上越来越抬不动，最多 42.5；往后最多 17 度；伸到全长九成一往上越来越伸不动，最多九成五，肘总留一点弯（弹簧还会再冲过去一点，余量留在这里）
  static func lim(_ a: V3,_ w: Int) -> V3 { let R = Chibi.rig[w], L = length(R.el-R.sh)+length(R.wr-R.el); func top(_ x: Float,_ a: Float,_ b: Float) -> Float { x <= a ? x : a+(b-a)*tanh((x-a)/(b-a)) }; return V3(-top(-a.x,10,17),top(a.y,37,42.5),top(a.z,0.91*L,0.95*L)) }
  /// 角度写法换回真的位置
  static func real(_ a: Mo,_ w: Int) -> Mo { var o = a; o.hL = unsph(a.hL); let r = unsph(a.hR); o.hR = V3(-r.x,r.y,r.z); o.wL = wri(a.wL,w); let q = wri(a.wR,w); o.wR = V3(q.x,-q.y,-q.z); o.s.y = 0; o.s.z = 0; return o }

  // ── かぐや ──
  // 胳膊：低垂、猫爪（脸旁）、举高、叉腰
  static let arL = V3(0.7,-0.8,-0.35), arR = V3(-0.7,-0.8,-0.35)
  static func P(_ f: (inout Mo) -> Void) -> Mo { var m = Mo(); m.hL = V3(25,-42,25); m.hR = V3(25,-42,25); m.eL = arL; m.eR = arR; f(&m); return m }
  static let kA = P { $0.h = V3(5.4,-0.6,0); $0.hr = V3(0,0.18,0.06); $0.cr = V3(-0.02,-0.26,-0.24); $0.nr = V3(-0.03,0.12,-0.27); $0.hR = V3(44,34,25.5); $0.hL = V3(22,-6,26.5); $0.fR = V3(-3.5,0,1); $0.gR = V3(0.24,-0.25,0) } // 重心在左、往左歪，右手猫爪举在脸旁，左手低低张开。她的侧马尾在右边，右手要在马尾前头
  static let kB = P { $0.h = V3(-5.4,-0.6,0); $0.hr = V3(0,-0.18,-0.06); $0.cr = V3(-0.02,0.26,0.24); $0.nr = V3(-0.03,-0.12,0.27); $0.hL = V3(30,40,27); $0.hR = V3(26,-8,26.5); $0.fL = V3(3.5,0,1); $0.gL = V3(0.24,0.25,0) }
  static let kDip = P { $0.h = V3(-1.5,-4.0,0); $0.hr = V3(0.10,-0.10,0); $0.cr = V3(0.14,-0.16,0.04); $0.nr = V3(0.05,0.04,0.05); $0.hL = V3(-4,-44,26); $0.hR = V3(22,-34,24) } // 起跳前团一下
  static let kSky = P { $0.h = V3(-5.4,-0.4,0); $0.hr = V3(0,0.14,-0.12); $0.cr = V3(-0.09,-0.02,0.36); $0.nr = V3(-0.17,-0.04,0.28); $0.hL = V3(7,43,27.4); $0.eL = V3(1,-0.4,-0.3); $0.hR = V3(28,-60,21.5); $0.eR = V3(-1,0.1,-0.35); $0.fL = V3(4.5,0,1.5); $0.gL = V3(0.26,0.35,0); $0.s.x = 0.015 } // 左手指天，右手叉腰
  static let kToI = P { $0.h = V3(5.4,-1.0,0); $0.hr = V3(0.02,0.08,0.05); $0.cr = V3(0,0.12,-0.24); $0.nr = V3(-0.04,0.44,-0.24); $0.hL = V3(8,22,25.8); $0.eL = V3(0.4,-1,-0.3); $0.hR = V3(8,-30,27); $0.fR = V3(-4,0,0.5); $0.gR = V3(0.26,-0.2,0) } // 整个人往彩葉那边倾，手伸过去摇一摇
  static let kToY = pose(mir(kToI)) { $0.hR.x = 12; $0.hR.y = 18; $0.nr.y = -0.46 }
  static let kCr = P { $0.h = V3(0,-5.5,-0.5); $0.hr.x = 0.16; $0.cr.x = 0.12; $0.nr.x = -0.03; $0.hL = V3(-12,-50,26); $0.hR = V3(-12,-50,26) }
  static let kUp = P { $0.cr.x = -0.12; $0.nr = V3(-0.18,0,0); $0.hL = V3(10,40,27.4); $0.hR = V3(16,40,27.4); $0.eL = V3(1,-0.3,-0.3); $0.eR = V3(-1,-0.3,-0.3); $0.s.x = 0.03; $0.fL = V3(1.5,0,0); $0.fR = V3(-1.5,0,0) }
  static let kUp2 = P { $0.h.y = -1.2; $0.cr.x = -0.05; $0.nr = V3(-0.10,0,0.12); $0.hL = V3(14,40,27.2); $0.hR = V3(14,40,27.2); $0.fL = V3(1.5,0,0); $0.fR = V3(-1.5,0,0) }
  static let kWind = P { $0.h = V3(-3,-3.8,0); $0.hr = V3(0.06,-0.16,-0.03); $0.cr = V3(0.07,-0.30,0.08); $0.nr = V3(0.02,-0.10,0.10); $0.hL = V3(44,-26,25); $0.hR = V3(16,-26,26) }
  static let kWind2 = P { $0.h = V3(2.5,-3.2,0); $0.hr = V3(0.05,-0.14,0.03); $0.cr = V3(0.06,-0.20,-0.06); $0.nr = V3(0.02,0.10,-0.06); $0.hL = V3(30,-26,25.5); $0.hR = V3(48,-30,24.5) }
  static let kSpin = P { $0.hr.y = 0.06; $0.cr.y = 0.12; $0.nr = V3(-0.02,0.22,-0.06); $0.hL = V3(18,-26,25.5); $0.hR = V3(26,-26,25); $0.s.x = 0.015 }
  static let kFive = P { $0.h = V3(0,-0.8,1.5); $0.hr.x = 0.05; $0.cr.x = 0.02; $0.nr = V3(-0.06,-0.34,0.08); $0.hL = V3(24,26,26.4); $0.hR = V3(17,22,26.4); $0.eL = V3(0.5,-1,-0.3); $0.eR = V3(-0.5,-1,-0.3); $0.fL = V3(2,0,0); $0.fR = V3(-2,0,0) } // 面朝里，两只手各伸给一个人
  static let kFive2 = pose(kFive) { $0.h.x = 2; $0.nr = V3(-0.06,0.36,-0.12); $0.cr.y = 0.08 }
  static let kEnd = P { $0.h = V3(-5.8,-0.6,0); $0.hr = V3(0.03,0.16,-0.11); $0.cr = V3(-0.05,0,0.34); $0.nr = V3(-0.10,0.02,0.30); $0.hL = V3(7,41,27.4); $0.eL = V3(1,-0.4,-0.3); $0.hR = V3(56,16,22); $0.eR = V3(-1,-0.8,0); $0.fL = V3(3,7.5,-7); $0.gL = V3(0.85,0.1,0) } // 一只脚往后勾起来，左手举着，右手贴在脸边
  static let cueK: [Cue] = [Cue(0.05,0.62,kA),Cue(1,0.62,kB),Cue(1.92,0.58,kA),Cue(2.42,0.45,kDip),Cue(3,0.50,kSky),Cue(4.45,0.75,kToI),Cue(5.70,0.78,kToY),Cue(6.5,0.55,kCr),Cue(6.98,0.42,kUp),Cue(7.5,0.45,kUp2),Cue(8.12,0.55,kWind),Cue(8.62,0.45,kSpin),Cue(9.05,0.45,kFive),Cue(9.62,0.50,kFive2),Cue(10.05,0.50,kWind2),Cue(10.52,0.42,kSpin),Cue(11,0.50,kEnd)]
  // 起跳的那一拍、跳多高（厘米）
  static let hopK: [(Float,Float)] = [(2.48,11),(5.04,8),(6.71,17),(8.27,9),(10.22,9)], hopI: [(Float,Float)] = [(6.77,10)]
  static func yawK(_ b: Float) -> Float { 0.26*q5(3.70,4.50,b)-0.52*q5(4.92,5.66,b)+0.26*q5(5.95,6.66,b)+PI*q5(7.86,9.02,b)+PI*q5(9.80,10.96,b) }

  // ── 彩葉 ──
  /// 键盘：和 keyR 一样的角度，往身上收 2 厘米，手才按得到面上
  static let kbP = V3(2,54,21), kbQ = Chibi.Q(0.40,0,0,1)*Chibi.Q(-0.16,1,0,0)
  static let iBase = P { $0.hr.y = -0.06; $0.nr = V3(0.06,0.05,0) }
  static let iL = P { $0.h = V3(4.8,0,0); $0.hr = V3(0.02,0.06,0.07); $0.cr = V3(0,0.08,-0.18); $0.nr = V3(0.08,0.12,-0.20); $0.fR = V3(-2.5,0,0); $0.gR = V3(0.24,-0.2,0); $0.hR = V3(40,30,26) }
  static let iR = P { $0.h = V3(-4.8,0,0); $0.hr = V3(0.02,-0.18,-0.07); $0.cr = V3(0,-0.08,0.18); $0.nr = V3(0.08,-0.12,0.20); $0.fL = V3(2.5,0,0); $0.gL = V3(0.24,0.2,0); $0.hR = V3(40,30,26) }
  static let iSee = P { $0.h = V3(-4.8,0,0.5); $0.hr = V3(0.02,-0.18,-0.06); $0.cr = V3(0,-0.08,0.16); $0.nr = V3(-0.02,-0.56,0.20); $0.fL = V3(2.5,0,0); $0.gL = V3(0.24,0.2,0); $0.hR = V3(30,20,26) } // 转头看かぐや
  static let iJan = P { $0.h = V3(-4.2,-0.4,0); $0.hr = V3(-0.03,-0.10,-0.08); $0.cr = V3(-0.10,-0.10,0.14); $0.nr = V3(-0.12,-0.16,0.24); $0.hR = V3(12,38.5,27); $0.eR = V3(-1,-0.5,-0.3); $0.s.y = 1; $0.fL = V3(3,0,2); $0.gL = V3(0.26,0.3,0) } // 弹完一下，手甩上去
  static let iWave = P { $0.h = V3(-3.6,-0.8,0.5); $0.hr = V3(0,-0.20,-0.04); $0.cr = V3(0,-0.14,0.07); $0.nr = V3(-0.04,-0.54,0.22); $0.hR = V3(30,34,26.5); $0.eR = V3(-0.8,-1,-0.1); $0.s.y = 1; $0.fL.x = -1 }
  static let iUp = P { $0.cr = V3(-0.11,-0.08,0); $0.nr = V3(-0.16,-0.10,0.08); $0.hR = V3(14,38,27); $0.eR = V3(-1,-0.4,-0.3); $0.s = V3(0.025,1,0); $0.fL.x = 1.5; $0.fR.x = -1.5 }
  static let iFive = P { $0.h = V3(-4.4,-0.8,2); $0.hr = V3(0.04,-0.22,-0.05); $0.cr = V3(0.03,-0.22,0.03); $0.nr = V3(-0.06,-0.46,0.20); $0.hR = V3(38,27,27); $0.eR = V3(-0.5,-1,-0.2); $0.s.y = 1; $0.fR = V3(-2,0,2.5); $0.gL.x = 0.2 }
  static let iDig = P { $0.h = V3(1.5,-2.6,0); $0.hr = V3(0.08,0.02,0); $0.cr = V3(0.10,0.05,-0.06); $0.nr = V3(0.17,0.02,-0.05); $0.hR = V3(35,30,26) } // 埋头猛弹一串
  static let iEnd = P { $0.h = V3(-5.0,-0.6,0); $0.hr = V3(-0.02,-0.16,-0.08); $0.cr = V3(-0.10,-0.12,0.14); $0.nr = V3(-0.12,-0.30,0.24); $0.hR = V3(12,38.5,27); $0.eR = V3(-1,-0.5,-0.3); $0.s.y = 1; $0.fL = V3(4,0,1.5); $0.gL = V3(0.25,0.3,0) }
  static let cueI: [Cue] = [Cue(0,0.62,iL),Cue(1.05,0.75,iSee),Cue(2.1,0.70,iL),Cue(3,0.55,iJan),Cue(4,0.60,iL),Cue(5.05,0.62,iWave),Cue(6.25,0.62,iR),Cue(6.98,0.50,iUp),Cue(8,0.62,iR),Cue(9.05,0.62,iFive),Cue(10.05,0.60,iDig),Cue(11,0.50,iEnd)]

  // ── ヤチヨ ──
  static let eYL = V3(0.45,-1,-0.25), eYR = V3(-0.45,-1,-0.25)
  static func Y(_ f: (inout Mo) -> Void) -> Mo { P { $0.eL = eYL; $0.eR = eYR; f(&$0) } }
  static let yA = Y { $0.h = V3(-3.8,-0.4,0); $0.hr = V3(0,0.12,-0.04); $0.cr = V3(-0.02,0.12,0.16); $0.nr = V3(-0.04,0.16,0.17); $0.hL = V3(22,26,28); $0.hR = V3(18,-34,28.5) }
  static let yB = Y { $0.h = V3(3.8,-0.4,0); $0.hr = V3(0,-0.12,0.04); $0.cr = V3(-0.02,-0.12,-0.16); $0.nr = V3(-0.04,-0.12,-0.17); $0.hL = V3(18,-30,28.5); $0.hR = V3(24,24,28) }
  static let yHit = Y { $0.h = V3(-3.4,0.6,0); $0.hr = V3(0,0.10,-0.07); $0.cr = V3(-0.08,0.10,0.24); $0.nr = V3(-0.12,0.18,0.18); $0.hL = V3(9,42,28.6); $0.hR = V3(8,-8,28); $0.fL = V3(1.5,0,1.5); $0.gL = V3(0.24,0.2,0) }
  static let yWv = Y { $0.h = V3(2.5,-2.0,0); $0.hr = V3(0.04,-0.10,0.03); $0.cr = V3(0.06,-0.10,-0.05); $0.nr = V3(0.07,-0.05,-0.08); $0.hL = V3(66,-22,27); $0.hR = V3(58,-8,28) } // 两手从身前慢慢划下来
  static let yAns = Y { $0.h = V3(4.0,-0.6,1); $0.hr = V3(0.02,0.16,0.04); $0.cr = V3(0,0.18,-0.10); $0.nr = V3(-0.04,0.52,-0.20); $0.hL = V3(36,20,29.4); $0.hR = V3(24,-40,28); $0.fL = V3(1.5,0,1.5) }
  static let yUp = Y { $0.h.y = 1.4; $0.cr.x = -0.11; $0.nr = V3(-0.15,0,0.04); $0.hL = V3(12,42,29); $0.hR = V3(12,42,29); $0.s.x = 0.02 }
  static let yOpen = Y { $0.h = V3(-2.8,-1.2,0); $0.hr = V3(0,-0.16,-0.03); $0.cr = V3(0,-0.12,0.06); $0.nr = V3(-0.02,-0.05,0.10); $0.hL = V3(8,-6,27.6); $0.hR = V3(8,-14,27.6) }
  static let yFive = Y { $0.h = V3(3.6,-0.4,1.5); $0.hr = V3(0.03,0.18,0.04); $0.cr = V3(0.02,0.18,-0.08); $0.nr = V3(-0.06,0.44,-0.20); $0.hL = V3(36,28,29.4); $0.hR = V3(4,-24,29); $0.fL = V3(1.5,0,1.5) }
  static let yTw = Y { $0.h = V3(-1.5,-2.2,0); $0.hr = V3(0,-0.24,0); $0.cr = V3(0.02,-0.16,0.04); $0.nr = V3(0.05,0.05,0.04); $0.hL = V3(30,-26,28); $0.hR = V3(0,-10,29) }
  static let yEnd = Y { $0.h = V3(-4.2,-1.6,0); $0.hr = V3(0,0.18,-0.06); $0.cr = V3(-0.05,0.02,-0.13); $0.nr = V3(-0.08,0.26,-0.18); $0.hR = V3(10,41,29); $0.hL = V3(24,-12,29.2); $0.fL = V3(3,0,3); $0.gL = V3(0.26,0.3,0) }
  static let cueY: [Cue] = [Cue(0.55,1.05,yA),Cue(1.8,1.15,yB),Cue(3,1.05,yHit),Cue(4.6,1.25,yWv),Cue(6.05,1.15,yAns),Cue(7,0.85,yUp),Cue(8.35,1.15,yOpen),Cue(9.5,1.0,yFive),Cue(10.35,0.80,yTw),Cue(11,0.70,yEnd)]

  /// 哪只脚什么时候离地：（0 左 1 右，从第几拍，到第几拍，抬多高）
  static let ftA: [[(Int,Float,Float,Float)]] = [
    [(1,-0.42,0.05,4.5),(0,0.50,1.0,4.5),(1,1.42,1.92,4.0),(0,3.95,4.35,3.0),(1,4.30,4.75,3.0),(1,5.95,6.30,2.4)],
    [(1,-0.40,0.0,2.4),(0,0.55,1.0,2.4),(1,1.55,2.05,2.4),(0,2.55,3.0,3.0),(1,3.55,4.0,2.4),(0,4.55,5.0,2.4),(1,5.75,6.2,2.2),(0,7.55,8.0,2.4),(1,8.5,9.0,2.8),(0,9.55,10.0,2.0),(1,10.55,11.0,3.0)],
    [(0,-0.15,0.6,1.5),(1,1.15,1.90,1.5),(0,2.30,3.0,1.5),(1,3.9,4.6,1.4),(0,5.35,6.05,1.5),(0,7.7,8.4,1.4),(0,8.85,9.5,1.5),(0,10.3,10.95,1.6)]]

  /// 三人合唱的编舞。b 从镜头开头算起的拍子（12 拍一轮），w 谁
  static func stage(_ b0: Float,_ w: Int) -> Mo { let b = md(b0,stN); let be = 0.5+0.5*cos(2*PI*b), dn = pow(be,1.5) // 正拍上往下坐
    var m = w == 0 ? reel(b,stN,cueK,0.085,0.055) : w == 1 ? reel(b,stN,cueI,0.075,0.045) : reel(b,stN,cueY,0.035,0.020)
    for (i,a,c,h) in ftA[w] { let l = h*max(bp(a,c,b),bp(a,c,b-stN)); if i == 0 { m.fL.y += l } else { m.fR.y += l } }
    switch w {
    case 0: // 每拍一颠，手跟着浮
      let air = hopK.contains { b > $0.0-0.35 && b < $0.0+airT($0.1)/bt+0.45 } ? Float(0.35) : 1; m.h.y -= 2.3*dn*air; m.cr.x += 0.035*dn; m.nr.x += 0.05*pow(0.5+0.5*cos(2*PI*(b-0.10)),2); let fl = cos(2*PI*(b-0.22)); m.hL.y += 2.6*fl; m.hR.y += 2.6*cos(2*PI*(b-0.30))
      for (a,H) in hopK { m.h.y += hopSq(b*bt,a*bt,H) }
      let wv = bp(4.25,5.15,b)+bp(5.5,6.35,b); m.wL.z += 0.40*wv*sin(2*PI*(b*2)); m.wR.z += 0.40*wv*sin(2*PI*(b*2)); let gg = bp(8.85,10.0,b); m.wL.z += 0.28*gg*sin(2*PI*b*2); m.wR.z -= 0.28*gg*sin(2*PI*b*2)
    case 1: // 膝盖一屈一伸，手在键上走八分音符
      m.h.y -= 3.3*dn*(b > 6.5 && b < 7.4 ? 0.3 : 1); m.nr.x += 0.10*pow(0.5+0.5*cos(2*PI*(b-0.09)),2); m.cr.x += 0.04*dn; m.cr.z += 0.02*sin(PI*b); for (a,H) in hopI { m.h.y += hopSq(b*bt,a*bt,H) }
      let off = simd_clamp(m.s.y,0,1.06); let dig = ss(9.7,10.0,b)*(1-ss(10.6,10.9,b)); let H = kbHand(b,dig); let s = Chibi.rig[1].sh; let kR = sph(V3(-(H.0.x+s.x),H.0.y-s.y,H.0.z-s.z)); m.hR = kR+(lim(m.hR,1)-kR)*off; m.wR = mix(H.1,m.wR,min(1,off)); m.eR = mix(V3(-1,-0.10,-0.55),m.eR,min(1,off)); let l = kbP+kbQ.act(V3(30.5,-4.4,-1.6))-s; m.hL = sph(l); m.eL = V3(1,-0.45,-0.35); m.wL = V3(0,0.25,0)
      m.wR.z += 0.42*bp(4.85,5.95,b)*sin(2*PI*b*2)
    default: // 两拍一个来回，人像浮在水上
      m.h.y -= 1.1*(0.5+0.5*cos(PI*(b-0.5))); m.h.x += 0.7*sin(PI*b*0.5); m.nr.z += 0.03*sin(PI*(b-0.4)); m.hL.y += 2.0*cos(PI*(b-0.9)); m.hR.y += 2.0*cos(PI*(b-1.1)); m.wL.x += 0.16*sin(PI*(b-0.3)); m.wR.x += 0.16*sin(PI*(b-0.6)); m.wL.z += 0.10*cos(PI*(b-0.5)); let tip = bp(6.35,7.95,b); m.fL.y += 2.0*tip; m.fR.y += 2.0*tip; m.gL.x += 0.35*tip; m.gR.x += 0.35*tip }
    if w != 1 { m.hL = lim(m.hL,w); m.hR = lim(m.hR,w) }; return real(m,w) }
  /// 右手在键盘上：手腕悬在琴身上沿前面，指头落到键上。返回（胸前的位置，手腕）
  static func kbHand(_ b: Float,_ dig: Float) -> (V3,V3) { let q = b*2; let k = floor(q), f = fr1(q); func x(_ i: Float) -> Float { 8*(hash2(Int(md(i,24))+200,77)-0.5) }; let X = mix(x(k-1),x(k),ss(0,0.55,f)); let run = 3.4*sin(PI*2*(b-9.7)); let hx = mix(X,run,dig); let tp = exp(-f*4.5); let sixteenth = 0.5-0.5*cos(2*PI*b*4); let li = mix(1.5*(1-tp),1.0*sixteenth,dig); return (kbP+kbQ.act(V3(-10+hx,6.6+li,7.0+0.5*li)),V3(0.55-0.16*(1-tp),0,0)) }
  /// 脚下：转身、小跳、往旁边挪半步。k 是放大（正片 2.2）
  static func stageRt(_ b0: Float,_ w: Int,_ p: V3,_ yaw: Float,k: Float = 2.2) -> Rt { let b = md(b0,stN); let t = b*bt; let Q = simd_quatf(angle: yaw,axis: V3(0,1,0)); switch w {
    case 0: let x = 0.08*q5(3.75,4.50,b)-0.16*q5(4.95,5.66,b)+0.08*q5(6.0,6.62,b); let z = 0.06*(q5(8.3,8.9,b)-q5(10.1,10.7,b)); var j: Float = 0; for (a,H) in hopK { j += hop(t,a*bt,H) }; return Rt(p+Q.act(V3(x,0,-z))*k,yaw+yawK(b),j: j)
    case 1: var j: Float = 0; for (a,H) in hopI { j += hop(t,a*bt,H) }; let y = -0.16*(q5(0.4,1.1,b)-q5(1.5,2.2,b))-0.24*(q5(4.3,5.0,b)-q5(5.6,6.3,b))-0.26*(q5(8.35,9.05,b)-q5(9.5,10.1,b))-0.12*(q5(10.4,11,b)-q5(11.4,12,b)); return Rt(p,yaw+y,j: j)
    default: let y = 0.16*(q5(5.0,6.1,b)-q5(6.3,7.1,b))-0.34*(q5(7.4,8.4,b)-q5(8.6,9.5,b))+0.26*(q5(8.8,9.6,b)-q5(9.7,10.35,b))-0.40*(q5(9.7,10.4,b)-q5(10.45,11.1,b)); return Rt(p,yaw+y) } }
  /// 打歌服、不走步、键盘挂好
  static func stageRole(_ r: inout Role,_ w: Int) { r.fit = 1; r.gait = 0; if w == 1 { r.prop = 1; r.pp = kbP; r.pq = kbQ }; if w == 2 { r.hz = 0.9 } }
  /// 眯眼笑的时刻；别的时候按平常眨
  static func stageEye(_ b0: Float,_ w: Int) -> Int? { let b = md(b0,stN); let K: [[(Float,Float)]] = [[(3.15,3.75),(9.0,9.45),(11.1,11.7)],[(5.2,5.7),(9.15,9.6)],[(3.1,3.9),(9.7,10.3)]]; return K[w].contains { b > $0.0 && b < $0.1 } ? 1 : nil }
  /// 嘴：有词的时候跟着字头，没词的时候按八分音符哼。t 是全片的秒数
  static func stageLip(_ t: Float,_ b0: Float,_ w: Int) -> Int { for l in lrc { if let a = l.first, let z = l.last, t > a.t-0.1, t < z.e { return sing(t) } }; let b = md(b0,stN); let q = b*2, i = Int(floor(q)), f = fr1(q); let on: [[Int]] = [[1,0,1,1,0,1,1,0, 1,1,0,1,1,0,1,1, 0,0,1,1,0,1,1,1],[0,0,1,1,0,0,1,1, 0,0,1,1,0,0,1,1, 0,0,1,1,0,0,1,1],[1,1,0,0,1,1,1,1, 0,1,1,0,1,1,1,1, 0,1,1,1,0,0,1,1]]; return on[w][i%24] == 1 && f > 0.04 && f < 0.66 ? 0 : 1 }

  // ── かぐや 一个人唱，穿月读那身红和服（fit 0，袖子会跟着手飞）。慢歌，动作要少而圆 ──
  // 长的八拍（210）：垫一下 → 左手从身侧画弧抬起、踮左脚、头跟着看 → 换右边 → 收手、踮着脚转一小圈 → 举手定住。首尾相接
  // 短的五拍（205，short）：同样的开头，只画一次弧，侧过身去、回头看一眼，转回来手贴着脸边歪头定住，正好落在“目”字上
  // 用法：go(&f,0,u,K,{ u in MV.soloRt(u/b1,p,-PI/2) },{ u in MV.solo(u/b1) },eye: MV.soloEye(u/b1),m: MV.stageLip(t,u/b1,0)) { MV.soloRole(&$0) }
  static func S(_ f: (inout Mo) -> Void) -> Mo { P { $0.eL = eYL; $0.eR = eYR; f(&$0) } }
  // 和服这身是及地的长发，头歪多了、人蹲低了，那一侧的发梢会顶着地抖：头最多歪九度，动作里不下蹲，常踮着
  static let sLow = S { $0.h = V3(-3.6,-0.6,0); $0.hr = V3(0.04,-0.08,-0.04); $0.cr = V3(0.06,-0.10,0.08); $0.nr = V3(0.07,0.20,0.03); $0.hL = V3(34,-44,26); $0.hR = V3(34,-36,26); $0.wL.y = 0.4 } // 重心在右，眼睛先看向要抬的左手
  static let sL = S { $0.h = V3(4.8,1.4,0.8); $0.hr = V3(0.02,0.14,0.07); $0.cr = V3(-0.07,0.14,0.13); $0.nr = V3(-0.16,0.36,-0.08); $0.hL = V3(12,42,27.4); $0.wL = V3(-0.10,0.7,0); $0.hR = V3(22,-24,27); $0.wR.y = 0.3; $0.fL.y = 1.8; $0.gL.x = 0.32; $0.fR = V3(-2,0,-1); $0.gR.x = 0.40 } // 踮左脚，左边的肩跟着手上去，头看着手
  static let sR = S { $0.h = V3(-4.8,1.4,0.8); $0.hr = V3(0.02,-0.14,-0.07); $0.cr = V3(-0.07,-0.14,-0.13); $0.nr = V3(-0.16,-0.36,0.08); $0.hR = V3(12,42,27.4); $0.wR = V3(-0.10,0.7,0); $0.hL = V3(22,-24,27); $0.wL.y = 0.3; $0.fR.y = 1.8; $0.gR.x = 0.32; $0.fL = V3(2,0,-1); $0.gL.x = 0.40 }
  static let sIn = S { $0.h = V3(-1.5,-0.6,0); $0.hr = V3(0.05,-0.14,0); $0.cr = V3(0.07,-0.16,0.03); $0.nr = V3(0.05,-0.06,0.03); $0.hL = V3(38,-32,26); $0.hR = V3(38,-32,26); $0.wL.y = 0.4; $0.wR.y = 0.4 }
  static let sTw = S { $0.h.y = 1.4; $0.hr.y = 0.06; $0.cr = V3(-0.03,0.10,-0.04); $0.nr = V3(-0.06,0.24,-0.04); $0.hL = V3(14,-10,27); $0.hR = V3(14,-18,27); $0.wL.y = 0.4; $0.wR.y = 0.4; $0.gL.x = 0.30; $0.gR.x = 0.30; $0.fL.y = 1.6; $0.fR.y = 1.6 } // 踮着脚转，两只袖子兜开
  static let sEnd = S { $0.h = V3(-4.6,1.0,0); $0.hr = V3(0.02,0.14,-0.08); $0.cr = V3(-0.07,0.02,0.24); $0.nr = V3(-0.14,0.16,0.15); $0.hL = V3(18,42,27.4); $0.eL = V3(1,-0.5,-0.3); $0.wL.y = 0.5; $0.hR = V3(14,-14,27.2); $0.wR.y = 0.6; $0.fL = V3(2.5,4.5,-5); $0.gL = V3(0.65,0.1,0); $0.fR.y = 1.2; $0.gR.x = 0.22 } // 左手举高、右手斜斜打开，左脚往后翘
  static let sBack = S { $0.h = V3(-3.4,1.6,0); $0.hr = V3(0.02,-0.10,-0.04); $0.cr = V3(0,0.10,0.08); $0.nr = V3(-0.05,0.52,0.07); $0.hL = V3(18,-14,27); $0.hR = V3(52,-32,25.5); $0.wL.y = 0.5; $0.wR.y = 0.3; $0.gL.x = 0.38; $0.fL.y = 2.4; $0.fR.y = 2.0; $0.gR.x = 0.32 } // 侧着身子，回头看过来
  static let sCute = S { $0.h = V3(4.4,1.8,0.5); $0.hr = V3(0.03,-0.06,0.07); $0.cr = V3(-0.02,-0.06,-0.10); $0.nr = V3(-0.04,-0.04,0.16); $0.hR = V3(60,16,22); $0.eR = V3(-0.5,-1,0.15); $0.wR.y = 0.2; $0.hL = V3(18,-12,27); $0.wL.y = 0.8; $0.fL.y = 2.0; $0.gL.x = 0.32; $0.fR = V3(-2,3.8,-4); $0.gR = V3(0.55,-0.1,0) } // 右手贴在脸边，头往手上歪，左手摊开，右脚尖点在后面
  static let cueS: [Cue] = [Cue(0.10,1.40,sLow),Cue(1.55,1.45,sL),Cue(3.05,1.45,sR),Cue(3.95,0.95,sIn),Cue(4.80,1.00,sTw),Cue(6.35,1.10,sEnd)]
  static let cueT: [Cue] = [Cue(0,1.40,sLow),Cue(1.35,1.35,sL),Cue(2.40,1.15,sBack),Cue(3.45,1.10,sCute)]
  static func solo(_ b0: Float,short: Bool = false) -> Mo { let b = md(b0,8); var m = reel(b,8,short ? cueT : cueS,0.045,0.03); let s = sin(PI*b*0.5)
    m.h.y -= 0.6*(0.5+0.5*cos(PI*(b-0.3))); m.h.x += 0.5*s; m.nr.z += 0.015*sin(PI*(b*0.5-0.2)); m.hL.y += 1.4*cos(PI*(b-0.8)); m.hR.y += 1.4*cos(PI*(b-1.0)); m.wL.x += 0.14*sin(PI*(b-0.4)); m.wR.x += 0.14*sin(PI*(b-0.7)); m.hL = lim(m.hL,0); m.hR = lim(m.hR,0); return real(m,0) }
  /// 脚下：长的转一整圈（不到三拍），短的侧过去六十多度再回来
  static func soloRt(_ b0: Float,_ p: V3,_ yaw: Float,short: Bool = false) -> Rt { let b = md(b0,8); return Rt(p,yaw+(short ? 0.20*(q5(0.1,1.4,b)-q5(1.4,2.2,b))-1.10*(q5(1.45,2.45,b)-q5(2.55,3.65,b)) : 0.24*(q5(0.1,1.6,b)-q5(1.6,2.9,b))-0.24*(q5(1.6,3.1,b)-q5(3.1,4.0,b))+2*PI*q5(3.75,6.45,b))) }
  static func soloRole(_ r: inout Role) { r.gait = 0; r.hz = 0.85 }
  static func soloEye(_ b0: Float,short: Bool = false) -> Int? { let b = md(b0,8); return (short ? b > 3.85 && b < 4.75 : b > 6.5 && b < 7.5) ? 1 : nil }

  // ── 远景里随歌轻摇 ──  两拍换一次重心，八拍里抬一次手、看一眼旁边的人
  static func sway(_ b0: Float,_ w: Int) -> Mo { let ph = [Float(0),0.35,0.8][w], b = b0-ph, am = [Float(1.1),0.9,1.0][w]; let s = sin(PI*b*0.5), c = cos(PI*b*0.5); let q = md(b,8); var m = P { _ in }
    let sg: Float = w == 1 ? -1 : 1; let g = q5(1.2,2.2,q)*(1-q5(4.4,5.6,q)); let g2 = q5(5.0,6.0,q)*(1-q5(7.0,8.0,q))
    m.h = V3(3.8*s*am,-0.4-1.3*(0.5+0.5*cos(2*PI*(b-0.5)))*(w == 2 ? 0.6 : 1),0); m.hr = V3(0.01,0.10*c,0.045*s)*am; m.cr = V3(0.02*cos(2*PI*b),-0.12*sin(PI*(b-0.25)*0.5),-0.11*sin(PI*(b-0.2)*0.5))*am; m.nr = V3(-0.03+0.04*cos(2*PI*(b-0.15)),0.08*c+sg*0.40*g2,-0.13*sin(PI*(b-0.4)*0.5))*am
    m.hL = V3(30+6*c,-38+7*sin(PI*(b-0.5)*0.5),26); m.hR = V3(30-6*c,-38-7*sin(PI*(b-0.6)*0.5),26); let hi = V3(26,26+6*sin(PI*(b-0.3)),27); if w == 0 { m.hL = mix(m.hL,hi,g); m.wL.z = 0.3*g*sin(2*PI*b); m.hR = mix(m.hR,V3(34,-8,26),g2) } else { m.hR = mix(m.hR,hi,g); m.wR.z = 0.3*g*sin(2*PI*b); m.hL = mix(m.hL,V3(30,-8,26),g2) } /* 抬没有马尾的那只手 */
    m.fR.y = 1.8*bp(0.30,0.95,md(b,4)); m.fL.y = 1.8*bp(2.30,2.95,md(b,4)); m.gL.x = 0.18*max(0,-s); m.gR.x = 0.18*max(0,s); m.hL = lim(m.hL,w); m.hR = lim(m.hR,w); return real(m,w) }
}
