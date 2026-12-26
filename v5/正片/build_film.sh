#!/bin/zsh
# 编译：先把源码抄一份再编，编的时候可以接着改；跟别的重活排一个队
cd "$(dirname "$0")"; mkdir -p build; n=${1:-film}; t=$(mktemp -d); cp -R src_film $t/
L=${RENDER_LOCK:-$HOME/Documents/projects/Aurora/C19/tools/blender.lock}; [ -d ${L:h} ] || L=${TMPDIR:-/tmp}/sakubou.lock
lockf -k -t 3400 $L swiftc -O -whole-module-optimization -num-threads 4 $t/src_film/*.swift -o build/$n.new 2>&1 | grep -E "error:" | sed "s#$t/##" | sort -u | head -40; [ -s build/$n.new ] && mv build/$n.new build/$n
rm -r $t
