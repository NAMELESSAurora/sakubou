#!/bin/zsh
# open.sh [宽] [缩放] [场名…]：渲正片 0:00–1:26，每秒 60 帧。moon 月面，ink 穿云落纸和水墨，soil 土里，dig 破土，rise 竹升云、竹壁、竹筒里的城，fold 对折的城。
# 一边渲一边落盘：每 30 帧存一个 f起始帧_帧数.mp4，被停了就从断点接着渲，最多丢半秒。要重渲某几秒，把那几个文件拿走再跑一次。
# 内存守卫：空闲连续两次低于 LOW%（默认 9）、或一次低于 5%，只停自己，等空出来再接着渲。峰值约 4 GB，MIN% 是开工前至少要空出来的。
# 一边渲一边改代码：先把 shaders_film 和 film 拷到 build/frozen_b，再带 FILM=build/frozen_b/film ROOT=$PWD/build/frozen_b 跑。
cd "$(dirname "$0")/.."; W=${1:-1920}; SC=${2:-0.75}; [ $# -ge 2 ] && shift 2 || shift $#; o=build/open_${W}_60c; mkdir -p $o; want=" $* "; LOW=${LOW:-9}; MIN=${MIN:-34}; FILM=${FILM:-build/film}; ROOT=${ROOT:-$PWD}; C=30
free(){ memory_pressure -Q | tail -1 | grep -o "[0-9]*%" | tr -d %; }
# 场 起始帧 帧数（都是 60 帧的帧号） 这一段开头是不是一场的开头
r(){ [ -z "${want// /}" ] || [[ $want == *" $1 "* ]] || return 0; local a=$2 n=$3 e=$(($2+$3)) t=0 c h
  while [ $t -lt 400 ]; do
    c=$a; while [ $c -lt $e ]; do h=($o/f$(printf %05d $c)_*.mp4(N)); [ ${#h} -gt 0 ] || break; c=$((c+${${h[1]:t:r}#*_})); done
    [ $c -ge $e ] && { echo "$1 $a 起 $n 帧 齐了"; return 0; }
    while [ $(free) -lt $MIN ]; do sleep 2; done; t=$((t+1))
    $FILM demov --root $ROOT --fps 60 --s $1 --f0 $c --frames $((e-c)) --pre $((c==a&&${4:-0}?0:10)) --w $W --scale $SC --chunk $C --dir $o > $o/run.log 2>&1 & local p=$! k=0 f
    while kill -0 $p 2>/dev/null; do f=$(free); [ $f -lt $LOW ] && k=$((k+1)) || k=0; { [ $f -lt 5 ] || [ $k -ge 2 ]; } && kill $p 2>/dev/null; sleep 1.5; done; wait $p 2>/dev/null; echo "$(date +%H:%M:%S) $1 从 $c 渲到 $(grep "^存" $o/run.log | tail -1 | tr -dc 0-9)"
  done; echo "$1 $a 没渲成"; }
r fold 3502 1644 1
r rise 2054 1448 1
r ink 972 308 1
r soil 1280 252 1
r dig 1532 522 1
# 月面：坑的九级网格一起装要 4.8 GB，砸地那两秒切短，每小段只装用得上的几级
for q in "0 122 1" "122 122" "244 122" "366 122" "488 122" "610 12" "622 18" "640 18" "658 10" "668 12" "680 14" "694 38" "732 120" "852 120"; do r moon ${=q}; done
echo 全部走完一遍
