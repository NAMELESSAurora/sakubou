#!/bin/zsh
# part.sh 镜头 起帧 止帧 N M 输出.mov ：只渲一段（按 30fps 帧号），高子帧
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; L=$HOME/Documents/MV/sakubou/v4/lab; cd $O/snapC/lab; export SB_CACHE=$O/vcache SB_MAX=300
s=$1 A=$(($2*$4)) T=$(($3*$4)) N=$4 M=$5 out=$6; C=80; list=()
for ((a=A; a<T; a+=C)); do b=$((a+C)); [ $((T-b)) -lt 16 ] && b=$T; d=$O/seg/$s.x$N/$(printf %05d $a); mkdir -p $d; if ! grep -q "$s 完成" $d/log 2>/dev/null; then ok=0
  for try in {1..25}; do while [ -e $O/lock ]; do sleep 1; done; for w in {1..60}; do f=$(memory_pressure | awk '/free percentage/{print int($NF)}'); [ "$f" -ge 45 ] && break; sleep 3; done
    $O/guard.sh 5000 $O/mem_seg.log ./sb.sh film --shot $s --fps $((30*N)) --from $a --to $b --vox 0.010 --style 4 --nogate 1 --w 1920 --h 1080 --spp 3 --warm 12 --out $d > $d/log 2>&1; grep -q "$s 完成" $d/log && { ok=1; break; }; sleep 4; done
  [ $ok = 0 ] && { echo "$s 段 $a 失败"; exit 1; }; fi; list+=$d/$s.mov; [ $b = $T ] && break; done
$L/build/shutter $out 30 $N $M $list
