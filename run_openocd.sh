#!/usr/bin/env bash
#
# Launch OpenOCD for the STM32 over SWD and leave it running:
#
#   :3333  GDB server     ./run_debug.sh, or any GDB / IDE debugger
#   :4444  telnet         OpenOCD command line
#   swo.log               ITM port 0 output (SWO on PB3), if the firmware uses it
#
# Default probe: ST-Link (V2/V2-1/V3). For another probe pass its OpenOCD
# interface config as $1, e.g.  ./run_openocd.sh interface/cmsis-dap.cfg
#
# The SWO line assumes a 170 MHz core clock (see the .ioc). Change the
# frequency there if you change the clock tree. "tpiu config" is the
# OpenOCD 0.11 syntax (0.12 still accepts it). It is wrapped in `catch` so a
# probe without SWO does not abort OpenOCD.
#
# Usage: ./run_openocd.sh [interface-cfg]

set -euo pipefail
cd "$(dirname "$0")"

INTERFACE="${1:-interface/stlink.cfg}"
TARGET="target/stm32g4x.cfg"

# Dev container: give the container user access to the probe/port.
tools/usb_access.sh
CORE_HZ=170000000
SWO_HZ=2000000

echo "✅ OpenOCD: GDB :3333, telnet :4444, SWO -> swo.log"
openocd -f "$INTERFACE" -f "$TARGET" \
    -c "init" \
    -c "catch {tpiu config internal swo.log uart off $CORE_HZ $SWO_HZ}" \
    -c "catch {itm port 0 on}"
echo "✅ OpenOCD closed"
