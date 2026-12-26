import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// 平绿底 → 透明底，去绿边，裁到人：degreen 绿底图 输出.png
let A = CommandLine.arguments, cs = CGColorSpace(name: CGColorSpace.sRGB)!
let g = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: A[1]) as CFURL,nil)!,0,nil)!; let W = g.width, H = g.height
var b = [UInt8](repeating: 0,count: W*H*4); b.withUnsafeMutableBytes { p in CGContext(data: p.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.draw(g,in: CGRect(x: 0,y: 0,width: W,height: H)) }
// 底色取四边的中位数
var e: [[Int]] = [[],[],[]]; for x in stride(from: 0,to: W,by: 4) { for y in [2,H-3] { let i = (y*W+x)*4; for k in 0..<3 { e[k].append(Int(b[i+k])) } } }; for y in stride(from: 0,to: H,by: 4) { for x in [2,W-3] { let i = (y*W+x)*4; for k in 0..<3 { e[k].append(Int(b[i+k])) } } }
let bg = e.map { Float($0.sorted()[$0.count/2]) }; let kb = bg[1]-max(bg[0],bg[2]); print("底色",bg)
var x0 = W, x1 = 0, y0 = H, y1 = 0
for i in 0..<W*H {
  let r = Float(b[i*4]), G = Float(b[i*4+1]), l = Float(b[i*4+2])
  let sp = G-max(r,l)                                     // 绿得比别的多出多少
  var a = 1-min(1,max(0,(sp/kb-0.17)/0.75)); if a < 0.06 { a = 0 }; if a > 0.94 { a = 1 }
  var c = [r,G,l]; if a > 0 { for k in 0..<3 { c[k] = min(255,max(0,(c[k]-bg[k]*(1-a))/a)) } }; c[1] = min(c[1],max(c[0],c[2])+(c[1] > max(c[0],c[2]) && a == 1 ? 6 : 0))
  for k in 0..<3 { b[i*4+k] = UInt8(c[k]*a) }; b[i*4+3] = UInt8(a*255)
  if a > 0.5 { x0 = min(x0,i%W); x1 = max(x1,i%W); y0 = min(y0,i/W); y1 = max(y1,i/W) }
}
let im = b.withUnsafeMutableBytes { p in CGContext(data: p.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()! }
let q = 12; let rc = A.count > 3 ? CGRect(x: 0,y: 0,width: W,height: H) /* 第三个参数：不裁，留整张画布，给合层用 */ : CGRect(x: max(0,x0-q),y: max(0,y0-q),width: min(W,x1+q)-max(0,x0-q),height: min(H,y1+q)-max(0,y0-q))
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: A[2]) as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,im.cropping(to: rc)!,nil); CGImageDestinationFinalize(d); print(Int(rc.width),Int(rc.height))
