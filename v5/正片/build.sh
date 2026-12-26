#!/bin/zsh
cd "$(dirname "$0")"; mkdir -p build; swiftc -O -whole-module-optimization src/*.swift -o build/zp 2>&1 | grep -E "error:" ; exit 0
