#!/usr/bin/env bash
# Optional helper: builds native Linux amd_fidelityfx_upscaler_vk.so (FSR 4.1.2 Lite INT8)
# locally from AMD's official FidelityFX SDK v2.4.0 using auz466/fsr4up-vk.
# No AMD proprietary binaries are redistributed in this repository.
set -euo pipefail

DEST_LIB="${1:-$(cd -- "$(dirname -- "$0")" && pwd)/lib}"
WORK_DIR="${TMPDIR:-/tmp}/fsr4up-vk-build"

for cmd in git cmake ninja python3 curl clang++; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing required build tool: $cmd"
        echo "Tip on SteamOS: run this inside a distrobox container (e.g. Arch) with:"
        echo "  sudo pacman -S --needed git cmake ninja python curl clang vulkan-headers"
        exit 1
    fi
done

rm -rf "$WORK_DIR"
git clone --depth 1 https://github.com/auz466/fsr4up-vk.git "$WORK_DIR"
cd "$WORK_DIR"
CC=clang CXX=clang++ CXXFLAGS="-O3 -march=znver2" ./tools/build/linux.sh

mkdir -p "$DEST_LIB"
cp -f "$WORK_DIR/build/amd_fidelityfx_upscaler_vk.so" "$DEST_LIB/amd_fidelityfx_upscaler_vk.so"
echo ""
echo "Installed: $DEST_LIB/amd_fidelityfx_upscaler_vk.so"
echo "Launch BOTW with FSR4UP_INT8=lite (already set in botw.sh) and pick Video -> Upscaler -> AMD FSR 4."
