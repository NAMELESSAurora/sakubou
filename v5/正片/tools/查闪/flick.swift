// flick 片… ：逐帧查闪烁和断口。缩到 160×90，分 8×5 块比。
// 闪：某帧和前、后都差得多，而前后两帧彼此很像（一帧突变）。断：这一帧和上一帧的差，比附近几帧的平均差大出好几倍（接缝、跳切）
import Foundation
import AVFoundation
let W = 160, H = 90
func load(_ p: String) -> [[Float]] { let a = AVURLAsset(url: URL(fileURLWithPath: p)); guard let t = a.tracks(withMediaType: .video).first, let r = try? AVAssetReader(asset: a) else { return [] }
  let o = AVAssetReaderTrackOutput(track: t,outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]); o.alwaysCopiesSampleData = false; r.add(o); r.startReading(); var R: [[Float]] = []
  while let s = o.copyNextSampleBuffer() { autoreleasepool { guard let b = CMSampleBufferGetImageBuffer(s) else { return }; CVPixelBufferLockBaseAddress(b,.readOnly); let w = CVPixelBufferGetWidthOfPlane(b,0), h = CVPixelBufferGetHeightOfPlane(b,0), st = CVPixelBufferGetBytesPerRowOfPlane(b,0), q = CVPixelBufferGetBaseAddressOfPlane(b,0)!.assumingMemoryBound(to: UInt8.self)
      var v = [Float](repeating: 0,count: W*H); let kx = w/W, ky = h/H; for y in 0..<H { for x in 0..<W { var c = 0; for j in stride(from: 0,to: ky,by: max(1,ky/3)) { for i in stride(from: 0,to: kx,by: max(1,kx/3)) { c += Int(q[(y*ky+j)*st+x*kx+i]) } }; let n = ((ky-1)/max(1,ky/3)+1)*((kx-1)/max(1,kx/3)+1); v[y*W+x] = Float(c)/Float(n) } }
      R.append(v); CVPixelBufferUnlockBaseAddress(b,.readOnly) } }; return R }
func dif(_ a: [Float],_ b: [Float]) -> [Float] { var o = [Float](repeating: 0,count: 40); for y in 0..<H { for x in 0..<W { o[(y*5/H)*8+x*8/W] += abs(a[y*W+x]-b[y*W+x]) } }; return o.map { $0/Float(W*H/40) } }
for p in CommandLine.arguments.dropFirst() { let F = load(p), n = F.count; if n < 4 { print("\(p) 读不到"); continue }
  var d1: [[Float]] = [[Float](repeating: 0,count: 40)]; for i in 1..<n { d1.append(dif(F[i],F[i-1])) }
  var A: [(Int,Float,Int)] = [], B: [(Int,Float,Float)] = []
  for i in 1..<(n-1) { let d2 = dif(F[i+1],F[i-1]); var m: Float = 0, k = 0; for b in 0..<40 { let s = min(d1[i][b],d1[i+1][b])-d2[b]; var q: [Float] = []; for e in [-5,-4,-3,-2,3,4,5,6] where i+e > 0 && i+e < n { q.append(d1[i+e][b]) }; q.sort(); let bg = q.isEmpty ? 0 : q[q.count*3/4]; if s > bg*1.6 && s-bg > m { m = s-bg; k = b } }; if m > 3.0 { A.append((i,m,k)) } }
  let g = d1.map { $0.reduce(0,+)/40 }; for i in 2..<(n-2) { let nb = (g[max(1,i-2)]+g[max(1,i-1)]+g[i+1]+g[i+2])/4; if g[i] > 4 && g[i] > nb*2.2 { B.append((i,g[i],nb)) } }
  print("\((p as NSString).lastPathComponent)：\(n) 帧 闪 \(A.count) 断 \(B.count)")
  for a in A.sorted(by: { $0.1 > $1.1 }).prefix(12) { print(String(format: "  闪 帧 %d（%.2f 秒）强 %.1f 在第 %d 列第 %d 行",a.0,Float(a.0)/60,a.1,a.2%8+1,a.2/8+1)) }
  for b in B.prefix(12) { print(String(format: "  断 帧 %d（%.2f 秒）%.1f，旁边 %.1f",b.0,Float(b.0)/60,b.1,b.2)) } }
