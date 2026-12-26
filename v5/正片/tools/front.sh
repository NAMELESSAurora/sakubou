#!/bin/zsh
# front.sh 输出.mov：把 0:00–1:26 的 60 帧小文件接成一条，配歌，查跳变（工具 jump、minfo 在草稿目录，给了 S 才查）。缺帧就报出从哪一帧开始缺。
cd "$(dirname "$0")/.."; o=build/open_1920_60c; c=0; L=()
while [ $c -lt 5146 ]; do h=($o/f$(printf %05d $c)_*.mp4(N)); [ ${#h} -gt 0 ] || { echo "从第 $c 帧起缺"; exit 1; }; L+=($h[1]); c=$((c+${${h[1]:t:r}#*_})); done
build/join $1 build/open_86.wav $L
[ -n "$S" ] && { $S/minfo $1; $S/jump $1 | grep 跳; }
