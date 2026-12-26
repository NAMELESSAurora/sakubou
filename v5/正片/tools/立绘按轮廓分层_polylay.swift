import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// polylay 整张.png 里.png 外.png 宽基准 "x,y x,y …;x,y …"：按轮廓把一张透明图分成两层，位置不动
let A = CommandLine.arguments, cs = CGColorSpace(name: CGColorSpace.sRGB)!; let g = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: A[1]) as CFURL,nil)!,0,nil)!; let W = g.width, H = g.height; let k = CGFloat(W)/CGFloat(Double(A[4])!)
func out(_ p: String,_ inside: Bool) { let c = CGContext(data: nil,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.setShouldAntialias(false); let q = CGMutablePath(); for r in A[5].split(separator: ";") { let ps = r.split(separator: " ").map { s -> CGPoint in let v = s.split(separator: ",").map { CGFloat(Double($0)!) }; return CGPoint(x: v[0]*k,y: CGFloat(H)-v[1]*k) }; q.addLines(between: ps); q.closeSubpath() }
  if !inside { q.addRect(CGRect(x: -5,y: -5,width: W+10,height: H+10)) }; c.addPath(q); c.clip(using: .evenOdd); c.draw(g,in: CGRect(x: 0,y: 0,width: W,height: H)); let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: p) as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,nil); CGImageDestinationFinalize(d) }
out(A[2],true); out(A[3],false)
