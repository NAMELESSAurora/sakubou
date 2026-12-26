#!/bin/sh
# 改过着色器先跑这个：小图渲金阁，近处的礁石应当是暗的；变成亮紫色说明深度又乱了
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}; cd "$(dirname "$0")"; SB_MAX=25 WARM=2 ./v.sh kin CHK 320 180 1 >/dev/null 2>&1; python3 -I $O/dep.py $O/st/CHK_07.40.png | tee /tmp/chk.txt; grep -q 好 /tmp/chk.txt
