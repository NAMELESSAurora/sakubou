import Foundation
import simd
/// 每一幕的外观：雾、天空、云、蒸汽、文字范围。颜色写成 0–255 的显示值，这里换成线性
struct Look { var hz: (Float, Float) = (0.0019, 200), hc = V3(90,41,95), hc2 = V3(28,48,94), sat: Float = 1.14, sh = V2(0.012,-0.042), hi = V2(0,0)
  var sky: [V3] = [V3(12,20,58),V3(30,42,104),V3(84,74,132),V3(206,120,118)]; var lake: Float = 0, lakeF: Float = 1, mist: Float = 0
  var lakeR: Float = 0.6; var ama: Float = 0  // 天の川的浓淡
  var clouds: [SIMD4<Float>] = [], cc: [V3] = [V3(255,180,190),V3(150,80,170),V3(50,34,100)]; var steam: [(SIMD4<Float>, V3)] = []
  var fogR: Float = 90; var rf = V3(0,0,0), rfK: Float = 0; var asD: Float = 1e6, asY: (Float, Float) = (-1e5, -1e4)
  func defs() -> [(String, String)] { func l(_ c: V3) -> V3 { V3(pow(c.x/255,2.2),pow(c.y/255,2.2),pow(c.z/255,2.2)) }; func f3(_ c: V3) -> String { "float3(\(c.x),\(c.y),\(c.z))" }; func f2(_ c: V2) -> String { "float2(\(c.x),\(c.y))" }; func f4(_ c: SIMD4<Float>) -> String { "float4(\(c.x),\(c.y),\(c.z),\(c.w))" }
    let cl = clouds.isEmpty ? [SIMD4<Float>(0,0,0,0)] : clouds, st = steam.isEmpty ? [(SIMD4<Float>(0,0,0,0),V3(0,0,0))] : steam
    let p = "constant float HSS=\(voxOn ? 2 : 3); constant float HZS=\(hz.0); constant float HZH=\(hz.1); constant float3 HZC=\(f3(l(hc))),HZC2=\(f3(l(hc2))); constant float HZSAT=\(sat); constant float2 HZSH=\(f2(sh)),HZHI=\(f2(hi)); constant float HZMONO=0,HZM=\(mist); constant int CLN=\(clouds.count); constant float4 CLP[\(cl.count)]={\(cl.map(f4).joined(separator: ","))}; constant float3 CLA=\(f3(l(cc[0]))),CLB=\(f3(l(cc[1]))),CLC=\(f3(l(cc[2]))); constant int STN=\(steam.count); constant float4 STP[\(st.count)]={\(st.map { f4($0.0) }.joined(separator: ","))}; constant float3 STC[\(st.count)]={\(st.map { f3(l($0.1)) }.joined(separator: ","))}; constant float ASD=\(asD),ASY0=\(asY.0),ASY1=\(asY.1);"
    let k = ["SKZ","SKM","SKL","SKG"]; let q = "constant float3 " + (0..<4).map { "\(k[$0])=\(f3(sky[$0]))" }.joined(separator: ",") + "; constant float LKW=\(lake),LKF=\(lakeF),LKR=\(lakeR); constant int HPT=\(hq ? 2 : 1); constant float AMA=\(ama); constant float FOGR=\(fogR); constant float3 RFC=\(f3(l(rf))); constant float RFK=\(rfK); constant int VXL=\(voxOn && hq ? 1 : 0);"
    return [("LOOK", p), ("SKY", q)] } }
let neonK: [String: V3] = ["mag": V3(1.0,0.045,0.30), "cy": V3(0.02,0.74,1.0), "amb": V3(1.0,0.36,0.08), "vio": V3(0.44,0.08,1.0), "red": V3(1.0,0.07,0.04), "grn": V3(0.04,1.0,0.45), "wht": V3(0.86,0.93,1.0)]
