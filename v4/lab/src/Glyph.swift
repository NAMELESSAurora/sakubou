import Foundation
import CoreGraphics
import CoreText
import simd
// 字符层：第 0 行 = 按墨量排序的 ASCII（48 级），第 1 行起 = 《竹取物语》开头原文，按阅读顺序
let taketori = "今は昔竹取の翁といふものありけり野山にまじりて竹を取りつゝ萬づの事に使ひけり名をば讃岐造麿となむいひけるその竹の中に本光る竹一筋ありけり怪しがりて寄りて見るに筒の中光りたりそれを見れば三寸ばかりなる人いと美しうて居たり"
var koiL: Float = 0, koiT: Float = 0, asciiMode: Float = 0
let GT = 16 // 每字 16 px
func makeGlyphs() -> (px: [UInt8], w: Int, h: Int, n: Int) {
  let W = 1024, H = 128; var px = [UInt8](repeating: 0, count: W*H)
  func tile(_ s: String, _ font: String, _ sz: CGFloat, _ gw: Int) -> [UInt8] { var b = [UInt8](repeating: 0, count: GT*GT); let c = CGContext(data: &b, width: GT, height: GT, bitsPerComponent: 8, bytesPerRow: GT, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    c.setShouldAntialias(false); c.setAllowsAntialiasing(false); c.setFillColor(gray: 1, alpha: 1); let f = CTFontCreateWithName(font as CFString, sz, nil); let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): f, NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 1, alpha: 1)])); let r = CTLineGetBoundsWithOptions(l, []); c.textPosition = CGPoint(x: ((CGFloat(gw)-r.width)/2).rounded(), y: ((CGFloat(GT)-r.height)/2 - r.minY).rounded()); CTLineDraw(l, c); return b }
  func put(_ t: [UInt8], _ i: Int, _ row: Int) { let x0 = (i % 64)*GT, y0 = (row + i/64)*GT; for y in 0..<GT { for x in 0..<GT { px[(y0+y)*W + x0+x] = t[y*GT+x] > 90 ? 255 : 0 } } }
  let asc = Array(" .'`:-,;~=+<>i!lr/|()1{}tfjxnuvczXYUJCLQ0OZmwqdkhao*#MW&8%B@$").map { c -> ([UInt8], Int) in let t = tile(String(c), "Menlo-Bold", 13, 8); return (t, t.reduce(0) { $0 + ($1 > 90 ? 1 : 0) }) }.sorted { $0.1 < $1.1 }
  for i in 0..<48 { put(asc[i*(asc.count-1)/47].0, i, 0) }
  let asS = Array(" .'`:-,;~=+<>i!lr/|()1{}tfjxnuvczXYUJCLQ0OZmwqdkhao*#MW&8%B@$").map { c -> ([UInt8], Int) in let t = tile(String(c), "Menlo-Bold", 9.5, 6); return (t, t.reduce(0) { $0 + ($1 > 90 ? 1 : 0) }) }.sorted { $0.1 < $1.1 }; for i in 0..<48 { put(asS[i*(asS.count-1)/47].0, i, 4) } // 小号：全息专用，6×10
  let tx = Array(taketori); for (i, c) in tx.enumerated() { put(tile(String(c), "HiraginoSans-W6", 14, 16), i, 1) }
  return (px, W, H, tx.count) }
