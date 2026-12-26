#!/bin/sh
# q.sh "参数组1" "参数组2" …：依次渲染（同一时间只跑一个渲染）
cd "$(dirname "$0")"; for a in "$@"; do SB_MAX=170 ./r.sh $a; done; echo 全部完成
