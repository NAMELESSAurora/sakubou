import AVFoundation
import CoreImage
import ImageIO
import UniformTypeIdentifiers
// 用法：frames <影片> <输出目录> 帧号,帧号,…   一遍读完，存出指定帧（PNG）
let A = CommandLine.arguments; let want = Set(A[3].split(separator: ",").map { Int($0)! }); let last = want.max()!
let a = AVURLAsset(url: URL(fileURLWithPath: A[1])); let sem = DispatchSemaphore(value: 0); var tk: AVAssetTrack!; a.loadTracks(withMediaType: .video) { t, _ in tk = t!.first!; sem.signal() }; sem.wait()
let r = try! AVAssetReader(asset: a); let o = AVAssetReaderTrackOutput(track: tk, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]); o.alwaysCopiesSampleData = false; r.add(o); r.startReading()
let cx = CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull()]); let q = DispatchQueue(label: "png", attributes: .concurrent), g = DispatchGroup(), lim = DispatchSemaphore(value: 4); var n = 0
while n <= last { let go: Bool = autoreleasepool { guard let s = o.copyNextSampleBuffer() else { return false }; guard let pb = CMSampleBufferGetImageBuffer(s) else { return true }; if want.contains(n) { let im = CIImage(cvPixelBuffer: pb, options: [.colorSpace: NSNull()]); let cg = cx.createCGImage(im, from: im.extent, format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)!; let k = n; lim.wait(); q.async(group: g) { let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: A[2]+String(format: "/f%04d.png", k)) as CFURL, UTType.png.identifier as CFString, 1, nil)!; CGImageDestinationAddImage(d, cg, nil); CGImageDestinationFinalize(d); lim.signal() } }; n += 1; return true }; if !go { break } }
g.wait(); print("读到第 \(n) 帧，存了 \(want.count) 张")
