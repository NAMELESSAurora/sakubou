import AVFoundation
// joint 输出 源1:跳过帧 源2:跳过帧 …（60 帧），出 1080p H.264
let a = Array(CommandLine.arguments.dropFirst()); let sem = DispatchSemaphore(value: 0)
Task { do { let c = AVMutableComposition(); let v = c.addMutableTrack(withMediaType: .video,preferredTrackID: 1)!; var t = CMTime.zero
  for p in a[1...] { let q = p.split(separator: ":"); let x = AVURLAsset(url: URL(fileURLWithPath: String(q[0]))); let k = try await x.loadTracks(withMediaType: .video)[0]; let r = try await k.load(.timeRange); let s = CMTime(value: CMTimeValue(Int(q[1])!),timescale: 60); let d = r.duration-s; try v.insertTimeRange(CMTimeRange(start: r.start+s,duration: d),of: k,at: t); t = t+d }
  let e = AVAssetExportSession(asset: c,presetName: AVAssetExportPreset1920x1080)!; e.shouldOptimizeForNetworkUse = true; try await e.export(to: URL(fileURLWithPath: a[0]),as: .mp4); print("好",t.seconds) } catch { print("错",error) }; sem.signal() }
sem.wait()
