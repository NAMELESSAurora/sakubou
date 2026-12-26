#!/bin/sh
# cam.sh 镜头 时刻 名字 "x,y,z,lx,ly,lz,fov" [采样]：换个机位看同一场景
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; export SB_CACHE=$O/vcache; d=$O/cam_$3; mkdir -p $d; cd "$(dirname "$0")"; ./sb.sh peek --shot $1 --u $2 --cam "$4" --vox 0.010 --style 4 --nogate 1 --w 1280 --h 720 --spp ${5:-3} --warm 6 --out $d 2>&1 | grep -E "rror|GPU"; mv $d/$1_*.png $O/st/cam_$3.png
