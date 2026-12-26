import Foundation
import simd
var args = Array(CommandLine.arguments.dropFirst()); func opt(_ k: String, _ d: String) -> String { if let i = args.firstIndex(of: "--" + k), i + 1 < args.count { return args[i+1] }; return d }
let root = opt("root", FileManager.default.currentDirectoryPath); let mode = args.first ?? "still"; let W = Int(opt("w", "1920"))!, H = Int(opt("h", "1080"))!
let R = Renderer(w: W, h: H, root: root); R.spp = Int(opt("spp", "4"))!; R.bounces = Int(opt("b", "3"))!; R.raw = opt("raw", "0") == "1"
let t0 = Date(); let S = Stage(root: root); S.build(); R.setAtlas(makeAtlas(), 2048); R.setTitle(makeTitle(W, H)); R.load(S.protos); R.dyn = S.dyn; log(String(format: "建场 %.1fs", Date().timeIntervalSince(t0)))
func nums(_ s: String) -> [Float] { s.split(separator: ",").map { Float($0)! } }
let warm = Int(opt("warm", "10"))!; let out = opt("out", root + "/out")
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
func tune(_ f: inout FrameState) { if let i = args.firstIndex(of: "--cam") { let c = nums(args[i+1]); f.cam = V3(c[0],c[1],c[2]); f.look = V3(c[3],c[4],c[5]); if c.count > 6 { f.fov = c[6] } }; let s = opt("style", ""); if s != "" { f.force = Float(s)!; f.forceP = f.pix; f.gateN.w = 1 }; let e = opt("ex", ""); if e != "" { f.exposure = Float(e)! }; if opt("nogate", "0") == "1" { f.gateN.w = 1 }; if opt("flat", "0") == "1" { f.panels = f.panels.map { _ in matrix_identity_float4x4 } } }
if mode == "still" { for (k, t) in nums(opt("t", "0")).enumerated() { for i in 0..<warm { let tt = t - Float(warm - 1 - i) / 60; var f = S.frame(max(0, tt)); tune(&f); R.render(f, reset: i == 0) }; let name = opt("name", "s") + String(format: "_%05.2f", t) + ".png"; R.savePNG(out + "/" + name); log("\(name) cpu \(String(format: "%.0f", R.last["cpu"]!*1000)) trace \(String(format: "%.0f", R.last["gpu1"]!*1000)) post \(String(format: "%.0f", R.last["gpu2"]!*1000)) ms, 光源 \(Int(R.last["lights"]!)) 满格 \(Int(R.last["cellsOver"]!)) [\(k)]") } }
if mode == "seq" { let a = Int(opt("from", "0"))!, b = Int(opt("to", "60"))!, st = Int(opt("step", "1"))!; let t1 = Date(); for i in stride(from: a - warm*st, to: b, by: st) { var f = S.frame(max(0, Float(i) / 60)); tune(&f); R.render(f, reset: i == a - warm*st); if i >= a { R.savePNG(out + String(format: "/f%05d.", (i - a)/st + Int(opt("base", "0"))!) + opt("fmt", "jpg")) }; if i % 60 == 0 { log(String(format: "帧 %d  %.0fs  %.2fs/帧", i, Date().timeIntervalSince(t1), R.last["all"]!)) } } }

if mode == "cams" { let t = nums(opt("t", "8"))[0]; for (k, c) in opt("cams", "").split(separator: ";").enumerated() { let v = nums(String(c)); for i in 0..<warm { var f = S.frame(t - Float(warm - 1 - i)/60); tune(&f); f.cam = V3(v[0],v[1],v[2]); f.look = V3(v[3],v[4],v[5]); f.fov = v[6]; f.upv = V3(0,1,0); R.render(f, reset: i == 0) }; R.savePNG(out + "/" + opt("name", "k") + "_\(k).png") } }

// 连续帧检查：相邻帧差的均值与 99 分位，找闪烁和跳变
