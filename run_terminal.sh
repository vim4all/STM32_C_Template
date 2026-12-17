#!/usr/bin/env bash
#
# Open an interactive terminal to the firmware's printf console (USART2,
# PA2/PA3). On Nucleo boards it reaches the PC through the ST-Link's
# virtual COM port, so no extra adapter is needed.
# Usage: ./run_terminal.sh [port]
# Default port: /dev/ttyACM0 (ST-Link VCP). For an external USB-UART
# bridge pass /dev/ttyUSB0 explicitly.
#
# Exit picocom with Ctrl-A Ctrl-X.

set -euo pipefail
cd "$(dirname "$0")"

PORT="${1:-/dev/ttyACM0}"

# Dev container: give the container user access to the probe/port.
tools/usb_access.sh
BAUD=115200

if [[ ! -e "$PORT" ]]; then
    echo "Error: $PORT not found — is the board plugged in?"
    exit 1
fi

echo "==> Connecting to $PORT at ${BAUD} baud (Ctrl-A Ctrl-X to exit)..."
picocom -b "$BAUD" "$PORT"
