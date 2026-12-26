import Foundation
import simd
// 粗样：一整张绘卷对折。没有铰链，纸在中段平滑地弯过去，街、河、房子都贴着弧面走。
// 后半张接在前半张左边：原来的 x 减去 joinD；整张纸 s∈[-3831,1300]
let joinD: Float = 2537.5
var upPairs: [(Int,Int)] = [], joinIdx: [Int] = []
func dupUpper(_ S: Stage) { upPairs = []; joinIdx = []; guard let ps = S.protos.firstIndex(where: { $0.name == "sheet" }) else { return }
  // 接缝处不要镶边：两端的锦边只留在整张纸的头尾
  for (k,i) in (S.ix["sheet"] ?? []).enumerated() where k < 3 { S.base[i].proto = ps }
  for n in ["sheet","river","grow"] { for (k,i) in (S.ix[n] ?? []).enumerated() { if n == "sheet" && k > 202 { continue }; var c = S.base[i]; if n == "sheet" && k < 3 { c.proto = S.base[S.ix["sheet"]![205]].proto }; let nm = S.protos[c.proto].name; if n == "grow" && nm != "mega" && nm != "kin" { let l = c.tint; c.tint = V3(0.55*l.z+0.25*l.x,0.55*l.y+0.30*l.x,0.75*l.x+0.30*l.z) }; S.base.append(c); upPairs.append((i,S.base.count-1)) } }
  // 接缝处补上三段河和护岸
  func zr(_ s: Float) -> Float { mix(tide(s+joinD),tide(s),ss(-1420,-1160,s)) }
  for i in 0..<5 { let x: Float = -1300+Float(i)*12.5; let kw = Mesh(); kw.quad(V3(-6.3,0.5,zr(x-6.3)+54),V3(6.3,0.5,zr(x+6.3)+54),V3(6.3,0.5,zr(x+6.3)-54),V3(-6.3,0.5,zr(x-6.3)-54),.water); joinIdx.append(S.put(S.proto("lakeJ\(i)", kw), T4(V3(x,0,0)), 0, tint: V3(0,0,x), seed: 7, on: 0.0185, tag: 47)) }
  if let kb = S.protos.firstIndex(where: { $0.name == "kishi0" }) { for i in 0..<4 { let x: Float = -1300+Float(i)*14.7; for sd in [Float(-1),1] { joinIdx.append(S.put(kb, T4(V3(x,0,zr(x)+sd*53.5))*R4((sd > 0 ? 0 : Float.pi)+0.3,V3(0,1,0)), 0, tint: V3(1,0.5,0.16), seed: 0.4, on: 2)) } } } }
/// 整张纸的弧线：k(s) 是曲率，自右端平铺处往左积分
struct Paper { static let x0: Float = -3900, dx: Float = 4, n = 1301; var P = [V3](repeating: .zero, count: n), A = [Float](repeating: 0, count: n)
  init(_ k: (Float) -> Float) { P[Self.n-1] = V3(Self.x0+Float(Self.n-1)*Self.dx,0,0); for i in stride(from: Self.n-2, through: 0, by: -1) { let x = Self.x0+(Float(i)+0.5)*Self.dx; let a = A[i+1]-k(x)*Self.dx; let m = (a+A[i+1])/2; A[i] = a; P[i] = P[i+1]-V3(cos(m),sin(m),0)*Self.dx } }
  func at(_ s: Float) -> (V3,Float) { let f = min(max((s-Self.x0)/Self.dx,0),Float(Self.n)-1.001); let i = Int(f), u = f-Float(i); return (P[i]+(P[i+1]-P[i])*u,A[i]+(A[i+1]-A[i])*u) }
  func xf(_ s: Float) -> M4 { let (p,a) = at(s); return T4(p)*R4(a,V3(0,0,1))*T4(V3(-s,0,0)) }
  func pt(_ q: V3) -> V3 { let v = xf(q.x)*SIMD4(q,1); return V3(v.x,v.y,v.z) } }
/// 一段弯：中心 c、弧长 w、总转角 deg；两头缓进缓出，曲率没有突变
func arc(_ s: Float,_ c: Float,_ w: Float,_ deg: Float) -> Float { let q = (s-c)/w+0.5; if q <= 0 || q >= 1 { return 0 }; let e: Float = 0.22; let v = ss(0,e,q)*(1-ss(1-e,1,q)); return deg * .pi/180/w*v/(1-e) }
func fold(_ S: Stage,_ f: inout FrameState,_ b: Paper,win: Float = 1) { let hide = T4(V3(0,-9000,0))
  for (i,j) in upPairs { let nm = S.protos[f.insts[j].proto].name; let src = f.insts[i]; if src.xf.columns.3.y < -5000 { f.insts[j].xf = hide; continue }; let s = src.xf.columns.3.x-joinD; f.insts[j].xf = b.xf(s)*T4(V3(-joinD,0,0))*src.xf; if nm.hasPrefix("lake") { f.insts[j].tint = src.tint; f.insts[j].on = src.on; f.insts[j].tint.y = (b.at(s+6).1-b.at(s-6).1)/12 } else { if nm.hasPrefix("sheet") { f.insts[j].tint = src.tint }; f.insts[j].on = src.on*win } }
  for n in ["sheet","river","grow"] { for i in S.ix[n] ?? [] { if f.insts[i].xf.columns.3.y < -5000 { continue }; let s = f.insts[i].xf.columns.3.x; let lake = S.protos[f.insts[i].proto].name.hasPrefix("lake"); f.insts[i].xf = b.xf(s)*f.insts[i].xf; if lake { f.insts[i].tint.y = (b.at(s+6).1-b.at(s-6).1)/12 } else { f.insts[i].on *= win } } }
  for i in joinIdx { let s = S.base[i].xf.columns.3.x; f.insts[i].xf = b.xf(s)*S.base[i].xf; if S.protos[S.base[i].proto].name.hasPrefix("lake") { f.insts[i].tint.y = (b.at(s+6).1-b.at(s-6).1)/12 } } }
func clapFrame(_ S: Stage,_ f: inout FrameState,_ k: Int) { setRoll(S,&f,1290,1,moon: 1.15,gx: 2100); hideIx(S,&f,["roller","skoi","fujiS","kemuri","horaiS","toro"]); f.shift = 0; f.ci1.x = 0.8
  func moon(_ p: V3,_ s: Float) { for (n,i) in (S.ix["mcap"] ?? []).enumerated() { f.insts[i].xf = n == 0 ? T4(p)*R4(-.pi/2,V3(0,1,0))*S4(V3(s,s,s)) : T4(V3(0,-9000,0)) } }
  func cam(_ c: V3,_ l: V3,_ fov: Float,_ roll: Float = 0) { f.cam = c; f.look = l; f.fov = fov; let d = normalize(l-c); let r = normalize(cross(d,V3(0,1,0))); let u = cross(r,d); f.upv = u*cos(roll)+r*sin(roll) }
  let cool = V3(0.66,0.70,1.0), warm = V3(1.0,0.76,0.56); func L(_ p: V3,_ r: Float,_ c: V3) { f.extra.append(Light(p: p,r: r,color: c,phase: 99)) }
  let c0: Float = -1290
  switch k {
  case 0: fold(S,&f,Paper { arc($0,c0,760,180) },win: 2.0); moon(V3(0,-9000,0),1); cam(V3(-560,46,tide(-560)+6),V3(-1200,190,20),88,0.04); L(V3(-900,240,260),50,warm*46); L(V3(-1330,240,-300),60,cool*50)
  case 1: fold(S,&f,Paper { arc($0,c0,760,176) },win: 2.0); moon(V3(2750,170,-40),1.6); let x: Float = -930; cam(V3(x,30,tide(x)),V3(x+400,66,tide(x+400)-10),76); L(V3(1700,190,0),110,warm*90); L(V3(-500,200,300),40,cool*30)
  case 2: fold(S,&f,Paper { arc($0,c0,1150,150)+arc($0,-3200,900,22) },win: 1.8); moon(V3(2300,560,-1500),2.3); cam(V3(150,430,2150),V3(-700,430,-100),70,0.08); L(V3(900,700,1700),200,cool*150); L(V3(200,250,-300),80,warm*70)
  case 3: fold(S,&f,Paper { arc($0,c0,1900,98)+arc($0,-3300,800,26) },win: 1.8); moon(V3(-2300,2150,-1500),2.4); cam(V3(120,46,tide(120)+4),V3(-420,300,30),86,0.05); L(V3(900,1500,700),220,cool*190); L(V3(100,500,-900),120,warm*70)
  case 4: fold(S,&f,Paper { arc($0,c0-200,2500,46)+arc($0,-3200,900,-22) },win: 1.7); moon(V3(-3300,1500,-900),2.4); cam(V3(-120,170,420),V3(-900,300,60),80,-0.10); L(V3(600,1900,900),240,cool*200); L(V3(-1500,900,-900),120,warm*60)
  default: fold(S,&f,Paper { arc($0,-3050,900,-16)+arc($0,-2350,800,16) },win: 1.8); moon(V3(-3900,820,-300),2.4); cam(V3(-330,430,520),V3(-1500,110,-20),72,0.04); L(V3(-700,2300,1300),280,cool*200); L(V3(-2400,900,-900),140,warm*70) } }
