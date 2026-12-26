#!/bin/zsh
# 第十二稿渲染.sh 段(cw|ca) 镜号:起帧:止帧,…：只渲切点两侧的小段，放到 build/第十二稿段，已有的跳过，断了再跑就接着渲。
# 2026-12-24 机器因为内存爆掉死机重启过两次，所以守得很紧：
#   开工前空闲内存要到 60%（cw 一路要 9 GB 多），每 2 秒看一次；
#   空闲低于 18%、交换文件超过 3 GB、硬盘低于 3 GB、或者别的程序单个占到 5 GB，就马上停掉自己，等宽松了再接着渲。
#   2026-12-25 改：别的程序早先换出去的不算，只看这次涨了多少，涨过 1.2 GB、总数过 5.6 GB、空闲低于 22%、硬盘低于 4 GB 就停。
#   停过 6 次就不再试。渲的时候别同时编译、别跑检查。
cd ${0:A:h}/..; O=build/第十二稿段; L=$O/$1.log; B=${BIN:-build/film_v13f}
free() { memory_pressure | tail -1 | grep -o '[0-9]*' }
swap() { sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9]+)\..*/\1/' }
disk() { df -m . | tail -1 | awk '{print $4}' }
other() { ps -axo pid,rss,comm | awk -v me=${1:-0} 'NR>1 && $1!=me && $2+0>5242880 {print $3; exit}' }
if pgrep -f "demo(shots|segs) --root" > /dev/null; then echo "已经有一路在渲，不再开"; exit 1; fi
for try in 1 2 3 4 5 6; do
  n=0; until [ $(free) -ge 60 -a -z "$(other)" ]; do n=$((n+1)); [ $n -gt 60 ] && { echo "等了 10 分钟内存还是不够（空闲 $(free)%，$(other)），先不渲"; exit 1 }; sleep 10; done
  $B demosegs --root "$PWD" --s $1 --dir $O --fps 60 --w 1920 --scale 1 --segs $2 >> $L 2>&1 & P=$!; why=''; low=100; S0=$(swap)
  while kill -0 $P 2>/dev/null; do F=$(free); W=$(swap); D=$(disk); X=$(other $P); [ $F -lt $low ] && low=$F
    if [ $F -lt 22 -o $W -gt $((S0+1200)) -o $W -gt 5600 -o $D -lt 4000 -o -n "$X" ]; then why="空闲 $F% 交换 $W MB 硬盘 $D MB $X"; kill $P; break; fi; sleep 2; done
  wait $P; r=$?
  if [ -z "$why" ]; then echo "$1 结束 $r，最低空闲 $low%，共 $(ls $O/s*.mp4 | wc -l | tr -d ' ') 镜"; exit $r; fi
  echo "停过一次：$why"; sleep 20
done; echo "停了 6 次，不再试"; exit 1
