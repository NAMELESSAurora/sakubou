#!/bin/zsh
# 逐帧.sh 出没|绳子|灯 程序 场景(cw|ca) 镜:起:止,…：不渲图，只算东西在哪，一镜几十秒
#   出没：凭空冒出或消失的件　绳子：绳和细杆的中心线有没有扎进体素　灯：前后两帧的灯和主光对账，查突然变色
. ${0:A:h}/头.sh; typeset -A K=(出没 POPD 绳子 ROPD 灯 LMPD); [ -n "${K[$1]}" ] || { sed -n 2,3p $0; exit 1 }
env ${K[$1]}=1 $2 demomate --root "$PWD" --s $3 --fps 60 --segs $4 2>&1 | tee $QC/$1_$3.txt | tail -60
