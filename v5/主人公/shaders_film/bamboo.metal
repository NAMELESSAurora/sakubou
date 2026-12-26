// 竹节里的城：一层层剪影立在每一节的底上，光从背后来。全用轮廓算，放多大都不糊
static float ssa(float e,float px){ return smoothstep(-px,px,e); }
/// 起翘的屋顶：x 离中线，y 离檐口；檐口两端往上弯，屋面往里凹
static float roofS(float x,float y,float hw,float h,float px){ float a=abs(x)/hw; float lo=.16*h*a*a*a,hi=h*pow(max(0.,1-a),1.55)+.10*h+lo*.9; return ssa(1-a,px/hw)*ssa(y-lo,px)*ssa(hi-y,px); }
static float boxS(float x,float y,float hw,float h,float px){ return ssa(hw-abs(x),px)*ssa(h-y,px)*ssa(y+.2,px); }
/// 一层天际线：返回遮挡，w 带出窗灯
static float skl(float x,float y,float per,float W,float hs,float sd,float px,thread float3&w){ float N=floor(per/W+.5); W=per/N; float c=floor(x/W); float cov=0; for(int k=-1;k<=1;k++){ float id=c+k; float idm=id-N*floor(id/N); float a=h21(float2(idm+.5,sd)),b=h21(float2(idm+7.3,sd+3.1)),e=h21(float2(idm+3.9,sd+8.7)); float xx=x-(id+.5+(e-.5)*.25)*W; float g=0; float hw=.30*W,H=hs*(.45+.75*b); float3 lit=0; float body=0;
    if(a<.30){ H*=.62; hw=.36*W; body=boxS(xx,y,hw,H,px); g=max(body,roofS(xx,y-H*.96,hw*1.38,H*.34+.5,px)); if(b>.45) g=max(g,roofS(xx,y-H*.50,hw*1.30,H*.10+.3,px)); }
    else if(a<.44){ float yy=0,ww=.36*W,hh=H*.30; for(int t=0;t<5;t++){ g=max(g,boxS(xx,y-yy,ww*.62,hh,px)); g=max(g,roofS(xx,y-yy-hh*.72,ww,hh*.42,px)); yy+=hh*.86; ww*=.86; hh*=.90; } g=max(g,ssa(.05+.02*W-abs(xx),px)*ssa(yy+hh*1.5-y,px)); body=boxS(xx,y,.22*W,H,px); hw=.22*W; }
    else if(a<.80){ H*=1.25; hw=(.17+.12*e)*W; float sh=hw*(1-.10*step(H*.62,y)-.16*step(H*.84,y)); body=boxS(xx,y,sh,H,px); g=max(body,ssa(.035+.006*W-abs(xx-hw*.3*(b-.5)),px)*ssa(H*(1.12+.25*e)-y,px)); }
    else { H*=.36; hw=.44*W; body=boxS(xx,y,hw,H,px); g=max(body,roofS(xx,y-H*.95,hw*1.12,H*.5+.4,px)); }
    // 窗：一层一道横窗，成片地亮，不撒点
    float st=clamp(H/11.,.42,.80); float fl=floor(y/st),fy=fract(y/st); float hl=h21(float2(idm*3.1+fl*.37,sd+floor(fl/3.)*5.3)); float ww=hw*(.45+.35*h21(float2(idm,floor(fl/3.)+sd))); float wn=ssa(ww-abs(xx),px)*ssa(fy*st-st*.30,px)*ssa(st*.74-fy*st,px)*step(.58,hl)*step(1.,fl)*ssa(H*.90-y,px); float mu=1-.45*smoothstep(px+.03,0.,abs(fract(xx/.36+.5)-.5)*.36); lit=mix(float3(1,.60,.26),float3(1,.80,.50),fract(hl*17.))*wn*mu*smoothstep(1.2,.3,px/st);
    if(a>.62&&a<.74){ float sg=ssa(.16+.02*W-abs(xx-hw*.55),px)*ssa(H*.80-y,px)*ssa(y-H*.42,px); lit=mix(lit,e>.5?float3(1.0,.26,.52):float3(.20,.85,.95),sg); }
    w=mix(w,lit*body,g); cov=max(cov,g); } return cov; }
/// 一整节：y 从底到顶，单位米
static float3 bamCity(float x,float y,float L,float per,float sd,float px,float glow,float fc,thread float&dark){ float q=y/L; float3 lo=float3(1.10,.64,.25),mi=float3(.78,.74,.30),up=float3(.20,.42,.17); float3 bg=mix(lo,mi,smoothstep(.10,.38,q)); bg=mix(bg,up,smoothstep(.34,.72,q)); float br=.14+1.55*exp(-pow((q-.24)/.17,2.))+.18*exp(-pow((q-.45)/.25,2.)); br*=smoothstep(1.,.80,q)*.85+.15; float3 c=bg*br; dark=0; float gy=y-L*.030; float3 w;
  float mt=L*(.150+.085*vn(float2(x*.11,sd))+.030*vn(float2(x*.37,sd+4))); mt+=0; c=mix(c,c*.62+bg*.03,ssa(mt-gy,px*2)*.75);
  for(int k=0;k<3;k++){ w=0; float s=skl(x+k*17.3+sd*2.1,gy,per,k==0?4.6:k==1?5.8:7.6,L*(k==0?.34:k==1?.25:.155),sd+k*11.7,px,w); float3 sh=k==0?bg*br*.36+bg*.02:k==1?bg*br*.13+float3(.010,.012,.007):float3(.010,.012,.009); c=mix(c,sh+w*(k==0?.35:k==1?.75:1.15),s); dark=mix(dark,k==0?.35:k==1?.75:1.,s); float hz=exp(-max(gy,0.)/(L*.045)); c+=lo*hz*(k==2?.0:.22)*(1-.3*s); }
  return c*glow*mix(.42,1.,fc); }
