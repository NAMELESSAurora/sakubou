#!/bin/zsh
# sheet.sh 名 "t1,t2,..." [列数] [格宽]：渲染并拼检查图
cd "$(dirname "$0")"; ./shots.sh "$2:$1" ; cd out && setopt nullglob; F=($1_*.png); $HOME/Documents/MV/velvet-wave-mv/tools/bin/montage $1.jpg ${3:-2} ${4:-960} $F
