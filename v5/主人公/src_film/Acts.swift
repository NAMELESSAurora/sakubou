import Foundation
import simd
/// 正片按镜分开渲：每一镜只装自己要用的东西，时间都用全片的秒数
func regActs() { acts["moon"] = Act(a: 0,b: inkA,lim: 3,build: moonBuild,at: moonAt)
  acts["ink"] = Act(a: inkA,b: B(8),lim: 400,build: inkBuild,at: inkAt2)
  acts["sea"] = Act(a: 16.70,b: B(8),lim: 120,build: seaBuild,at: seaAt)
  acts["soil"] = Act(a: B(8),b: sTx,lim: 0.45,build: soilBuild,at: soilAt)
  acts["dig"] = Act(a: sTx,b: B(13),lim: 0.45,build: brBuild,at: brAt)
  acts["rise"] = Act(a: B(13),b: tFold,lim: 9,build: cl5Build,at: cl5At)
  acts["kit"] = Act(a: 0,b: 12,lim: 12,build: tViewBuild,at: tView)
  acts["mega"] = Act(a: 0,b: 9,lim: 9,build: megaBuild,at: megaView)
  acts["hero"] = Act(a: 0,b: 12,lim: 3,build: heroBuild,at: heroView)
  acts["chibi"] = Act(a: 0,b: 40,lim: 3,build: chBuild,at: chView)
  acts["live"] = Act(a: 0,b: 12,lim: 400,build: liveBuild,at: liveView)
  acts["fold"] = Act(a: tFold,b: 85.75,lim: 9,build: foldBuild,at: foldAt,cuts: foldCuts) }
