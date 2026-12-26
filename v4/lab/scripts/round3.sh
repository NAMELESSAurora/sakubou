#!/bin/zsh
O=${SB_TMP:-${TMPDIR:-/tmp}/sakubou_lab}
export EX="--mb 2"; $O/seg.sh U4:180:4:2 U2:360:4:2 U1:90:4:2
export EX="--mb 1"; $O/seg.sh U3:180:1:1 M1:495:1:1
export EX=""; $O/seg.sh P1:360:1:1
