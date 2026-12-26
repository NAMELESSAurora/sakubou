import Foundation
import Metal
import CoreText
import CoreGraphics
import simd
/// 歌词：逐字时间来自 data/song.lrc；字形做成距离场，既能当发光体、水、蒸汽，也能印在城市和水面上
struct Ch { var c: String; var t: Float; var e: Float }
var lrc: [[Ch]] = []
let fontNames = ["HiraMinProN-W6","YuKyo-Bold","HiraMaruProN-W4","HiraMinProN-W3","HiraginoSans-W8","HiraginoSans-W4"]
var gIdx: [String:Int] = [:], gSd: [[Float]] = []
let gN = 256, gPad: Float = 0.25 // 一格 1.5 个字宽，四周留 0.25
func loadLrc(_ p: String) { let s = (try? String(contentsOfFile: p, encoding: .utf8)) ?? ""; for l in s.split(separator: "\n") { let parts = l.components(separatedBy: "<"); if parts.count < 3 { continue }; var o: [Ch] = []; for q in parts.dropFirst() { let a = q.components(separatedBy: ">"); if a.count < 2 { continue }; let mm = a[0].split(separator: ":"); if mm.count != 2 { continue }; let t = (Float(mm[0]) ?? 0)*60+(Float(mm[1]) ?? 0); if var z = o.last, z.e < 0 { z.e = t; o[o.count-1] = z }; let c = a[1].trimmingCharacters(in: .whitespacesAndNewlines); o.append(Ch(c: c,t: t,e: -1)) }; let r = o.filter { !$0.c.isEmpty && $0.e > 0 }; if !r.isEmpty { lrc.append(r) } } }
/// 一维平方距离变换
func edt1(_ f: UnsafeMutablePointer<Float>,_ n: Int,_ st: Int,_ v: inout [Int],_ z: inout [Float],_ g: inout [Float]) { for i in 0..<n { g[i] = f[i*st] }; var k = 0; v[0] = 0; z[0] = -1e20; z[1] = 1e20; for q in 1..<n { var s: Float; repeat { let r = v[k]; s = ((g[q]+Float(q*q))-(g[r]+Float(r*r)))/Float(2*q-2*r); if s <= z[k] { k -= 1 } else { break } } while k >= 0; k += 1; v[k] = q; z[k] = s; z[k+1] = 1e20 }; k = 0; for q in 0..<n { while z[k+1] < Float(q) { k += 1 }; let d = Float(q-v[k]); f[q*st] = d*d+g[v[k]] } }
func glyphSDF(_ ch: String,_ font: String) -> [Float] { let S = gN*3; let em = Float(S)/1.5; var px = [UInt8](repeating: 0,count: S*S); px.withUnsafeMutableBytes { p in let c = CGContext(data: p.baseAddress,width: S,height: S,bitsPerComponent: 8,bytesPerRow: S,space: CGColorSpaceCreateDeviceGray(),bitmapInfo: CGImageAlphaInfo.none.rawValue)!; let f = CTFontCreateWithName(font as CFString,CGFloat(em),nil); let l = CTLineCreateWithAttributedString(NSAttributedString(string: ch,attributes: [NSAttributedString.Key(kCTFontAttributeName as String): f,NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 1,alpha: 1)])); let w = Float(CTLineGetTypographicBounds(l,nil,nil,nil)); c.textPosition = CGPoint(x: CGFloat((Float(S)-w)/2),y: CGFloat(em*(gPad+0.12))); CTLineDraw(l,c) }
  func dist(_ on: Bool) -> [Float] { var d = px.map { ($0 > 127) == on ? Float(0) : 1e12 }; var v = [Int](repeating: 0,count: S+1), z = [Float](repeating: 0,count: S+2), g = [Float](repeating: 0,count: S); d.withUnsafeMutableBufferPointer { b in for x in 0..<S { edt1(b.baseAddress!+x,S,S,&v,&z,&g) }; for y in 0..<S { edt1(b.baseAddress!+y*S,S,1,&v,&z,&g) } }; return d }
  let di = dist(false), dox = dist(true); var o = [Float](repeating: 0,count: gN*gN); for y in 0..<gN { for x in 0..<gN { let i = (y*3+1)*S+x*3+1; o[y*gN+x] = (sqrt(di[i])-sqrt(dox[i]))/em } }; return o } // 第 0 行是字的上沿；里面为正，单位是字宽
func buildType(_ E: Eng,_ dir: String) { loadLrc(dir+"/data/song.lrc"); var cs = Set<String>(); for l in lrc { for c in l { cs.insert(c.c) } }; for c in ["朔","望"]+["竹","月","茶","湯","宿","灯","花","酒","星","光","火","空","団","子","見","読","ツ","ク","ヨ","ミ","兎","狐","飴","祭","夜","市","屋","寿","司","麺","甘","味","金","魚","鯛","焼","楽","舞","歌"] { cs.insert(c) }; var jobs: [(String,String)] = []; for c in cs.sorted() { for (k,f) in fontNames.enumerated() { gIdx["\(k)\(c)"] = jobs.count; jobs.append((c,f)) } }; gSd = Array(repeating: [],count: jobs.count); let lk = NSLock(); DispatchQueue.concurrentPerform(iterations: jobs.count) { i in let s = glyphSDF(jobs[i].0,jobs[i].1); lk.lock(); gSd[i] = s; lk.unlock() }
  let d = MTLTextureDescriptor(); d.textureType = .type2DArray; d.pixelFormat = .r32Float; d.width = gN; d.height = gN; d.arrayLength = max(1,jobs.count); d.usage = .shaderRead; d.storageMode = .shared; let half = MTLTextureDescriptor(); half.textureType = .type2DArray; half.pixelFormat = .r16Float; half.width = gN; half.height = gN; half.arrayLength = max(1,jobs.count); half.usage = .shaderRead; half.storageMode = .shared; let t = E.dev.makeTexture(descriptor: half)!; for (i,s) in gSd.enumerated() { let h = s.map { Float16($0) }; h.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0,0,gN,gN),mipmapLevel: 0,slice: i,withBytes: $0.baseAddress!,bytesPerRow: gN*2,bytesPerImage: gN*gN*2) } }; E.gly = t
  let card = MB(); card.surf(10,10) { u,v in V3(u-0.5,v-0.5,0) }; E.mesh("gly",card); do { let crd = MB(); crd.surf(44,44) { u,v in V3(u-0.5,v-0.5,0) }; E.mesh("crd",crd); let cdq = MB(); cdq.surf(1,1) { u,v in V3(u-0.5,v-0.5,0) }; for i in cdq.v.indices { cdq.v[i].nz = -cdq.v[i].nz } /* 正面朝 +z，和会飘的那种一致，不然贴纸露背面 */; E.mesh("cdq",cdq); let rd = MB(); tube(rd,1,12,{ u in V3(0,u-0.5,0) },{ _ in 1 }); E.mesh("lyrod",rd); let rg = MB(); tube(rg,72,10,{ u in V3(cos(u*2*PI),sin(u*2*PI),0) },{ _ in 0.040 }); E.mesh("lyrng",rg) }; for (n,th) in [("glyA",Float(0.64)),("glyB",Float(1.5))] { let b = MB(); b.surf(28,6) { u,v in let a = (u-0.5)*th; return V3(sin(a)/th,v-0.5,(cos(a)-1)/th) }; E.mesh(n,b) }
  print("歌词 \(lrc.count) 句 \(lrc.reduce(0) { $0+$1.count }) 字，字形 \(jobs.count) 张") }
func gid(_ c: String,_ f: Int) -> Int { gIdx["\(f)\(c)"] ?? 0 }
/// 字里的点（单位字宽，中心为原点，x 右 y 上），大约 n 个
var ptCache: [String:[V2]] = [:]
func gpts(_ c: String,_ f: Int,_ n: Int) -> [V2] { let key = "\(f)\(c)\(n)"; if let p = ptCache[key] { return p }; let s = gSd[gid(c,f)]; var g = RNG(7); var cand: [V2] = []; while cand.count < 9000 { let q = V2(g.r(-0.58,0.58),g.r(-0.58,0.58)); let px = min(gN-1,max(0,Int((q.x/1.5+0.5)*Float(gN)))), py = min(gN-1,max(0,Int((0.5-q.y/1.5)*Float(gN)))); if s[py*gN+px] > 0.006 { cand.append(q) } else if g.f() < 0.0005 { cand.append(cand.last ?? .zero) } }; var st: Float = 0.11; var o: [V2] = []; while st > 0.008 { o = []; for q in cand { if !o.contains(where: { simd_length_squared($0-q) < st*st }) { o.append(q); if o.count > n+n/6 { break } } }; if o.count >= n { break }; st *= 0.90 }; ptCache[key] = o; return o }
// ───────── 字的摆放 ─────────
/// 写法（出现 / 消失）
enum Md: Float { case soak = 0, grow = 1, burn = 2, write = 3, focus = 4, phase = 5 }
/// 材质
enum Mt: Float { case solid = 30, light = 31, glass = 32, steam = 33, hollow = 34, ember = 35, holo = 38 }
struct Gl { var c: String; var f: Int = 0; var p = V3.zero; var r = V3(1,0,0), u = V3(0,1,0); var s: Float = 1; var sx: Float = 1, sy: Float = 1; var m: Mt = .solid; var col = V3(1,0.95,0.86); var a: Float = 1; var pr: Float = 1; var md: Md = .write; var out: Float = 0; var om: Md = .focus; var sd: Float = 0; var cut: Float = 0; var mesh = "gly" }
extension Fr { mutating func glyph(_ g: Gl) { if g.pr <= 0 || g.out >= 1 || g.a <= 0.002 { return }; let n = normalize(cross(g.r,g.u)); let k = g.s*1.5; var i = Ins(M4(V4(g.r*k*g.sx,0),V4(g.u*k*g.sy,0),V4(n*k,0),V4(g.p,1)),g.col,g.a,k: g.m.rawValue,y: min(1,g.pr),z: Float(gid(g.c,g.f)),bend: g.cut); i.ext = V4(g.md.rawValue,g.sd,g.out,g.om.rawValue); tra.append((g.mesh+(g.m == .light || g.m == .hollow || g.m == .holo ? "+" : ""),[i])) } }
/// 屏幕坐标：以半个画面高为 1，D 是离镜头多远
func scr(_ c: Cam,_ D: Float,_ x: Float,_ y: Float) -> V3 { let r = normalize(cross(c.f,c.u)), u = cross(r,normalize(c.f)); let h = D*tan(c.fov * .pi/360); return c.p+normalize(c.f)*D+r*(x*h)+u*(y*h) }
func unit(_ c: Cam,_ D: Float) -> Float { D*tan(c.fov * .pi/360) }
func right(_ c: Cam) -> V3 { normalize(cross(c.f,c.u)) }
func upv(_ c: Cam) -> V3 { cross(right(c),normalize(c.f)) }
/// 某一刻的机位（不带手持的细微晃动）
func tcam(_ t: Float,_ si: Int) -> Cam { let s = shots[si], tr = track[si]; let i = min(tr.count-1,max(0,Int((t-s.a)*SR))); return tr[i] }
func eo(_ x: Float,_ p: Float = 3) -> Float { 1-pow(1-min(max(x,0),1),p) }
func rot(_ v: V3,_ ax: V3,_ a: Float) -> V3 { simd_quatf(angle: a,axis: normalize(ax)).act(v) }
