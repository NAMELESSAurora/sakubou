#!/bin/zsh
# 用法：shots.sh "t:name[:extra args]" ...   720p 预览
cd "$(dirname "$0")"; for a in "$@"; do t=${a%%:*}; r=${a#*:}; n=${r%%:*}; x=""; [[ "$r" == *:* ]] && x=${r#*:}; SB_MAX=70 ./sb.sh still --t $t --w ${PW:-1280} --h ${PH:-720} --spp ${SPP:-4} --warm ${WARM:-10} --name $n ${=x} | grep -vE '建场|原型'; done
