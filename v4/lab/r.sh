#!/bin/sh
# r.sh 场景 名字 体素 宽 高 spp [其余参数]：出一张静帧到草稿目录
export SB_CACHE=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}/vcache; O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}/st; s=$1 n=$2 v=$3 w=$4 h=$5 p=$6; shift 6
cd "$(dirname "$0")" && ./sb.sh still --scene $s --style 3 --nogate 1 --norelief 1 --w $w --h $h --spp $p --warm 6 --t 7.4 --vox $v --ascii 4 --out $O --name $n "$@" 2>&1 | grep -E "rror|体素面|trace|保留"
