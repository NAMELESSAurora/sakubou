import AVFoundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// fc 片 出图 列 格边 x,y,边(按 0–1，边按画面宽) 帧,帧,…：抽帧只截一块，放大看动作
let a = CommandLine.arguments; let cols = Int(a[3])!, w = Int(a[4])!; let r = a[5].split(separator: ",").map { Double($0)! }; let F = a[6].split(separator: ",").map { Int($0)! }; let sem = DispatchSemaphore(value: 0)
Task { let As = AVURLAsset(url: URL(fileURLWithPath: a[1])); let fps = Double(try! await As.loadTracks(withMediaType: .video)[0].load(.nominalFrameRate)).rounded(); let g = AVAssetImageGenerator(asset: As); g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero; let rows = (F.count+cols-1)/cols
  let c = CGContext(data: nil,width: cols*(w+2),height: rows*(w+2),bitsPerComponent: 8,bytesPerRow: 0,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  for (i,f) in F.enumerated() { guard let im = try? await g.image(at: CMTime(value: CMTimeValue(f),timescale: CMTimeScale(fps))).image else { continue }; let S = r[2]*Double(im.width); if let k = im.cropping(to: CGRect(x: r[0]*Double(im.width),y: r[1]*Double(im.height),width: S,height: S)) { c.draw(k,in: CGRect(x: (i%cols)*(w+2),y: (rows-1-i/cols)*(w+2),width: w,height: w)) } }
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL,UTType.jpeg.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,[kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary); CGImageDestinationFinalize(d); sem.signal() }
sem.wait()
