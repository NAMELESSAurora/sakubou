#!/bin/sh
# guard2.sh 上限MB 日志 命令…：只看自己启动的进程；超上限、空闲低于 5%，或连续两次低于 10%，才停
lim=$1 log=$2; shift 2; "$@" & p=$!; pk=0; n=0; : > "$log"
while kill -0 $p 2>/dev/null; do m=$(footprint -p $p 2>/dev/null | awk '/phys_footprint:/{v=$2; if($3=="GB")v*=1024; if($3=="KB")v/=1024; print int(v)}' | head -1); m=${m:-0}; f=$(memory_pressure 2>/dev/null | awk '/free percentage/{print int($NF)}'); f=${f:-100}; [ "$m" -gt "$pk" ] && pk=$m; echo "$(date +%T) $m MB 空闲 ${f}%" >> "$log"
if [ "$f" -lt 10 ]; then n=$((n+1)); else n=0; fi
if [ "$m" -gt "$lim" ] || [ "$f" -lt 5 ] || [ "$n" -ge 2 ]; then echo "停下：$m MB 空闲 $f%" >> "$log"; kill $p; fi; sleep 3; done; wait $p; r=$?; echo "峰值 $pk MB 退出 $r" >> "$log"; exit $r
