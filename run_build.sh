#!/usr/bin/env bash
#
# Configure and build the firmware.
# Usage: ./run_build.sh [Debug|Release]
# Default: Debug (unoptimized, full symbols, matches ./run_debug.sh).

set -euo pipefail
cd "$(dirname "$0")"

BUILD_TYPE="${1:-Debug}"

if [[ "$BUILD_TYPE" != "Debug" && "$BUILD_TYPE" != "Release" ]]; then
    echo "Error: build type must be Debug or Release, got '$BUILD_TYPE'"
    exit 1
fi

echo "==> Configuring ($BUILD_TYPE)..."
cmake --preset "$BUILD_TYPE" >/dev/null

echo "==> Building ($BUILD_TYPE)..."
if ! cmake --build --preset "$BUILD_TYPE"; then
    echo ""
    echo "❌ Build FAILED."
    exit 1
fi

echo ""
echo "✅ Build successful: build/${BUILD_DIR_PREFIX:-}$BUILD_TYPE/STM32_C_Template.elf"
