# STM32 C Template

Minimal bare-metal STM32 project: STM32CubeMX (HAL) + CMake + Ninja +
arm-none-eabi-gcc, flashed and debugged with OpenOCD. It blinks two LEDs and
prints to a UART console. It is the STM32 counterpart of `ESP32_C_Template`.

Target: **STM32G431RBTx** (LQFP64, 128 KB flash, 32 KB RAM), for example the
NUCLEO-G431RB.

| Item | Setting |
|------|---------|
| Clock | HSI 16 MHz → PLL (/4 ×85 /2) → **170 MHz** (no crystal needed) |
| LED1 | PA5 (the Nucleo's user LED LD2) |
| LED2 | PB0 (external LED + resistor) |
| Console | USART2 PA2/PA3, 115200 8N1 → ST-Link virtual COM port |
| Debug | SWD PA13/PA14, SWO PB3 |

## Quick start

```bash
./install_toolchain.sh        # once: gcc-arm-none-eabi, cmake, ninja, openocd, gdb-multiarch, picocom
./run_build.sh [Debug|Release]   # → build/<type>/STM32_C_Template.{elf,bin,hex}
./run_flash.sh [Debug|Release] [interface-cfg]   # OpenOCD, default interface/stlink.cfg
./run_rebuild.sh              # build + flash
./run_terminal.sh [port]      # printf console, default /dev/ttyACM0
```

Debugging (two terminals):

```bash
./run_openocd.sh [interface-cfg]   # GDB :3333, telnet :4444, SWO → swo.log
./run_debug.sh [Debug|Release]     # gdb-multiarch, attached and halted at reset
```

Another probe: pass its OpenOCD config, e.g. `./run_flash.sh Debug interface/cmsis-dap.cfg`.

In VS Code: **Ctrl+Shift+B** builds Debug, **F5** builds, flashes and stops at
`main()` (Cortex-Debug + OpenOCD), and *Tasks: Run Task* has Flash and Serial
terminal.

## Dev container (Linux and Windows)

`.devcontainer/` is an Ubuntu 22.04 image with arm-none-eabi-gcc, CMake,
Ninja, OpenOCD, gdb-multiarch and picocom. Inside it every host is Linux, so
the `run_*.sh` scripts, tasks and F5 work the same on Linux and Windows.
Open the folder in VS Code and choose *Reopen in Container*.

The container builds to `build/container-<type>/`, the host to
`build/<type>/`. CMake caches absolute paths, so the two must not share a
build folder.

**User.** The container runs as the non-root user `dev`. On a Linux host VS
Code changes its UID to yours, so `build/` and `.git` stay owned by you and
committing from inside the container is safe.

**ST-Link access.** The container runs privileged with `/dev/bus/usb` mounted,
so it sees the probe and its COM port `/dev/ttyACM0`. **Plug the board in
before the container starts**: if `/dev/ttyACM0` is missing, run
*Dev Containers: Rebuild/Reopen in Container*. The container has no udev, so
`tools/usb_access.sh` makes the device nodes usable by `dev` (through
passwordless sudo). It runs when the container starts and before every
flash, debug (F5) or terminal session. Run it yourself (task *USB access*)
if a tool you start directly, like `openocd`, reports permission denied after
a replug.

- **Linux host:** nothing else to do.
- **Windows host** (Docker Desktop, WSL2 backend): USB must be passed to WSL
  with [usbipd-win](https://github.com/dorssel/usbipd-win).
  1. Once: `winget install usbipd`.
  2. Each session, before opening the container, in PowerShell:
     ```powershell
     powershell -ExecutionPolicy Bypass -File tools\attach_stlink.ps1
     ```
     The first run asks for admin rights once. Keep the window open: it
     re-attaches the probe after a replug (`-Once` attaches and exits).
  3. While attached, the ST-Link is gone from Windows (no COMx, no
     STM32CubeProgrammer). Close the window and replug to get it back.
- **Line endings:** `.gitattributes` forces LF, so a Windows checkout with
  `core.autocrlf=true` still gives scripts that run in the container.
  Clone inside WSL (`\\wsl$\...`) rather than on `C:\` for much faster builds.

STM32CubeMX is **not** in the container: run it (and `./run_cubemx.sh`) on the
host.

## Layout

```
STM32_C_Template.ioc      CubeMX project: the source of truth for pins, clocks, peripherals
Core/Src/main.c           generated; user code only between USER CODE BEGIN/END
Core/Src/stmGPIO.c        application code (LED helpers)
Core/Inc/stmGPIO.h
Core/Src/stm32g4xx_*.c    generated (IRQ handlers, MSP init)
Drivers/                  generated (HAL + CMSIS)
cmake/                    generated toolchain file + CubeMX source list
CMakeLists.txt            top level: yours to edit, CubeMX never rewrites it
.devcontainer/            Docker image + VS Code dev container settings
.vscode/                  tasks (build/flash/terminal) and F5 debug config
tools/attach_stlink.ps1   Windows host: pass the ST-Link to the container
tools/usb_access.sh       dev container: let the non-root user open the probe
STM32G431XX_FLASH.ld      linker script (CubeMX keeps it on regeneration)
```

## Changing pins, clocks or peripherals

1. Open `STM32_C_Template.ioc` in STM32CubeMX and edit it, keeping
   *Toolchain/IDE = CMake*.
2. Regenerate, from the GUI or headless:
   ```bash
   ./run_cubemx.sh       # CUBEMX=/path/to/STM32CubeMX to override ~/STM32CubeMX
   ```
3. Only code between `USER CODE BEGIN` / `USER CODE END` survives regeneration.
   Put real application code in your own files (like `stmGPIO.c`) and call it
   from those blocks in `main.c`.

## Adding a source file

Add it to the top-level `CMakeLists.txt` in **both** `target_sources` and the
`set_source_files_properties` warnings list (`-Wall -Wextra -Wshadow
-Wdouble-promotion` apply to your code only, not to the HAL).

## Porting to another STM32

Create a new project for the chip in CubeMX (Toolchain = CMake), copy
`Core/Src/stmGPIO.c`, `Core/Inc/stmGPIO.h`, the `run_*.sh` scripts and the
USER CODE blocks of `main.c`, then change `TARGET=target/stm32g4x.cfg` in
`run_flash.sh` / `run_openocd.sh` and the core clock in `run_openocd.sh`.
