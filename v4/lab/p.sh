#!/bin/sh
# p.sh 镜头 宽 高 采样 时刻列表(0…1) [其余]：样片镜头的静帧预览
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; export SB_CACHE=$O/vcache; s=$1 w=$2 h=$3 p=$4 u=$5; shift 5
cd "$(dirname "$0")" && ./sb.sh peek --shot $s --vox 0.010 --style 4 --nogate 1 --w $w --h $h --spp $p --warm ${WARM:-7} --u $u --out $O/st "$@" 2>&1 | grep -E "rror|trace|致命|atal|体素面|保留|没有|GPU"
