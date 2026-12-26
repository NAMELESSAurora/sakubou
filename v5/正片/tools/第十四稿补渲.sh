#!/bin/zsh
# 第十四稿补渲.sh 二进制 出片.mp4：没改过的段从第十三稿段硬链接过来（不占地方），改过的段重渲，再合成。断了再跑就接着来。
# 改过的：rise（竹壳落云）、rise旧竹、mat、wf（题签字、旗）、201 灯竿、202 横卷、203 河灯、204 和 205 光团、211 月相波、35 伞贴纸；另加的写在 MORE 里，空格隔开
setopt no_nomatch; export LC_ALL=en_US.UTF-8; cd ${0:A:h}/..; B=$1; OUT=$2; A=build/第十三稿段; O=build/第十四稿段; LK=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${LK:h} ] || LK=${TMPDIR:-/tmp}/sakubou.lock
CH=(rise rise旧竹 mat wf s201_05135 s202_05756 s203_06372 s204_06996 s205_07274 s211_09319 s35_12720 ${=MORE}); mkdir -p $O
for d in $A/*(/); do n=${d:t}; [ -n "${CH[(r)$n]}" ] && continue; mkdir -p $O/$n; for f in $d/f*.mp4(N); do [ -e $O/$n/${f:t} ] || ln $f $O/$n/${f:t}; done; done
if [ ! -e $O/rise旧竹/f02784_24.mp4 ]; then mkdir -p $O/rise旧竹; WLT=99 lockf -k -t 3000 $LK $B demov --root "$PWD" --s rise --f0 2760 --frames 48 --chunk 24 --dir $O/rise旧竹 --w 2560 --scale 0.75 >> $O/rise旧竹/log 2>&1 || exit 1; fi
FMIN=14 MAXF=480 tools/第十三稿全片_分批.sh $B $O 2560 0.75 $OUT
