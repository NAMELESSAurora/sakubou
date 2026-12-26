import Foundation
import simd
typealias I2 = SIMD2<Int>
extension Chibi {
  /// かぐや：外形和颜色全用底模的，这里只拆件。材质号（只拿来拆件）：0 发 1 发里黄 2 兔耳里 3 皮肤 4 和服和鞋 5 黄绿边 6 腰带 7 腰带边 8 红绳 9 蝶纹 10 发珠 11 袜 13 鞋上兔脸 14/15 月饰
  static func kaguya(_ N: String = "kg") -> Rig { let G = TexFig(dir+"kg.cvt",136); func sn(_ x: Float,_ y: Float,_ z: Float) -> V3 { G.sn(x,y,z) }
    let R = Rig(yR: 50,neck: sn(0,86,4),sh: sn(13,80,5),el: sn(24.5,69.5,6.5),wr: sn(33.5,60.5,7.5),hip: sn(6,46,6),kn: sn(6,27,6),an: sn(6,9,7),wst: sn(0,60,0).y,zC: sn(0,0,5).z,hb: sn(18,92,-6),lk: sn(14,86,14),tex: true)
    let hs: Set<Int> = [0,1,2,10,14,15], red = N == "kr" ? V3(0.88,0.78,0.86) : V3(0.84,0.16,0.13), obi = N == "kr" ? V3(0.46,0.20,0.36) : V3(0.36,0.08,0.13)
    G.remap { u,a in (a == 7 || a == 8) && abs(u.x) > 17.2 ? 2 : a } // 兔耳里子和腰带边颜色相近
    let top = G.grow({ u,a in a == 0 && u.y > 118 }) { u,a in a == 0 && !(abs(u.x) < 15.5 && u.y > 85.6 && u.y < 110.2 && u.z > 8) } /* 鼻梁和眼角有一片皮肤被底模标成了发色，不算头发，不然闭眼合嘴时换不掉 */ // 连着头顶的头发；眼睛里和头发同色的格子连不上，不会混进来
    let lk = G.grow({ u,a in a == 0 && (u.y > 83 && u.y < 85 && u.z >= 10 && u.z < 20 || u.z >= 15 && u.y > 43 && u.y < 86 && abs(u.x) > 7) }) { u,a in a == 0 && u.y < 86 && u.y > 36 && abs(u.x) < 22 && u.z >= 8+max(0,82-u.y)*0.16 }
    let bk = G.grow({ u,a in hs.contains(a) && u.z < -12 && u.y < 86 }) { u,a in u.y < 86 && (hs.contains(a) && !(abs(u.x) < 21 && u.z > 5) || (a == 3 && u.z < -6)) }
    let lg = G.grow({ u,a in u.y > 9.5 && u.y < 11 && a != 10 && abs(u.x) < 13 && u.z > 0 && u.z < 13 }) { u,_ in u.y < 47 && abs(u.x) < 18 && u.z > -5 && (u.y < 13 ? u.z < 30 : u.z < 18 && (u.z-6)*(u.z-6)/150+u.x*u.x/330 < 1) }
    /// 身子的横截面：前后不一样厚的椭圆。外面的是袖子
    let PA: [(Float,Float)] = [(43,22.6),(46,21.7),(51,19.6),(57,18.3),(64,17.0),(70,16.6),(76,13.9),(90,13)], PB: [(Float,Float)] = [(46,17.4),(51,16.4),(57,13.4),(64,12.5),(76,11.2)]
    func out(_ u: V3) -> Bool { let x = u.x/k1(PA,u.y), z = (u.z-9)/(u.z > 9 ? 16.4 : k1(PB,u.y)); return x*x+z*z > 1 }
    // 头发、袖子底下原来看不见的格子，颜色按衣服补
    G.inner { k,u,a in bk[k] || lk[k] || a == 3 && !(abs(u.x) < 19 && u.z > 3 && u.y < 74) || u.y > 86 || u.y < 36 || a == 5 ? nil : !out(u) && u.y > 60.9 && u.y < 73.5 ? (u.y > 60.9 && u.y < 72.4 && a == 7 || !(6...9).contains(a) ? obi : nil) : a == 4 ? nil : red }
    G.each { k,_,u,a in if [0,1,2,3,7,15].contains(a) && !lk[k] && !bk[k] && u.y > 60.9 && u.y < 72.4 && abs(u.x) < 17 && u.z > 2 { G.c[k] = rgb8(obi)|1<<24 } } // 垂发压着的腰带，贴图上渗了发色
    let rb: (V3) -> Bool = { $0.x-$0.y > 0.26 || $0.y-$0.x > 0.02 }; G.bleed({ k,u,_ in lk[k] && u.y < 62 },rb)
    if N == "kr" { robe(G) { k in lk[k] || bk[k] || lg[k] } }; let up = N == "kl"; if up { liveKg(G,N,R,bk,lk,top) }
    for i in 0..<2 { let s: Float = i == 0 ? 1 : -1, w = i == 0 ? "l" : "r"; func mi(_ v: V3) -> V3 { V3(v.x*s,v.y,v.z) }
      G.cut(N+"_lk"+w,mi(R.lk),{ k,u,_ in lk[k] && u.x*s > 0 },{ k,u,a in a == 0 && u.x*s > 8 && u.x*s < 22 && u.y >= 86 && u.y < 92 && u.z > 8 && G.d[k] > 0 },isl: 1000)
      if !up { G.cut(N+"_bk"+w,mi(R.hb),{ k,u,_ in bk[k] && !lk[k] && u.x*s > 0 },{ k,u,a in hs.contains(a) && u.x*s > 0 && u.y >= 86 && u.y < 93 && u.z < 6 && G.d[k] > 0 }) } }
    G.each { k,_,u,_ in if lk[k] && u.y < 84 { G.c[k] = rgb8(u.y > 60.9 && u.y < 72.4 ? obi : red)|1<<24 } } // 垂发切走后剩的零碎粘在衣服上，染回布色
    lids(G,N,R,(4.0,19.2,98.6,111.6),(5.8,89.6,98.5),top,V3(0.40,0.07,0.11),V3(0.78,0.13,0.17),V3(0.45,0.12,0.14),clean: true)
    G.cut(N+"_hd",R.neck,{ _,u,a in u.y >= 86 && !(u.y < 90 && (a == 4 || a == 5)) })
    limbs(G,N,R,lg) { u,a in u.y > 47 && u.y < 88 && u.z > -2 && u.z < 16.5 && abs(u.x) > 9 && out(u) || (a == 5 && abs(u.x) > 15 && u.y > 45 && u.y < 62 && u.z > -2 && u.z < 16.5) }
    if N == "kl" { liveBody(N,R,17.5); return R }
    G.cut(N+"_sk",V3(0,R.wst,R.zC),{ _,u,_ in u.y < R.wst },nil,last: true); G.cut(N+"_bd",V3(0,R.wst,R.zC),{ _,_,_ in true },nil,last: true); return R }
}
extension Chibi {
  /// 只染脖子以下：眼妆和虹膜里有跟和服、衣边同类的颜色，染到就没神了
  /// 羽衣：红衣褪成白和藕粉，四角星纹，薄荷绿的边，腰带退成绛紫
  static func robe(_ G: TexFig,_ hair: (Int) -> Bool) { G.each { k,_,u,a0 in var a = a0; if !(4...5).contains(a) && !((6...9).contains(a) && u.y > 58), u.y > 14, u.y < 84, abs(u.x) < 21, u.z > 2, !hair(k) { a = u.y > 60.9 && u.y < 72.4 ? 6 : 4 } /* 垂发压过的布上渗了发色 */; if u.y < (a == 5 ? 9 : 14) || u.y >= 90 { return }; let y = u.y; if a == 5, !(y > 59 && y < 74 && abs(u.x) < 13 && u.z > 8) { G.c[k] = rgb8(V3(0.42,0.78,0.66))|1<<24; return }; if (5...9).contains(a) && y > 58 && y < 76 { G.c[k] = rgb8(V3(0.46,0.20,0.36))|1<<24; return }; if a != 4 { return }
      let g: Float = 13; let row = floor(y/g); let qx = u.x/g+0.5*(row.truncatingRemainder(dividingBy: 2)); let dx = abs(qx-floor(qx)-0.5)*g, dy = abs(y/g-row-0.5)*g; let star = pow(dx/4.6,0.62)+pow(dy/4.6,0.62) < 1; let top = ss(70,86,y); var c = mix(V3(0.86,0.80,0.88),V3(0.90,0.58,0.68),ss(40,18,y)*0.75+top*0.55); if star { c = V3(0.98,0.98,1.0) }; G.c[k] = rgb8(c*(0.94+0.08*vn3(u*0.6)))|1<<24 } }
}
