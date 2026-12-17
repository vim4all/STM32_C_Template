#!/usr/bin/env bash
#
# Flash the STM32 over SWD via OpenOCD (ST-Link, or any other probe OpenOCD
# supports: pass its interface config as $2, e.g. interface/cmsis-dap.cfg).
# Usage: ./run_flash.sh [Debug|Release] [interface-cfg]
# Default build type: Debug. Default interface: interface/stlink.cfg.

set -euo pipefail
cd "$(dirname "$0")"

BUILD_TYPE="${1:-Debug}"
INTERFACE="${2:-interface/stlink.cfg}"
TARGET="target/stm32g4x.cfg"

# Dev container: give the container user access to the probe/port.
tools/usb_access.sh
ELF="build/${BUILD_DIR_PREFIX:-}$BUILD_TYPE/STM32_C_Template.elf"

if [[ ! -f "$ELF" ]]; then
    echo "Error: $ELF not found — run ./run_build.sh $BUILD_TYPE first"
    exit 1
fi

echo "==> Flashing $ELF via OpenOCD ($INTERFACE)..."
openocd -f "$INTERFACE" -f "$TARGET" \
    -c "program $ELF verify reset exit"

echo ""
echo "✅ Flash complete."
