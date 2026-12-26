#!/bin/zsh
# 成片.sh 新片.mp4 [上一稿.mp4]：交片前的终检。帧数、规格、闪、断、总览；给了上一稿就只列两稿不同的地方
. ${0:A:h}/头.sh; N=${QCN:-14646}; F=$1; G=$2
( build/jump $F > $QC/jump_新.txt 2>&1 ) & ( build/flick $F > $QC/flick_新.txt 2>&1 ) & wait
[ -n "$G" ] && { ( build/jump $G > $QC/jump_旧.txt 2>&1 ) & ( build/flick $G > $QC/flick_旧.txt 2>&1 ) & wait }
c=$(head -1 $QC/jump_新.txt | grep -oE '[0-9]+'); [ "$c" = $N ] && echo "帧数对：$c" || echo "帧数不对：$c，应是 $N（合成可能中途被停）"
avmediainfo $F 2>/dev/null | grep -E "Dimensions|Nominal frame rate|Format: |Sample rate" | sort -u
head -1 $QC/flick_新.txt; grep "^跳" $QC/jump_新.txt
[ -n "$G" ] && { echo "── 和上一稿不同的"; diff <(tail +2 $QC/flick_旧.txt) <(tail +2 $QC/flick_新.txt); diff <(grep "^跳" $QC/jump_旧.txt) <(grep "^跳" $QC/jump_新.txt) }
build/sheetv $F $QC/总览.jpg 8 480 2 $((N/60.0-0.2)) 8.1 0 | tail -1; echo "总览 $QC/总览.jpg，要用眼睛看一遍"
