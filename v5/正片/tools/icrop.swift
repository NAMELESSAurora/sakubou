import AppKit
import ImageIO
import UniformTypeIdentifiers
// icrop 图 输出.jpg x y w h 放大 ；或 icrop 图 输出目录 grid W H（把二乘二大图拆成四张，放大到 W×H）
let a = CommandLine.arguments; let im = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL,nil)!,0,nil)!
func out(_ r: CGRect,_ w: Int,_ h: Int,_ p: String,_ q: CGInterpolationQuality) { let c = CGContext(data: nil,width: w,height: h,bitsPerComponent: 8,bytesPerRow: 0,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!; c.interpolationQuality = q; c.draw(im.cropping(to: r)!,in: CGRect(x: 0,y: 0,width: w,height: h)); let png = p.hasSuffix("png"); let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: p) as CFURL,(png ? UTType.png : UTType.jpeg).identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,[kCGImageDestinationLossyCompressionQuality: 0.93] as CFDictionary); CGImageDestinationFinalize(d) }
if a[3] == "grid" { let W = Int(a[4])!, H = Int(a[5])!; let w = im.width/2, h = im.height/2; print("大图",im.width,im.height); for k in 0..<4 { out(CGRect(x: (k%2)*w,y: (k/2)*h,width: w,height: h),W,H,"\(a[2])/g\(k).png",.high) } }
else { let v = a[3...].map { Int($0)! }; out(CGRect(x: v[0],y: v[1],width: v[2],height: v[3]),v[2]*v[4],v[3]*v[4],a[2],.none) }
