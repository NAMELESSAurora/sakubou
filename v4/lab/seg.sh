#!/bin/sh
# seg.sh 输出目录 镜头:起帧 …：每个镜头只渲 24 帧，量闪烁
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; export SB_CACHE=$O/vcache SB_MAX=90; d=$1; shift; mkdir -p "$d"; cd "$(dirname "$0")"
for q in "$@"; do s=${q%%:*} f=${q##*:}; ./sb.sh film --shot $s --fps 30 --from $f --to $((f+24)) --vox 0.010 --style 4 --nogate 1 --w 1920 --h 1080 --spp 3 --warm 6 --out "$d" > "$d/$s.log" 2>&1 || { echo "$s 失败"; grep -E "rror|atal" "$d/$s.log" | head -2; }; ./build/flick "$d/$s.mov"; done
