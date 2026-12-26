// 按拍看能量：build/edge 曲子 bpm 第一小节秒 从秒 到秒   每拍一格，前 60 毫秒的低频冲击 + 整拍响度
import AVFoundation
import Accelerate
let A = CommandLine.arguments; let bpm = Double(A[2])!, t0 = Double(A[3])!, a = Double(A[4])!, z = Double(A[5])!
let f = try! AVAudioFile(forReading: URL(fileURLWithPath: A[1])); let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!; try! f.read(into: b); let sr = f.processingFormat.sampleRate, n = Int(b.frameLength)
var x = [Float](repeating: 0, count: n); for c in 0..<Int(f.processingFormat.channelCount) { vDSP_vadd(x,1,b.floatChannelData![c],1,&x,1,vDSP_Length(n)) }
var lo = x; for _ in 0..<2 { let w = Float(1-exp(-2 * .pi*110/sr)); var s: Float = 0; for i in 0..<n { s += (lo[i]-s)*w; lo[i] = s } }
func db(_ v: [Float],_ p: Double,_ q: Double) -> Float { let i = max(0,Int(p*sr)), j = min(n,Int(q*sr)); if j-i < 8 { return -99 }; var m: Float = 0; v.withUnsafeBufferPointer { vDSP_rmsqv($0.baseAddress!+i,1,&m,vDSP_Length(j-i)) }; return 20*log10(max(m,1e-5)) }
let bt = 60/bpm; var k = Int(((a-t0)/bt).rounded(.down)); var row = ""; while t0+Double(k)*bt < z { let t = t0+Double(k)*bt; let br = Int((Double(k)/4).rounded(.down)), q = ((k%4)+4)%4; if q == 0 || row.isEmpty { if !row.isEmpty { print(row) }; row = String(format: "%3d %7.2f ",br,t); if q > 0 { row += String(repeating: "              ",count: q) } }; row += String(format: "| %5.0f %5.0f ",db(lo,t-0.01,t+0.09),db(x,t,t+bt)); k += 1 }; print(row+"\n（每格：低频冲击 / 整拍响度）")
