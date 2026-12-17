#!/usr/bin/env bash
#
# Attach GDB to an already-running OpenOCD server (./run_openocd.sh in
# another terminal) and load the ELF's debug symbols.
# Usage: ./run_debug.sh [Debug|Release]
# Default: Debug (unoptimized, full symbols, matches ./run_build.sh default).

set -euo pipefail
cd "$(dirname "$0")"

BUILD_TYPE="${1:-Debug}"
ELF="build/${BUILD_DIR_PREFIX:-}$BUILD_TYPE/STM32_C_Template.elf"

if [[ ! -f "$ELF" ]]; then
    echo "Error: $ELF not found — run ./run_build.sh $BUILD_TYPE first"
    exit 1
fi

echo "==> Connecting gdb-multiarch to :3333 (make sure ./run_openocd.sh is running)..."
gdb-multiarch "$ELF" \
    -ex "target extended-remote localhost:3333" \
    -ex "monitor reset halt"
