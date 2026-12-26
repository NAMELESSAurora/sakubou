#!/bin/zsh
# （分批版：后半段一次只渲一镜就让队）
# 第十三稿渲染.sh 二进制 输出目录 宽 倍率 [只渲这几段，逗号隔开]：按顺序一段一段渲全片，断了再跑就接着渲。
#   样片：第十三稿渲染.sh build/film_x build/第十三稿段_样 960 0.5
#   成片：第十三稿渲染.sh build/film_x build/第十三稿段 2560 0.75
# 每段都排那把共用的锁（Aurora 会话也在用），一次只开一路。看守照第十二稿：空闲低于 22%、交换这次涨过 1.2 GB 或总数过 5.6 GB、硬盘低于 4 GB、别的程序单个过 5 GB 就停，等宽松了再接。
export LC_ALL=en_US.UTF-8; cd ${0:A:h}/..; B=$1; O=$2; W=$3; SC=$4; ONLY=$5; mkdir -p $O; MAXF=${MAXF:-100000}; LK=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${LK:h} ] || LK=${TMPDIR:-/tmp}/sakubou.lock
free() { memory_pressure | tail -1 | grep -o '[0-9]*' }
swap() { sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9]+)\..*/\1/' }
disk() { df -m . | tail -1 | awk '{print $4}' }
other() { ps -axo pid,rss,comm | awk -v me=${1:-0} 'NR>1 && $1!=me && $2+0>5242880 {print $3; exit}' }
log() { echo "$(date +%H:%M:%S) $*" | tee -a $O/看守.log }
# LOWP=1：只在没人排队的时候才拿锁，让赶着看画面的活先走
grab() { while [ -n "$LOWP" -a -n "$(lsof -t $LK 2>/dev/null)" ]; do sleep 5; done; exec 9>>$LK; until lockf -s -t 600 9; do :; done }
# MAXF=240：每次拿锁最多渲这么多帧就让一让，别的活好插进来
# 已经接着渲好了多少帧：目录里 f起_帧数.mp4 一块接一块
next() { local a=$2 e=$(($2+$3)) g; while [ $a -lt $e ]; do g=($1/f$(printf %05d $a)_*.mp4(N)); [ ${#g} -eq 0 ] && break; a=$((a+${${g[1]:t:r}#*_})); done; echo $a }
one() { # 段名 场景 起 帧数 另加的参数
  local d=$O/$1 a e=$(($3+$4)) try why P S0 F X low r n pre b; mkdir -p $d
  try=0; while [ $try -lt 6 ]; do a=$(next $d $3 $4); [ $a -ge $e ] && { log "$1 好 $((e-$3)) 帧"; return 0 }
    grab
    n=0; until [ $(free) -ge 60 -a -z "$(other)" ]; do n=$((n+1)); [ $n -gt 60 ] && { log "等了 10 分钟内存不够"; exec 9>&-; return 1 }; sleep 10; done
    pre=''; [ $a -gt $3 ] && pre='--pre 8' # 接着渲的时候先空渲 8 帧，把累积的画面养回来
    rm -f $d/part.mp4; $B demov --root "$PWD" --s $2 --f0 $a --frames $(( e-a > MAXF ? MAXF : e-a )) --chunk 24 --dir $d --w $W --scale $SC ${=pre} ${=5} >> $d/log 2>&1 9>&- & P=$!; why=''; low=100; S0=$(swap)
    while kill -0 $P 2>/dev/null; do F=$(free); [ $F -lt $low ] && low=$F; X=$(other $P); if [ $F -lt ${FMIN:-22} -o $(swap) -gt $((S0+${SUP:-1200})) -o $(swap) -gt ${SMAX:-5600} -o $(disk) -lt 4000 -o -n "$X" ]; then why="空闲 $F% 交换 $(swap) 硬盘 $(disk) $X"; kill $P; break; fi; sleep 2; done; wait $P; r=$?; exec 9>&-
    b=$(next $d $3 $4); if [ -n "$why" ]; then try=$((try+1)); log "$1 停过：$why"; sleep 20; elif [ $b -le $a ]; then try=$((try+1)); log "$1 没有进展，退出 $r"; sleep 5; else log "$1 到 $b/$e 最低空闲 $low%"; sleep 1; fi; done; log "$1 没渲完"; return 1 }
# 后半段：cw、ca 两组各开一次程序，一镜一个文件夹，每 60 帧落一个盘
long() { # 组 镜单
  local try why P S0 F X low r n
  for try in 1 2 3 4 5 6; do [ "$(python3 tools/第十三稿合成.py $O 1 1 --miss $1)" != 0 ] || { log "$1 组齐了"; return 0 }
    grab
    n=0; until [ $(free) -ge 60 -a -z "$(other)" ]; do n=$((n+1)); [ $n -gt 60 ] && { log "等了 10 分钟内存不够"; exec 9>&-; return 1 }; sleep 10; done
    $B demolong --root "$PWD" --s $1 --dir $O --segs $2 --fps 60 --chunk 60 --w $W --scale $SC >> $O/$1.log 2>&1 9>&- & P=$!; why=''; low=100; S0=$(swap)
    while kill -0 $P 2>/dev/null; do F=$(free); [ $F -lt $low ] && low=$F; X=$(other $P); if [ $F -lt ${FMIN:-22} -o $(swap) -gt $((S0+${SUP:-1200})) -o $(swap) -gt ${SMAX:-5600} -o $(disk) -lt 4000 -o -n "$X" ]; then why="空闲 $F% 交换 $(swap) 硬盘 $(disk) $X"; kill $P; break; fi; sleep 2; done; wait $P; r=$?; exec 9>&-
    [ -n "$why" ] && { log "$1 组停过：$why"; sleep 20 } || log "$1 组结束 $r 最低空闲 $low%"; done; log "$1 组没渲完"; return 1 }
# 分批：一次拿锁只渲一镜，渲完让一让
miss1() { local x=(${(s.:.)1}); [ $(next $O/s${x[1]}_$(printf %05d ${x[2]}) ${x[2]} $((x[3]-x[2]))) -lt ${x[3]} ] }
one1() { local try why P S0 F X low r n; for try in 1 2 3 4 5 6; do miss1 $2 || { log "镜 $2 齐了"; return 0 }; grab
    n=0; until [ $(free) -ge 60 -a -z "$(other)" ]; do n=$((n+1)); [ $n -gt 60 ] && { log "等了 10 分钟内存不够"; exec 9>&-; return 1 }; sleep 10; done
    $B demolong --root "$PWD" --s $1 --dir $O --segs $2 --fps 60 --chunk 60 --w $W --scale $SC >> $O/$1.log 2>&1 9>&- & P=$!; why=''; low=100; S0=$(swap)
    while kill -0 $P 2>/dev/null; do F=$(free); [ $F -lt $low ] && low=$F; X=$(other $P); if [ $F -lt ${FMIN:-22} -o $(swap) -gt $((S0+${SUP:-1200})) -o $(swap) -gt ${SMAX:-5600} -o $(disk) -lt 4000 -o -n "$X" ]; then why="空闲 $F% 交换 $(swap) 硬盘 $(disk) $X"; kill $P; break; fi; sleep 2; done; wait $P; r=$?; exec 9>&-
    [ -n "$why" ] && { log "镜 $2 停过：$why"; sleep 20 } || { log "镜 $2 退出 $r 最低空闲 $low%"; sleep 2 }; done; miss1 $2 && { log "镜 $2 没渲完"; return 1 }; return 0 }
# 只渲几镜：SEGS="ca 213:10088:10743,214:10711:11347"（组名、空格、镜:起:止，不写就全渲）
if [ "$6" = long ]; then { [ -n "$SEGS" ] && echo "$SEGS" || python3 tools/第十三稿合成.py $O 1 1 --segs } | while read g l; do for x in ${(s:,:)l}; do one1 $g $x < /dev/null || exit 1; done; done; exit $?; fi
while read n s a c x; do [ -z "$n" ] && continue; [ -n "$ONLY" ] && [[ ",$ONLY," != *",$n,"* ]] && continue; one $n $s $a $c "$x" || exit 1; done <<LIST
moon moon 0 972
ink ink 972 303
hit hit 1266 118
soil soil 1372 166
dig dig 1532 524
rise rise 2040 1208
mat rise 3150 98 --mt 1
lake lake 3180 322
wf wf 3494 1657
mend mend 13048 1598
LIST
log 单路全部结束
