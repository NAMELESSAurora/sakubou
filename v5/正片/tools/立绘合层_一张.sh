# lay1 名字 延伸 额外环境 层…（从后到前）
export LC_ALL=en_US.UTF-8; S=${IE:-${TMPDIR:-/tmp}}; B=${0:A:h}/../../立绘全息; n=$1; e=$2; x=$3; shift 3; f=($B/原图/${n}_seed*.png); L=(); for q in $@; do L+=($S/ie_zip/$q.png); done
env ALPHA=1 ${WD-WIDE=1} EXT=$e ${=x} $S/laykey "$f[1]" "$S/ie_out/$n" 0 1 0 $L > $S/ie_out/$n.txt 2>&1; echo "$n $(grep 放在 $S/ie_out/$n.txt | awk '{printf "%s,%s:%.0f  ",$4,$5,$7}') $(grep 认领 $S/ie_out/$n.txt)"
