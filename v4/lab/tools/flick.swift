// flick a.mov …：找出“亮了又灭”的闪点。对每个 8×8 小块看相邻三帧，|中-前|与|中-后|同号且都大，才算闪；平稳运动不算
import AVFoundation
import Foundation
for path in CommandLine.arguments.dropFirst() { let a = AVURLAsset(url: URL(fileURLWithPath: path)); let sem = DispatchSemaphore(value: 0); var trk: AVAssetTrack?; Task { trk = try? await a.loadTracks(withMediaType: .video).first; sem.signal() }; sem.wait(); guard let t = trk, let r = try? AVAssetReader(asset: a) else { print(path,"打不开"); continue }
  let o = AVAssetReaderTrackOutput(track: t, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]); r.add(o); r.startReading(); var fs: [[Float]] = [], bw = 0, bh = 0
  while let s = o.copyNextSampleBuffer(), let p = CMSampleBufferGetImageBuffer(s) { CVPixelBufferLockBaseAddress(p,.readOnly); let w = CVPixelBufferGetWidthOfPlane(p,0), h = CVPixelBufferGetHeightOfPlane(p,0), st = CVPixelBufferGetBytesPerRowOfPlane(p,0); let b = CVPixelBufferGetBaseAddressOfPlane(p,0)!.assumingMemoryBound(to: UInt8.self); bw = w/8; bh = h/8; var f = [Float](repeating: 0, count: bw*bh); f.withUnsafeMutableBufferPointer { q in let Q = q.baseAddress!; DispatchQueue.concurrentPerform(iterations: bh) { y in for x in 0..<bw { var v = 0; for j in 0..<8 { for i in 0..<8 { v += Int(b[(y*8+j)*st+x*8+i]) } }; Q[y*bw+x] = Float(v)/64 } } }; fs.append(f); CVPixelBufferUnlockBaseAddress(p,.readOnly) }
  if fs.count < 3 { print(path,"帧太少",fs.count); continue }
  var hot = [Float](repeating: 0, count: bw*bh), sum: Float = 0, n = 0, gl: [Float] = []
  for k in 1..<(fs.count-1) { for i in 0..<bw*bh { let d1 = fs[k][i]-fs[k-1][i], d2 = fs[k][i]-fs[k+1][i]; let q: Float = d1*d2 > 0 ? min(abs(d1),abs(d2)) : 0; hot[i] += q; sum += q; n += 1 } }
  for f in fs { gl.append(f.reduce(0,+)/Float(f.count)) }; var gj: Float = 0; for k in 1..<(gl.count-1) { let d1 = gl[k]-gl[k-1], d2 = gl[k]-gl[k+1]; if d1*d2 > 0 { gj = max(gj,min(abs(d1),abs(d2))) } }
  let m = Float(fs.count-2); let top = hot.enumerated().sorted { $0.element > $1.element }.prefix(5).map { "(\($0.offset%bw*8),\($0.offset/bw*8)) \(String(format: "%.1f",$0.element/m))" }; let bad = hot.filter { $0/m > 4 }.count
  print(String(format: "%@  帧 %d  平均闪 %.3f  闪块 %.2f%%  整体跳 %.2f  最重 ", (path as NSString).lastPathComponent, fs.count, sum/Float(n), Float(bad)*100/Float(bw*bh), gj), top.joined(separator: " ")) }
