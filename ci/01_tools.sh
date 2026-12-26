#!/bin/bash
set -e
export PATH=~/xnu-tools/bin:$PATH
cd ~/ios-sapphire
echo "[ci 01] mktools $(date -u +%H:%M:%S)"
bash tools/xnu-linux/mktools.sh
echo "[ci 01] pin PureDarwin 2cb5bae802"
PD=~/tools-dl/pd/PureDarwin
git -C "$PD" fetch -q --depth 1 origin 2cb5bae802ec798bfec1c44e8731db535c0e89e4
git -C "$PD" checkout -q FETCH_HEAD
echo "[ci 01] mkld64 $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/mkld64.sh > ~/mkld64.log 2>&1; then tail -40 ~/mkld64.log; exit 1; fi
tail -2 ~/mkld64.log
echo "[ci 01] mkcct $(date -u +%H:%M:%S)"
bash tools/xnu-linux/mkcct.sh > ~/mkcct.log 2>&1 || true
tail -10 ~/mkcct.log
echo "[ci 01] mkmig $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/mkmig.sh > ~/mkmig.log 2>&1; then tail -30 ~/mkmig.log; exit 1; fi
tail -1 ~/mkmig.log
echo "[ci 01] mkiig $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/mkiig.sh > ~/mkiig.log 2>&1; then tail -30 ~/mkiig.log; exit 1; fi
tail -2 ~/mkiig.log
echo "[ci 01] xsdk $(date -u +%H:%M:%S)"
bash tools/xnu-linux/xsdk.sh > ~/xsdk.log 2>&1 || { tail -20 ~/xsdk.log; exit 1; }
test -f ~/xnu-tools/MacOSX.sdk/usr/include/TargetConditionals.h
echo "[ci 01] xavail $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/xavail.sh > ~/xavail.log 2>&1; then tail -30 ~/xavail.log; exit 1; fi
echo "[ci 01] xdisp $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/xdisp.sh > ~/xdisp.log 2>&1; then tail -30 ~/xdisp.log; exit 1; fi
echo "[ci 01] tools in bin:"; ls -l ~/xnu-tools/bin
echo "[ci 01] tools ok $(date -u +%H:%M:%S)"
