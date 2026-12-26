#!/bin/zsh
# 叠面.sh 程序 场景(cw|ca|wf) 镜:起:止,… [隔几帧]：哪两张面贴在一起打架，按像素数排
. ${0:A:h}/头.sh
lockf -k -t 3000 $LK $1 demozf --root "$PWD" --s $2 --fps 60 --w 1280 --scale 0.75 --st ${4:-15} --segs $3 2>&1 | tee $QC/叠面_$2.txt | tail -40
