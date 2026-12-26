#!/usr/bin/env bash
# Build the Aeolus standalone app on a Raspberry Pi 4 (64-bit Raspberry Pi OS with desktop).
# Keep aeolus-pi4-neon.patch in the same folder as this script.
set -euo pipefail

if [ "$(uname -m)" != "aarch64" ]; then
    echo "This needs 64-bit Raspberry Pi OS (aarch64)." >&2
    exit 1
fi
HERE="$(cd "$(dirname "$0")" && pwd)"

sudo apt-get update
sudo apt-get install -y git cmake g++ pkg-config libasound2-dev libx11-dev libxext-dev \
    libxrandr-dev libxinerama-dev libxcursor-dev libfreetype-dev libfontconfig1-dev

[ -d aeolus_plugin ] || git clone https://github.com/ajvdw/aeolus_plugin
cd aeolus_plugin
git submodule update --init --recursive

# Apply the NEON patch once.
if ! git apply --reverse --check "$HERE/aeolus-pi4-neon.patch" 2>/dev/null; then
    git apply "$HERE/aeolus-pi4-neon.patch"
fi

cmake -B build -DCMAKE_BUILD_TYPE=Release -DWITH_ASIO=OFF -DCMAKE_CXX_FLAGS="-mcpu=cortex-a72"

# Compiling JUCE is memory hungry: use one job below about 3 GB of RAM.
JOBS=2
[ "$(awk '/MemTotal/ {print $2}' /proc/meminfo)" -lt 3000000 ] && JOBS=1
cmake --build build --target Aeolus_Standalone -j"$JOBS"

echo "Done: $PWD/build/Aeolus_artefacts/Release/Standalone/Aeolus"
