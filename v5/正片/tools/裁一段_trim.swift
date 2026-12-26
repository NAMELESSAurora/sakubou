import AVFoundation
// trim 进.mp4 出.mp4 起秒 长秒：不重新压，直接截
let a = CommandLine.arguments; let s = AVURLAsset(url: URL(fileURLWithPath: a[1])); let o = URL(fileURLWithPath: a[2]); try? FileManager.default.removeItem(at: o)
let e = AVAssetExportSession(asset: s,presetName: AVAssetExportPresetPassthrough)!; e.outputURL = o; e.outputFileType = .mp4
e.timeRange = CMTimeRange(start: CMTime(seconds: Double(a[3])!,preferredTimescale: 600),duration: CMTime(seconds: Double(a[4])!,preferredTimescale: 600))
let g = DispatchSemaphore(value: 0); e.exportAsynchronously { g.signal() }; g.wait(); print(e.status.rawValue == 3 ? "好" : "败 \(String(describing: e.error))")
