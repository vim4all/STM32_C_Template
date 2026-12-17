#!/usr/bin/env bash
#
# Rebuild the project and flash the board.
# Usage: ./run_rebuild.sh [Debug|Release] [interface-cfg]
# Default build type: Debug. Default interface: interface/stlink.cfg.

set -euo pipefail
cd "$(dirname "$0")"

BUILD_TYPE="${1:-Debug}"
INTERFACE="${2:-interface/stlink.cfg}"

./run_build.sh "$BUILD_TYPE"
echo ""
./run_flash.sh "$BUILD_TYPE" "$INTERFACE"
