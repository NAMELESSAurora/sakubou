#!/bin/zsh
# 第十三稿全片.sh 二进制 段目录 宽 倍率 出片.mp4：单路各段 → 后段每镜 → 前段合成 → 全片合成 → 配乐。断了再跑就接着来。
export LC_ALL=en_US.UTF-8; cd ${0:A:h}/..; B=$1; O=$2; W=$3; SC=$4; OUT=$5; H=$((W*9/16)); LK=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${LK:h} ] || LK=${TMPDIR:-/tmp}/sakubou.lock; mkdir -p $O
MB=$((W*H*13/1000000))
tools/第十三稿渲染_分批.sh $B $O $W $SC || exit 1
tools/第十三稿渲染_分批.sh $B $O $W $SC '' long || exit 1
python3 tools/第十三稿合成.py $O $W $H || exit 1
( cd $O; FW=$W lockf -k -t 3000 $LK $OLDPWD/build/filmcut2 前段.txt 前段_无声.mp4 $MB ) || exit 1
lockf -k -t 3000 $LK build/fx11 $O/全片.txt $O/全片_无声.mp4 $MB || exit 1
build/join $OUT build/第七稿段/full.m4a $O/全片_无声.mp4 && echo "成了 $OUT"
