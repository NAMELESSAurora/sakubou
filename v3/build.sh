#!/bin/sh
cd "$(dirname "$0")" && swiftc -O -swift-version 5 -o build/sb src/*.swift 2>&1 | grep -E 'error|warning: var' ; [ -x build/sb ] && ls -la build/sb | awk '{print $5,$6,$7,$8}'
