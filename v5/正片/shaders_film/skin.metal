#include <metal_stdlib>
using namespace metal;
struct Quad { short x,y,z; uchar f,m; uchar r,g,b,e; uchar w,h; ushort p; };
// 每个格角跟着最多四根骨头走。用双四元数：扭着弯的时候不会塌、不会缩成糖纸
kernel void skin(uint i [[thread_position_in_grid]],device const Quad*Q [[buffer(0)]],device const uint2*W [[buffer(1)]],device packed_float3*O [[buffer(2)]],constant float4*B [[buffer(3)]],constant float4&k [[buffer(4)]]){
  Quad q=Q[as_type<uint>(k.x)+(i>>2)]; uint c=i&3,f=q.f&7; float e=(f&1)?0.:1.; float2 ab=float2(c==1||c==2,c>1); float3 p=float3(q.x,q.y,q.z); p+=f<2?float3(e,ab.x,ab.y):f<4?float3(ab.x,e,ab.y):float3(ab.y,ab.x,e); p*=k.y;
  uint2 w=W[i]; float4 r=0,d=0,r0=B[(w.x&255)*2]; for(int j=0;j<4;j++){ float v=float((w.y>>(8*j))&255)/255.; if(v<=0) continue; uint b=(w.x>>(8*j))&255; float4 a=B[b*2],t=B[b*2+1]; if(dot(a,r0)<0) v=-v; r+=a*v; d+=t*v; }
  float l=length(r); r/=l; d/=l; float3 u=p+2*cross(r.xyz,cross(r.xyz,p)+r.w*p); float3 t=2*(r.w*d.xyz-d.w*r.xyz+cross(r.xyz,d.xyz)); O[i]=packed_float3(u+t); }
