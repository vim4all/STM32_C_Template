FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        gcc-arm-none-eabi libnewlib-arm-none-eabi gdb-multiarch \
        cmake ninja-build python3 \
        openocd stlink-tools picocom usbutils \
        git ca-certificates sudo \
    && rm -rf /var/lib/apt/lists/*

# Non-root user. On a Linux host VS Code changes its UID/GID to the host
# user's, so files written into the bind-mounted project (build/, .git) stay
# owned by you. Passwordless sudo is only for tools/usb_access.sh.
ARG USERNAME=dev
RUN useradd -m -s /bin/bash -u 1000 -G dialout,plugdev "$USERNAME" \
    && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME
USER $USERNAME
