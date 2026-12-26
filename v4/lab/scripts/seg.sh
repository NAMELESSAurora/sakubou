#!/bin/zsh
# seg.sh 镜头:总帧数(30fps):每帧子帧N:开快门M …  分段渲染，段内失败只重来那一段；最后用 shutter 合成 30 帧
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; L=$HOME/Documents/MV/sakubou/v4/lab; cd $O/snapC/lab; export SB_CACHE=$O/vcache SB_MAX=300
for spec in "$@"; do p=(${(s.:.)spec}); s=$p[1] F=$p[2] N=$p[3] M=$p[4]; T=$((F*N)); C=64; [ $T -gt 1000 ] && C=80; mkdir -p $O/seg/$s; list=(); t0=$(date +%s); bad=0; retry=0
  for ((a=0; a<T; a+=C)); do b=$((a+C)); [ $((T-b)) -lt 16 ] && b=$T; d=$O/seg/$s/$(printf %05d $a); mkdir -p $d; ok=0; if grep -q "$s 完成" $d/log 2>/dev/null; then list+=$d/$s.mov; [ $b = $T ] && break; continue; fi
    for try in {1..25}; do while [ -e $O/lock ]; do sleep 1; done; for w in {1..60}; do f=$(memory_pressure | awk '/free percentage/{print int($NF)}'); [ "$f" -ge 45 ] && break; sleep 3; done
      $O/guard.sh 5000 $O/mem_seg.log ./sb.sh film --shot $s --fps $((30*N)) --from $a --to $b --vox 0.010 --style 4 --nogate 1 --w 1920 --h 1080 --spp 3 --warm 12 ${=EX} --out $d > $d/log 2>&1; if grep -q "$s 完成" $d/log; then ok=1; break; fi; retry=$((retry+1)); sleep 4; done
    [ $ok = 0 ] && { bad=1; echo "$s 段 $a 失败：$(tail -2 $d/log)"; break; }; list+=$d/$s.mov; [ $b = $T ] && break; done
  if [ $bad = 0 ]; then $L/build/shutter $O/film/D/$s.new.mov 30 $N $M $list && mv $O/film/D/$s.new.mov $O/film/D/$s.mov && echo "$s 好 $(( $(date +%s)-t0 ))s 重来 $retry 段"; fi; done; echo 全部跑完
