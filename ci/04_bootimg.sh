#!/bin/bash
set -e
export PATH=~/xnu-tools/bin:$PATH
export SPLASH="${SPLASH:-old}"
cd ~/ios-sapphire
K=~/xnu-local/build/xnu.obj/DEVELOPMENT_ARM64_SWEET/kernel.development.sweet
OUT=~/out
DEST="${DEST:-$GITHUB_WORKSPACE/dist-boot}"
rm -rf "$OUT" && mkdir -p "$OUT"
cp "$K" "$OUT/kernel.development.sweet"
echo "[ci 04] build rw boot image $(date -u +%H:%M:%S)"
if ! bash tools/sapphire-boot.sh "$K" "$OUT/sapphire-boot.img" > "$OUT/build-rw.log" 2>&1; then tail -30 "$OUT/build-rw.log"; exit 1; fi
cp shim/out/payload.bin "$OUT/payload-rw.bin"
cp shim/out/sapphire.adt "$OUT/sapphire.adt"
echo "[ci 04] build readonly boot image $(date -u +%H:%M:%S)"
if ! bash tools/sapphire-boot.sh --readonly "$K" "$OUT/sapphire-boot-readonly.img" > "$OUT/build-ro.log" 2>&1; then tail -30 "$OUT/build-ro.log"; exit 1; fi
cp shim/out/payload.bin "$OUT/payload-readonly.bin"
cp ~/xnu-local/build/xnu.obj/DEVELOPMENT_ARM64_SWEET/kernel.development.sweet "$OUT/kernel.development.sweet"
(cd "$OUT" && sha256sum * > SHA256SUMS)
ls -l "$OUT"
mkdir -p "$DEST"
cp -f "$OUT"/* "$DEST"/
echo "[ci 04] bootimg ok $(date -u +%H:%M:%S)"
