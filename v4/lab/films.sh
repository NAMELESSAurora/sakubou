#!/bin/sh
# films.sh 输出目录 采样 镜头…：逐个渲成 1080p30 动态
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; export SB_CACHE=$O/vcache SB_MAX=1500; d=$1 p=$2; shift 2; mkdir -p "$d"; cd "$(dirname "$0")"
for s in "$@"; do a=$(date +%s); ./sb.sh film --shot $s --fps 30 --vox 0.010 --style 4 --nogate 1 --w 1920 --h 1080 --spp $p --warm 8 --out "$d" > "$d/$s.log" 2>&1; echo "$s 退出 $? 用时 $(( $(date +%s)-a ))s $(ls -la "$d/$s.mov" 2>/dev/null | awk '{print $5}')"; done
