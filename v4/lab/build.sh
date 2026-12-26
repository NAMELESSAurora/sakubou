#!/bin/sh
# 编译失败就退出，不留旧程序冒充新结果
cd "$(dirname "$0")" && if swiftc -O -wmo -num-threads 8 -swift-version 5 -o build/sb.new src/*.swift 2> build/log.txt; then mv build/sb.new build/sb; ls -la build/sb | awk '{print $5,$6,$7,$8}'; else grep -E 'error' build/log.txt | cut -c1-300; exit 1; fi
