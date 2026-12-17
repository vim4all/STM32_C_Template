#!/usr/bin/env bash
#
# One-shot install of the build/flash/debug toolchain for this project:
# arm-none-eabi-gcc, CMake, Ninja, OpenOCD, gdb-multiarch, picocom and
# stlink-tools (ST-Link probe support + udev rules).
# STM32CubeMX is not in apt: download it from st.com and install it to
# ~/STM32CubeMX (only needed to change pins/clocks, not to build).
#
# Usage: ./install_toolchain.sh

set -euo pipefail

# ── colours ──────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info() { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC}  $*"; }
err()  { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

# ── root check ───────────────────────────────────────────────────────────────
[ "$(id -u)" -eq 0 ] && err "Do not run as root. Run as your normal user."

# ── apt packages ─────────────────────────────────────────────────────────────
info "Installing apt prerequisites..."
sudo apt-get update -qq
sudo apt-get install -y \
    gcc-arm-none-eabi libnewlib-arm-none-eabi gdb-multiarch \
    cmake ninja-build \
    openocd stlink-tools \
    picocom git

# ── probe / serial access groups ─────────────────────────────────────────────
# openocd/stlink-tools ship udev rules that grant ST-Link/CMSIS-DAP access to
# the "plugdev" group; the ST-Link virtual COM port needs "dialout".
for grp in plugdev dialout; do
    if groups "$USER" | grep -qw "$grp"; then
        warn "User $USER already in $grp group."
    else
        info "Adding $USER to $grp group (re-login required to take effect)..."
        sudo usermod -aG "$grp" "$USER"
    fi
done

# ── done ─────────────────────────────────────────────────────────────────────
echo ""
info "Installation complete."
echo ""
arm-none-eabi-gcc --version | head -1
cmake --version | head -1
openocd --version 2>&1 | head -1
echo ""
echo "  To build this project:"
echo "      ./run_build.sh"
echo ""
echo "  To flash it (ST-Link, or any SWD probe OpenOCD supports):"
echo "      ./run_flash.sh"
echo ""
echo "  To see its printf output:"
echo "      ./run_terminal.sh"
echo ""
echo "  To debug it:"
echo "      ./run_openocd.sh   # terminal 1 — leave running"
echo "      ./run_debug.sh     # terminal 2"
echo ""
warn "If you were just added to 'plugdev'/'dialout', log out and back in before flashing."
