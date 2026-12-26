import Foundation
import simd
// ── 水道上的龙身：光滑的网格，鳞片在着色器里（kd 47）──
func drgP(_ u: Float) -> V3 { let k = ss(0.905,0.992,u); let p = V3(318+250*u,5.5+mix(2.6,7.5,ss(0.42,0.74,u))*sin(u*17-0.6)+3*u,rz(318+250*u)+mix(4,9,ss(0.45,0.8,u))*sin(u*11)); return V3(p.x+3.4*k,mix(p.y,-4.6,k),mix(p.z,67.4,k)) }
func drgR(_ u: Float) -> Float { (2.5*ss(0,0.25,u)*(0.75+0.25*u)+0.15)*0.94 }
func buildDragon(_ E: Eng,_ K: inout Kit) { let N = 1440; var S: [Float] = [0]; for i in 1...N { S.append(S[i-1]+length(drgP(Float(i)/Float(N))-drgP(Float(i-1)/Float(N)))) }
  for q in 0..<12 { let b = MB(), fb = MB(); let u0 = Float(q)/12, xm = 318+250*(Float(q)+0.5)/12; let o = V3(xm,0,rz(xm)+9*sin((Float(q)+0.5)/12*11)); let a = q*N/12, e = (q+1)*N/12; let sd = 40; _ = u0
    func fr(_ u: Float) -> (V3,V3,V3) { let d = normalize(drgP(min(1,u+0.001))-drgP(max(0,u-0.001))); let r = normalize(cross(d,V3(0,1,0))); return (d,cross(r,d),r) }
    for i in a...e { let u = Float(i)/Float(N); let p = drgP(u)-o; let (_,up,rt) = fr(u); let R = drgR(u); for j in 0...sd { let t = Float(j)/Float(sd)*2*PI; let c = cos(t), s = sin(t); let k: Float = 1+0.10*max(0,c)*max(0,c)-0.06*max(0,-c); let n = normalize(up*c+rt*s*0.92); _ = b.pt(p+(up*(c*k)+rt*(s*0.92))*R,n,V2(Float(j)/Float(sd),S[i])) } }
    for i in 0..<UInt32(e-a) { for j in 0..<UInt32(sd) { let q = i*UInt32(sd+1)+j, w = q+UInt32(sd+1); b.i += [q,w,w+1,q,w+1,q+1] } }; E.mesh("drgm\(q)",b)
    // 脊鳍
    var i = a; while i < e { let u = Float(i)/Float(N); let R = drgR(u); if R > 0.5 { let (d,up,rt) = fr(u); let p = drgP(u)-o+up*(R*1.04); let h = R*(0.62+0.10*sin(Float(i))), w = R*0.46; let ov = UInt32(fb.v.count); for sdd in [Float(-1),1] { for v in 0...8 { let y = Float(v)/8; for x in 0...4 { let q = (Float(x)/4-0.5)*2; let wd = w*pow(1-y,0.62); let c = p+up*(h*y-0.08)+d*(-h*0.62*y*y+q*wd)+rt*(sdd*0.055*R*(1-y)*(1-q*q)); _ = fb.pt(c,normalize(rt*sdd+d*(q*0.35)),V2((q+1)/2,y)) } } }; for f in 0..<UInt32(2) { for v in 0..<UInt32(8) { for x in 0..<UInt32(4) { let q = ov+f*45+v*5+x; fb.i += [q,q+5,q+6,q,q+6,q+1] } } } }; i += max(4,Int(R*0.80/(S[N]/Float(N)))) }; if !fb.v.isEmpty { E.mesh("drgf\(q)",fb); K.put("drgf\(q)",T4(o),V3(0.80,0.52,0.18),0,k: 47,y: 1) }
    K.put("drgm\(q)",T4(o),V3(0.055,0.235,0.245),0,k: 47) } }
