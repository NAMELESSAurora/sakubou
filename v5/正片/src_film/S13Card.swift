import Foundation
import Metal
import CoreGraphics
import ImageIO
import simd
// ───────── 第十三稿：歌词的底子 ─────────
// 用户（2026-12-25）：“歌词设计要更丰富，现有的主要为粒子ascii组成歌词，可以设计一些浮世绘绘画字，以及一些平面和立体的歌词以及motion design”，
// “还可以搭配一些小巧思，例如stickers，关键词小特效和意象stickers以及特殊motion演出等等”。
// 三种字：画出来的（版画）、排出来的（平面）、搭出来的（体素）。再加贴纸。每一句归一镜管，写在 l13[镜号] 里；写了的镜，旧的粒子字就不出了。
//
// 图放在 正片/lyr/名字.png（方的，1024 见方，透明底，四周留 8% 以上的空；边长对应世界里的 s 米）。
// 名字@ord.png（可选，灰度）：笔画出现的先后，黑先白后，没有就从左上往右下。名字@ink.png（可选）：哪里是墨线，白的是；没有就把很暗的当墨线。
struct Cd { var n: String; var p: V3; var r: V3; var u: V3; var s: Float
  /// 画法：0 版画 1 平面 2 贴纸 3 贴纸的影子
  var md: Float = 0
  /// 出现到几成 0…1（贴纸：撕起来多少，0 贴平）；收走到几成 0…1
  var on: Float = 1; var off: Float = 0; var a: Float = 1; var lit: Float = 1.15; var col = V3(1,1,1)
  /// 沿横向飘动的幅度（边长的几成）
  var wave: Float = 0
  /// 自己发多少光（光追里用）：纸片留一点点，夜里才看得清；灯管 2 以上，会真的照亮旁边的东西
  var em: Float = 0.16
  /// 真：还照老办法，最后贴在画面上（只给锦绘那几秒，字要压在印好的画上）
  var top = false }
/// 用户（2026-12-25）：“能不能把歌词演出有机融入场景空间中，而不是置于顶层”。字卡现在是场景里真的东西：吃遮挡、景深、动态模糊、灯光，有影子和倒影。NOLYRT=1 退回老办法
let lyRT = ProcessInfo.processInfo.environment["NOLYRT"] == nil
extension Fr {
  mutating func card(_ c: Cd) { if c.a < 0.004 || c.s < 1e-4 || (c.md < 1.5 && (c.on <= 0 || c.off >= 1)) { return }; let n = normalize(cross(c.r,c.u))
    if lyRT && !c.top && !ukP.on { if c.md > 2.5 && c.md < 3.5 { return }; var i = Ins(M4(V4(c.r*c.s,0),V4(c.u*c.s,0),V4(n*c.s,0),V4(c.p,1)),c.col,c.em,k: 71,y: c.a,z: c.lit,bend: c.wave > 0 ? 2+c.wave : 0); i.ext = V4(Float(lyTx.id(c.n)),c.on,c.md,c.off); let j = lyc[c.n,default: 0]; lyc[c.n] = j+1; dyn["\(c.wave > 0 || (c.md > 1.5 && c.md < 2.5 && c.on > 0.001) ? "crd" : "cdq")#\(c.n)_\(j)"] = [i]; return }
    var i = Ins(M4(V4(c.r*c.s,0),V4(c.u*c.s,0),V4(n*c.s,0),V4(c.p,1)),c.col,1,k: 36,y: c.a,z: c.lit,bend: c.wave > 0 ? 2+c.wave : 0); i.ext = V4(Float(lyTx.id(c.n)),c.on,c.md,c.off); tra.append(("crd^",[i])) }
  /// 贴纸带影子：hi 离开底面多高（边长的几成），影子就错开多远
  mutating func sticker(_ c: Cd,hi: Float = 0.03) { var s = c; s.md = 3; s.p -= (c.u*0.55-c.r*0.35)*(c.s*(0.012+hi)); s.p -= normalize(cross(c.r,c.u))*(0.002*c.s); s.a *= 1/(1+hi*7); card(s); var o = c; o.md = 2; card(o) } }
/// 图一张张用到才装，最多 lyMax 张
let lyMax = 300, lyN = 512
nonisolated(unsafe) var lyDir = "", lyDev: MTLDevice! = nil
final class LyTx: @unchecked Sendable { var ix: [String:Int] = [:]; var t: MTLTexture? = nil
  /// 每张图的平均颜色（线性）和占了多少面积：发光的字按它照亮周围
  var avg: [Int:V4] = [:]
  func id(_ n: String) -> Int { if let i = ix[n] { return i }; let i = ix.count; if i >= lyMax { die("歌词图超过 \(lyMax) 张") }; ix[n] = i; if t == nil { let d = MTLTextureDescriptor(); d.textureType = .type2DArray; d.pixelFormat = .rgba8Unorm; d.width = lyN; d.height = lyN; d.arrayLength = lyMax*2; d.mipmapLevelCount = 7; d.usage = .shaderRead; d.storageMode = .shared; t = lyDev.makeTexture(descriptor: d)! }; load(n,i); return i }
  func px(_ f: String,_ N: Int) -> [UInt8]? { guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: f) as CFURL,nil), let m = CGImageSourceCreateImageAtIndex(s,0,nil) else { return nil }; var p = [UInt8](repeating: 0,count: N*N*4); p.withUnsafeMutableBytes { b in let c = CGContext(data: b.baseAddress,width: N,height: N,bitsPerComponent: 8,bytesPerRow: N*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high; c.draw(m,in: CGRect(x: 0,y: 0,width: N,height: N)) }; return p }
  func load(_ n: String,_ i: Int) { let N = lyN; guard let c = px(lyDir+"/"+n+".png",N) else { die("没有歌词图 \(n)") }; let od = px(lyDir+"/"+n+"@ord.png",N), ik = px(lyDir+"/"+n+"@ink.png",N)
    do { var a = V4.zero; for k in stride(from: 0,to: N*N,by: 7) { let w = Float(c[k*4+3])/255; if w < 0.02 { continue }; let f = V3(Float(c[k*4]),Float(c[k*4+1]),Float(c[k*4+2]))/(255*w); a += V4(pow(min(1,f.x),2.2)*w,pow(min(1,f.y),2.2)*w,pow(min(1,f.z),2.2)*w,w) }; avg[i] = a.w > 0 ? V4(a.x/a.w,a.y/a.w,a.z/a.w,a.w*7/Float(N*N)) : .zero }
    // 离外形的边有多远（边长的几成，里面为正）
    func dist(_ on: Bool) -> [Float] { var d = (0..<N*N).map { (c[$0*4+3] > 127) == on ? Float(0) : 1e12 }; var v = [Int](repeating: 0,count: N+1), z = [Float](repeating: 0,count: N+2), g = [Float](repeating: 0,count: N); d.withUnsafeMutableBufferPointer { b in for x in 0..<N { edt1(b.baseAddress!+x,N,N,&v,&z,&g) }; for y in 0..<N { edt1(b.baseAddress!+y*N,N,1,&v,&z,&g) } }; return d }
    let di = dist(false), dox = dist(true); var x0 = N, x1 = 0, y0 = N, y1 = 0; for y in 0..<N { for x in 0..<N where c[(y*N+x)*4+3] > 40 { x0 = min(x0,x); x1 = max(x1,x); y0 = min(y0,y); y1 = max(y1,y) } }
    var a = [UInt8](repeating: 0,count: N*N*4); for y in 0..<N { for x in 0..<N { let k = y*N+x; let sd = (sqrt(di[k])-sqrt(dox[k]))/Float(N); let u = Float(x-x0)/Float(max(1,x1-x0)), v = Float(y-y0)/Float(max(1,y1-y0)); let o = od.map { Float($0[k*4])/255 } ?? min(1,max(0,u*0.72+v*0.28)); let al = Float(c[k*4+3])/255; let l = al > 0.02 ? (Float(c[k*4])*0.30+Float(c[k*4+1])*0.59+Float(c[k*4+2])*0.11)/255/al : 1; let q = ik.map { Float($0[k*4])/255 } ?? (1-ss(0.13,0.24,l)); func b(_ x: Float) -> UInt8 { UInt8(max(0,min(255,x*255+0.5))) }; a[k*4] = b(o); a[k*4+1] = b(0.5+sd/0.32); a[k*4+2] = b(q); a[k*4+3] = 255 } }
    if let h = px(lyDir+"/"+n+"@h.png",N) { for k in 0..<N*N { a[k*4] = h[k*4]; a[k*4+2] = h[k*4+1]; a[k*4+3] = h[k*4+2] } } // 浪：高低和流向（画法 6）
    for (z,q0) in [(i*2,c),(i*2+1,a)] { var q = q0, w = N; for l in 0..<7 { q.withUnsafeBytes { t!.replace(region: MTLRegionMake2D(0,0,w,w),mipmapLevel: l,slice: z,withBytes: $0.baseAddress!,bytesPerRow: w*4,bytesPerImage: w*w*4) }; let h = w/2; if h < 1 { break }; var o = [UInt8](repeating: 0,count: h*h*4); for y in 0..<h { for x in 0..<h { for c in 0..<4 { let s = Int(q[(y*2*w+x*2)*4+c])+Int(q[(y*2*w+x*2+1)*4+c])+Int(q[((y*2+1)*w+x*2)*4+c])+Int(q[((y*2+1)*w+x*2+1)*4+c]); o[(y*h+x)*4+c] = UInt8((s+2)/4) } } }; q = o; w = h } } } }
let lyTx = LyTx()
/// 一镜一份：镜号 → 每帧怎么摆。u 是这一镜走了几秒，t 是全片第几秒
typealias L13 = (inout Fr,inout Env,Float,Float) -> Void
nonisolated(unsafe) var l13: [Int:L13] = [:], l13ok = false
func lyr13() { if l13ok { return }; l13ok = true; if ProcessInfo.processInfo.environment["OLDLYR"] != nil { return }; lyrInk(); lyrFlat(); lyrVox() }

// ───────── 小工具 ─────────
/// 弹一下再停：0 起、1 落；z 越小弹得越多（0.45 俏皮，0.7 稳），w 快慢
func spr(_ u: Float,_ w: Float = 14,_ z: Float = 0.5) -> Float { if u <= 0 { return 0 }; let d = w*(1-z*z).squareRoot(); return 1-exp(-z*w*u)*(cos(d*u)+z*w/d*sin(d*u)) }
/// 画面坐标 (x,y)（高的一半算 1，右上为正）、离镜头 D 米的地方：位置、右、上、半高多少米
func onScr(_ c: Cam,_ x: Float,_ y: Float,_ D: Float) -> (p: V3,r: V3,u: V3,h: Float) { let H = tan(c.fov*PI/360)*D, R = right(c), U = upv(c); return (c.p+normalize(c.f)*D+R*(x*H)+U*(y*H),R,U,H) }
/// 字形距离（单位字宽，里面为正）：q 是以字心为原点、右上为正的坐标
func gAt(_ c: String,_ f: Int,_ q: V2) -> Float { let s = gSd[gid(c,f)]; let x = (q.x/1.5+0.5)*Float(gN)-0.5, y = (0.5-q.y/1.5)*Float(gN)-0.5; if x < 0 || y < 0 || x >= Float(gN-1) || y >= Float(gN-1) { return -1 }; let i = Int(x), j = Int(y), a = x-Float(i), b = y-Float(j); return mix(mix(s[j*gN+i],s[j*gN+i+1],a),mix(s[(j+1)*gN+i],s[(j+1)*gN+i+1],a),b) }
/// 搭一个体素字，存成一件 n。字宽 1 米、正面朝 +z、厚 D 米、横向 N 格；skin(格心位置, 离边多远, 是不是正面那一层) 给颜色，返回 0 就空着
/// 要更大的字，摆的时候再放大。fat 把笔画撑粗一点（字宽的几成）
func vGly(_ n: String,_ c: String,_ f: Int = 4,N: Int = 40,D: Float = 0.20,fat: Float = 0,lamp: Float = 0,_ skin: @escaping (V3,Float,Bool) -> UInt32) { if voxLib[n] != nil { return }; let s = 1/Float(N); let d = max(1,Int((D/s).rounded())); vP(n,V3(-0.62,-0.62,-Float(d)*s),V3(0.62,0.62,0),lamp,s) { p in let e = gAt(c,f,V2(p.x,p.y))+fat; return e > 0 ? skin(p,e,p.z > -s*1.01) : 0 } }
/// 三种字的登记处，各写在自己的文件里
