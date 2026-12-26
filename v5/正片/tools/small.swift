import AVFoundation
// small 输入 输出.mp4 宽 高 视频码率(kbps)：转一份小的 H.264 + AAC，手机和网页都能直接播
let A = CommandLine.arguments; let a = AVURLAsset(url: URL(fileURLWithPath: A[1])), out = URL(fileURLWithPath: A[2]); try? FileManager.default.removeItem(at: out)
let W = Int(A[3])!, H = Int(A[4])!, br = Int(A[5])!*1000; let done = DispatchSemaphore(value: 0)
Task { do {
  let v = try await a.loadTracks(withMediaType: .video)[0], s = try await a.loadTracks(withMediaType: .audio)[0]
  let r = try AVAssetReader(asset: a), w = try AVAssetWriter(outputURL: out,fileType: .mp4); w.shouldOptimizeForNetworkUse = true
  let vo = AVAssetReaderTrackOutput(track: v,outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,kCVPixelBufferWidthKey as String: W,kCVPixelBufferHeightKey as String: H])
  let so = AVAssetReaderTrackOutput(track: s,outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM,AVLinearPCMBitDepthKey: 16,AVLinearPCMIsFloatKey: false,AVLinearPCMIsBigEndianKey: false,AVLinearPCMIsNonInterleaved: false])
  let vi = AVAssetWriterInput(mediaType: .video,outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264,AVVideoWidthKey: W,AVVideoHeightKey: H,AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: br,AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,AVVideoMaxKeyFrameIntervalKey: 60]])
  let si = AVAssetWriterInput(mediaType: .audio,outputSettings: [AVFormatIDKey: kAudioFormatMPEG4AAC,AVSampleRateKey: 44100,AVNumberOfChannelsKey: 2,AVEncoderBitRateKey: 160000])
  r.add(vo); r.add(so); w.add(vi); w.add(si); r.startReading(); w.startWriting(); w.startSession(atSourceTime: .zero); let g = DispatchGroup()
  for (i,o,n) in [(vi,vo,"v"),(si,so,"a")] { g.enter(); var end = false; i.requestMediaDataWhenReady(on: DispatchQueue(label: n)) { while i.isReadyForMoreMediaData && !end { if let b = o.copyNextSampleBuffer() { i.append(b) } else { end = true; i.markAsFinished(); g.leave() } } } }
  g.notify(queue: .global()) { let ok = r.status == .completed; w.finishWriting { if !ok { print("没读完",r.status.rawValue) }; print(w.status == .completed ? "好" : "失败 \(String(describing: w.error))"); done.signal() } }
} catch { print("失败 \(error)"); done.signal() } }
done.wait()
