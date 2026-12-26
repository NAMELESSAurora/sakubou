#!/bin/zsh
# cams.sh 名 "cam;cam;..." [t] [style] [列]：同一时刻多机位近看
cd "$(dirname "$0")"; SB_MAX=70 ./sb.sh cams --cams "$2" --t ${3:-8} --style ${4:-0} --w ${PW:-1280} --h ${PH:-720} --spp ${SPP:-6} --warm ${WARM:-12} --name $1 --flat ${FLAT:-0} >/dev/null; cd out; setopt nullglob; F=($1_*.png); $HOME/Documents/MV/velvet-wave-mv/tools/bin/montage $1.jpg ${5:-2} 960 $F
