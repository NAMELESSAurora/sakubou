// crops a.mov x y w h 起帧 张数 放大 out.png：同一处连续几帧并排
import AVFoundation
import CoreImage
import Foundation
import ImageIO
let A = CommandLine.arguments; let v = A[2...8].map { Int($0)! }; let (x,y,w,h,k0,n,z) = (v[0],v[1],v[2],v[3],v[4],v[5],v[6]); let a = AVURLAsset(url: URL(fileURLWithPath: A[1])); let sem = DispatchSemaphore(value: 0); var trk: AVAssetTrack?; Task { trk = try? await a.loadTracks(withMediaType: .video).first; sem.signal() }; sem.wait()
let r = try! AVAssetReader(asset: a); let o = AVAssetReaderTrackOutput(track: trk!, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]); r.add(o); r.startReading(); let ctx = CGContext(data: nil, width: (w*z+4)*n, height: h*z, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!; ctx.interpolationQuality = .none; let ci = CIContext(); var i = 0
while let s = o.copyNextSampleBuffer(), let p = CMSampleBufferGetImageBuffer(s) { if i >= k0 && i < k0+n { let im = CIImage(cvPixelBuffer: p); let H = Int(im.extent.height); let c = ci.createCGImage(im, from: CGRect(x: x, y: H-y-h, width: w, height: h))!; ctx.draw(c, in: CGRect(x: (i-k0)*(w*z+4), y: 0, width: w*z, height: h*z)) }; i += 1 }
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: A[9]) as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(d, ctx.makeImage()!, nil); CGImageDestinationFinalize(d)
