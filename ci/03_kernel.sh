#!/bin/bash
set -e
export PATH=~/xnu-tools/bin:$PATH
export XNU_JOBS="${XNU_JOBS:-4}"
cd ~/ios-sapphire
echo "[ci 03] xall $(date -u +%H:%M:%S) XNU_JOBS=$XNU_JOBS"
if ! bash tools/xnu-linux/xall.sh > ~/xall.log 2>&1; then echo "xall failed"; tail -40 ~/xall.log; exit 1; fi
echo "[ci 03] xcckext $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/xcckext.sh > ~/xcckext.log 2>&1; then tail -20 ~/xcckext.log; exit 1; fi
echo "[ci 03] xmake install $(date -u +%H:%M:%S)"
bash tools/xnu-linux/xmake.sh install > ~/xmake-wrapper.log 2>&1 || true
K=~/xnu-local/build/xnu.obj/DEVELOPMENT_ARM64_SWEET/kernel.development.sweet
if [ ! -s "$K" ]; then
  echo "NO KERNEL"
  tail -50 ~/xnu-local/install.log 2>/dev/null
  exit 1
fi
ls -l "$K"
strings "$K" | grep -m1 'Darwin Kernel Version' || true
echo "[ci 03] kernel ok $(date -u +%H:%M:%S)"
