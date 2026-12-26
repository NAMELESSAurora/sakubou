#!/bin/zsh
# 花绳和七朵花有没有扎进鸟居：直接拿 src_film/L4Hana.swift 里的走线，逐点查。几秒钟
cd "${0:a:h}"; T=$(mktemp -d); sed -n '1,45p' ../../src_film/L4Hana.swift | sed '/^func hnP/d;/^\/\/\/ 圆杆/,$d' > $T/path.swift; swiftc -O base.swift $T/path.swift main.swift -o $T/t && $T/t; rm -r $T
