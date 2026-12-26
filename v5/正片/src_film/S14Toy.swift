import Foundation
import simd
// ───────── 第十三稿：移轴 ─────────
// 用户（2026-12-25）：“移轴的感觉要优化，做的更可爱，并且优化进入移轴的衔接，要做的丝滑精致。”
// 原来只按画面高低虚，立着的楼上半截和地面一起糊，像蒙了条纱；换一镜强弱就跳一下。
// 现在按真的微距镜头来：对焦在主体上，前面后面都化开，光斑是圆的；画面高低只再补一点点，而且过渡很宽。
// 清楚的那条跟着主体在画面里的位置走，不写死。k 从 0 到 1 是“变成小模型”的程度，跨镜头连着写。
/// p 主体中心；k 多像小模型；px 远处最虚几像素（按 1080 高算）；h 清楚那条的半宽；fd 对焦多远，不给就按主体
func toy(_ f: inout Fr,_ e: inout Env,_ p: V3,_ k: Float,_ px: Float = 15,_ h: Float = 0.13,_ w: Float = 0.44,fd: Float? = nil) { let c = f.cam; f.focus = max(0.2,fd ?? dot(p-c.p,normalize(c.f))); f.ap = apPx(max(0.06,px*k),f.focus,c.fov); let y = simd_clamp(0.5-0.5*proj(c,p).0.y,0.34,0.74); f.tilt = V4(y,h+0.25*(1-k),w,0.50*px*k); e.sat *= 1+0.10*k; e.bal *= mix(V3(1,1,1),V3(1.035,1.0,0.965),k); if nearDbg { hako(&f,y,h,0.5*px*k) } }
/// 一段一段接起来的强弱：给几个（秒, 强弱），中间缓入缓出，两头站住
func toyK(_ a: [(Float,Float)],_ u: Float) -> Float { if u <= a[0].0 { return a[0].1 }; for i in 1..<a.count where u < a[i].0 { let x = (u-a[i-1].0)/(a[i].0-a[i-1].0); return mix(a[i-1].1,a[i].1,s5(x)) }; return a[a.count-1].1 }
