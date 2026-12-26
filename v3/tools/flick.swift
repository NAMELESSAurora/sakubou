// flick 帧目录 起 止 [热力图.png]：逐帧二阶差（闪烁）与一阶差（跳变）；热力图标出闪烁最重的位置
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let A = CommandLine.arguments; let dir = A[1], a = Int(A[2])!, b = Int(A[3])!; var W = 0, H = 0
func load(_ i: Int) -> [Float]? { let u = URL(fileURLWithPath: dir + String(format: "/f%05d.jpg", i)); guard let s = CGImageSourceCreateWithURL(u as CFURL, nil), let im = CGImageSourceCreateImageAtIndex(s, 0, nil) else { return nil }; W = im.width; H = im.height; var px = [UInt8](repeating: 0, count: W*H); let c = CGContext(data: &px, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!; c.draw(im, in: CGRect(x: 0, y: 0, width: W, height: H)); return px.map { Float($0) } }
var p0: [Float]? = nil, p1: [Float]? = nil; var heat: [Float] = []; var rows: [(Int, Float, Float, Float)] = []
for i in a...b { guard let c = load(i) else { continue }; if heat.isEmpty { heat = [Float](repeating: 0, count: c.count) }; if let x = p0, let y = p1 { var d1: Float = 0, d2: Float = 0, big: Float = 0; for k in 0..<c.count { d1 += abs(c[k]-y[k]); let s = abs(x[k]-2*y[k]+c[k]); let osc = (c[k]-y[k])*(y[k]-x[k]) < 0 ? min(abs(c[k]-y[k]), abs(y[k]-x[k])) : 0; d2 += s; heat[k] += osc; if osc > 12 { big += 1 } }; let n = Float(c.count); rows.append((i, d1/n, d2/n, big/n*100)) }; p0 = p1; p1 = c }
let med = rows.map { $0.1 }.sorted()[rows.count/2]; print(String(format: "帧数 %d  一阶差中位 %.2f", rows.count, med))
let hot = rows.sorted { $0.3 > $1.3 }.prefix(8); print("来回闪最重（帧, 一阶差, 二阶差, 闪烁像素%）:"); for r in hot { print(String(format: "  %d  %.2f  %.2f  %.2f%%", r.0, r.1, r.2, r.3)) }
print("一阶差突增:"); for k in 2..<max(3,rows.count-2) where rows.count > 5 { let nb = (rows[k-2].1 + rows[k-1].1 + rows[k+1].1 + rows[k+2].1)/4; if rows[k].1 > nb*1.9 + 1.2 { print(String(format: "  %d  %.2f（邻近 %.2f）", rows[k].0, rows[k].1, nb)) } }
if A.count > 4 { let m = max(1, heat.sorted()[Int(Float(heat.count)*0.997)]); var o = heat.map { UInt8(min(255, $0/m*255)) }; let c = CGContext(data: &o, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!; let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: A[4]) as CFURL, UTType.png.identifier as CFString, 1, nil)!; CGImageDestinationAddImage(d, c.makeImage()!, nil); CGImageDestinationFinalize(d) }
