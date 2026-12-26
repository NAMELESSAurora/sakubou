#!/bin/zsh
# 编译小工具.sh：把合成和检查用的小程序编到 build/。换机器或清空 build/ 之后跑一次，约一分钟
export LC_ALL=en_US.UTF-8; cd ${0:A:h}/..; mkdir -p build
c() { swiftc -O "$2" -o build/$1 2>&1 | grep "error:"; [ -x build/$1 ] && echo "好 $1" || echo "没编成 $1" }
c reel tools/首尾相接_reel.swift      # 首尾相接，不重压
c trim tools/裁一段_trim.swift         # 裁一段，不重压
c join tools/join.swift                # 接片配歌
c filmcut2 tools/film.swift            # 前段合成
c fx11 tools/转场合成_fx11.swift       # 全片合成和转场
c sheetv tools/sheetv.swift            # 抽帧拼表
c jump tools/jump.swift                # 数帧、查突跳
c flick tools/查闪/flick.swift         # 查闪和断口
