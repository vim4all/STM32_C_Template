#!/usr/bin/env bash
#
# Regenerate the CubeMX code from STM32_C_Template.ioc headless (no GUI).
# Code between USER CODE BEGIN/END is kept; everything else in the generated
# files is overwritten.
# Usage: ./run_cubemx.sh
# CubeMX location: $CUBEMX, default ~/STM32CubeMX/STM32CubeMX.

set -euo pipefail
cd "$(dirname "$0")"

CUBEMX="${CUBEMX:-$HOME/STM32CubeMX/STM32CubeMX}"
IOC="$PWD/STM32_C_Template.ioc"

[[ -x "$CUBEMX" ]] || { echo "Error: STM32CubeMX not found at $CUBEMX (set CUBEMX=...)"; exit 1; }

SCRIPT="$(mktemp)"
trap 'rm -f "$SCRIPT"' EXIT
printf 'config load %s\nproject generate\nexit\n' "$IOC" > "$SCRIPT"

echo "==> Generating code from $IOC..."
"$CUBEMX" -q "$SCRIPT"

# CubeMX writes CRLF; the repo is LF (.gitattributes).
grep -rlIZ $'\r' Core Drivers cmake .mxproject ./*.ld ./*.s 2>/dev/null | xargs -0 -r sed -i 's/\r$//'

# CubeMX leaves backup copies behind.
find . -name '*_save' -not -path './build/*' -exec rm -rf {} +

echo "✅ Generation complete. Review with: git status"
