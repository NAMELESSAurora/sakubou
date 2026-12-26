#!/bin/sh
# guard.sh 上限MB 日志 命令…：只看自己启动的那个进程；占用超过上限，或全机空闲低于 25%，就停掉它
lim=$1 log=$2; shift 2; "$@" & p=$!; pk=0; : > "$log"
while kill -0 $p 2>/dev/null; do c=$(pgrep -P $p -f "build/sb" | head -1); q=${c:-$p}; m=$(footprint -p $q 2>/dev/null | awk '/phys_footprint:/{v=$2; if($3=="GB")v*=1024; if($3=="KB")v/=1024; print int(v)}' | head -1); [ -z "$m" ] && m=$(ps -o rss= -p $q 2>/dev/null | awk '{print int($1/1024)}'); m=${m:-0}; f=$(memory_pressure 2>/dev/null | awk '/free percentage/{print int($NF)}'); [ "$m" -gt "$pk" ] && pk=$m; echo "$(date +%T) $m MB 空闲 ${f}%" >> "$log"
if [ "$m" -gt "$lim" ] || [ "${f:-100}" -lt 25 ]; then echo "超限，停下：$m MB 空闲 $f%" | tee -a "$log"; kill $q; fi; sleep 3; done; wait $p; r=$?; echo "峰值 $pk MB 退出 $r"; exit $r
