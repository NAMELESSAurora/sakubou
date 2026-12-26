import Foundation
import simd
// ───────── 第七稿 3:35–4:04：回到开头的那片月面。月壤底下透出彩光，一颗笋一下一下拱出来；最后一粒光往地球飞去 ─────────
let edS: V3 = { let x: Float = 2.62, z: Float = 10.10; return V3(x,mHf(x,z,0.02),z) }()
let edD: V3 = normalize(-eQ.act(eCam(5.4).0))
let edH: [(Float,Float)] = [(217.46,0.020),(220.04,0.055),(221.95,0.030),(222.62,0.050),(225.20,0.060),(227.13,0.035),(227.78,0.050),(228.42,0.045),(231.0,0.060),(233.58,0.040)]
func edG(_ t: Float) -> Float { var h: Float = -0.02; for (a,k) in edH { let u = t-a+0.03; if u > 0 { h += k*(1-(1+u/0.11)*exp(-u/0.11)) } }; return h }
func edO(_ x: Float,_ y: Float,_ z: Float) -> V3 { edS+V3(x,y,z) }
let edRail = Rail(k: [(214.0,edO(1.05,0.36,1.75),edO(0.02,0.03,0),32,0.02),(218.0,edO(0.86,0.29,1.60),edO(0.01,0.05,0),32,0.01),(222.0,edO(0.62,0.23,1.46),edO(0,0.11,0),32,0),(226.0,edO(0.36,0.17,1.36),edO(0,0.19,0),33,-0.01),(229.5,edO(0.14,0.14,1.27),edO(0,0.30,0),35,0),(232.0,edO(0.05,0.13,1.20),edO(0,0.42,0),38,0),(234.0,edO(0.02,0.14,1.15),edO(0,0.55,0),40,0)])
func edEnd(_ t: Float) -> Cam { let u0 = V3(0,0,1); let f0 = edD; let r = normalize(cross(f0,u0)); let u = cross(r,f0); let f = normalize(f0-u*0.052); return Cam(p: edO(0,0.34+0.02*(t-236),0.95),f: f,u: normalize(cross(cross(f,u),f)),fov: 36-0.35*max(0,t-236.5)) }
func edCam(_ t: Float) -> Cam { let a = edRail.at(min(t,234)); let w = s5((t-231.4)/5.4); return held(w <= 0 ? a : w >= 1 ? edEnd(t) : slp(a,edEnd(t),w),t,0.0022,71) }
func edTip(_ t: Float) -> V3 { edS+V3(0,edG(t),0) }
/// 从笋尖飞出去的那一粒光
func edL(_ t: Float) -> V3 { let u = max(0,t-231.0); let k = u*0.10+0.16*u*u+0.05*u*u*u; let P = edTip(231.0)+V3(0,0.03,0); return P+mix(V3(0,1,0),edD,ss(0,3.5,u))*k+V3(0.05*sin(u*2.1)*exp(-u*0.3),0,0) }
func edBuild() { BS = 0.007; demoWin = (0.6,5.6); demoGlyph(); moonMove(); moonTiles(); moonStones(); lvCap = 1; demoShoot(); lvCap = 9; poleKit(); glyKeys = glyP.keys.sorted(); Chibi.kit(); _ = Chibi.kaguya("kr"); Chibi.skinBuild("kr",0) }
func edAt(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let t0: Float = 5.4; f.t = t; f.cam = camOv ?? edCam(t); let c = f.cam; (f.vs,f.vm) = ruler(t0,MS,[]); spaceSky(&f); f.near = 0.03; f.shR = 12; var v: [Ins] = []
  let pc = eCam(t0).0; f.earth = V4(c.p-eQ.act(pc),1300); f.eR = eQ.act(V3(1,0,0)); f.eU = eQ.act(V3(0,1,0)); f.eL = eQ.act(normalize(V3(-0.80,0.16,0.62))); f.moonOn = true; f.mound = -1; f.soil = V3(mPit.x,mPit.y,0); f.shine = 0.30; for n in mTile+mRings(t0) { f.add(n,vin(matrix_identity_float4x4)) }; for (q,m) in mStone { f.add("@ms\(q)",vin(m)) }
  let h = edG(t), tp = edTip(t); f.add("@shoot",vin(T4(edS+V3(0,h-SH,0))*YR(0.7),V3(1,1,1),1.0))
  // 拱开的月壤：一圈小土块被顶起来，往外滚半步
  for i in 0..<34 { let a = Float(i)/34*2*PI+0.4*hash2(i,991), h1 = hash2(i,992), h2 = hash2(i,993); let g = ss(-0.02,0.10+0.10*h1,h); let r = 0.045+0.035*h1+(0.055+0.06*h2)*g; let y = 0.030*sin(PI*min(1,g*1.0))*(0.4+h2)+0.004; let z: Float = 0.030+0.045*h2*h2; f.add("@ms\(mStone[i%mStone.count].0)",vin(T4(edS+V3(cos(a)*r,y-0.004,sin(a)*r))*R4(g*(1.5+2*h1)+h2*6,normalize(V3(sin(a),0.2,-cos(a))))*S4(V3(repeating: z)))) }
  // 裂缝里的彩光：顶一下亮一下
  var hit: Float = 0; for (a,_) in edH where t > a-0.05 { hit = max(hit,exp(-(t-a)*1.3)) }; let on = ss(216.2,218.4,t)*(1-0.6*ss(231.5,235,t)); let hue = hueC(t*0.07); for q in 0..<5 { let a = Float(q)*2*PI/5+0.3; f.lamps.append(lmp(edS+V3(cos(a)*0.105,0.012,sin(a)*0.105),0.012,hueC(t*0.07+Float(q)*0.2),(0.5+1.7*hit)*on)) }; f.lamps.append(lmp(edS+V3(0,0.05+max(0,h)*0.4,0.13),0.02,hue,0.5*(0.4+hit)*on)); for q in 0..<9 { let a = Float(q)*2*PI/9+0.2; let p = edS+V3(cos(a)*0.088,0.004,sin(a)*0.088); puf(&v,p,0.032,hueC(t*0.07+Float(q)*0.11),(0.30+0.9*hit)*on,Float(q)) }
  // 从缝里飘上来的小字
  for i in 0..<90 { let h1 = hash2(i,995), h2 = hash2(i,996), h3 = hash2(i,997); let u = fr1(h1+t*(0.055+0.03*h2)); let a = h3*6.283+u*2; let r = 0.09+0.10*u+0.05*h2; glyBill(&f,i,edS+V3(cos(a)*r,0.01+0.55*u*u+0.12*u,sin(a)*r),(0.0045+0.0075*h2)*ss(0,0.1,u)*(1-ss(0.6,1,u))*on+1e-5,mix(V3(1,0.84,0.56),hueC(h3+t*0.05),0.5),1.5*on) }
  // 最后一粒光
  if t > 230.95 { let P = edL(t); let d = length(P-c.p); let k = ss(231,231.4,t)*(1-ss(239.5,242,t)); glyBill(&f,3,P,max(0.012,d*0.010)*k+1e-5,V3(1,0.90,0.66),2.6*k); puf(&v,P,max(0.05,d*0.030),V3(1,0.82,0.52),0.55*k,3); if d < 6 { f.lamps.append(lmp(P,0.01,V3(1,0.80,0.50),0.35*k)) }; let pts = (0...40).map { edL(t-Float(40-$0)*0.035) }; silk(f,&v,pts,{ q in max(0.0016,d*0.0018)*q },{ q in 1.2*q*q*k },{ _ in V3(1,0.80,0.50) },0.4) }
  if !v.isEmpty { f.tra.append(("puff+",v)) }
  f.ex = 1.12; let q = s5((t-231.8)/4.0); f.focus = exp(mix(log(length(edS+V3(0,max(0.03,h*0.7),0)-c.p)),6.6,q)); f.ap = mix(0.017,0.004,q)
  castEnd(&f,t)
  e.keyK = 1.15; e.shut = 0.28; e.fmin = 0.2; e.cine = 1; e.vig = 0.55; e.bloom = 0.06; e.cell = 4; e.bar = s5((t-215.0)/2.6); f.fade = V4(0,0,0,ss(242.9,243.9,t)); return (f,e) }
