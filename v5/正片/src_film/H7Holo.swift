import Foundation
import simd
import Metal
import CoreGraphics
import ImageIO
// ───────── 2.5D 粒子全息：立绘拆成前后几层，每层是一片会发光的细尘 ─────────
/// 一粒尘。x、y 以画面高为 1，y 从脚底量起；z 是前后；s 大小；h 去留的次序；w 飘动的多少；e 离轮廓多近
struct HP { var x, y, z: Float; var c: UInt32; var s, h, w, e: Float }
/// m 摆放；a 时间、显现 0…1、亮度、画面高（米）；b 全息色、掺多少；c 水面高、是否倒影、飘动、种子；d 一粒最细占几个像素
struct HU { var m: M4; var a, b, c, d: V4 }
struct HLay { var z: Float, bulge: Float, sway: Float, px: Float, py: Float, bw: Float = 0.08 } // 前后、鼓起、飘动、飘动的根（0…1，y 向上）
nonisolated(unsafe) var holoP: [String:[HP]] = [:]
nonisolated(unsafe) var holoAsp: [String:Float] = [:]
struct Pic { var w = 0, h = 0; var d: [UInt8] = [] }
func loadPic(_ p: String,_ hi: Int = 2432) -> Pic? { guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL,nil), let im = CGImageSourceCreateImageAtIndex(s,0,nil) else { return nil }; let k = Double(hi)/Double(im.height); let w = Int(Double(im.width)*k), h = Int(Double(im.height)*k); var q = Pic(w: w,h: h,d: [UInt8](repeating: 0,count: w*h*4)); q.d.withUnsafeMutableBytes { b in let c = CGContext(data: b.baseAddress,width: w,height: h,bitsPerComponent: 8,bytesPerRow: w*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high; c.draw(im,in: CGRect(x: 0,y: 0,width: w,height: h)) }; return q }
/// 到边的距离（像素），两遍扫描
func edgeDist(_ on: [Bool],_ w: Int,_ h: Int) -> [Float] { var d = on.map { $0 ? Float(1e4) : 0 }; for y in 0..<h { for x in 0..<w { let i = y*w+x; if d[i] == 0 { continue }; if x == 0 || y == 0 || x == w-1 || y == h-1 { d[i] = 1; continue }; d[i] = min(d[i],min(min(d[i-1],d[i-w])+1,min(d[i-w-1],d[i-w+1])+1.414)) } }; for y in stride(from: h-2,through: 1,by: -1) { for x in stride(from: w-2,through: 1,by: -1) { let i = y*w+x; if d[i] == 0 { continue }; d[i] = min(d[i],min(min(d[i+1],d[i+w])+1,min(d[i+w+1],d[i+w-1])+1.414)) } }; return d }
/// 一张立绘 → 尘。细节多的地方（眼睛、线条）粒子又小又密，平的地方大而疏，粒与粒之间看得见缝
func holoMake(_ name: String,_ lays: [(Pic,HLay)],_ st: Int = 2) { var out: [HP] = []; var base: [Float] = []; guard let f0 = lays.first else { return }; let W = f0.0.w, H = f0.0.h; let hh = Float(H); holoAsp[name] = Float(W)/hh
  for (li,(q,L)) in lays.enumerated() { let on = (0..<W*H).map { q.d[$0*4+3] > 14 }; let ed = edgeDist(on,W,H); func lum(_ x: Int,_ y: Int) -> Float { let i = (min(H-1,max(0,y))*W+min(W-1,max(0,x)))*4; return (0.3*Float(q.d[i])+0.6*Float(q.d[i+1])+0.1*Float(q.d[i+2]))/255 }
    var det = [Float](repeating: 0,count: W*H); for y in 1..<H-1 { for x in 1..<W-1 where on[y*W+x] { let i = y*W+x; det[i] = min(1,(abs(lum(x+1,y)-lum(x-1,y))+abs(lum(x,y+1)-lum(x,y-1)))*2.6) } }
    let drape = L.z > 5 && base.count == W*H; var zz = [Float](repeating: -9,count: W*H); for i in 0..<W*H where on[i] { let nb = min(1,ed[i]/(L.bw*hh)); zz[i] = drape ? (base[i] > -5 ? base[i] : 0)+L.bulge : L.z+L.bulge*sqrt(max(0,1-(1-nb)*(1-nb))) }; if !drape { base = zz }
    let bs = 8; let bw = (W+bs-1)/bs, bh = (H+bs-1)/bs; var blk = [Float](repeating: 0,count: bw*bh); for y in 0..<H { for x in 0..<W { blk[(y/bs)*bw+x/bs] += det[y*W+x]/Float(bs*bs) } }
    func bay(_ x: Int,_ y: Int) -> Float { var v = 0, a = x, b = y; for _ in 0..<4 { v = v*4+(((a&1)^(b&1))*2+(b&1)); a >>= 1; b >>= 1 }; return (Float(v)+0.5)/256 }
    func put(_ x: Int,_ y: Int,_ sz: Float,_ br: Float,_ jit: Float,_ lift: Float = 0,hot: Float = 0) { let k = li*7919+y*W+x; let i = y*W+x; if !on[i] { return }; let jt = ed[i] < 9 ? min(jit,0.30) : jit; let jx = (hash2(k,1)-0.5)*Float(sz)*jt, jy = (hash2(k,2)-0.5)*Float(sz)*jt; let a = Float(q.d[i*4+3])/255; func ch(_ n: Int) -> UInt32 { UInt32(min(255,Float(q.d[i*4+n])/a)) }
      let e = ed[i]; let px = Float(x)+jx, py = Float(H)-Float(y)-jy; let u = px/Float(W), v = py/hh; let r = length(V2((u-L.px)*Float(W)/hh,v-L.py)); let sw = L.sway*min(1,max(0,r-0.05)*2.2)
      out.append(HP(x: (px-Float(W)/2)/hh,y: v,z: zz[i]+lift*(0.4+hash2(k,3)),c: ch(0)|ch(1)<<8|ch(2)<<16|((br < 0.27 ? 0 : br < 0.5 ? 1 : 2)<<30|UInt32(min(1,a)*63)<<24),s: sz/hh,h: br < 0.5 ? Float(min(5,min(x/st == 0 ? 5 : (x/st).trailingZeroBitCount,y/st == 0 ? 5 : (y/st).trailingZeroBitCount))) : hash2(k,4)*0.5+0.5*bay(x/max(1,Int(sz)),y/max(1,Int(sz))),w: sw,e: br < 0.5 ? 0 : exp(-e/9))) }
    // 先一层连续的薄光膜，托住整张画；再是上面亮的细尘
    for y in stride(from: 0,to: H,by: st) { for x in stride(from: 0,to: W,by: st) { put(min(W-1,x+st/2),min(H-1,y+st/2),Float(st),drape || blk[(y/bs)*bw+x/bs] > 0.035 ? 0.20 : 0.34,0) } }
    for by in 0..<bh { for bx in 0..<bw { let fine = blk[by*bw+bx] > 0.035; let s = fine ? st : st*2;  for y in stride(from: by*bs,to: min(H,by*bs+bs),by: s) { for x in stride(from: bx*bs,to: min(W,bx*bs+bs),by: s) { if fine && hash2(y*W+x,li+77) > 0.22 { continue }; put(min(W-1,x+s/2),min(H-1,y+s/2),Float(s),1,fine ? 0.40 : 0.95,fine ? 0.0005 : 0.004) } } } } }
  holoP[name] = out }
/// 从文件夹读各层：文件名按前后排，后面的在先；没有拆层图就用整张
func holoLoad(_ name: String,_ dir: String,_ ls: [(String,HLay)]) { if holoP[name] != nil { return }; var a: [(Pic,HLay)] = []; for (n,l) in ls { if let q = loadPic(dir+"/"+n) { a.append((q,l)) } else { print("缺图 \(n)") } }; holoMake(name,a) }
extension Fr { /// 放一张全息。H 画面高（米），col 全息色，mixk 掺多少，on 显现，wy 水面高（有就带倒影）
  mutating func holoAdd(_ n: String,_ m: M4,_ H: Float,_ t: Float,on: Float = 1,gain: Float = 1,col: V3 = V3(0.30,0.85,1.0),mixk: Float = 0.22,sway: Float = 1,wy: Float? = nil,dot: Float = 2.2,lift: Float = 0,hot: Float = 0) { if chrOff { return }; if let y = wy { holo.append((n,HU(m: m,a: V4(t,on,gain*0.24,H),b: V4(col,mixk),c: V4(y,1,sway,1),d: V4(dot,lift,hot,0)))) }; holo.append((n,HU(m: m,a: V4(t,on,gain,H),b: V4(col,mixk),c: V4(0,0,sway,1),d: V4(dot,lift,hot,0)))) } }
