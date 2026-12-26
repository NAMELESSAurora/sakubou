import Foundation
import Metal
import MetalKit
import simd
import ImageIO
import UniformTypeIdentifiers
// 模型检查：glbview 模型.glb 输出.jpg [格宽] [--clay] [--view 方位,仰角,距离,x,y,z]…
// 默认六格：正、右前上、左、背、俯、正面近景。上一行贴图，下一行素模，方便分开看形体和颜色
typealias V3 = SIMD3<Float>
setvbuf(stdout, nil, _IONBF, 0)
var args = Array(CommandLine.arguments.dropFirst()); var clayOnly = false; var custom: [[Float]] = []
if let i = args.firstIndex(of: "--clay") { clayOnly = true; args.remove(at: i) }
while let i = args.firstIndex(of: "--view") { custom.append(args[i+1].split(separator: ",").map { Float($0)! }); args.removeSubrange(i...i+1) }
let path = args[0], out = args[1], cw = args.count > 2 ? Int(args[2])! : 480
let d = try! Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
func u32(_ o: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
guard u32(0) == 0x46546C67 else { print("不是 GLB"); exit(1) }
let jl = u32(12), J = try! JSONSerialization.jsonObject(with: d.subdata(in: 20..<(20+jl))) as! [String: Any], B = 20+jl+8
let acc = J["accessors"] as? [[String: Any]] ?? [], bv = J["bufferViews"] as? [[String: Any]] ?? [], ms = J["meshes"] as? [[String: Any]] ?? [], mats = J["materials"] as? [[String: Any]] ?? [], texs = J["textures"] as? [[String: Any]] ?? [], imgs = J["images"] as? [[String: Any]] ?? []
print("必需扩展", J["extensionsRequired"] ?? "无", "网格", ms.count, "材质", mats.count, "图", imgs.count)
let dev = MTLCreateSystemDefaultDevice()!, q = dev.makeCommandQueue()!
func view(_ a: Int) -> (Int,Int,Int,Int) { let A = acc[a], v = bv[A["bufferView"] as! Int]; let ct = A["componentType"] as! Int; let nc = ["SCALAR": 1,"VEC2": 2,"VEC3": 3,"VEC4": 4][A["type"] as! String]!; let cs = [5121: 1,5123: 2,5125: 4,5126: 4][ct]!; return (B+(v["byteOffset"] as? Int ?? 0)+(A["byteOffset"] as? Int ?? 0), v["byteStride"] as? Int ?? nc*cs, A["count"] as! Int, ct) }
struct Prim { var p, n, uv, ix: MTLBuffer; var count: Int; var tex: Int }
var prims: [Prim] = [], lo = V3(repeating: 1e9), hi = V3(repeating: -1e9), nt = 0, nv = 0
func pack(_ a: Int?, _ c: Int, _ n: Int) -> MTLBuffer { let b = dev.makeBuffer(length: max(n*c*4,16), options: .storageModeShared)!; guard let a = a else { memset(b.contents(),0,b.length); return b }; let (o,s,k,_) = view(a); let dst = b.contents().assumingMemoryBound(to: Float.self); d.withUnsafeBytes { r in if s == c*4 { memcpy(dst,r.baseAddress!+o,k*s) } else { for i in 0..<k { memcpy(dst+i*c,r.baseAddress!+o+i*s,c*4) } } }; return b }
for m in ms { for pr in m["primitives"] as? [[String: Any]] ?? [] { let at = pr["attributes"] as! [String: Int]; guard let pa = at["POSITION"], let ia = pr["indices"] as? Int else { continue }; let n = view(pa).2; let pb = pack(pa,3,n); let f = pb.contents().assumingMemoryBound(to: Float.self); for i in 0..<n { let v = V3(f[i*3],f[i*3+1],f[i*3+2]); lo = min(lo,v); hi = max(hi,v) }
  let (o,s,k,ct) = view(ia); let ib = dev.makeBuffer(length: k*4, options: .storageModeShared)!; let I = ib.contents().assumingMemoryBound(to: UInt32.self); d.withUnsafeBytes { r in if ct == 5125 && s == 4 { memcpy(I,r.baseAddress!+o,k*4) } else { for i in 0..<k { I[i] = ct == 5123 ? UInt32(r.loadUnaligned(fromByteOffset: o+i*s, as: UInt16.self)) : r.loadUnaligned(fromByteOffset: o+i*s, as: UInt32.self) } } }
  var ti = -1; if let mi = pr["material"] as? Int, let pbr = mats[mi]["pbrMetallicRoughness"] as? [String: Any], let bt = pbr["baseColorTexture"] as? [String: Any], let x = bt["index"] as? Int { ti = texs[x]["source"] as? Int ?? ((texs[x]["extensions"] as? [String: Any])?.values.compactMap { ($0 as? [String: Any])?["source"] as? Int }.first ?? -1) }
  prims.append(Prim(p: pb,n: pack(at["NORMAL"],3,n),uv: pack(at["TEXCOORD_0"],2,n),ix: ib,count: k,tex: ti)); nt += k/3; nv += n } }
print("三角", nt, "顶点", nv, "尺寸", hi-lo, "文件", d.count/1_000_000, "MB")
let loader = MTKTextureLoader(device: dev); var tx: [Int: MTLTexture] = [:]
for (i,im) in imgs.enumerated() { guard let b = im["bufferView"] as? Int else { continue }; let v = bv[b]; let o = B+(v["byteOffset"] as? Int ?? 0); let data = d.subdata(in: o..<(o+(v["byteLength"] as! Int))); if let s = CGImageSourceCreateWithData(data as CFData,nil), let p = CGImageSourceCopyPropertiesAtIndex(s,0,nil) as? [CFString: Any] { print("图",i,p[kCGImagePropertyPixelWidth] ?? 0,"×",p[kCGImagePropertyPixelHeight] ?? 0,data.count/1_000_000,"MB",im["mimeType"] ?? "") }
  if prims.contains(where: { $0.tex == i }) { tx[i] = try? loader.newTexture(data: data, options: [.SRGB: true, .generateMipmaps: true, .textureUsage: MTLTextureUsage.shaderRead.rawValue]) } }
let src = """
#include <metal_stdlib>
using namespace metal;
struct U { float4x4 vp; float4 eye; float4 k; };
struct O { float4 p [[position]]; float3 w; float3 n; float2 uv; };
vertex O vs(uint i [[vertex_id]], constant packed_float3* P [[buffer(0)]], constant packed_float3* N [[buffer(1)]], constant packed_float2* T [[buffer(2)]], constant U& u [[buffer(3)]]) { O o; o.w=P[i]; o.n=N[i]; o.uv=T[i]; o.p=u.vp*float4(o.w,1); return o; }
fragment float4 fs(O i [[stage_in]], constant U& u [[buffer(3)]], texture2d<float> t [[texture(0)]]) { constexpr sampler s(filter::linear,mip_filter::linear,address::repeat,max_anisotropy(8)); float3 g=normalize(cross(dfdx(i.w),dfdy(i.w))); float3 v=normalize(u.eye.xyz-i.w); if(dot(g,v)<0) g=-g; float3 n=length(i.n)>.1?normalize(i.n):g; if(dot(n,v)<-0.2) n=-n; float3 c=u.k.x>.5?float3(.62):t.sample(s,i.uv).rgb; float3 l=normalize(float3(.55,.8,.6)); float d=max(dot(n,l),0.0); float a=.38+.22*n.y; float3 L=float3(1.05,1.0,.92)*d*1.05+float3(.7,.8,1.0)*a; float r=pow(1-max(dot(n,v),0.0),4.0)*.12; return float4(c*L+r,1); }
"""
let lib = try! dev.makeLibrary(source: src, options: nil); let pd = MTLRenderPipelineDescriptor(); pd.vertexFunction = lib.makeFunction(name: "vs"); pd.fragmentFunction = lib.makeFunction(name: "fs"); pd.colorAttachments[0].pixelFormat = .bgra8Unorm_srgb; pd.depthAttachmentPixelFormat = .depth32Float; pd.rasterSampleCount = 4
let ps = try! dev.makeRenderPipelineState(descriptor: pd); let dd = MTLDepthStencilDescriptor(); dd.depthCompareFunction = .less; dd.isDepthWriteEnabled = true; let ds = dev.makeDepthStencilState(descriptor: dd)!
let white: MTLTexture = { let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 1, height: 1, mipmapped: false); let x = dev.makeTexture(descriptor: t)!; var p: [UInt8] = [200,200,200,255]; x.replace(region: MTLRegionMake2D(0,0,1,1), mipmapLevel: 0, withBytes: &p, bytesPerRow: 4); return x }()
func mk(_ f: MTLPixelFormat, _ s: Int) -> MTLTexture { let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: f, width: cw, height: cw, mipmapped: false); t.usage = .renderTarget; if s > 1 { t.textureType = .type2DMultisample; t.sampleCount = s; t.storageMode = .private } else { t.storageMode = .shared }; return dev.makeTexture(descriptor: t)! }
let cM = mk(.bgra8Unorm_srgb,4), dM = mk(.depth32Float,4), res = mk(.bgra8Unorm_srgb,1); struct U { var vp: simd_float4x4; var eye: SIMD4<Float>; var k: SIMD4<Float> }
let ce = (lo+hi)/2, R = simd_length(hi-lo)/2
func shot(_ az: Float, _ el: Float, _ dist: Float, _ off: V3, _ clay: Bool) -> CGImage { let a = az * .pi/180, e = el * .pi/180; let dir = V3(sin(a)*cos(e),sin(e),cos(a)*cos(e)); let tgt = ce+off*(hi-lo)/2; let eye = tgt+dir*R*dist; let z = dir, x = simd_normalize(simd_cross(abs(el) > 89 ? V3(0,0,-1) : V3(0,1,0),z)), y = simd_cross(z,x)
  let V = simd_float4x4(columns: (SIMD4(x.x,y.x,z.x,0),SIMD4(x.y,y.y,z.y,0),SIMD4(x.z,y.z,z.z,0),SIMD4(-simd_dot(x,eye),-simd_dot(y,eye),-simd_dot(z,eye),1))); let f: Float = 1/tan(14 * .pi/180), n = R*0.05, fa = R*20; let P = simd_float4x4(columns: (SIMD4(f,0,0,0),SIMD4(0,f,0,0),SIMD4(0,0,fa/(n-fa),-1),SIMD4(0,0,n*fa/(n-fa),0)))
  var u = U(vp: P*V, eye: SIMD4(eye,1), k: SIMD4(clay ? 1 : 0,0,0,0)); let cb = q.makeCommandBuffer()!; let rp = MTLRenderPassDescriptor(); rp.colorAttachments[0].texture = cM; rp.colorAttachments[0].resolveTexture = res; rp.colorAttachments[0].loadAction = .clear; rp.colorAttachments[0].storeAction = .multisampleResolve; rp.colorAttachments[0].clearColor = MTLClearColor(red: 0.16, green: 0.17, blue: 0.2, alpha: 1); rp.depthAttachment.texture = dM; rp.depthAttachment.loadAction = .clear; rp.depthAttachment.clearDepth = 1; rp.depthAttachment.storeAction = .dontCare
  let en = cb.makeRenderCommandEncoder(descriptor: rp)!; en.setRenderPipelineState(ps); en.setDepthStencilState(ds); en.setVertexBytes(&u,length: MemoryLayout<U>.stride,index: 3); en.setFragmentBytes(&u,length: MemoryLayout<U>.stride,index: 3); for p in prims { en.setVertexBuffer(p.p,offset: 0,index: 0); en.setVertexBuffer(p.n,offset: 0,index: 1); en.setVertexBuffer(p.uv,offset: 0,index: 2); en.setFragmentTexture(tx[p.tex] ?? white,index: 0); en.drawIndexedPrimitives(type: .triangle,indexCount: p.count,indexType: .uint32,indexBuffer: p.ix,indexBufferOffset: 0) }; en.endEncoding(); cb.commit(); cb.waitUntilCompleted()
  var px = [UInt8](repeating: 0, count: cw*cw*4); res.getBytes(&px, bytesPerRow: cw*4, from: MTLRegionMake2D(0,0,cw,cw), mipmapLevel: 0); let c = CGContext(data: &px, width: cw, height: cw, bitsPerComponent: 8, bytesPerRow: cw*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue|CGBitmapInfo.byteOrder32Little.rawValue)!; return c.makeImage()! }
var vs: [[Float]] = custom.isEmpty ? [[0,4,4.3,0,0,0],[35,22,4.4,0,0,0],[-90,4,4.3,0,0,0],[180,8,4.4,0,0,0],[20,8,1.5,0,0.25,0],[-35,10,1.3,0,-0.45,0.2]] : custom
var tiles: [CGImage] = []; if !clayOnly { for v in vs { tiles.append(shot(v[0],v[1],v[2],V3(v[3],v[4],v[5]),false)) } }; for v in vs { tiles.append(shot(v[0],v[1],v[2],V3(v[3],v[4],v[5]),true)) }
let cols = vs.count, rows = tiles.count/cols; let C = CGContext(data: nil, width: cols*cw, height: rows*cw, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!; for (i,t) in tiles.enumerated() { C.draw(t, in: CGRect(x: (i%cols)*cw, y: (rows-1-i/cols)*cw, width: cw, height: cw)) }
let de = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!; CGImageDestinationAddImage(de, C.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary); CGImageDestinationFinalize(de); print("好了", out)
