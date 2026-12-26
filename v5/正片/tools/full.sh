#!/bin/zsh
# tools/full.sh 输出.mov 歌.wav [工作文件夹]：一次只渲一小段（都在镜头分界处断开），渲完打勾；被停就等内存空出来只补那一段；最后接片配歌
# 先编译：./build_film.sh film，以及 swiftc -O tools/join.swift -o build/join
cd "${0:A:h}/.."; O=$1 W=$2 D=${3:-out/seg}; mkdir -p $D
L=("01 0 16.7" "02 16.7 21.33333" "03 21.33333 41.3" "04 41.3 80.7" "05 80.7 121.2" "06 121.2 127.56667" "07 127.56667 136.83333" "08 136.83333 145.23333" "09 145.23333 154.23333" "10 154.23333 163.26667" "11 163.26667 205.86667" "12 205.86667 214.9" "13 214.9 225.23333" "14 225.23333 244")
fr() { memory_pressure | awk '/free percentage/{print int($NF)}' }
for r in {1..12}; do for x in $L; do set -- ${=x}; [ -f $D/$1.done ] && continue
  g=0; for w in {1..240}; do [ $(fr) -ge 45 ] && g=$((g+1)) || g=0; [ $g -ge 2 ] && break; sleep 4; done
  tools/guard.sh 7000 $D/$1.log build/film video --w 1920 --scale 0.75 --a $2 --b $3 --out $D/$1.mp4 > $D/$1.txt 2>&1 && touch $D/$1.done; done; done
f=(); for x in $L; do i=${x%% *}; [ -f $D/$i.done ] || { echo "第 $i 段没渲成"; exit 1; }; f+=($D/$i.mp4); done
build/join "$O" "$W" $f
