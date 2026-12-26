import AVFoundation
// 逐帧：平均亮度、与前一帧的差、与前两帧的差（闪烁 = 隔帧像、邻帧不像）
let a = CommandLine.arguments; let v = AVURLAsset(url: URL(fileURLWithPath: a[1])); let sem = DispatchSemaphore(value: 0)
Task { let ts = try await v.loadTracks(withMediaType: .video); let au = try await v.loadTracks(withMediaType: .audio); let tr = ts[0]; let sz = try await tr.load(.naturalSize); let fr = try await tr.load(.nominalFrameRate); let d = try await v.load(.duration)
  print("画面 \(Int(sz.width))x\(Int(sz.height)) \(fr) 帧/秒 时长 \(d.seconds) 音轨 \(au.count)"); for x in au { let r = try await x.load(.timeRange); print("音轨 起 \(r.start.seconds) 长 \(r.duration.seconds)") }
  let rd = try AVAssetReader(asset: v); let o = AVAssetReaderTrackOutput(track: tr,outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]); o.alwaysCopiesSampleData = false; rd.add(o); rd.startReading()
  var hist: [[Float]] = [], n = 0, lastT = -1.0, bad = 0; var D: [(Float,Float,Float,Float)] = []
  while let s = o.copyNextSampleBuffer() { let t = CMSampleBufferGetPresentationTimeStamp(s).seconds; guard let p = CMSampleBufferGetImageBuffer(s) else { continue }; if lastT >= 0 && abs(t-lastT-1/30.0) > 0.002 { bad += 1 }; lastT = t; CVPixelBufferLockBaseAddress(p,.readOnly); let b = CVPixelBufferGetBaseAddressOfPlane(p,0)!.assumingMemoryBound(to: UInt8.self), st = CVPixelBufferGetBytesPerRowOfPlane(p,0); var g = [Float](repeating: 0,count: 96*52); for y in 0..<52 { for x in 0..<96 { var q: Float = 0; for j in 0..<4 { for i in 0..<4 { q += Float(b[(y*20+j*5)*st+x*20+i*5]) } }; g[y*96+x] = q/16 } }; CVPixelBufferUnlockBaseAddress(p,.readOnly)
    func df(_ u: [Float],_ w: [Float]) -> Float { var s: Float = 0; for i in 0..<u.count { s += abs(u[i]-w[i]) }; return s/Float(u.count) }
    let m = g.reduce(0,+)/Float(g.count); let vr = sqrt(g.reduce(0) { $0+($1-m)*($1-m) }/Float(g.count)); D.append((m,vr,hist.count > 0 ? df(g,hist.last!) : 0,hist.count > 1 ? df(g,hist[hist.count-2]) : 0)); hist.append(g); if hist.count > 2 { hist.removeFirst() }; n += 1 }
  print("帧数 \(n) 时间戳异常 \(bad)"); let cuts = a.count > 2 ? a[2].split(separator: ",").map { Float($0)! } : []
  func near(_ t: Float) -> Bool { cuts.contains { abs($0-t) < 0.05 } }
  var out: [String] = []; for i in 2..<D.count-1 { let t = Float(i)/30; let nb = max(D[i-1].2,D[i+1].2,0.6); if D[i].2 > 9 && D[i].2 > nb*2.2 && !near(t) { out.append(String(format: "跳变 %.2f 差%.1f 邻%.1f",t,D[i].2,nb)) }; if D[i].2 > 3 && D[i].3 < D[i].2*0.45 && !near(t) && !near(t-1/30.0) { out.append(String(format: "闪烁 %.2f 邻帧差%.1f 隔帧差%.1f",t,D[i].2,D[i].3)) } }; print(out.count,"处可疑"); out.prefix(70).forEach { print($0) }
  var s0 = -1; for i in 0...D.count { let flat = i < D.count && D[i].1 < 2.5; if flat && s0 < 0 { s0 = i }; if !flat && s0 >= 0 { if i-s0 > 6 { print(String(format: "空画面 %.2f–%.2f 亮度%.0f",Float(s0)/30,Float(i)/30,D[s0].0)) }; s0 = -1 } }
  var f0 = -1; for i in 1...D.count { let fz = i < D.count && D[i].2 < 0.02; if fz && f0 < 0 { f0 = i }; if !fz && f0 >= 0 { if i-f0 > 20 { print(String(format: "静止 %.2f–%.2f",Float(f0)/30,Float(i)/30)) }; f0 = -1 } }
  sem.signal() }
sem.wait()
