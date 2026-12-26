// 混拼：按一张剪辑表，从几首曲子里取段，统一速度和调，按小节线拼成一首
// 用法：build/mash 剪辑表.txt 输出.wav
// 剪辑表（# 开头是注释）：
//   bpm 160
//   src A 路径.mp3 原速 第一小节秒 升降半音 [变速拖长的 ppm]
//   cut 起始小节 A 源小节 小节数 [db=0] [in=0.25] [out=0.25] [hp=0] [lp=0] [loop=0]
//     in/out 是淡入淡出的拍数；loop=4 表示把源里那 4 小节循环铺满；hp/lp 是高通、低通的赫兹数
//   mute 起始小节 拍 拍数      整体静音（炸之前那一拍）
//   end 小节数 [fade=小节]
import AVFoundation
import Accelerate
func die(_ s: String) -> Never { FileHandle.standardError.write((s+"\n").data(using: .utf8)!); exit(1) }
let SR = 48000.0
typealias Ch2 = [[Float]]
func load(_ p: String) -> Ch2 {
  guard let f = try? AVAudioFile(forReading: URL(fileURLWithPath: p)) else { die("打不开 \(p)") }
  let inB = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!; try! f.read(into: inB)
  let of = AVAudioFormat(standardFormatWithSampleRate: SR, channels: 2)!; let c = AVAudioConverter(from: f.processingFormat, to: of)!
  let out = AVAudioPCMBuffer(pcmFormat: of, frameCapacity: AVAudioFrameCount(Double(f.length)*SR/f.processingFormat.sampleRate)+4096)!
  var done = false; var e: NSError?; c.convert(to: out, error: &e) { _, s in if done { s.pointee = .endOfStream; return nil }; done = true; s.pointee = .haveData; return inB }
  if let e { die("转换失败 \(p)：\(e)") }
  let n = Int(out.frameLength); return (0..<2).map { Array(UnsafeBufferPointer(start: out.floatChannelData![$0], count: n)) } }
/// 变速不变调（可另外移调），离线渲
func stretch(_ x: Ch2, _ rate: Double, _ semi: Double) -> Ch2 { if abs(rate-1) < 1e-6 && semi == 0 { return x }
  let fm = AVAudioFormat(standardFormatWithSampleRate: SR, channels: 2)!; let e = AVAudioEngine(), pl = AVAudioPlayerNode(), tp = AVAudioUnitTimePitch(); tp.rate = Float(rate); tp.pitch = Float(semi*100); tp.overlap = 16
  e.attach(pl); e.attach(tp); e.connect(pl, to: tp, format: fm); e.connect(tp, to: e.mainMixerNode, format: fm); try! e.enableManualRenderingMode(.offline, format: fm, maximumFrameCount: 4096)
  let pad = Int(SR); let b = AVAudioPCMBuffer(pcmFormat: fm, frameCapacity: AVAudioFrameCount(x[0].count+pad))!; b.frameLength = b.frameCapacity; for c in 0..<2 { let d = b.floatChannelData![c]; vDSP_vclr(d,1,vDSP_Length(x[0].count+pad)); x[c].withUnsafeBufferPointer { d.update(from: $0.baseAddress!, count: x[c].count) } }
  try! e.start(); pl.scheduleBuffer(b); pl.play(); let want = Int(Double(x[0].count)/rate)+Int(SR/2); var out: Ch2 = [[],[]]; for c in 0..<2 { out[c].reserveCapacity(want) }
  let r = AVAudioPCMBuffer(pcmFormat: fm, frameCapacity: 4096)!; while out[0].count < want { let s = try! e.renderOffline(4096, to: r); if s != .success { break }; for c in 0..<2 { out[c].append(contentsOf: UnsafeBufferPointer(start: r.floatChannelData![c], count: Int(r.frameLength))) } }
  e.stop()
  // 系统的变速单元自己扣过延迟（节拍器测过，头上 0 毫秒），这里不再补；它内部取整会让结果略长，用 src 行最后的 ppm 换算每段起点
  print(String(format: "  变速 ×%.5f，移调 %+.0f 半音",rate,semi)); return out }
/// 二阶滤波，来回各一遍，不挪相位
func biquad(_ x: inout [Float],_ fc: Double,high: Bool) { let w = 2 * .pi*fc/SR, al = sin(w)/(2*0.7071), c = cos(w); let a0 = 1+al; let b: [Double] = high ? [(1+c)/2/a0,-(1+c)/a0,(1+c)/2/a0] : [(1-c)/2/a0,(1-c)/a0,(1-c)/2/a0]; let a1 = -2*c/a0, a2 = (1-al)/a0
  for _ in 0..<2 { var x1 = 0.0,x2 = 0.0,y1 = 0.0,y2 = 0.0; for i in 0..<x.count { let v = Double(x[i]); let y = b[0]*v+b[1]*x1+b[2]*x2-a1*y1-a2*y2; x2 = x1; x1 = v; y2 = y1; y1 = y; x[i] = Float(y) }; x.reverse() } }
struct Src { var x: Ch2; var bar0: Double; var barLen: Double }
let A = CommandLine.arguments; if A.count < 3 { die("用法：build/mash 剪辑表.txt 输出.wav") }
guard let txt = try? String(contentsOfFile: A[1], encoding: .utf8) else { die("读不到剪辑表 \(A[1])") }
var bpm = 160.0; var srcs: [String:Src] = [:]; var mix: Ch2 = [[],[]]; var joints: [Double] = []; var mutes: [(Double,Double)] = []; var total = 0.0, fade = 0.0
func BAR() -> Double { 240/bpm }
func opt(_ w: [String],_ k: String,_ d: Double) -> Double { for s in w where s.hasPrefix(k+"=") { return Double(s.dropFirst(k.count+1)) ?? d }; return d }
for (ln,raw) in txt.components(separatedBy: "\n").enumerated() { let w = raw.split(separator: " ").map(String.init); if w.isEmpty || w[0].hasPrefix("#") { continue }
  func num(_ i: Int) -> Double { guard i < w.count, let v = Double(w[i]) else { die("第 \(ln+1) 行第 \(i+1) 项应是数字：\(raw)") }; return v }
  switch w[0] {
  case "bpm": bpm = num(1)
  case "src": guard w.count >= 5 else { die("第 \(ln+1) 行 src 缺项") }; let b = num(3), t0 = num(4), semi = w.count > 5 ? num(5) : 0; print("\(w[1])：\(w[2])"); let rate = bpm/b; let lg = 1+(w.count > 6 ? num(6) : 0)/1e6; srcs[w[1]] = Src(x: stretch(load(w[2]),rate,semi), bar0: t0/rate*lg, barLen: BAR()*lg)
  case "cut": let at = num(1); guard let s = srcs[w[2]] else { die("第 \(ln+1) 行：没有曲子 \(w[2])") }; let from = num(3), bars = num(4); let g = Float(pow(10,opt(w,"db",0)/20)); let beat = 60/bpm; let fi = Int(opt(w,"in",0.25)*beat*SR), fo = Int(opt(w,"out",0.25)*beat*SR); let lp = opt(w,"loop",0)
    let n = Int((bars*BAR()*SR).rounded()), pre = Int(0), o0 = Int((at*BAR()*SR).rounded())-pre; let tail = fo; let s0 = Int(((s.bar0+from*s.barLen)*SR).rounded()); let lN = lp > 0 ? Int((lp*s.barLen*SR).rounded()) : 0
    if mix[0].count < o0+n+tail { for c in 0..<2 { mix[c].append(contentsOf: [Float](repeating: 0, count: o0+n+tail-mix[c].count)) } }
    for c in 0..<2 { var v = [Float](repeating: 0, count: n+tail); let S = s.x[c]; func at(_ i: Int) -> Float { i >= 0 && i < S.count ? S[i] : 0 }; let xf = 480
      for i in 0..<(n+tail) { if lN > 0 { let k = i%lN; var y = at(s0+k); if i >= lN && k < xf { let u = Float(k)/Float(xf); y = y*sin(u * .pi/2)+at(s0+lN+k)*cos(u * .pi/2) }; v[i] = y } else { v[i] = at(s0+i) } }
      if opt(w,"hp",0) > 0 { biquad(&v,opt(w,"hp",0),high: true) }; if opt(w,"lp",0) > 0 { biquad(&v,opt(w,"lp",0),high: false) }
      for i in 0..<min(fi,v.count) { v[i] *= sin(Float(i)/Float(max(1,fi)) * .pi/2) }; for i in 0..<tail { v[n+i] *= cos(Float(i)/Float(max(1,tail)) * .pi/2) }
      for i in 0..<v.count { mix[c][o0+i] += v[i]*g } }
    if at > 0 { joints.append(at) }
  case "mute": let b = num(1)*BAR()+num(2)*60/bpm; mutes.append((b,b+num(3)*60/bpm))
  case "end": total = num(1); fade = opt(w,"fade",0)
  default: die("第 \(ln+1) 行看不懂：\(raw)") } }
if total > 0 { let n = Int(total*BAR()*SR); for c in 0..<2 { if mix[c].count > n { mix[c].removeLast(mix[c].count-n) } else { mix[c].append(contentsOf: [Float](repeating: 0, count: n-mix[c].count)) } } }
let N = mix[0].count; for (a,b) in mutes { let i0 = max(0,Int(a*SR)), i1 = min(N,Int(b*SR)), e = 240; for c in 0..<2 { for i in i0..<i1 { let k = min(1,max(1-Float(i-i0)/Float(e),0)+max(1-Float(i1-1-i)/Float(e),0)); mix[c][i] *= k } } }
if fade > 0 { let f = Int(fade*BAR()*SR); for c in 0..<2 { for i in max(0,N-f)..<N { let u = Float(N-i)/Float(f); mix[c][i] *= u*u } } }
// 软限幅：峰值压到 -1 dB，不削顶
var pk: Float = 0; for c in 0..<2 { var m: Float = 0; vDSP_maxmgv(mix[c],1,&m,vDSP_Length(N)); pk = max(pk,m) }
let lim: Float = 0.89; if pk > lim { let look = 240; var need = [Float](repeating: 1, count: N); for i in 0..<N { let a = max(abs(mix[0][i]),abs(mix[1][i])); if a > lim { need[i] = lim/a } }
  var g = [Float](repeating: 1, count: N); var cur: Float = 1; var dq: [Int] = []; var hd = 0; for i in 0..<(N+look) { if i < N { while dq.count > hd && need[dq.last!] >= need[i] { dq.removeLast() }; dq.append(i) }; let o = i-look; if o < 0 { continue }; while dq[hd] < o { hd += 1 }; let t = need[dq[hd]]; cur = t < cur ? cur+(t-cur)*0.03 : cur+(t-cur)*0.0004; g[o] = min(cur,need[o]) }; for c in 0..<2 { for i in 0..<N { mix[c][i] *= g[i] } } }
let of = AVAudioFormat(standardFormatWithSampleRate: SR, channels: 2)!; do { let f = try AVAudioFile(forWriting: URL(fileURLWithPath: A[2]), settings: [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: SR, AVNumberOfChannelsKey: 2, AVLinearPCMBitDepthKey: 24, AVLinearPCMIsFloatKey: false], commonFormat: .pcmFormatFloat32, interleaved: false); let b = AVAudioPCMBuffer(pcmFormat: of, frameCapacity: AVAudioFrameCount(N))!; b.frameLength = AVAudioFrameCount(N); for c in 0..<2 { mix[c].withUnsafeBufferPointer { b.floatChannelData![c].update(from: $0.baseAddress!, count: N) } }; try f.write(from: b) } catch { die("写不出 \(A[2])：\(error)") }
func db(_ a: Double,_ b: Double) -> Float { let i = max(0,Int(a*SR)), j = min(N,Int(b*SR)); if j <= i { return -99 }; var m: Float = 0; mix[0].withUnsafeBufferPointer { vDSP_rmsqv($0.baseAddress!+i,1,&m,vDSP_Length(j-i)) }; return 20*log10(max(m,1e-5)) }
/// 接缝处有没有“啪”的一下：看相邻采样的跳变，和前后半秒的平均跳变比
func click(_ t: Double) -> Float { let i0 = Int(t*SR); func d(_ a: Int,_ b: Int) -> Float { var m: Float = 0; for i in max(1,a)..<max(2,min(N,b)) { m = max(m,abs(mix[0][i]-mix[0][i-1])) }; return m }; return d(i0-96,i0+96)/max(1e-4,max(d(i0-24000,i0-480),d(i0+480,i0+24000))) }
print(String(format: "时长 %.2f 秒（%.0f 小节，%.0f BPM），压限前峰值 %.2f",Double(N)/SR,Double(N)/SR/BAR(),bpm,pk)); for j in joints.sorted() { let t = j*BAR(); print(String(format: "接缝 第 %.0f 小节 %6.2f 秒：前 %.1f dB → 后 %.1f dB，跳变比 %.2f%@",j,t,db(t-BAR(),t),db(t,t+BAR()),click(t),click(t) > 1.6 ? "  ← 可能有爆音" : "")) }
