#!/bin/zsh
# 分段渲染，断了接着来：vid.sh 段 起帧 帧数 目录
cd "${0:A:h}/.."; s=$1; f0=$2; n=$3; d=$4; shift 4; mkdir -p $d; ck=24
for try in 1 2 3 4 5 6 7 8; do
  a=$f0; while [ $a -lt $((f0+n)) ]; do g=($d/f$(printf %05d $a)_*.mp4(N)); [ ${#g} -eq 0 ] && break; b=${${g[1]:t:r}#*_}; a=$((a+b)); done
  [ $a -ge $((f0+n)) ] && { echo 全了; exit 0; }
  for w in 1 2 3 4 5 6 7 8 9 10; do [ $(memory_pressure | tail -1 | grep -o '[0-9]*') -gt 25 ] && break; sleep 5; done
  rm -f $d/part.mp4; build/film demov --root "$PWD" --s $s --f0 $a --frames $((f0+n-a)) --chunk $ck --dir $d "$@" >> $d/log 2>&1
done; echo 没渲完; exit 1
