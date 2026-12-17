<div align="center">

# 🔧 STM32 C Template

**A minimal bare-metal C project for the STM32G431: CubeMX + CMake + OpenOCD, ready to build, flash and debug**

[![Guide](https://img.shields.io/badge/guide-step_by_step-0D9488)](https://vim4all.github.io/posts/STM32-C-Template/)
![STM32G431](https://img.shields.io/badge/STM32-G431RB-03234B?logo=stmicroelectronics&logoColor=white)
![C](https://img.shields.io/badge/C-HAL-A8B9CC?logo=c&logoColor=white)
![STM32CubeMX](https://img.shields.io/badge/STM32CubeMX-.ioc-03234B)
![CMake](https://img.shields.io/badge/CMake-Ninja-064F8C?logo=cmake&logoColor=white)
![OpenOCD](https://img.shields.io/badge/OpenOCD-ST--Link-2E7D32)
![Dev Container](https://img.shields.io/badge/Dev_Container-Linux_%7C_Windows-2496ED?logo=docker&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-blue)

</div>

---

> [!NOTE]
> **What it is.** A starting point for STM32 firmware in plain C without an IDE lock-in. The hardware setup lives in an STM32CubeMX `.ioc` file, the build is CMake + Ninja + `arm-none-eabi-gcc`, and flashing and debugging go through OpenOCD and an ST-Link.
>
> **What it does.** The example blinks two LEDs and prints to a serial console. That's enough to prove that the clock, GPIO, UART, flashing and debugging all work, and small enough to delete when you start your own project.
>
> **Where it runs.** On a Linux host directly, or in the included dev container on Linux and Windows. It's the STM32 counterpart of [ESP32_C_Template](https://github.com/vim4all/ESP32_C_Template).
>
> **Step-by-step guide:** [STM32 project template in C: CubeMX, CMake and OpenOCD, on Linux and Windows](https://vim4all.github.io/posts/STM32-C-Template/).

## ✨ What's inside

- 🧩 **STM32CubeMX project** (`STM32_C_Template.ioc`) with only the LEDs, USART2 and the debug pins. Regenerate it from the GUI or headless with `./run_cubemx.sh`; your code between `USER CODE` markers survives
- ⚙️ **CMake presets** for Debug and Release, Ninja, `arm-none-eabi-gcc`. Strict warnings (`-Wall -Wextra -Wshadow -Wdouble-promotion`) apply to your code only, not to the HAL
- 💡 **LED helper module** (`stmGPIO.c/.h`) with the same API as `espGPIO` in the ESP32 template: `my_led_initialize`, `my_led_blink`, `my_led_set`
- 🖨️ **`printf` over USART2**, which a Nucleo board passes to the PC through the ST-Link's virtual COM port: no USB-UART adapter needed
- 🛠️ **One script per step**: install, build, flash, serial console, OpenOCD, GDB, CubeMX regeneration
- 🐞 **VS Code integration**: **Ctrl+Shift+B** builds, **F5** builds, flashes and stops at `main()` (Cortex-Debug)
- 🐳 **Dev container** with the whole toolchain, a non-root user and ST-Link USB access, for Linux and Windows hosts

## 🎯 Target

| Item | Setting |
|---|---|
| MCU | **STM32G431RBTx**: Cortex-M4F, LQFP64, 128 KB flash, 32 KB RAM |
| Board | [NUCLEO-G431RB](https://www.st.com/en/evaluation-tools/nucleo-g431rb.html), or any board with this chip |
| Clock | HSI 16 MHz → PLL (/4 ×85 /2) → **170 MHz**, no crystal needed |
| LED1 | **PA5**, the Nucleo's user LED LD2 |
| LED2 | **PB0**, external LED + resistor |
| Console | **USART2** PA2/PA3, 115200 8N1 → ST-Link virtual COM port (`/dev/ttyACM0`) |
| Debug | SWD PA13/PA14, SWO PB3 |

## 🗺️ How it fits together

```mermaid
flowchart LR
    IOC["STM32_C_Template.ioc<br/>pins, clocks, peripherals"] -- "CubeMX<br/>./run_cubemx.sh" --> GEN["Core/, Drivers/<br/>generated HAL code"]
    APP["stmGPIO.c<br/>+ USER CODE in main.c"] --> CM
    GEN --> CM["CMake + Ninja<br/>./run_build.sh"]
    CM --> ELF["build/Debug/<br/>STM32_C_Template.elf"]
    ELF -- "OpenOCD + ST-Link<br/>./run_flash.sh" --> MCU(["STM32G431"])
    MCU -- "USART2 → VCP<br/>./run_terminal.sh" --> PC(["Serial console"])
    DBG(["Debugger"]) -. "SWD · GDB :3333<br/>F5 / ./run_debug.sh" .-> MCU
```

## 🚀 Quick start

Click **Use this template** on GitHub to get a copy with its own history, or clone it:

```bash
git clone https://github.com/vim4all/STM32_C_Template.git my_project
cd my_project
```

**On a Linux host** (Debian/Ubuntu):

```bash
./install_toolchain.sh      # once: gcc-arm-none-eabi, cmake, ninja, openocd, gdb-multiarch, picocom
./run_rebuild.sh            # build Debug and flash it
./run_terminal.sh           # serial console (exit: Ctrl-A Ctrl-X)
```

**In the dev container** (Linux or Windows): open the folder in VS Code and choose **Reopen in Container**. The same scripts work in its terminal, plus the VS Code shortcuts below. On Windows, attach the ST-Link first, as described in [Dev container](#-dev-container-linux-and-windows).

| In VS Code | Does |
|---|---|
| **Ctrl+Shift+B** | Build Debug |
| **F5** | Build, flash and stop at `main()` |
| *Tasks: Run Task* | Build Release, Flash Debug/Release, Serial terminal, USB access |

## 🧰 Scripts

| Script | What it does |
|---|---|
| `install_toolchain.sh` | Installs the apt packages for building, flashing and debugging (Linux host) |
| `run_build.sh [Debug\|Release]` | Configures and builds → `build/<type>/STM32_C_Template.{elf,bin,hex}` |
| `run_flash.sh [type] [interface-cfg]` | Flashes the existing build through OpenOCD (default `interface/stlink.cfg`) |
| `run_rebuild.sh [type] [interface-cfg]` | Build, then flash |
| `run_terminal.sh [port]` | Serial console with `picocom` at 115200 baud (default `/dev/ttyACM0`) |
| `run_openocd.sh [interface-cfg]` | Starts OpenOCD: GDB on `:3333`, telnet on `:4444`, SWO → `swo.log` |
| `run_debug.sh [type]` | Starts `gdb-multiarch`, attached to OpenOCD and halted at reset |
| `run_cubemx.sh` | Regenerates the code from the `.ioc` without opening CubeMX |

Another probe: pass its OpenOCD config, e.g. `./run_flash.sh Debug interface/cmsis-dap.cfg`.

Command-line debugging takes two terminals:

```bash
./run_openocd.sh            # terminal 1
./run_debug.sh              # terminal 2
```

## 🐳 Dev container (Linux and Windows)

`.devcontainer/` builds an Ubuntu 22.04 image with `arm-none-eabi-gcc`, CMake, Ninja, OpenOCD, `gdb-multiarch` and `picocom`. Inside it every host is Linux, so the scripts, tasks and **F5** behave the same on Linux and Windows.

- **Separate build folders.** The container builds to `build/container-<type>/`, the host to `build/<type>/`. CMake caches absolute paths, so the two must not share one.
- **Non-root user.** The container runs as `dev`. On a Linux host VS Code changes its UID to yours, so `build/` and `.git` stay owned by you and committing from inside the container is safe.
- **Line endings.** `.gitattributes` forces LF, so a Windows checkout still gives scripts that run in the container.
- **STM32CubeMX is not in the container.** Run it, and `./run_cubemx.sh`, on the host.

**ST-Link access.** The container runs privileged with `/dev/bus/usb` mounted, so it sees the probe and its COM port `/dev/ttyACM0`. **Plug the board in before the container starts**; if `/dev/ttyACM0` is missing, run *Dev Containers: Rebuild/Reopen in Container*.

The container has no udev, so `tools/usb_access.sh` makes the ST-Link's device files usable by `dev`. It touches only ST devices (USB vendor 0483), and runs on container start and before every flash, debug or terminal session. Run the *USB access* task yourself if a tool you start directly, like `openocd`, reports permission denied after a replug.

| Host | What to do |
|---|---|
| 🐧 **Linux** | Nothing extra. |
| 🪟 **Windows** (Docker Desktop, WSL2 backend) | USB has to be passed to WSL with [usbipd-win](https://github.com/dorssel/usbipd-win): see below. |

**Windows, step by step:**

1. Once: `winget install usbipd`.
2. Each session, before opening the container, in PowerShell:
   ```powershell
   powershell -ExecutionPolicy Bypass -File tools\attach_stlink.ps1
   ```
   The first run asks for admin rights once. Keep the window open: it re-attaches the probe after a replug (`-Once` attaches a single time and exits).
3. While attached, the ST-Link is gone from Windows (no COM port, no STM32CubeProgrammer). Close the window and replug to get it back.

> [!TIP]
> On Windows, clone the project inside WSL (`\\wsl$\...`) rather than on `C:\`: builds are much faster there.

## 🧩 Changing pins, clocks or peripherals

1. Open `STM32_C_Template.ioc` in STM32CubeMX and edit it, keeping *Project Manager → Toolchain/IDE = CMake*.
2. Regenerate, from the GUI or headless:
   ```bash
   ./run_cubemx.sh       # CUBEMX=/path/to/STM32CubeMX overrides ~/STM32CubeMX
   ```
3. Only code between `USER CODE BEGIN` / `USER CODE END` survives regeneration. Put real application code in your own files (like `stmGPIO.c`) and call it from those blocks in `main.c`.

**Adding a source file:** list it in the top-level `CMakeLists.txt` in **both** `target_sources` and the `set_source_files_properties` warnings list.

## 🗂️ Project layout

```
STM32_C_Template.ioc      CubeMX project: the source of truth for pins, clocks, peripherals
Core/Src/main.c           generated; user code only between USER CODE BEGIN/END
Core/Src/stmGPIO.c        application code (LED helpers)
Core/Inc/stmGPIO.h
Core/Src/stm32g4xx_*.c    generated (IRQ handlers, MSP init)
Drivers/                  generated (HAL + CMSIS)
cmake/                    generated toolchain file + CubeMX source list
CMakeLists.txt            top level: yours to edit, CubeMX never rewrites it
CMakePresets.json         Debug / Release presets
STM32G431XX_FLASH.ld      linker script (CubeMX keeps it on regeneration)
run_*.sh                  build, flash, debug, console, regeneration
.devcontainer/            Docker image + VS Code dev container settings
.vscode/                  tasks (build/flash/terminal) and F5 debug config
tools/attach_stlink.ps1   Windows host: pass the ST-Link to the container
tools/usb_access.sh       dev container: let the non-root user open the probe
```

<details>
<summary><b>🔁 Starting your own project / porting to another STM32</b></summary>

**Renaming.** Change `CMAKE_PROJECT_NAME` in `CMakeLists.txt`, rename the `.ioc` (and *Project Name* inside CubeMX), and replace `STM32_C_Template` in the `run_*.sh` scripts and `.vscode/launch.json`.

**Another STM32.** Create a new project for the chip in CubeMX (*Toolchain = CMake*), then copy over:

- `Core/Src/stmGPIO.c`, `Core/Inc/stmGPIO.h`
- the `run_*.sh` scripts, `.devcontainer/`, `.vscode/`, `tools/`
- the `USER CODE` blocks of `main.c`

Then change `TARGET=target/stm32g4x.cfg` in `run_flash.sh` / `run_openocd.sh` (and in `.vscode/launch.json`), and the core clock `CORE_HZ` in `run_openocd.sh`.

</details>

## 🔗 Related

- [ESP32_C_Template](https://github.com/vim4all/ESP32_C_Template): the same idea for the ESP32-S3 with ESP-IDF
- [MicroPython on ESP32](https://github.com/vim4all/Lectures_MicroPython_for_ESP32): course book and lab works (in Ukrainian)

## 📄 License

[MIT](LICENSE). The generated STM32 HAL and CMSIS code in `Drivers/` keeps its own licenses (see the `LICENSE.txt` files there).

---

<div align="center">

*Bohdan Pakhaliuk*

</div>
