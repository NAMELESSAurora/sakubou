import AVFoundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
// sheetv 片 出图 列 宽 起(片内秒) 止 间隔 偏移(标注用)：成片抽帧拼表，左上角标全片秒数
let a = CommandLine.arguments; let cols = Int(a[3])!, w = Int(a[4])!, t0 = Double(a[5])!, t1 = Double(a[6])!, st = Double(a[7])!, off = Double(a[8])!; let h = w*9/16
let sem = DispatchSemaphore(value: 0)
Task { let g = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: a[1]))); g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero; g.maximumSize = CGSize(width: w,height: h); var T: [Double] = []; var t = t0; while t < t1 { T.append(t); t += st }; let rows = (T.count+cols-1)/cols
  let c = CGContext(data: nil,width: cols*(w+4),height: rows*(h+4),bitsPerComponent: 8,bytesPerRow: 0,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  for (i,t) in T.enumerated() { guard let im = try? await g.image(at: CMTime(seconds: t,preferredTimescale: 600)).image else { print("缺 \(t)"); continue }; let x = (i%cols)*(w+4), y = (rows-1-i/cols)*(h+4); c.draw(im,in: CGRect(x: x,y: y,width: w,height: h)); let s = CFAttributedStringCreate(nil,String(format: "%.1f",t+off) as CFString,[kCTFontAttributeName: CTFontCreateWithName("Menlo-Bold" as CFString,CGFloat(w)/20,nil),kCTForegroundColorAttributeName: CGColor(red: 1,green: 1,blue: 0.3,alpha: 1)] as CFDictionary)!; c.textPosition = CGPoint(x: x+6,y: y+h-w/18); CTLineDraw(CTLineCreateWithAttributedString(s),c) }
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL,UTType.jpeg.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,[kCGImageDestinationLossyCompressionQuality: 0.86] as CFDictionary); CGImageDestinationFinalize(d); print("\(T.count) 帧"); sem.signal() }
sem.wait()
