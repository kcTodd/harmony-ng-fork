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

# Bootlin toolchains (the exact files and checksums of CI) and the kernel source tarball
RUN mkdir -p /opt/toolchains /opt/kbuild6 && cd /tmp \
    && curl -fsSL -o mips.tar.bz2 "https://toolchains.bootlin.com/downloads/releases/toolchains/mips32/tarballs/mips32--uclibc--stable-2017.05-toolchains-1-1.tar.bz2" \
    && echo "a75aeb0f82eaeaf1989a7dfdf80219486b5ed1470c29c6f253fbcf824922c29f  mips.tar.bz2" | sha256sum -c - \
    && tar -xjf mips.tar.bz2 -C /opt/toolchains && rm mips.tar.bz2 \
    && curl -fsSL -o arm.tar.bz2 "https://toolchains.bootlin.com/downloads/releases/toolchains/armv5-eabi/tarballs/armv5-eabi--uclibc--stable-2017.05-toolchains-1-1.tar.bz2" \
    && echo "9afe6d92b2fdb5eee75c90f776374d19aa1203d5679651b289a4030dc9982036  arm.tar.bz2" | sha256sum -c - \
    && tar -xjf arm.tar.bz2 -C /opt/toolchains && rm arm.tar.bz2 \
    && curl -fsSL -o "/opt/kbuild6/linux-${KVER}.tar.xz" "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${KVER}.tar.xz"

# depmod (kmod), which build_kernel6.sh runs as /sbin/depmod for the module sets
RUN apt-get update && apt-get install -y --no-install-recommends kmod && rm -rf /var/lib/apt/lists/*

ENV KERNEL_TARBALL=/opt/kbuild6/linux-${KVER}.tar.xz
COPY container-build.sh /usr/local/bin/container-build.sh
RUN chmod +x /usr/local/bin/container-build.sh
WORKDIR /src
ENTRYPOINT ["/usr/local/bin/container-build.sh"]
