import AppKit
import ImageIO
// sortlay 层文件夹 原图1 原图2 … ：把 Image Extract 整包里的每一层对到它的原图（整张画布，位置不动），打印：层 → 原图、尺寸、覆盖面、重心、有多少看得见
let a = CommandLine.arguments; let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let w = 228, h = 304   // 1824×2432 的八分之一
func load(_ p: String) -> ([UInt8],Int,Int)? { guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL,nil), let im = CGImageSourceCreateImageAtIndex(s,0,nil) else { return nil }; var d = [UInt8](repeating: 0,count: w*h*4); d.withUnsafeMutableBytes { let c = CGContext(data: $0.baseAddress,width: w,height: h,bitsPerComponent: 8,bytesPerRow: w*4,space: cs,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high; c.draw(im,in: CGRect(x: 0,y: 0,width: w,height: h)) }; return (d,im.width,im.height) }
let G = a[2...].compactMap { p in load(p).map { ((p as NSString).lastPathComponent,$0.0) } }
for f in try FileManager.default.contentsOfDirectory(atPath: a[1]).sorted() { guard let (d,W,H) = load(a[1]+"/"+f) else { continue }; var n = 0, sx = 0, sy = 0; for y in 0..<h { for x in 0..<w where d[(y*w+x)*4+3] > 200 { n += 1; sx += x; sy += y } }
  var r = [(Float,String)](); for (g,o) in G { var e: Float = 0, m = 0; for i in 0..<w*h where d[i*4+3] > 235 { var q = 0; for k in 0..<3 { q += abs(Int(d[i*4+k])-Int(o[i*4+k])) }; e += q < 50 ? 1 : 0; m += 1 }; r.append((e/Float(max(1,m)),g)) }; r.sort { $0.0 > $1.0 }
  print(f,"\(W)×\(H)","面",String(format: "%.1f%%",Float(n)*100/Float(w*h)),"重心",n > 0 ? "\(sx*100/n/w),\(sy*100/n/h)" : "-","→",r[0].1,String(format: "%.2f",r[0].0),"次",r.count > 1 ? r[1].1+String(format: " %.2f",r[1].0) : "") }
