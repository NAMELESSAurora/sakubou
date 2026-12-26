import Foundation
import simd
// ───────── 镜头磨顺（第十三稿） ─────────
// 用户的标准：“减少镜头角度的微调感，要一次性顺滑”。哪一镜哪几帧来回小修正，就在外头把朝向磨成一个动作，存成 cam13/镜号_起帧.txt，
// 每行：帧 x y z 朝向xyz 上方xyz 视角。表里有的帧用表，表外还是原来的机位，两头严丝合缝。镜号 0 是画卷段（wfCam）。NOSM=1 关掉看原样
struct SmT { var a: Int, c: [Cam] }
nonisolated(unsafe) var smDir = "", smLib: [Int:[SmT]] = [:]
func smLoad(_ root: String) { guard ProcessInfo.processInfo.environment["NOSM"] == nil else { return }; smDir = root+"/cam13"; smLib = [:]; for n in ((try? FileManager.default.contentsOfDirectory(atPath: smDir)) ?? []).sorted() where n.hasSuffix(".txt") { guard let id = Int(n.split(separator: "_")[0]), let s = try? String(contentsOfFile: smDir+"/"+n,encoding: .utf8) else { continue }; let r = s.split(separator: "\n").map { $0.split(separator: " ").compactMap { Float($0) } }.filter { $0.count == 11 }; if r.count < 4 { continue }; smLib[id,default: []].append(SmT(a: Int(r[0][0]),c: r.map { Cam(p: V3($0[1],$0[2],$0[3]),f: V3($0[4],$0[5],$0[6]),u: V3($0[7],$0[8],$0[9]),fov: $0[10]) })) } }
/// t 是全片第几秒；表里没有就给 nil
func smCam(_ id: Int,_ t: Float) -> Cam? { guard let L = smLib[id] else { return nil }; let x = t*fps; for q in L { let y = x-Float(q.a); let n = q.c.count; if y < -0.02 || y > Float(n-1)+0.02 { continue }; let i = min(n-2,max(0,Int(y))); let u = simd_clamp(y-Float(i),0,1); let b = q.c[i], c = q.c[i+1], a = i > 0 ? q.c[i-1] : b, d = i+2 < n ? q.c[i+2] : c
    func h(_ a: V3,_ b: V3,_ c: V3,_ d: V3) -> V3 { let k0 = 2*b, k1 = u*(c-a); let k2 = u*u*(2*a-5*b+4*c-d), k3 = u*u*u*(3*(b-c)+d-a); return 0.5*(k0+k1+k2+k3) }
    let f = normalize(h(a.f,b.f,c.f,d.f)); let w = h(a.u,b.u,c.u,d.u); return Cam(p: h(a.p,b.p,c.p,d.p),f: f,u: normalize(w-f*dot(w,f)),fov: b.fov+(c.fov-b.fov)*u) }; return nil }
/// 各镜的机位外头再套一层
func smWrap() { for (i,q) in cut9.enumerated() { _ = i; guard smLib[q.0] != nil, let s = sb[q.0] else { continue }; let c0 = s.cam, a = (q.1*fps).rounded()/fps, id = q.0; sb[id]!.cam = { u in smCam(id,a+u) ?? c0(u) } } }
