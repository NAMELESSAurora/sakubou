#!/bin/zsh
# 把 koipath.py 的路线写回 Stage.swift
cd "$(dirname "$0")/.."; python3 -I - <<'P'
import subprocess
o=subprocess.run(['python3','-I','tools/koipath.py'],capture_output=True,text=True).stdout
P=[l for l in o.split('\n') if l.startswith('swift: ')][0][7:].strip()
s=open('src/Stage.swift',encoding='utf-8').read(); a=s.index("  lazy var koiPath = Spline(k: ["); b=s.index("\n",a); open('src/Stage.swift','w',encoding='utf-8').write(s[:a]+"  lazy var koiPath = Spline(k: ["+P+"])"+s[b:])
P
