#!/bin/zsh
# 全片分段渲染，自己看内存和硬盘。用法：全片渲染_看守.sh 二进制 清单 输出目录 [最多几路]
# 清单一行一段：段名 起帧 帧数。每段每 24 帧落一个盘，断了从断的地方接着渲。
# 空闲内存低于 35% 不开新的一路；低于 15% 就停掉最后开的那一路（只停自己开的），留给别的程序；停掉的排回队尾。
BIN=$1; LIST=$2; OUT=$3; MAX=${4:-2}; ROOT="${0:A:h}/.."; mkdir -p $OUT; cd $ROOT; zmodload zsh/datetime
free(){ memory_pressure | tail -1 | grep -o '[0-9]*' }
disk(){ df -m . | tail -1 | awk '{print $4}' }
done_n(){ local d=$1 n=0 f; for f in $d/f*_*.mp4(N); do n=$((n+${${f:t:r}#*_})); done; echo $n }
typeset -a Q PID SEG; while read s a n; do [ -n "$s" ] && Q+=("$s $a $n"); done < $LIST
log(){ echo "$(strftime %H:%M:%S $EPOCHSECONDS) $*" | tee -a $OUT/看守.log }
next(){ local a=$2 e=$(($2+$3)) d=$OUT/$1_$2 g b; while [ $a -lt $e ]; do g=($d/f$(printf %05d $a)_*.mp4(N)); [ ${#g} -eq 0 ] && break; b=${${g[1]:t:r}#*_}; a=$((a+b)); done; echo $a }
typeset -A TRY
while [ ${#Q} -gt 0 -o ${#PID} -gt 0 ]; do
  F=$(free); D=$(disk)
  for ((i=${#PID};i>=1;i--)); do if ! kill -0 ${PID[$i]} 2>/dev/null; then q=(${=SEG[$i]}); a=$(next $q); if [ $a -ge $((q[2]+q[3])) ]; then log "好 $q 空闲 $F%"; else TRY[$SEG[$i]]=$((${TRY[$SEG[$i]]:-0}+1)); if [ ${TRY[$SEG[$i]]} -gt 6 ]; then log "放弃 $q 停在 $a"; else log "断 $q 停在 $a，排回去"; Q+=("$SEG[$i]"); fi; fi; PID[$i]=(); SEG[$i]=(); fi; done
  if [ ${#PID} -gt 0 ] && [ $F -lt 15 -o $D -lt 2500 ]; then log "空闲 $F% 硬盘 $D MB，停掉 ${SEG[-1]}"; kill ${PID[-1]}; sleep 4; continue; fi
  if [ ${#Q} -gt 0 -a ${#PID} -lt $MAX -a $F -ge 35 -a $D -gt 3500 ]; then q=(${=Q[1]}); Q[1]=(); a=$(next $q); d=$OUT/$q[1]_$q[2]; e=$((q[2]+q[3])); if [ $a -lt $e ]; then mkdir -p $d; rm -f $d/part.mp4; $BIN demov --root "$PWD" --s $q[1] --f0 $a --frames $((e-a)) --chunk 24 --dir $d --w ${FW:-1920} --scale ${SCALE:-0.6} >> $d/log 2>&1 & PID+=($!); SEG+=("$q"); log "开 $q 从 $a，空闲 $F%，共 ${#PID} 路"; sleep 12; fi; continue; fi
  sleep 3
done; log 全部结束
