#!/bin/zsh
# 第十五稿补渲.sh 二进制 出片.mp4：没改过的段从第十四稿段硬链接过来（不占地方），改过的段重渲，再合成。断了再跑就接着来。
# 改过的：moon 10.8 秒以后（蹬地的尘、飞向地球的字流；前面的块照旧用）、rise（竹壳长在竹节上）、rise旧竹、mat、206 花绳、211 月相波；另加的写在 MORE 里，空格隔开
setopt no_nomatch; export LC_ALL=en_US.UTF-8; cd ${0:A:h}/..; B=$1; OUT=$2; A=build/第十四稿段; O=build/第十五稿段; LK=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${LK:h} ] || LK=${TMPDIR:-/tmp}/sakubou.lock
CH=(rise rise旧竹 mat s206_07468 s211_09319 ${=MORE}); mkdir -p $O
for d in $A/*(/); do n=${d:t}; [ -n "${CH[(r)$n]}" ] && continue; mkdir -p $O/$n; for f in $d/f*.mp4(N); do if [ $n = moon ]; then k=${${f:t}[2,6]}; (( 10#$k >= 648 )) && continue; fi; [ -e $O/$n/${f:t} ] || ln $f $O/$n/${f:t}; done; done
if [ ! -e $O/rise旧竹/f02784_24.mp4 ]; then mkdir -p $O/rise旧竹; WLT=99 lockf -k -t 3000 $LK $B demov --root "$PWD" --s rise --f0 2760 --frames 48 --chunk 24 --dir $O/rise旧竹 --w 2560 --scale 0.75 >> $O/rise旧竹/log 2>&1 || exit 1; fi
[ -n "$LINKONLY" ] && exit 0
FMIN=14 MAXF=480 tools/第十三稿全片_分批.sh $B $O 2560 0.75 $OUT
