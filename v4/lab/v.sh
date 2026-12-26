#!/bin/sh
# v.sh 场景 名字 宽 高 采样 [其余参数]：真体素模型 + 电影光影、景深、调色（没有像素滤镜）
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; export SB_CACHE=$O/vcache; s=$1 n=$2 w=$3 h=$4 p=$5; shift 5
cd "$(dirname "$0")" && ./sb.sh still --scene $s --vox ${VOX:-0.010} --style 4 --nogate 1 --w $w --h $h --spp $p --warm ${WARM:-8} --t 7.4 --out $O/st --name $n "$@" 2>&1 | grep -E "rror|trace|致命|atal|体素面|全息方块|保留|建场|s 0"
