import Foundation
import simd
extension Chibi {
  /// 彩葉：外形和颜色全用底模的，这里只拆件。材质号（只拿来拆件）：0–2 发 3 发里 4 5 狐耳狐尾 6 奶白毛 7 8 皮肤 9 红菱和眼影 10 11 兜帽和里袖 12 13 藏青 14 15 青 16 17 黑革 18 银扣 19 白纹 20 灰纱褶
  static func iroha(_ N: String = "ir") -> Rig { let G = TexFig(dir+"ir.cvt",329*0.425); func sn(_ x: Float,_ y: Float,_ z: Float) -> V3 { G.sn(x,y,z) }
    let R = Rig(yR: 50,neck: sn(0,80,3),sh: sn(13.5,71,2),el: sn(25.5,64.4,2),wr: sn(38,57.5,2),hip: sn(8,31,3.6),kn: sn(8,17,3.5),an: sn(7.4,6.5,3.5),wst: sn(0,51.5,0).y,zC: sn(0,0,5).z,hb: sn(18,92,-6),tex: true,skin: 7,hm: [7,8],hz: -6)
    /// 身子的横截面，外面的是袖子和绕在上臂上的皮带
    let PA: [(Float,Float)] = [(30,24.0),(34,21.4),(38,19.6),(42,18.2),(46,17.0),(50,14.9),(54,14.1),(60,14.1),(66,14.5),(70,14.0),(74,13.0),(78,10.5),(82,8.5)], PB: [(Float,Float)] = [(30,16.8),(38,14.8),(46,13.2),(52,12.2),(60,12.0),(66,11.0),(72,9.4),(78,8.2)]
    func out(_ u: V3) -> Bool { let x = u.x/k1(PA,u.y), z = (u.z-5.5)/k1(PB,u.y); return x*x+z*z > 1 }
    let hair = G.grow({ u,a in a <= 2 && u.y > 122 && abs(u.x) < 14 }) { u,a in a <= 3 && u.y > 75.5 && !(u.y < 82 && abs(u.x) < 16 && u.z > -7 && u.z < 13) }
    let top = G.grow({ u,a in a <= 2 && u.y > 122 && abs(u.x) < 14 }) { u,a in a <= 3 && u.y > 88 }
    let tl = G.grow({ u,a in (a == 4 || a == 5) && u.y > 26 && u.y < 34 && u.z < -13 }) { u,a in (4...8).contains(a) && u.y < 56 && u.z < -6.4 }
    func arm(_ u: V3,_ a: Int) -> Bool { if a <= 3 || u.y < 30.5 || u.y > 81 || abs(u.x) < 9 || u.z < -9 || u.z > 14 { return false }; if (a == 10 || a == 11) && abs(u.x) < 19 && u.y > 66 { return false }; if u.y < 50 && a == 20 { return false }; return out(u) }
    let lg = G.grow({ u,a in u.y > 3 && u.y < 5 && abs(u.x) > 5 && abs(u.x) < 10 && u.z > 1 && u.z < 7 }) { u,_ in let x = abs(u.x)-(7.5+0.03*u.y), z = u.z-3.6; return u.y < 33 && (u.y < 8 ? abs(u.x) < 14 && u.z > -5 && u.z < 17 : x*x+z*z < (6.2+0.03*u.y)*(6.2+0.03*u.y)) }
    let nv = V3(0.172,0.166,0.335), blk = V3(0.140,0.135,0.155)
    // 袖子、尾巴、头发底下原来看不见的格子，颜色按衣服补；腿的上半截补成黑袜
    G.inner { k,u,a in if lg[k] { return u.y > 14 ? blk : nil }; if hair[k] || tl[k] || u.y > 79 || (a == 7 || a == 8) && u.y > 73 { return nil }; if u.y > 51 && u.y < 62 && !out(u) { return blk }; return out(u) || u.y < 40 ? ([4,5,6,7,8].contains(a) ? nv : nil) : nv }
    G.each { k,_,_,a in if a <= 2 || a == 12 || a == 13 { G.c[k] = rgb8(G.col(k)*V3(1.0,1.09,0.80))|1<<24 } } // 渲染器会把暗紫、暗蓝推艳，压回底模看上去的样子
    if N == "il" { G.rg = R; liveIr(G,N) }
    G.cut(N+"_tl",tl0(sn(1,48,-6.4)),{ k,_,_ in tl[k] }); if N == "il" { have.remove("il_tl"); skP["il_tl"] = nil }
    lids(G,N,R,(4.2,19.6,92.2,105.6),(4.6,85.0,89.8),top,V3(0.25,0.10,0.10),V3(0.76,0.13,0.17),V3(0.45,0.20,0.20))
    G.cut(N+"_hd",R.neck,{ k,u,a in hair[k] && G.m[k] > 0 || u.y >= 80 && !(u.y < 88 && (10...13).contains(a) && u.z < 9) },{ _,u,a in (a == 7 || a == 8) && u.y > 77 && u.y < 80 && abs(u.x) < 6 })
    limbs(G,N,R,lg,arm,0.6); if N == "il" { liveBody(N,R,12.5); return R }; G.cut(N+"_sk",V3(0,R.wst,R.zC),{ _,u,_ in u.y < R.wst },nil,last: true); G.cut(N+"_bd",V3(0,R.wst,R.zC),{ _,_,_ in true },nil,last: true); return R }
  static func tl0(_ p: V3) -> V3 { tail = p; return p }
}
