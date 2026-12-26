import AVFoundation
// reel 出.mp4 片 片 …：首尾相接，不重压
let a = CommandLine.arguments; let c = AVMutableComposition(); let v = c.addMutableTrack(withMediaType: .video,preferredTrackID: kCMPersistentTrackID_Invalid)!; var t = CMTime.zero
for p in a[2...] { let s = AVURLAsset(url: URL(fileURLWithPath: p)); let k = s.tracks(withMediaType: .video)[0]; try! v.insertTimeRange(k.timeRange,of: k,at: t); t = t+k.timeRange.duration }
let o = URL(fileURLWithPath: a[1]); try? FileManager.default.removeItem(at: o); let e = AVAssetExportSession(asset: c,presetName: AVAssetExportPresetPassthrough)!; e.outputURL = o; e.outputFileType = .mp4; let g = DispatchSemaphore(value: 0); e.exportAsynchronously { g.signal() }; g.wait(); print(e.status == .completed ? "好 \(t.seconds) 秒" : "败 \(String(describing: e.error))")
