#!/bin/sh
# 带超时的渲染入口：SB_MAX 秒后自动停
cd "$(dirname "$0")" && exec perl -e 'alarm shift; exec @ARGV' "${SB_MAX:-100}" ./build/sb "$@"
