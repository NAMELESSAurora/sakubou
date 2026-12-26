#!/bin/sh
# 带超时的渲染入口：SB_MAX 秒后自动停
# 关掉系统对大块内存的缓存：建场时的临时数据用完立刻归还，能省约 1 GB
export MallocLargeCache=0
cd "$(dirname "$0")" && exec perl -e 'alarm shift; exec @ARGV' "${SB_MAX:-100}" ./build/sb "$@"
