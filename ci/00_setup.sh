#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive
echo "[ci 00] dirs $(date -u +%H:%M:%S)"
sudo mkdir -p /mnt/b
sudo chown -R "$(id -u):$(id -g)" /mnt/b
mkdir -p /mnt/b/xnu-tools /mnt/b/tools-dl /mnt/b/xnu-local /mnt/b/sdks /mnt/b/xnu-src
ln -sfn /mnt/b/xnu-tools ~/xnu-tools
ln -sfn /mnt/b/tools-dl ~/tools-dl
ln -sfn /mnt/b/xnu-local ~/xnu-local
ln -sfn /mnt/b/sdks ~/sdks
ln -sfn /mnt/b/xnu-src ~/xnu-src
ln -sfn "$GITHUB_WORKSPACE" ~/ios-sapphire
echo "[ci 00] apt $(date -u +%H:%M:%S)"
sudo apt-get update -qq
sudo apt-get install -y -qq git curl ca-certificates xz-utils make build-essential \
  clang-18 lld-18 llvm-18 cmake ninja-build bison flex libssl-dev zlib1g-dev \
  libxml2-dev uuid-dev unifdef tcsh ed gawk pax xxd python3-yaml python3-numpy \
  python3-pil ruby gcc-aarch64-linux-gnu cpio
echo "[ci 00] xnu-src $(date -u +%H:%M:%S)"
if [ ! -d ~/xnu-src/.git ]; then
  git clone -q --depth 1 --branch xnu-8796.141.3 https://github.com/apple-oss-distributions/xnu.git ~/xnu-src
fi
git -C ~/xnu-src log --oneline -1
git -C ~/xnu-src cat-file -t 1b191cb
echo "[ci 00] theos sdk $(date -u +%H:%M:%S)"
if [ ! -d ~/sdks/theos-sdks/.git ]; then
  git clone -q --filter=blob:none --no-checkout https://github.com/theos/sdks.git ~/sdks/theos-sdks
fi
cd ~/sdks/theos-sdks
git sparse-checkout init --cone
git sparse-checkout set iPhoneOS16.5.sdk
git checkout -q
du -sh ~/sdks/theos-sdks/iPhoneOS16.5.sdk
mkdir -p ~/xnu-local
echo "[ci 00] setup ok $(date -u +%H:%M:%S)"
