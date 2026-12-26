import AVFoundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
// fr 出图 列 格宽 片[:帧,帧,…] 片[:…] …：每片抽帧拼一组，组和组之间留条缝。不写帧号就从头到尾均匀抽 8 格
let a = CommandLine.arguments; let cols = Int(a[2])!, w = Int(a[3])!, h = w*9/16; let sem = DispatchSemaphore(value: 0)
Task { var G: [[CGImage]] = []
  for q in a[4...] { let z = q.split(separator: ":",maxSplits: 1).map(String.init); let As = AVURLAsset(url: URL(fileURLWithPath: z[0])); let tr = try! await As.loadTracks(withMediaType: .video)[0]; let fps = Double(try! await tr.load(.nominalFrameRate)).rounded(); let n = Int((try! await As.load(.duration)).seconds*fps); let F = z.count > 1 ? z[1].split(separator: ",").map { Int($0)! } : (0..<8).map { 2+$0*(n-5)/7 }
    let g = AVAssetImageGenerator(asset: As); g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero; g.maximumSize = CGSize(width: w,height: h); var L: [CGImage] = []; for f in F { if let im = try? await g.image(at: CMTime(value: CMTimeValue(f),timescale: CMTimeScale(fps))).image { L.append(im) } else { print("缺",z[0],f) } }; G.append(L) }
  let rows = G.map { ($0.count+cols-1)/cols }; let H = rows.reduce(0,+)*(h+2)+G.count*8; let c = CGContext(data: nil,width: cols*(w+2),height: H,bitsPerComponent: 8,bytesPerRow: 0,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!; c.setFillColor(gray: 1,alpha: 1); c.fill(CGRect(x: 0,y: 0,width: cols*(w+2),height: H)); var y = H
  for (k,L) in G.enumerated() { for (i,im) in L.enumerated() { c.draw(im,in: CGRect(x: (i%cols)*(w+2),y: y-(i/cols+1)*(h+2),width: w,height: h)) }; y -= rows[k]*(h+2)+8 }
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL,UTType.jpeg.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,[kCGImageDestinationLossyCompressionQuality: 0.88] as CFDictionary); CGImageDestinationFinalize(d); sem.signal() }
sem.wait()
