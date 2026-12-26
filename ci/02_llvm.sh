#!/bin/bash
set -e
cd ~/ios-sapphire
echo "[ci 02] llvmget $(date -u +%H:%M:%S)"
if ! bash tools/xnu-linux/llvmget.sh > ~/llvmget.log 2>&1; then tail -20 ~/llvmget.log; exit 1; fi
tail -3 ~/llvmget.log
echo "[ci 02] patch clang $(date -u +%H:%M:%S)"
S=~/xnu-tools/llvm-src
B=~/xnu-tools/llvm-build
python3 tools/xnu-linux/clang-xnu-builtins.py "$S/clang"
mkdir -p "$B"
if [ ! -f "$B/build.ninja" ]; then
  echo "[ci 02] cmake $(date -u +%H:%M:%S)"
  cmake -S "$S/llvm" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER=clang-18 -DCMAKE_CXX_COMPILER=clang++-18 -DLLVM_USE_LINKER=lld \
    -DCMAKE_CXX_FLAGS='-include cstdint' \
    -DCMAKE_C_FLAGS_RELEASE='-O1 -DNDEBUG' -DCMAKE_CXX_FLAGS_RELEASE='-O1 -DNDEBUG' \
    -DLLVM_PARALLEL_LINK_JOBS=1 \
    -DLLVM_ENABLE_PROJECTS=clang -DLLVM_TARGETS_TO_BUILD=AArch64 -DLLVM_ENABLE_ASSERTIONS=OFF \
    -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DCLANG_INCLUDE_TESTS=OFF \
    -DCLANG_ENABLE_STATIC_ANALYZER=OFF -DCLANG_ENABLE_ARCMT=OFF \
    -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF -DLLVM_ENABLE_TERMINFO=OFF > ~/cmake-llvm.log 2>&1 || { tail -30 ~/cmake-llvm.log; exit 1; }
fi
echo "[ci 02] ninja $(date -u +%H:%M:%S) jobs=${LLVM_JOBS:-4}"
set +e
ninja -C "$B" -j"${LLVM_JOBS:-4}" clang > ~/ninja-llvm.log 2>&1
r=$?
set -e
tail -5 ~/ninja-llvm.log
echo "[ci 02] ninja exit=$r $(date -u +%H:%M:%S)"
if [ $r -ne 0 ]; then grep -m 20 -i -e 'error' -e 'killed' ~/ninja-llvm.log; exit $r; fi
"$B/bin/clang" --version | head -1
echo "[ci 02] llvm ok $(date -u +%H:%M:%S)"
