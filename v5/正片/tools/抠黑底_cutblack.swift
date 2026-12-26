import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// 人物图 → 透明底，裁到人：cutblack 黑底图 绿底图 输出.png。两张同一机位；颜色取黑底那张，轮廓取绿底那张（film demo 前面加 GREEN=1）
let A = CommandLine.arguments, cs = CGColorSpace(name: CGColorSpace.sRGB)!; var W = 0, H = 0
func load(_ p: String) -> [UInt8] { let g = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL,nil)!,0,nil)!; W = g.width; H = g.height; var b = [UInt8](repeating: 0,count: W*H*4); b.withUnsafeMutableBytes { p in CGContext(data: p.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.draw(g,in: CGRect(x: 0,y: 0,width: W,height: H)) }; return b }
var b = load(A[1]); let m = load(A[2]); let bg = (Float(m[0]),Float(m[1]),Float(m[2])); print("底色",bg)
var al = (0..<W*H).map { i -> Float in let r = Float(m[i*4]), g = Float(m[i*4+1]), l = Float(m[i*4+2]); let d = abs(g-bg.1)+abs(r-bg.0)+abs(l-bg.2); return min(1,max(0,(d-26)/34)) }
var x0 = W, x1 = 0, y0 = H, y1 = 0; for i in 0..<W*H { let a = al[i]; if a > 0.5 { x0 = min(x0,i%W); x1 = max(x1,i%W); y0 = min(y0,i/W); y1 = max(y1,i/W) }; for k in 0..<3 { b[i*4+k] = UInt8(min(Float(b[i*4+k]),a*255)) }; b[i*4+3] = UInt8(a*255) }
let im = b.withUnsafeMutableBytes { p in CGContext(data: p.baseAddress,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()! }
let q = 12; let r = CGRect(x: max(0,x0-q),y: max(0,y0-q),width: min(W,x1+q)-max(0,x0-q),height: min(H,y1+q)-max(0,y0-q)); let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: A[3]) as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,im.cropping(to: r)!,nil); CGImageDestinationFinalize(d); print(r)
