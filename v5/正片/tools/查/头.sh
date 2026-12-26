# 各检查脚本共用：回到 正片/，准备排队的锁和临时目录
export LC_ALL=en_US.UTF-8; cd ${0:A:h}/../..
LK=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${LK:h} ] || LK=${TMPDIR:-/tmp}/sakubou.lock
QC=${QC:-build/qc}; mkdir -p $QC
