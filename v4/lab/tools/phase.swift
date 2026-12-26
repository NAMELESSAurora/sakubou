// 鼓点离格子多远：build/phase 曲子.wav bpm   每 4 小节报一次低频鼓点相对拍线的偏差（毫秒，中位数）
import AVFoundation
import Accelerate
let A = CommandLine.arguments; let bpm = Double(A[2])!; let f = try! AVAudioFile(forReading: URL(fileURLWithPath: A[1])); let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!; try! f.read(into: b); let sr = f.processingFormat.sampleRate, n = Int(b.frameLength)
var x = [Float](repeating: 0, count: n); for c in 0..<Int(f.processingFormat.channelCount) { vDSP_vadd(x,1,b.floatChannelData![c],1,&x,1,vDSP_Length(n)) }
for _ in 0..<2 { let w = Float(1-exp(-2 * .pi*150/sr)); var s: Float = 0; for i in 0..<n { s += (x[i]-s)*w; x[i] = s } }
let h = 48; var e = [Float](); var i = 0; while i+480 <= n { var m: Float = 0; x.withUnsafeBufferPointer { vDSP_rmsqv($0.baseAddress!+i,1,&m,480) }; e.append(m); i += h }
let bt = 60/bpm; var out = ""; for g in 0..<Int(Double(n)/sr/(bt*16)) { var d: [Double] = []; for q in 0..<16 { let c = Int((Double(g*16+q)*bt)*1000); let lo = max(12,c-60), hi = min(e.count-12,c+60); if lo >= hi { continue }; var best = (0,Float(0)); for j in lo..<hi { let r = e[j+8]-e[j-8]; if r > best.1 { best = (j,r) } }; if best.1 > 0.05 { d.append(Double(best.0-c)) } }; d.sort(); out += String(format: "%2d–%2d 小节：%@\n",g*4,g*4+4,d.count > 3 ? String(format: "%+.0f 毫秒（%d 个鼓点，散布 %.0f）",d[d.count/2],d.count,d[d.count*3/4]-d[d.count/4]) : "鼓点太少") }; print(out)
