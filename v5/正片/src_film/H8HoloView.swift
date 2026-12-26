import Foundation
import simd
let HOLO = root+"/../立绘全息/"
/// 立绘各层；拆层图还没有时用整张
let holoSet: [(String,String,HLay)] = [("kg","辉夜_立绘",HLay(z: 0,bulge: 0.05,sway: 0.5,px: 0.5,py: 0.55)),("ir","彩葉_立绘",HLay(z: 0,bulge: 0.05,sway: 0.5,px: 0.5,py: 0.55)),("ya","八千代_立绘",HLay(z: 0,bulge: 0.05,sway: 0.5,px: 0.5,py: 0.55)),("sac","萨卡班甲鱼",HLay(z: 0,bulge: 0.05,sway: 0,px: 0.5,py: 0.55))
  ,("kg_live","辉夜_打歌服",HLay(z: 0,bulge: 0.06,sway: 0.1,px: 0.5,py: 0.6)),("ir_live","彩葉_打歌服",HLay(z: 0,bulge: 0.06,sway: 0.1,px: 0.5,py: 0.6)),("ya_live","八千代_打歌服",HLay(z: 0,bulge: 0.06,sway: 0.1,px: 0.5,py: 0.6)) // 舞台上只放原作服饰（用户 2026-12-23）；自设计的服饰只进街景
  ,("kg_idol","辉夜_舞台装",HLay(z: 0,bulge: 0.05,sway: 0.5,px: 0.52,py: 0.62)),("kg_yukata","辉夜_金鱼浴衣",HLay(z: 0,bulge: 0.05,sway: 0.4,px: 0.5,py: 0.62)),("kg_sweater","辉夜_毛衣托腮",HLay(z: 0,bulge: 0.06,sway: 0.15,px: 0.5,py: 0.55))
  ,("ir_rain","彩葉_雨伞大衣",HLay(z: 0,bulge: 0.05,sway: 0.2,px: 0.5,py: 0.60)),("ir_lantern","彩葉_捧灯浴衣",HLay(z: 0,bulge: 0.06,sway: 0.12,px: 0.5,py: 0.45)),("ir_jump","彩葉_跳跃键盘",HLay(z: 0,bulge: 0.05,sway: 0.3,px: 0.5,py: 0.60))
  ,("ya_moon","八千代_满月伞",HLay(z: 0,bulge: 0.05,sway: 0.4,px: 0.5,py: 0.62)),("ya_red","八千代_红伞",HLay(z: 0,bulge: 0.05,sway: 0.4,px: 0.45,py: 0.62)),("ya_kagura","八千代_神乐铃舞",HLay(z: 0,bulge: 0.05,sway: 0.5,px: 0.5,py: 0.60))]
/// 要用哪几张就装哪几张；拆层图还没有时用整张
/// 人物立绘全息的总开关。用户 2026-12-23 定：改回原作主角，全息照常出现
let chrOff = false
func holoKit(_ want: [String] = ["kg","ir","ya","sac"]) { if chrOff { return }; let fm = FileManager.default
  for (n,file,one) in holoSet where want.contains(n) { if holoP["h_"+n] != nil { continue }; let dir = file.hasSuffix("_立绘") ? String(file.dropLast(3)) : file; let ld = HOLO+dir
    if let s = try? String(contentsOfFile: ld+"/层.txt",encoding: .utf8) { let ls = s.split(separator: "\n").compactMap { r -> (String,HLay)? in let q = r.split(separator: " "); if q.count < 6 || r.hasPrefix("#") { return nil }; let v = q[1...].compactMap { Float($0) }; return (String(q[0]),HLay(z: v[0],bulge: v[1],sway: v[2],px: v[3],py: v[4],bw: v.count > 5 ? v[5] : 0.08)) }; if !ls.isEmpty { holoLoad("h_"+n,ld,ls); continue } }
    if let f = (try? fm.contentsOfDirectory(atPath: HOLO+"原图"))?.first(where: { $0.precomposedStringWithCanonicalMapping.hasPrefix(file.precomposedStringWithCanonicalMapping) }) { holoLoad("h_"+n,HOLO+"原图",[(f,one)]) } else { print("没有 \(file)") } } }
func h25Build() { openBuild() }
/// 看样：0 三张立绘并排；1、2、3 各一张，镜头左右绕；4 甲鱼
func h25View(_ t: Float) -> (Fr,Env) { var f = Fr(), e = Env(); let i = Int(t), u = fr1(t); let tt = t*2+3; f.t = tt
  let ns = ["kg","ir","ya","sac","kg_idol","kg_yukata","kg_sweater","ir_rain","ir_lantern","ir_jump","ya_moon","ya_red","ya_kagura"].map { "h_"+$0 }; if i > 4 { holoKit([String(ns[min(12,i-1)].dropFirst(2))]) }; if i == 0 { f.cam = Cam(V3(0,5.2,17+u),V3(0,5.0,0),40); for k in 0..<3 { f.holoAdd(ns[k],T4(V3(Float(k-1)*7.2,0.4,0)),10,tt,wy: 0) } } else { let a = (u-0.5)*1.1; let H: Float = i == 4 ? 9 : 10; f.cam = Cam(V3(16.5*sin(a),4.6,16.5*cos(a)),V3(0,5.1,0),40); f.holoAdd(ns[min(12,i-1)],T4(V3(0,0.4,0)),i == 4 ? 6 : H,tt,gain: i == 4 ? 1.0 : 1.15,col: i == 4 ? V3(0.42,0.80,1.0) : V3(0.30,0.85,1.0),wy: 0,dot: 1.7) }
  f.lamps.append(lmp(V3(0,6,3),1.0,V3(0.4,0.8,1.0),160)); f.focus = 16; f.ap = 0; f.moon = V4(normalize(V3(0.90,0.36,0.42)),0.0001); f.key = normalize(V3(0.4,0.5,0.42)); f.keyc = V3(0.60,0.74,1.0); f.top = V3(0.0022,0.0100,0.0270); f.hor = V3(0.012,0.040,0.080); f.fog = V4(0.0011,0.006,46,-4); e.range = 60; e.cell = 12; e.wA = V4(1,0,0.05,0.045); e.wA2 = V4(0.55,2.8,1.6,0); WSP = 14; openEnv(&f,&e); return (f,e) }

nonisolated(unsafe) var cityOn = true
/// 朝镜头立着的一张（只绕竖轴转），extra 是额外偏一点角度
func standM(_ f: Fr,_ p: V3,_ extra: Float = 0,_ tilt: Float = 0,_ H: Float = 0) -> M4 { let d = f.cam.p-(p+V3(0,H*0.6,0)); let yaw = atan2(d.x,d.z)+extra; let pit = atan2(d.y,length(V2(d.x,d.z)))*tilt; let c = cos(-pit), n = sin(-pit); let X = M4(V4(1,0,0,0),V4(0,c,n,0),V4(0,-n,c,0),V4(0,0,0,1)); return T4(p)*YR(yaw)*X }
/// 城里的大全息：雨街尽头的八千代、月虹下的辉夜和彩葉
func cityHolo(_ f: inout Fr,_ t: Float,_ i: Int) { if !cityOn { return }; let S = Sht(i == 5 ? 72 : 90)
  func at(_ x: Float,_ z: Float,_ y: Float) -> V3 { S.pt(x,z,y) }
  let j = min(3,Int(((t-Float(i))*10).rounded(.down)))
  /// 摆一张：p 脚下，H 高，光从它身前打到四周
  func big(_ n: String,_ p: V3,_ H: Float,_ ex: Float,_ c: V3,_ w: Float,wy: Float? = nil,tilt: Float = 0.85,lift: Float = 0,hot: Float = 0,g: Float = 1.0) { holoKit([n]); f.holoAdd("h_"+n,standM(f,p,ex,tilt,H),H,f.t,gain: g,wy: wy,dot: 1.5,lift: lift,hot: hot); f.lamps.append(lmp(p+V3(0,H*0.55,0)+normalize(f.cam.p-p)*(4+H*0.05),1+H*0.015,holoG ? mix(c,holoC(f.t*0.08+p.x*0.01),0.22) : c,w*(holoG ? kn("hi_l",1.5) : 1))) }
  if i == 12 { big("ya",at(186,rvZ(186)-2,-34),96,0.06,V3(0.55,0.72,1.0),9e3) }
  if i == 7 { big("kg",at(210,rvZ(222),-62),150,-0.12,V3(1.0,0.66,0.60),9e3) }
  if i == 15 { big("ir_rain",at(168,rvZ(168)-49,-20),88,0.06,V3(0.50,0.74,1.0),8e3,lift: 0.45) }
  if i == 13 { big("kg_sweater",at(196,rvZ(210)-30,-10),58,0.0,V3(1.0,0.80,0.55),8e3) }
  if i == 14 { let d: Float = 78, o: Float = 15; let p = V3(-330+0.93*d-0.36*o,-1.1,-150+0.36*d+0.93*o); big("ir_lantern",p,51,0.05,V3(1.0,0.72,0.34),6e4,wy: -1.15,tilt: 0.25,lift: 0.15,hot: 1.8) }
  if i == 16 { big("kg_idol",V3(sX,sY+8,sZ),146,0.05,V3(1.0,0.56,0.62),2e4,tilt: 0.5,g: 1.22) }
  if i == 17 { big("ir_jump",V3(uX+4,18,40),122,0.05,V3(0.45,0.80,1.0),2e4,wy: -1.15,tilt: 0.4,lift: 0.22,g: 1.12) }
  if i == 18 { big("ya_red",at(150,rvZ(150)+34,0),86,0.05,V3(1.0,0.50,0.46),1e4,tilt: 0.6) } }
