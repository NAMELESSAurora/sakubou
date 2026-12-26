#!/bin/sh
cd "$(dirname "$0")" && mkdir -p build && swiftc -O -wmo -swift-version 5 -o build/grey.new src/*.swift 2> build/log.txt && mv build/grey.new build/grey || { grep error: build/log.txt | cut -c1-260 | head -20; exit 1; }
