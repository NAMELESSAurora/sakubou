#!/bin/zsh
# 一镜.sh 段目录 镜号_起帧,…：把一镜拼起来，查闪和断口，再抽 24 帧成一张表
. ${0:A:h}/头.sh; S=$1
for x in ${(s:,:)2}; do n=0; for f in $S/s$x/f*.mp4; do n=$((n+${${f:t:r}#*_})); done
  build/reel $QC/$x.mp4 $S/s$x/f*.mp4 > /dev/null; build/flick $QC/$x.mp4; build/sheetv $QC/$x.mp4 $QC/$x.jpg 6 420 0 $((n/60.0)) $((n/60.0/24+0.002)) 0 | tail -1; done
