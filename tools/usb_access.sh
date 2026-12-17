#!/usr/bin/env bash
#
# Dev container only: let the non-root container user open the ST-Link (USB
# node for OpenOCD, plus its virtual COM port). There is no udev in the
# container, so these nodes can be root-only: always on a Windows host (WSL2
# VM), and on a Linux host without the openocd/stlink udev rules.
#
# Only ST devices (USB vendor 0483) that are not already accessible are
# touched. On a Linux host /dev/bus/usb is the host's own, so the change is
# visible there too, until the probe is replugged.
#
# Called by run_flash/run_openocd/run_terminal, the F5 debug config and
# postStartCommand. Does nothing outside the container.

[[ "${STM32_DEVCONTAINER:-}" == 1 ]] || exit 0
command -v sudo >/dev/null || exit 0

ST_VID=0483
nodes=()

for dev in /sys/bus/usb/devices/*; do
    [[ -f "$dev/idVendor" && "$(<"$dev/idVendor")" == "$ST_VID" ]] || continue
    node=$(printf '/dev/bus/usb/%03d/%03d' "$(<"$dev/busnum")" "$(<"$dev/devnum")")
    [[ -e "$node" && ! -w "$node" ]] && nodes+=("$node")
    # Its CDC-ACM serial port(s), if any.
    for tty in "$dev"/*/tty/tty* "$dev"/*/tty?*; do
        name=${tty##*/}
        [[ "$name" == tty?* && -e "/dev/$name" && ! -w "/dev/$name" ]] && nodes+=("/dev/$name")
    done
done

((${#nodes[@]})) && sudo -n chmod a+rw "${nodes[@]}" 2>/dev/null
exit 0
