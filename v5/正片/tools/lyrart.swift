import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
// 歌词图的画具。用法：swiftc -O tools/lyrart.swift 你的目录/main.swift -o 你的程序；画布 1024 见方，原点左下，透明底
public typealias P2 = CGPoint
public func pt(_ x: Double,_ y: Double) -> P2 { CGPoint(x: x,y: y) }
public func rgb(_ h: Int,_ a: Double = 1) -> CGColor { CGColor(srgbRed: Double(h >> 16 & 255)/255,green: Double(h >> 8 & 255)/255,blue: Double(h & 255)/255,alpha: a) }
/// 价值噪声，0…1
public func nz(_ x: Double,_ y: Double,_ s: Int = 0) -> Double { func h(_ i: Int,_ j: Int) -> Double { var v = UInt64(bitPattern: Int64(i &* 374761393 &+ j &* 668265263 &+ s &* 1274126177)); v = (v ^ (v >> 13)) &* 1274126177; v ^= v >> 16; return Double(v & 0xffffff)/Double(0xffffff) }; let i = Int(floor(x)), j = Int(floor(y)); var f = x-floor(x), g = y-floor(y); f = f*f*(3-2*f); g = g*g*(3-2*g); return (h(i,j)*(1-f)+h(i+1,j)*f)*(1-g)+(h(i,j+1)*(1-f)+h(i+1,j+1)*f)*g }
/// 字体：系统字体给名字（HiraMinProN-W6、HiraginoSans-W9、YuKyo-Bold、HiraMaruProN-W4…），或者给字体文件的路径
public func font(_ n: String,_ s: Double) -> CTFont { if n.hasSuffix(".ttf") || n.hasSuffix(".otf") { let d = CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: n) as CFURL) as! [CTFontDescriptor]; return CTFontCreateWithFontDescriptor(d[0],s,nil) }; return CTFontCreateWithName(n as CFString,s,nil) }
/// 一个字的外形，字身中心放在 c
public func glyph(_ ch: String,_ f: CTFont,_ c: P2) -> CGPath { let a = CFAttributedStringCreate(nil,ch as CFString,[kCTFontAttributeName: f] as CFDictionary)!; let l = CTLineCreateWithAttributedString(a); let o = CGMutablePath(); for r in CTLineGetGlyphRuns(l) as! [CTRun] { let n = CTRunGetGlyphCount(r); var g = [CGGlyph](repeating: 0,count: n), p = [CGPoint](repeating: .zero,count: n); CTRunGetGlyphs(r,CFRange(location: 0,length: 0),&g); CTRunGetPositions(r,CFRange(location: 0,length: 0),&p); let rf = (CTRunGetAttributes(r) as NSDictionary)[kCTFontAttributeName] as! CTFont; for i in 0..<n { if let q = CTFontCreatePathForGlyph(rf,g[i],nil) { o.addPath(q,transform: CGAffineTransform(translationX: p[i].x,y: p[i].y)) } } }; let b = o.boundingBoxOfPath; var t = CGAffineTransform(translationX: c.x-b.midX,y: c.y-b.midY); return o.copy(using: &t) ?? o }
/// 把外形打碎成短折线再推一推：amp 推多远，fr 多密。木刻刀走过的边、毛笔的边都靠它
public func rough(_ p: CGPath,_ amp: Double,_ fr: Double = 0.02,_ seed: Int = 1,_ step: Double = 5) -> CGPath { let o = CGMutablePath(); var cur = P2.zero, st = P2.zero; func mv(_ q: P2) -> P2 { pt(q.x+amp*2*(nz(q.x*fr,q.y*fr,seed)-0.5)+amp*0.7*(nz(q.x*fr*3.7,q.y*fr*3.7,seed+5)-0.5),q.y+amp*2*(nz(q.x*fr+50,q.y*fr,seed+9)-0.5)+amp*0.7*(nz(q.x*fr*3.7+50,q.y*fr*3.7,seed+3)-0.5)) }
  func run(_ n: Int,_ f: (Double) -> P2) { for i in 1...max(1,n) { o.addLine(to: mv(f(Double(i)/Double(max(1,n))))) } }; func d(_ a: P2,_ b: P2) -> Double { hypot(a.x-b.x,a.y-b.y) }
  p.applyWithBlock { e in let q = e.pointee.points; switch e.pointee.type { case .moveToPoint: cur = q[0]; st = cur; o.move(to: mv(cur)); case .addLineToPoint: let a = cur, b = q[0]; run(Int(d(a,b)/step)) { u in pt(a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u) }; cur = b; case .addQuadCurveToPoint: let a = cur, b = q[0], c = q[1]; run(Int((d(a,b)+d(b,c))/step)) { u in let v = 1-u; return pt(v*v*a.x+2*v*u*b.x+u*u*c.x,v*v*a.y+2*v*u*b.y+u*u*c.y) }; cur = c; case .addCurveToPoint: let a = cur, b = q[0], c = q[1], g = q[2]; run(Int((d(a,b)+d(b,c)+d(c,g))/step)) { u in let v = 1-u; return pt(v*v*v*a.x+3*v*v*u*b.x+3*v*u*u*c.x+u*u*u*g.x,v*v*v*a.y+3*v*v*u*b.y+3*v*u*u*c.y+u*u*u*g.y) }; cur = g; case .closeSubpath: let a = cur, b = st; if d(a,b) > step { run(Int(d(a,b)/step)) { u in pt(a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u) } }; o.closeSubpath(); cur = st; @unknown default: break } }; return o }
/// 往外撑一圈
public func fat(_ p: CGPath,_ w: Double) -> CGPath { p.union(p.copy(strokingWithWidth: w*2,lineCap: .round,lineJoin: .round,miterLimit: 2),using: .winding) }
/// 一张 1024 见方的透明画布
public final class Art { public let N = 1024; public let c: CGContext
  public init() { c = CGContext(data: nil,width: 1024,height: 1024,bitsPerComponent: 8,bytesPerRow: 4096,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.setAllowsAntialiasing(true) }
  public func fill(_ p: CGPath,_ k: CGColor) { c.addPath(p); c.setFillColor(k); c.fillPath() }
  public func line(_ p: CGPath,_ k: CGColor,_ w: Double) { c.addPath(p); c.setStrokeColor(k); c.setLineWidth(w); c.setLineJoin(.round); c.setLineCap(.round); c.strokePath() }
  /// 在外形里头画：晕色、纹样
  public func clip(_ p: CGPath,_ f: (CGContext) -> Void) { c.saveGState(); c.addPath(p); c.clip(); f(c); c.restoreGState() }
  /// 一文字ぼかし：外形里从 a 点到 b 点晕过去
  public func bokashi(_ p: CGPath,_ a: P2,_ b: P2,_ ks: [CGColor],_ at: [CGFloat]) { clip(p) { c in let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,colors: ks as CFArray,locations: at)!; c.drawLinearGradient(g,start: a,end: b,options: [.drawsBeforeStartLocation,.drawsAfterEndLocation]) } }
  /// 存成 目录/名字.png
  public func save(_ dir: String,_ n: String) { let u = URL(fileURLWithPath: dir+"/"+n+".png"); let d = CGImageDestinationCreateWithURL(u as CFURL,UTType.png.identifier as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,nil); if !CGImageDestinationFinalize(d) { print("没存上 \(n)") } } }
