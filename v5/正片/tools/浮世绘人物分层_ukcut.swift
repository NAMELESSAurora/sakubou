import Foundation
import CoreGraphics
import ImageIO
// ukcut 立绘全息文件夹：把 Image Extract 拆出来的浮世绘人物（拆层原件/浮世绘）再切细，切成能各动各的层。坐标：横图按 1200×800，竖图按 800×1200
let R = CommandLine.arguments[1]; let O = R+"/拆层原件/浮世绘/"
func img(_ n: String) -> CGImage { CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath: O+n+".png") as CFURL,nil)!,0,nil)! }
struct P { var n: String; var keep: [[(Double,Double)]]? = nil; var cut: [[(Double,Double)]] = []; var fill: ((Double,Double,Double),[(Double,Double)])? = nil }
func out(_ f: String,_ land: Bool,_ ps: [P]) { let W = land ? 1248 : 832, H = land ? 832 : 1248; let k = CGFloat(W)/(land ? 1200 : 800); let c = CGContext(data: nil,width: W,height: H,bitsPerComponent: 8,bytesPerRow: W*4,space: CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high
  func path(_ q: [(Double,Double)]) -> CGPath { let p = CGMutablePath(); for (i,a) in q.enumerated() { let v = CGPoint(x: CGFloat(a.0)*k,y: CGFloat(H)-CGFloat(a.1)*k); i == 0 ? p.move(to: v) : p.addLine(to: v) }; p.closeSubpath(); return p }
  let full = CGRect(x: 0,y: 0,width: W,height: H)
  for p in ps { c.saveGState(); if let (q,g) = p.fill { c.setFillColor(red: q.0/255,green: q.1/255,blue: q.2/255,alpha: 1); c.addPath(path(g)); c.fillPath() }
    if let k = p.keep { let m = CGMutablePath(); for q in k { m.addPath(path(q)) }; c.addPath(m); c.clip() }; for q in p.cut { let m = CGMutablePath(); m.addRect(full); m.addPath(path(q)); c.addPath(m); c.clip(using: .evenOdd) }; if !p.n.isEmpty { c.draw(img(p.n),in: full) }; c.restoreGState() }
  let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: R+"/"+f+".png") as CFURL,"public.png" as CFString,1,nil)!; CGImageDestinationAddImage(d,c.makeImage()!,nil); CGImageDestinationFinalize(d) }
// かぐや：披帛只留在衣服那一层，手跟着袖子
let sc: [[(Double,Double)]] = [[(560,185),(660,185),(706,196),(716,250),(712,292),(684,306),(662,326),(676,340),(724,366),(724,495),(560,495)],[(100,380),(520,380),(520,545),(100,545)],[(730,345),(905,340),(912,400),(905,440),(830,540),(800,620),(730,620)]]
let hd: [(Double,Double)] = [(600,150),(1100,150),(1100,400),(985,445),(925,445),(850,372),(795,380),(740,345),(600,345)]
out("浮世绘_辉夜/0_发",true,[P(n: "辉夜_发和披帛",cut: sc)])
out("浮世绘_辉夜/1_衣",true,[P(n: "辉夜_发和披帛",keep: Array(sc[1...])),P(n: "辉夜_衣"),P(n: "辉夜_头和手",cut: [hd])])
out("浮世绘_辉夜/2_头",true,[P(n: "辉夜_头和手",keep: [hd])])
// ヤチヨ：头单独一层，夹在里袖和袍子中间
let yh: [(Double,Double)] = [(240,40),(560,40),(560,400),(240,400)]
out("浮世绘_八千代/0_后发",false,[P(n: "八千代_后发")])
out("浮世绘_八千代/1_里袖",false,[P(n: "八千代_头里袖裙",cut: [yh])])
out("浮世绘_八千代/2_头",false,[P(n: "八千代_头里袖裙",keep: [yh])])
out("浮世绘_八千代/3_袍",false,[P(n: "八千代_袍")])
out("浮世绘_八千代/4_章鱼",false,[P(n: "八千代_章鱼")])
// 彩葉：尾巴单独一层（它在衣摆前面）；衣摆被尾巴挡住的地方用里子的灰补一截，尾巴摆开才不露洞
func t(_ x: Double,_ y: Double) -> (Double,Double) { ((832+x*0.8)*800/1664,(1150+y*0.8)*800/1664) }
let tail = [(166,80),(240,108),(288,140),(300,185),(318,215),(356,256),(400,286),(436,292),(500,312),(560,324),(596,340),(710,400),(790,490),(845,620),(840,760),(730,930),(640,965),(635,830),(590,720),(400,700),(300,670),(170,590),(118,480),(104,402),(140,280),(160,180)].map { t(Double($0.0),Double($0.1)) }
out("浮世绘_彩葉/0_后摆",false,[P(n: "",fill: ((146,137,140),[(150,60),(240,100),(300,170),(360,250),(440,290),(535,322),(520,350),(420,345),(330,310),(250,230),(130,170)].map { t(Double($0.0),Double($0.1)) })),P(n: "彩葉_后摆和尾",cut: [tail])])
out("浮世绘_彩葉/1_尾",false,[P(n: "彩葉_后摆和尾",keep: [tail])])
out("浮世绘_彩葉/2_身",false,[P(n: "彩葉_身")])
out("浮世绘_彩葉/3_琴",false,[P(n: "彩葉_琴")])
