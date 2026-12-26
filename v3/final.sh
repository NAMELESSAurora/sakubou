#!/bin/zsh
# final.sh [起 止]：单进程分块渲 1080p60（并行会触发显卡超时），缺帧自动补渲两次，最后核对帧数
cd "$(dirname "$0")"; O=${OUT:-out/fin}; A=${1:-0}; B=${2:-1560}; mkdir -p $O
part(){ SB_MAX=${MAXS:-600} ./sb.sh seq --from $1 --to $2 --base $1 --step 1 --w 1920 --h 1080 --spp ${SPP:-14} --warm 12 --out $O > $O.p$1.log 2>&1; }
miss(){ python3 -I - $O $A $B <<'P'
import os,sys
o,a,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); r=[]
for i in range(a,b):
    if not os.path.exists('%s/f%05d.jpg'%(o,i)):
        if r and r[-1][1]==i and i-r[-1][0]<130: r[-1][1]=i+1
        else: r.append([i,i+1])
print('\n'.join('%d %d'%tuple(x) for x in r))
P
}
for n in 1 2 3; do L=("${(@f)$(miss)}"); [[ -z "$L[1]" ]] && break; for x in $L; do part ${=x}; done; done
R=$(miss); if [[ -n "$R" ]]; then echo "仍缺帧: $R"; exit 1; fi; echo "帧齐全 $A-$B"
