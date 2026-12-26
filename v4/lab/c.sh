#!/bin/sh
# c.sh 场景 名字 宽 高 采样 [其余参数]：高模 + 电影像素，出一张静帧到草稿目录
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}/st; s=$1 n=$2 w=$3 h=$4 p=$5; shift 5
cd "$(dirname "$0")" && ./sb.sh still --scene $s --style 4 --nogate 1 --w $w --h $h --spp $p --warm ${WARM:-8} --t 7.4 --out $O --name $n "$@" 2>&1 | grep -E "rror|trace|致命|atal"
