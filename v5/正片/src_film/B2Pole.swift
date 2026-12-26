import Foundation
import simd
// ───────── 第七稿 0:26–0:46：电线杆竹。竹节的缝里流着彩光，第五节起横担打开，电线自己搭过来 ─────────
/// 给一根竹子装上灯缝和节环。M 是这一节的底，L 是节长，R 是杆的半径（杆子原件半径 0.6，格子跟着一起缩）
func slotAt(_ f: inout Fr,_ M: M4,_ L: Float,_ R: Float,_ t: Float,_ y0: Float,_ g: Float,_ rot: Float = 0,_ out: Float = 1.075) { if g < 0.01 { return }; let k = R/0.575*out, q = R/0.6; let h = 0.15*q; let n = Int(L*0.86/h); let a = (L-Float(n)*h)*0.5; for i in 0..<n { let y = a+Float(i)*h; let Y = (y0+y)/q; let pu = 0.5+0.5*sin(Y*1.25-t*4.2); f.add("@pls",vin(M*T4(V3(0,y,0))*YR(rot)*S4(V3(k,q,k)),hueC(Y*0.085-t*0.22),(0.12+0.85*pu*pu)*g)) }
  let r = R*1.12/0.665; for (i,dy) in [Float(0.05),0.95].enumerated() { f.add("@plr",vin(M*T4(V3(0,L*dy,0))*S4(V3(r,q,r)),hueC((y0+L*dy)/q*0.085-t*0.22+0.04*Float(i)),0.85*g)) } }
/// 横担：先竖着贴在杆上，往两边一转打平；四根线从林子里自己搭过来，搭上那一下亮一遍
let armJ: [Int] = [4,7,10]
func armT(_ i: Int) -> Float { hT(armJ[i])+0.62 }
func armAt(_ f: inout Fr,_ v: inout [Ins],_ t: Float,_ y0: Float) { let q: Float = 0.135; for i in armJ.indices { let t0 = armT(i), j = armJ[i]; let s = t-t0; if s < 0 { continue }; let y = y0+hP(j,t)-HL*0.42; let op = 1-(1+s/0.10)*exp(-s/0.10); let M = heroM(y,t)*YR(0.95+0.5*Float(i)); for (n,sd) in [Float(1),-1].enumerated() { let A = M*T4(V3(sd*0.088,0.05*Float(n),0))*R4((1-op)*PI/2*sd,V3(1,0,0))*S4(V3(repeating: q)); f.add("@plc",vin(A)) }
    let W: [V3] = [V3(-1.18,0.25,-1.75),V3(1.75,0.10,-1.45),V3(0.86,0.42,-2.10),V3(-2.10,0.30,-2.55)]; for (n,p) in W.enumerated() { let tw = t0+0.16+0.09*Float(n); let g = eoK((t-tw)/0.42,2.6); if g <= 0 { continue }; let sd: Float = n%2 == 0 ? 1 : -1; let e = M*V4(sd*0.088,0.062+0.05*Float(n%2),(n < 2 ? 1.0 : 0.72)*q*(p.x > 0 ? -1.22 : 1.22),1); let E1 = e.xyz3; let B = V3(p.x,y+p.y,p.z); let N = 44; let pts = (0...N).map { k -> V3 in let u = Float(k)/Float(N)*g; let c = B+(E1-B)*u; return c+V3(0,-0.16*4*u*(1-u)+0.05*(1-g)*sin(u*9),0) }
      let w = 7.0*max(0,t-tw-0.36); silk(f,&v,pts,{ _ in 0.0085 },{ u in 0.55+0.35*sin(u*20-t*5+Float(n))+1.8*exp(-pow((w-u*3)/0.5,2))*(w > 0 ? 1 : 0) },{ u in hueC(u*0.42+Float(n)*0.13+Float(i)*0.2-t*0.16) },0.3); f.lamps.append(lmp(E1+V3(0,0.02,0.05),0.02,hueC(Float(n)*0.13+Float(i)*0.2-t*0.16),0.10*g)) } } }
