#!/bin/zsh
# pv.sh 镜头 u列表 …：占住让位锁，等当前这一段渲完，再出预览
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; cd $HOME/Documents/MV/sakubou/v4/lab; touch $O/lock; trap 'rm -f $O/lock' EXIT; for i in {1..60}; do pgrep -f "build/sb film" >/dev/null || break; sleep 1; done
while [ $# -ge 2 ]; do ./p.sh $1 1920 1080 3 $2 2>&1 | grep -E "rror|超时"; shift 2; done
