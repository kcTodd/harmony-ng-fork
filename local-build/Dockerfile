# Build environment for Harmony-NG, matching the CI's dev-ota build job (ubuntu-24.04).
# The Bootlin toolchains are x86_64 binaries, so the image is always linux/amd64. On an Apple
# Silicon Mac, OrbStack or Docker Desktop runs it under Rosetta.
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG NODE_MAJOR=26
ARG EMSDK_VERSION=6.0.13
ARG KVER=6.18.65

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential gcc-mips-linux-gnu flex bison bc xz-utils bzip2 u-boot-tools \
        squashfs-tools pkg-config git curl ca-certificates file cpio rsync unzip \
        software-properties-common gnupg \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && apt-get update && apt-get install -y --no-install-recommends python3.13 python3.13-venv \
    && ln -sf /usr/bin/python3.13 /usr/local/bin/python3 \
    && ln -sf /usr/bin/python3.13 /usr/local/bin/python \
    && curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Emscripten, for the remote screen renderer (WebAssembly) in the web UI
RUN git clone --depth 1 https://github.com/emscripten-core/emsdk.git /opt/emsdk \
    && /opt/emsdk/emsdk install "${EMSDK_VERSION}" \
    && /opt/emsdk/emsdk activate "${EMSDK_VERSION}"

# Bootlin toolchains (the exact files and checksums of CI) and the kernel source tarball.
# 2026.08-1 (MIPS and ARM) builds the Linux 6.18 system and the remote; MIPS 2017.05 builds the
# static tools that run on a stock 2.6.31 Hub (rescue hub_util, busybox_stock for the root tool).
RUN set -e; mkdir -p /opt/toolchains /opt/kbuild6; cd /tmp; \
    B=https://toolchains.bootlin.com/downloads/releases/toolchains; \
    fetch() { curl -fsSL --retry 3 -o tc.tar "$1" && echo "$2  tc.tar" | sha256sum -c - \
              && tar -xf tc.tar -C /opt/toolchains && rm tc.tar; }; \
    fetch "$B/mips32/tarballs/mips32--uclibc--stable-2017.05-toolchains-1-1.tar.bz2" \
          a75aeb0f82eaeaf1989a7dfdf80219486b5ed1470c29c6f253fbcf824922c29f; \
    fetch "$B/mips32/tarballs/mips32--uclibc--stable-2026.08-1.tar.xz" \
          bc4529aec62251d2dc59215944354b571dd8a66c4cfb17a552663f50a6d9e290; \
    fetch "$B/armv5-eabi/tarballs/armv5-eabi--uclibc--stable-2026.08-1.tar.xz" \
          2e78440c4b37a9c84d6165f12fd2525e72bf88c32445e1c3400d1e01384c92ce; \
    curl -fsSL --retry 3 -o "/opt/kbuild6/linux-${KVER}.tar.xz" "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${KVER}.tar.xz"

# depmod (kmod), which build_kernel6.sh runs as /sbin/depmod for the module sets
RUN apt-get update && apt-get install -y --no-install-recommends kmod && rm -rf /var/lib/apt/lists/*

# The cross compiler build_kernel6_remote.sh uses for the screen remotes' Linux 6.18 kernel
RUN apt-get update && apt-get install -y --no-install-recommends gcc-arm-linux-gnueabi && rm -rf /var/lib/apt/lists/*

# ARM 2017.05 (32-bit time): busybox_stock, the BusyBox that runs on a stock 2.6.37 remote (its
# backup in setup_remote.py and deploy_remote.py's /data/busybox there), as the release build does
RUN set -e; cd /tmp; \
    curl -fsSL --retry 3 -o tc.tar "https://toolchains.bootlin.com/downloads/releases/toolchains/armv5-eabi/tarballs/armv5-eabi--uclibc--stable-2017.05-toolchains-1-1.tar.bz2" \
    && echo "9afe6d92b2fdb5eee75c90f776374d19aa1203d5679651b289a4030dc9982036  tc.tar" | sha256sum -c - \
    && tar -xf tc.tar -C /opt/toolchains && rm tc.tar

ENV KERNEL_TARBALL=/opt/kbuild6/linux-${KVER}.tar.xz
COPY container-build.sh /usr/local/bin/container-build.sh
RUN chmod +x /usr/local/bin/container-build.sh
WORKDIR /src
ENTRYPOINT ["/usr/local/bin/container-build.sh"]
