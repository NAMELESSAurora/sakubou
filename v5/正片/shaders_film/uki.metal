
// ───────── 浮世绘：套色版（接在 tra.metal 后面一起编）。每一版一张距离场，单位和画面一样，形里为正 ─────────
static float ukS(texture2d_array<float> T, float2 p, int s) { constexpr sampler S(coord::normalized,filter::linear,mip_filter::linear,address::clamp_to_edge); return T.sample(S,float2(p.x/40.+.5,.5-p.y/22.5),uint(s)).r; }
static float ukSl(texture2d_array<float> T, float2 p, int s, float l) { constexpr sampler S(coord::normalized,filter::linear,mip_filter::linear,address::clamp_to_edge); return T.sample(S,float2(p.x/40.+.5,.5-p.y/22.5),uint(s),level(l)).r; }
// 木版的崩口：大多数地方是利的，隔一段缺一小块；还有一点极细的毛
static float ukChip(float2 p, float s) { float a = vn(p*float2(2.3,3.7)+s*11.), b = vn(p*float2(9.1,13.)+s*5.); return -.080*smoothstep(.74,.92,a)*smoothstep(.50,.85,b)+.016*(vn(p*19.+s)-.5); }
// 淡淡的木纹：顺着横里走，绕过几个节子
static float ukWood(float2 p, float s, float px) { float2 q = p*float2(.16,1.)+float2(s*7.3,s*3.1); float w = vn(q*float2(1.,.55))*2.6+vn(q*float2(2.3,.21))*3.4; float g = .5+.5*sin((p.y*2.1+w*2.7)*3.1); float fine_ = vn(float2(p.x*.7+s*3,p.y*17.)); return (g*.24+fine_*.76-.5)*smoothstep(.10,.03,px); }
static float3 ukL(float3 T, float3 ink, float c, float d) { return T*mix(float3(1),pow(ink,float3(max(d,0.))),saturate(c)); } // c 有没有墨，d 墨有多浓：淡的地方是透的，不是灰的
static int ukI(texture2d_array<float> T, int g, int s) { return int(T.read(uint2(s,g),0,0).r+(T.read(uint2(s,g),0,0).r < 0 ? -.5 : .5)); } // 目录：第 g 层第 s 块版在第几张
constant float3 ukPap = float3(.91,.83,.71); // 盖上去的东西，纸白要和底下照亮的纸一样亮
constant float ukR = 21.6; // 站在这么远的地方看，前后层正好对成一张画
constant float ukZ[15] = {-10.,-8.6,-7.6,-6.4,-5.6,-4.4,-3.6,-2.8,-2.1,-1.8,-1.5,-1.3,-.9,-.45,0.};
/// 每一层自己怎么动（返回这一点挪了多少）。都是慢的、连着的：浪往前卷，水纹走，霞横移，天衣起伏，竹子让风
static float2 ukD(int g, float2 a, float t, texture2d_array<float> T) { float e = t-17.2, on = smoothstep(0.,1.6,e);
  if (g == 1) return float2(.26*(t-19.),0);
  if (g == 3) { float v = smoothstep(-1.5,-9.,a.y); return on*float2((.10+.34*v)*sin(t*1.05+a.y*1.35),(.012+.035*v)*sin(a.x*1.1-t*1.9+a.y)); }
  if (g == 4) return float2(.34*(t-19.)*cos(a.y*.75+.3),0);
  if (g == 5) { float h = smoothstep(-4.4,.5,a.y); return on*float2(.10*h*sin(t*1.35+a.y*.5),.025*h*sin(t*1.9+a.x*1.3)); }
  if (g == 7) return float2(.42*(t-19.),.07*sin(t*1.7+a.x*.35)*on);
  if (g >= 8 && g <= 10) { float k = clamp(e/4.4,0.,1.); k = k*k*(3-2*k)*.65+k*.35; float w = smoothstep(-10.,2.2,a.y+.12*a.x); float th = -.135*k*w; float2 c = float2(-9.5,-7.5), q = a-c; float cs = cos(-th), sn = sin(-th); float2 b = float2(q.x*cs-q.y*sn,q.x*sn+q.y*cs)+c; float2 d = a-b; d += on*w*float2(.045*sin(a.y*1.25-t*2.1),.060*sin(a.x*.95-t*2.3+a.y*.5));
    if (g >= 9) d += on*.030*float2(sin(a.y*2.7+t*2.6),sin(a.x*2.5-t*2.9)); if (g == 10) d += float2(.30*(t-19.),.42*sin((t-17.6)*.95)); return d; }
  if (g == 12) { float u = ukS(T,a,ukI(T,15,14)); return on*float2(.10,.25)*sin(u*19.-t*3.1)*sqrt(max(0.,sin(3.14159*clamp(u,0.,1.)))); }
  if (g == 11 || g == 13) { float h = clamp((a.y+8.8)/18.8,0.,1.); float gu = 1+.6*smoothstep(19.6,20.4,t); float x = pow(h,1.6)*(.30*sin(t*1.55+a.x*.22+(g == 11 ? 1.3 : 0.))+.09*sin(t*3.1+a.x*.5)); return on*gu*(g == 11 ? .6 : 1.)*float2(x-.10*h*h,.030*h*sin(t*4.2+a.x*1.9+a.y*1.1)); }
  return float2(0); }
constant float3 ukSumi = float3(.030,.030,.034), ukUsu = float3(.34,.34,.35), ukAi = float3(.028,.070,.160), ukDeep = float3(.42,.40,.33), ukAsa = float3(.24,.53,.62), ukOdo = float3(.80,.50,.155), ukMomo = float3(.87,.45,.41), ukShu = float3(.50,.125,.060);
fragment float4 ftM(VO o [[stage_in]],constant U&u [[buffer(2)]],texture2d<float> Z [[texture(2)]],texture2d_array<float> T [[texture(3)]]) {
  int kd = int(o.par.x+.5); float v = seen(o,u,Z,kd); if (v <= 0) discard_fragment(); int md = int(o.par.z+.5); float2 p = o.lp.xy; float px = max(1e-4,.55*length(fwidth(p))); float3 M = float3(1);
  if (md == 0) { // 纸：楮皮纤维、帘纹、画框外一圈压痕
    float fb = 0; for (int k = 0; k < 3; k++) { float a = .5+k*1.25; float2 q = float2(p.x*cos(a)+p.y*sin(a),p.y*cos(a)-p.x*sin(a)); q += float2(vn(q*.9+k*9.),vn(q*.9+k*5.+3))*1.1; float r = abs(vn(q*float2(.55,3.1)+k*17.)-.5); float br = smoothstep(.60,.78,vn(q*float2(.8,1.7)+k*4.)); fb += smoothstep(.030,.0,r)*br; } float far_ = smoothstep(.12,.03,px);
    M *= 1-.050*fb*far_; M *= 1+.028*(fbm(p*1.7)-.5)+.05*(fbm(p*.13+4)-.5); M *= 1-.012*(.5+.5*sin(p.y*21.))*smoothstep(.05,.015,px); if (px < .02) M *= 1+.05*(vn(p*41.)-.5)*smoothstep(.02,.006,px);
    float2 b = abs(p)-float2(19.3,10.6); float d = max(b.x,b.y); M *= 1-.06*exp(-abs(d-.05)/.07); return float4(M,1); }
  // 一张画：从最远的天到最近的土，一层一层盖上来。每层先把后面挡住（回到纸色），再印自己的色，最后印墨线
  float open = o.ext.x, rb = o.ext.y, dark = o.ext.w, t = u.t.x; float3 cam = u.cam.xyz; float inside = min(18.66-abs(p.x),9.96-abs(p.y)); float fr = smoothstep(-px,px,inside); int iA = ukI(T,15,13);
  if (fr > .001) for (int g = 0; g < 15; g++) { float zi = ukZ[g]*open*(g == 12 ? rb : 1.); float sc = (cam.z-zi)/cam.z*ukR/(ukR-zi); float2 a = (cam.xy+(p-cam.xy)*(cam.z-zi)/cam.z)*(ukR/(ukR-zi)); float q = px*sc; a -= ukD(g,a,t,T);
    int i12 = ukI(T,g,12), i0 = ukI(T,g,0); float oc = i12 > 0 ? ukS(T,a,i12) : -9., s0 = i0 > 0 ? ukS(T,a,i0) : -9.; if (g > 0 && max(oc,s0) < -.55-q*2) continue;
    if (g >= 5 && i12 > 0) M *= 1-.15*open*smoothstep(-.42,.30,ukS(T,a+float2(-.10,.15),i12)); // 前一层落在后一层上的淡影
    M = mix(M,float3(1),smoothstep(-q,q,oc));
    float tau = t-(17.+ukS(T,a,iA)); tau += .42*(fbm(a*.55+3.)-.5)+.14*(vn(a*2.1+7.)-.5); float ln = smoothstep(-.42,.10,tau), wet = smoothstep(-.05,.85,tau); wet = wet*wet*(3-2*wet); float pool = 1+.22*exp(-pow((tau-.48)/.26,2.)); // 先是线，再是颜色；颜色到的时候前面稍浓一点，像水赶着色走
    float mot = ((vn(a*27.)-.5)*.13+(vn(a*float2(9.,11.))-.5)*.08)*smoothstep(.035,.012,q); float gr = wet > .01 ? ukWood(a,1.+(g%5),q) : 0.; float op = wet*pool*(1+mot); float wv = .30*(vn(float2(a.x*.21,1))-.5)+.10*(vn(float2(a.x*1.3,3))-.5);
    #define SS(I) ({ smoothstep(-q,q,ukS(T,a,I)+ukChip(a,float(I%13))*.6); })
    #define RM(I) (1+.12*exp(-max(ukS(T,a,I),0.)/.05))
    if (wet > .002) {
      int k; if ((k = ukI(T,g,8)) > 0) { float3 M0 = M; float in8 = smoothstep(-q,q,ukS(T,a,k)); // 天：普鲁士蓝从顶上一层层往下化开，天边透一点桃色和黄
        float y = a.y+wv*1.6; float up = smoothstep(.6,10.6,y); float b1 = .10*smoothstep(-.5,3.5,y)+.24*smoothstep(3.,7.2,y)+.52*up*up*up, ich = smoothstep(7.7,9.9,a.y+wv*1.2); float md_ = length(a-float2(-9.3,5.2)); float hz = smoothstep(7.2,.2,a.y+wv);
        M = ukL(M,ukMomo,1,hz*.62*op*(1+.22*gr)); M = ukL(M,ukOdo,1,smoothstep(3.6,-.9,a.y+wv)*.36*op*(1+.2*gr)); M = ukL(M,ukAi,1,b1*op*(1+.32*gr)*(1-.34*exp(-max(md_-3.75,0.)*.75))); M = ukL(M,ukDeep,1,ich*.95*op*(1+.10*gr)); M = mix(ukL(M0,ukOdo,1,.17*smoothstep(1.2,3.75,md_)*op),M,in8); }
      if ((k = ukI(T,g,1)) > 0) M = ukL(M,ukUsu,SS(k),(g == 0 ? .16 : .80)*op*(1+.3*gr)*RM(k));
      if ((k = ukI(T,g,6)) > 0) { float bk = a.y > 2 ? .80 : mix(.42,.96,smoothstep(.85,-.85,a.y)); M = ukL(M,ukMomo,SS(k),bk*op*(1+.20*gr)*RM(k)); }
      if ((k = ukI(T,g,5)) > 0) M = ukL(M,ukOdo,SS(k),.92*op*(1+.20*gr)*RM(k));
      if ((k = ukI(T,g,4)) > 0) { float se = g == 3 ? mix(.34,1.10,smoothstep(-1.4,-8.2,a.y+wv)) : 1.; M = ukL(M,ukAsa,SS(k),se*op*(1+.24*gr)*RM(k)); }
      if ((k = ukI(T,g,2)) > 0) { float d = g == 8 ? mix(.70,1.06,smoothstep(3.,-8.5,a.y+wv)) : g == 3 ? .78 : 1.; M = ukL(M,ukAi,SS(k),d*op*(1+.26*gr)*RM(k)); }
      if ((k = ukI(T,g,11)) > 0) M = ukL(M,ukAi,SS(k),mix(.08,.95,smoothstep(.3,5.2,a.y+wv))*op*(1+.26*gr)*RM(k));
      if ((k = ukI(T,g,3)) > 0) M = ukL(M,ukDeep,SS(k),op*(1+.10*gr));
      if ((k = ukI(T,g,7)) > 0) M = ukL(M,ukShu,SS(k),.92*op*(1+.10*gr)*RM(k)); }
    if (i0 > 0) { float sk = s0+.30*ukChip(a,0.)+.010*(vn(a*float2(4.7,3.1))-.5)-.010*(1-ln); float big = g == 14 ? smoothstep(.02,.16,s0) : 0.; float d = mix(.30,.97,ln)*(1-big*(1-mix(.12,1.,wet))*.8); float c = smoothstep(-q,q,sk); M = ukL(M,g == 2 ? float3(.045,.055,.085) : ukSumi,c,d*(1+mot+.05*gr)); M *= mix(1.,.12,dark*c); }
    #undef SS
    #undef RM
  }
  M = mix(float3(1),M,fr);
  { int i0 = ukI(T,15,0), i7 = ukI(T,15,7), i12 = ukI(T,15,12); if (i12 > 0) M = mix(M,float3(1),smoothstep(-px,px,ukS(T,p,i12))); float tau = t-(17.+ukS(T,p,iA)); float ln = smoothstep(-.6,.1,tau+.3*(vn(p*.7)-.5)); if (i7 > 0) { float s7 = ukS(T,p,i7); float c7 = smoothstep(-px,px,s7+.18*ukChip(p,7.)); M = mix(M,ukL(float3(1),ukShu,1,.90*smoothstep(-.1,.8,tau)),c7*smoothstep(-.3,.1,tau)); } if (i0 > 0) M = ukL(M,ukSumi,smoothstep(-px,px,ukS(T,p,i0)+.2*ukChip(p,0.)),mix(.30,.95,ln)); }
  { float3 q = cam+(float3(p,0)-cam); float d = length((q.xy-float2(12.75,-7.55))*float2(1.,.72)); float k = smoothstep(19.3,20.95,t); M *= 1+float3(1.,.70,.26)*(1.9*k*exp(-d*d*.9)+.55*k*exp(-d*.75))*fr; } // 笋里头亮起来
  return float4(M,1); }
// 燕：身子朝 +x。m 0 是一颗浪沫，1 是一只鸟；f 是翅膀抬到哪
static float ukCap(float2 p, float2 a, float2 b, float ra, float rb) { float2 q = p-a, d = b-a; float h = clamp(dot(q,d)/dot(d,d),0.,1.); return mix(ra,rb,h)-length(q-d*h); }
static float ukWing(float2 p, float2 r, float an, float L, float w) { float s = -9; float2 a = r; float th = an; for (int i = 0; i < 5; i++) { float2 b = a+float2(cos(th),sin(th))*L/5; s = max(s,ukCap(p,a,b,w*pow(1-i/5.,.8)+.006,w*pow(1-(i+1)/5.,.8)+.006)); a = b; th += (an > 0 ? .26 : -.20)*(i < 2 ? .5 : 1.2); } return s; }
static float4 ukBird(float2 p, float f, float m, float w) { float bd = max(ukCap(p,float2(-.40,.02),float2(.14,0),.030,.112),ukCap(p,float2(.08,.01),float2(.36,.045),.112,.088)); float tl = max(max(ukCap(p,float2(-.34,.02),float2(-.62,.05),.045,.034),ukCap(p,float2(-.60,.06),float2(-1.02,.19),.030,.005)),ukCap(p,float2(-.52,.02),float2(-.98,-.10),.034,.005)); float bk = ukCap(p,float2(.43,.04),float2(.55,.02),.030,.004); float body = max(bd,tl);
  float w1 = ukWing(p,float2(.12,.05),mix(2.75,1.95,.5+.5*f)+.10,.98,.080), w0 = ukWing(p,float2(.06,.04),f > -.15 ? mix(3.05,2.05,smoothstep(-.15,.9,f)) : mix(-2.35,-2.95,smoothstep(-1.,-.15,f)),1.04,.092);
  float ci = .20-length(p); body = mix(ci,body,m); w0 = mix(ci,w0,m); w1 = mix(ci,w1,m); bk = mix(ci,bk,m); float lw = .030; float4 c = float4(0); float3 pap = ukPap, ai = float3(.050,.085,.185);
  float A = smoothstep(-w,w,w1+lw); c = mix(c,float4(ukSumi,1),A); c = mix(c,float4(mix(pap,float3(.105,.165,.30),m),1),smoothstep(-w,w,w1));
  A = smoothstep(-w,w,max(body,bk)+lw); c = mix(c,float4(ukSumi,1),A); c = mix(c,float4(pap,1),smoothstep(-w,w,body)); c = mix(c,float4(mix(pap,ai,m),1),smoothstep(-w,w,min(body,p.y-.006+.10*smoothstep(-.3,-.7,p.x)+.02*sin(p.x*9.)))); c = mix(c,float4(.62,.22,.09,1),m*smoothstep(-w,w,min(body,.085-length((p-float2(.38,-.02))*float2(.8,1.)))));
  A = smoothstep(-w,w,w0+lw); c = mix(c,float4(ukSumi,1),A); c = mix(c,float4(mix(pap,ai,m),1),smoothstep(-w,w,w0)); return c; }
fragment float4 ftU(VO o [[stage_in]],constant U&u [[buffer(2)]],texture2d<float> Z [[texture(2)]],texture2d_array<float> T [[texture(3)]],texture2d_array<float> F [[texture(4)]]) {
  int kd = int(o.par.x+.5); float v = seen(o,u,Z,kd); if (v <= 0) discard_fragment(); int md = int(o.par.z+.5);
  if (md == 21) { float r = length(o.uv-.5)*2, w = fwidth(r); float a = smoothstep(1.,1.-1.5*w,r); if (a <= .001) discard_fragment(); return float4(o.col.rgb,a*o.par.y*v); }
  if (md == 22) { float2 p = float2(o.uv.x-.5,.5-o.uv.y)*2.2; float w = max(1e-4,.55*length(fwidth(p))); float4 c = ukBird(p,o.ext.x,o.ext.y,w); if (c.a <= .001) discard_fragment(); return float4(c.rgb,c.a*o.par.y*v); }
  if (md == 23) { float r = length(o.uv-.5)*2, w = fwidth(r); float a = smoothstep(1.,1.-1.5*w,r); if (a <= .001) discard_fragment(); float i = smoothstep(1.-o.ext.x+w,1.-o.ext.x-w,r); return float4(mix(ukSumi,o.col.rgb,i),a*o.par.y*v); } // 水珠：一圈墨线，里头是纸色
  if (md == 24) { constexpr sampler S(coord::normalized,filter::linear,mip_filter::linear,max_anisotropy(4),address::clamp_to_zero); int k = int(o.ext.x+.5)*2; if (abs(o.col.x) > 1e-5) { float2 d = o.uv-o.col.yz; float r = length(d), am = abs(o.col.x)*smoothstep(.06,.62,r)*(o.col.x < 0 ? smoothstep(.06,-.16,d.x) : 1.); o.uv += normalize(float2(-d.y,d.x)+1e-5)*am*(sin(r*15.-u.t.x*5.2)+.45*sin(r*27.-u.t.x*8.1+1.3)); } /* 头发和衣摆：波从根上往梢上走 */ float4 c = F.sample(S,o.uv,k); float2 rd = o.par.w*float2(1.); float dl = c.a; for (int i = 0; i < 12; i++) { float a = i*.5236; float2 e = float2(cos(a),sin(a)); dl = max(dl,max(F.sample(S,o.uv+e*rd,k).a,F.sample(S,o.uv+(e*.5+float2(.15,.20))*rd,k).a)); } if (dl <= .004) discard_fragment(); // 外面一圈墨线，和画里别的东西一样粗；右下略重
    float ca = c.a; float wl = o.ext.w > 0 ? o.ext.w+.010*sin(o.uv.x*23.+u.t.x*2.4)-o.uv.y : 1.; if (wl < 0) discard_fragment(); float l = 0; for (int i = 0; i < 5; i++) { float2 e = i == 0 ? float2(0) : float2(i < 3 ? (i == 1 ? 1 : -1) : 0,i >= 3 ? (i == 3 ? 1 : -1) : 0); l = max(l,F.sample(S,o.uv+e*rd*.22,k+1).r); } l = saturate(l*1.25); float3 g = c.rgb/max(c.a,.02); g = pow(g,float3(2.2)); float2 q = o.uv*20.+o.ext.x*3.; float px = .55*length(fwidth(q)); // 人物的锦绘版：先是线，再是平涂的色，色里带一点木纹和纸
    float tau = o.ext.y+.30*(vn(q*.45)-.5); float ln = smoothstep(-.42,.10,tau), wet = smoothstep(-.05,.85,tau); float gr = ukWood(q,2.,px); float3 pap = ukPap; float3 col = mix(pap,pap*1.10*g*(1+.10*gr+.10*(vn(q*17.)-.5)*smoothstep(.04,.012,px)),wet); col = mix(col,pap*mix(ukSumi,g*.12,.40*wet),saturate(l)*mix(.30,.95,ln)); col = mix(col,pap,smoothstep(.020,.014,wl)); col = mix(col,ukSumi,smoothstep(.006,.003,wl)); float3 gc = mix(float3(1.75,1.15,.42)*(.50+.75*dot(g,float3(.3,.59,.11))),float3(.62,.20,.03),saturate(l)); col = mix(col,gc,o.ext.z); float ink = mix(.34,1.,ln); float3 lc = mix(mix(pap,pap*ukSumi,ink),float3(1.35,.60,.12),o.ext.z); col = mix(lc,col,smoothstep(.35,.85,ca)); return float4(col,smoothstep(.15,.75,dl)*o.par.y*v); }
  float2 p = (o.uv-.5)*float2(40,-22.5); float px = max(1e-4,.55*length(fwidth(p))); float s = ukS(T,p,ukI(T,16,10)); float a = smoothstep(-px,px,s); if (a <= .001) discard_fragment(); float3 c = mix(float3(1.42,1.34,1.18),float3(1.15,.66,.55),.80*smoothstep(1.5,.0,s)*smoothstep(1.8,-3.,p.y)); c = mix(c,float3(.16,.15,.15),smoothstep(.10+px,.10-px,s)*.92); return float4(c,a*o.par.y*v); }
