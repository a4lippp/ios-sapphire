#!/bin/bash
set -e
export PATH=~/xnu-tools/bin:$PATH
cd ~/ios-sapphire
echo "[ci 02prep] xprep $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/xprep.sh > ~/xprep.log 2>&1; then tail -40 ~/xprep.log; exit 1; fi
grep -E 'applied [0-9]+, skipped' ~/xprep.log | tail -1
grep -E '^SKIP ' ~/xprep.log | tr '\n' ' '; echo
echo "[ci 02prep] ok $(date -u +%H:%M:%S)"
