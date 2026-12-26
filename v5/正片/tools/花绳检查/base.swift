import Foundation
import simd
typealias V2 = SIMD2<Float>; typealias V3 = SIMD3<Float>; typealias V4 = SIMD4<Float>; typealias M4 = simd_float4x4
let PI = Float.pi
func ss(_ a: Float,_ b: Float,_ x: Float) -> Float { let q = min(max((x-a)/(b-a),0),1); return q*q*(3-2*q) }
func mix(_ a: Float,_ b: Float,_ t: Float) -> Float { a+(b-a)*t }
func mix(_ a: V3,_ b: V3,_ t: Float) -> V3 { a+(b-a)*t }
