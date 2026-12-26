import Foundation
import simd

// 鸟居的实心部分（相对石台面；鸟居自己的零点低 0.62 米）
func solidAt(_ q: V3) -> String? { let y = q.y; for sd in [Float(-1),1] { let z = q.z-sd*9.2; let S = sd < 0 ? "左" : "右"
  do { let r = length(V2(q.x,z)); let R = 1.00+0.26*pow(max(0,23-y)/27,3); if y < 22.2 && r < R+0.065 { return S+"大柱" } }
  for k in [Float(-1),1] { let dx = q.x-k*7.2; let ax = abs(dx), az = abs(z), r = length(V2(dx,z)), m = max(ax,az); let nm = S+(k < 0 ? "近柱" : "远柱"); if y < 13.55 { let R = 0.74+0.16*pow((14-y)/18,3); let b = (y > 12 && y < 13) || abs(y-11.62) < 0.1; if r < R+(b ? 0.065 : 0) { return nm } } else if m < 1.95 && y < 15 { return nm+"顶" } }
  for y0 in [Float(5.4),16.4] { let v = y-y0; let ax = abs(q.x); if v > 0 && v < 1.15 && ax < 9.1 && abs(z) < (ax > 8.72 ? 0.44 : 0.38) { return S+(y0 < 9 ? "下横枋" : "上横枋") } } }; return q.y < 0 ? "台面" : nil }
let argv = CommandLine.arguments; let sz: [Float] = [1.13,1.18,1.26,1.32,1.26,1.18,1.08]; let eye = V3(-32.7,16.4,9.6)
// 绳子
do { var hit: [(Float,V3,String)] = []; for (a,b,q) in hnSeg { let d = b-a; let l = length(d); if l < 1e-4 { continue }; let y = d/l; let x = normalize(abs(y.y) > 0.9 ? cross(y,V3(1,0,0)) : cross(y,V3(0,1,0))), z = cross(x,y); let m = max(1,Int(l/0.03)); for i in 0...m { let c = mix(a,b,Float(i)/Float(m)); for k in 0..<12 { let an = Float(k)/12*2*PI; let p = c+(x*cos(an)+z*sin(an))*0.050; if let s = solidAt(p) { hit.append((q,p,s)); break } } } }
  if hit.isEmpty { print("绳子：没有一处落进木头") } else { var g: [String:(Float,Float,Int,V3)] = [:]; for h in hit { let k = h.2+" 段\(Int(h.0))"; if let o = g[k] { g[k] = (min(o.0,h.0),max(o.1,h.0),o.2+1,o.3) } else { g[k] = (h.0,h.0,1,h.1) } }; for (k,v) in g.sorted(by: { $0.value.0 < $1.value.0 }) { print(String(format: "绳子撞 %@：路程 %.2f–%.2f，%d 点，头一点 (%.2f %.2f %.2f)",k,v.0,v.1,v.2,v.3.x,v.3.y,v.3.z)) } } }
// 花：圆牌加翻开的八片瓣，左右各荡一点
for i in 0..<7 { let s = sz[i]*1.20, H = hnFl[i]; let N = normalize(eye-(H-V3(0,1.4,0))); let R0 = normalize(cross(V3(0,1,0),N)), U1 = normalize(cross(N,R0)); let rC = 0.84*s; var g: [String:(Int,Float)] = [:]; for sw in [Float(-0.13),-0.06,0,0.06,0.13] { let q = simd_quatf(angle: sw,axis: N); let U = q.act(U1), R = q.act(R0); let P = H-U*(rC*1.02+0.30); for k in 0..<96 { let a = Float(k)/96*2*PI; for j in 0...24 { let r = (rC+0.52*s)*Float(j)/24; let pet = r > rC*1.02; for t in [Float(-0.06),0.06] { let p = P+(R*cos(a)+U*sin(a))*r+N*t; if let z = solidAt(p) { let key = z+(pet ? "（花瓣）" : "（圆牌）"); let o = g[key] ?? (0,9); g[key] = (o.0+1,min(o.1,r)) } } } } }; print("花\(i+1)："+(g.isEmpty ? "干净" : g.sorted { $0.key < $1.key }.map { String(format: "%@ %d 点、离中心 %.2f 起",$0.key,$0.value.0,$0.value.1) }.joined(separator: "；"))) }
