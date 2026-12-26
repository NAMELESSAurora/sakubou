import Foundation
import simd
// ───────── 各镜共用的小工具 ─────────
/// 第八稿的 40 镜已经全部换成 S9Shots / S9Tube 里的新镜头；旧的在 源码备份_第八稿定稿
func sbInit() {}
/// 第 38 镜落到多低：竹口在画面里正好和第 39 镜起头的圆环一样大
let cutY1: Float = 153
/// 挪开的东西只缩成一个点，不从表里拿掉：渲染器按“同名第几件”认上一帧，少一件后面全错位，会拖出亮痕
func gone(_ i: Ins,_ k: Float = 0) -> Ins { var o = i; let s = max(1e-4,k); o.m = M4(i.m[0]*s,i.m[1]*s,i.m[2]*s,i.m[3]); return o }
/// 把站在主角身上和镜头前的路人、摊子让开
func clearAt(_ f: inout Fr,_ p: V3,_ r: Float) { for k in Array(f.dyn.keys) where k.hasPrefix("@pp") || k.hasPrefix("@st") || k.hasPrefix("@um") || k.hasPrefix("@mlp") || k.hasPrefix("@u_au") || k.hasPrefix("@u_pe") { f.dyn[k] = f.dyn[k]!.map { let q = ss(r*0.86,r,length(V2($0.m[3].x-p.x,$0.m[3].z-p.z))); return q >= 1 ? $0 : gone($0,q) } } }
func clearRay(_ f: inout Fr,_ a: V3,_ b: V3,_ r: Float) { let d = V2(b.x-a.x,b.z-a.z); for k in Array(f.dyn.keys) where ["@pp","@st","@um","@ml","@mtt","@gl","@cl","@ne","@pst"].contains(where: { k.hasPrefix($0) }) { let rr = k.hasPrefix("@pp") ? r : r+0.75; f.dyn[k] = f.dyn[k]!.map { let q = V2($0.m[3].x-a.x,$0.m[3].z-a.z); let s = max(-0.1,min(1,dot(q,d)/dot(d,d))); let g = ss(rr*0.86,rr,length(q-d*s)); return g >= 1 ? $0 : gone($0,g) } } }
func clearBox(_ f: inout Fr,_ a: V3,_ b: V3) { for k in Array(f.dyn.keys) where ["@pp","@st","@um","@ml","@mt","@mc","@gl","@cl","@ne","@pst","@to_"].contains(where: { k.hasPrefix($0) }) { f.dyn[k] = f.dyn[k]!.map { let p = $0.m[3]; return p.x > a.x && p.x < b.x && p.y > a.y && p.y < b.y && p.z > a.z && p.z < b.z ? gone($0) : $0 } } }

/// 演唱会的近景：看台的灯棒、射灯、霓虹全收下去，只留打在人身上的光。all 留着大全息和白方块
/// 街头的灯箱海报：只放我们自己设计的服饰（用户 2026-12-23：舞台上用原作服饰，自设计的放街景）
/// 立在街边的灯箱，两面都是画；3.1 米宽、4.6 米高，k 缩放
func ad(_ f: inout Fr,_ n: String,_ p: V3,_ k: Float) { let d = f.cam.p-p; f.add("@ad_"+n,vin(T4(p)*YR(atan2(d.x,d.z)*0.8)*M4(diagonal: V4(k,k,k,1)),V3(1,1,1),0.034)); f.lamps.append(lmp(p+V3(0,2.4*k,0)+normalize(V3(d.x,0,d.z))*0.9,0.7,V3(1,0.82,0.66),14*k)) }
func adKit() { let P = HOLO+"原图/"; let fs = (try? FileManager.default.contentsOfDirectory(atPath: P)) ?? []
  for (n,file,x0,y0,w0,bg) in [("kg","辉夜_金鱼浴衣",Float(150),Float(40),Float(560),V3(0.90,0.74,0.60)),("ir","彩葉_雨伞大衣",130,30,600,V3(0.20,0.42,0.56)),("ya","八千代_红伞",110,30,640,V3(0.80,0.70,0.62))] { guard let q = fs.first(where: { $0.precomposedStringWithCanonicalMapping.hasPrefix(file.precomposedStringWithCanonicalMapping) }), let im = loadPic(P+q,1216) else { print("没有 \(file)"); continue }
    let cs: Float = 0.032, nx = 90, ny = 128, px = w0/Float(nx); let V = VG(cs,V3(-1.7,0,-0.2),V3(1.7,4.9,0.2)); V.fill(V3(-1.6,0,-0.16),V3(1.6,4.8,0.16)) { p,_ in let i = Int(floor(p.x/cs))+nx/2, j = ny-1-Int(floor((p.y-0.45)/cs)); let a = abs(p.z)
      if i >= 0 && i < nx && j >= 0 && j < ny { if a > 0.10 { return 0 }; let ii = p.z > 0 ? i : nx-1-i; let X = Int(x0+(Float(ii)+0.5)*px), Y = Int(y0+(Float(j)+0.5)*px); var s = V3.zero, al: Float = 0; for u in -1...1 { for v in -1...1 { let x = X+u*2, y = Y+v*2; if x >= 0 && y >= 0 && x < im.w && y < im.h { let k = (y*im.w+x)*4; s += V3(Float(im.d[k]),Float(im.d[k+1]),Float(im.d[k+2]))/255; al += Float(im.d[k+3])/255 } } }; s /= 9; al /= 9; let g = bg*(0.62+0.30*Float(j)/Float(ny)); let c = s+g*(1-al); return vx(simd_clamp(V3(pow(max(c.x,0),1.5),pow(max(c.y,0),1.5),pow(max(c.z,0),1.5))*0.8,.zero,.one),2) }
      if abs(p.x) < 1.53 && p.y > 0.36 && p.y < 4.64 { return vx(V3(0.42,0.10,0.09)) }; return p.y < 0.4 && abs(abs(p.x)-1.2) < 0.09 && a < 0.09 ? vx(V3(0.36,0.09,0.08)) : 0 }; voxLib["@ad_"+n] = V.multi("@ad_"+n,1,1) } }
func solo(_ f: inout Fr,_ g: Float,_ all: Bool = false,_ fl: Float = 0.24) { for (k,q) in [("@v_std",all ? 0.05 : 0.022),("@v_sp",g*2.2),("@v_rod",g*1.6),("@v_ed",g*2.6),("@v_fl",fl),("@v_fc",fl),("@v_rg",g*1.5),("@v_pn",all ? 0.8 : g*2)] as [(String,Float)] { f.dyn[k] = f.dyn[k]?.map { var o = $0; o.col *= q; return o } }; f.lamps = f.lamps.map { ($0.0,$0.1,$0.2*(all ? 0.45 : 0.16)) }; f.tra = []; f.dyn = f.dyn.filter { !$0.key.hasPrefix("@g") }; if !all { f.holo = []; f.dyn["@v_c1"] = nil; f.dyn["@v_c2"] = nil } }
/// 八千年的人来人往：拖成一圈圈光，只有她是清楚的
func crowdLines(_ f: inout Fr,_ O: V3,_ u: Float) { f.dyn = f.dyn.filter { !$0.key.hasPrefix("@pp") }; var v: [Ins] = []; for i in 0..<64 { let h = hash2(i,4601), h2 = hash2(i,4602), h3 = hash2(i,4603); let r = 2.6+9.4*h, a0 = h2*6.283+(i%2 == 0 ? 1 : -1)*u*0.22, L = 0.5+1.5*h3; let y = 0.28+1.25*hash2(i,4604); let c = [V3(1,0.78,0.48),V3(1,0.60,0.44),V3(0.50,0.88,0.96),V3(1,0.92,0.78)][i%4]; let pts = (0...36).map { j -> V3 in let q = Float(j)/36, a = a0+L*q; return O+V3(cos(a)*r,y+0.05*sin(a*7+h*9),sin(a)*r) }; if pts.contains(where: { length($0-f.cam.p) < 3.0 }) { continue }; silk(f,&v,pts,{ _ in 0.012+0.020*h3 },{ q in 1.0*pow(sin(PI*q),0.7) },{ _ in c },0.5) }; f.tra.append(("puff+",v)) }

/// 把镜头和人之间的池灯让开
func clearLn(_ f: inout Fr,_ a: V3,_ b: V3,_ r: Float) { let d = V2(b.x-a.x,b.z-a.z); f.dyn["@w_ln"] = f.dyn["@w_ln"]?.map { if $0.m[3].y > a.y+3 { return $0 }; let q = V2($0.m[3].x-a.x,$0.m[3].z-a.z); let s = max(-0.3,min(1,dot(q,d)/dot(d,d))); return length(q-d*s) > r ? $0 : gone($0) } }


/// 单人特写：身后看台上一格一格的灯点压下去，只剩一层暗光（用户怕密集小格）
func crowdDim(_ f: inout Fr,_ k: Float,_ q: Float? = nil) { for n in Array(f.dyn.keys) where n.hasPrefix("@w_st") || n.hasPrefix("@u_ew") || n.hasPrefix("@u_cw") { let st = n.hasPrefix("@w_st"); f.dyn[n] = f.dyn[n]!.map { var o = $0; o.col *= st ? k*4 : (q ?? k*0.6); return o } } }
