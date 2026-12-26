#!/bin/zsh
# 认领一个下载：intake.sh "下载文件名" 名字 高(米) 体素(米) [voxbake 其他参数]
cd "$(dirname "$0")"; [[ -n "$1" ]] && mv -n ~/Downloads/"$1" ../glb/$2.glb; n=$2; h=$3; s=$4; shift 4; mkdir -p ../vx ../预览; ./voxbake ../glb/$n.glb ../vx/$n.vx --h $h --s $s --jpg ../预览/$n.jpg --w 700 --view 62,8,1.25,0,0,0 --view 80,5,0.45,0.1,0.15,0 $@ | grep -E "合并后|灯|太细" | tr '\n' ' '; echo " ← $n"
