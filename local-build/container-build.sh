#!/bin/bash
# Runs inside the build container, with the repository mounted at /src.
# Usage: container-build.sh [all|hub|remote|remote-kernel|webui|kernel]   (default: all)
# Follows the build order of the README ("Building from Source"). Unlike build/ci_build_all.sh it
# does not rewrite VERSION, so the working tree stays clean apart from ignored build output.
set -euo pipefail
SRC="${SRC:-/src}"
cd "$SRC"
git config --global --add safe.directory "$SRC"

# Toolchains live in the image; build scripts look for them under build/toolchains.
mkdir -p build/toolchains
for t in "${TOOLCHAINS_DIR:-/opt/toolchains}"/*; do
    ln -sfn "$t" "build/toolchains/$(basename "$t")"
done

# shellcheck disable=SC1091
source "${EMSDK_DIR:-/opt/emsdk}"/emsdk_env.sh >/dev/null 2>&1

what="${1:-all}"
step() { echo; echo "===== $* ====="; }

build_remote() { step "Remote binaries (ARM)"; ./build/compile_all.sh remote; }
build_remote_kernel() {
    # Docs: FIRST_INSTALL_REMOTE.md, sections 1 (Option B) and 8
    step "Remote tools: BusyBox, SSH program copies"
    ./build/build_busybox.sh arm                  # remote/bin/busybox (static, 64-bit time: Linux 6.18)
    TOOLCHAIN_VER=2017.05 ./build/build_busybox.sh arm  # remote/bin/busybox_stock (runs on the stock kernel)
    LINK=shared ./build/build_busybox.sh arm      # the root file system's BusyBox
    ./build/build_minimal_dropbear.sh arm
    for n in dropbear dropbearkey scp; do cp remote/bin/dropbearmulti_musl "remote/bin/$n"; done
    # work folders in the container, as for the Hub (case-insensitive Mac disk, Finder files)
    step "Remote Linux 6.18 kernel"; WORK=/var/tmp/kwork-remote bash build/build_kernel6_remote.sh
    step "Remote root file system image"; STAGE=/var/tmp/rootfs6-remote bash build/build_rootfs6_remote.sh
}
build_hub() {
    step "Hub binaries (MIPS)"; ./build/compile_all.sh all
    step "Static tools for stock 2.6.31 Hubs (rescue hub_util, busybox_stock for the root tool)"
    LINK=static TOOLCHAIN_VER=2017.05 ./build/compile_all.sh util
    TOOLCHAIN_VER=2017.05 LINK=static ./build/build_busybox.sh mips
}
build_kernel() {
    step "Root file system parts"
    ./build/compile_all.sh util
    # the static rescue BusyBox first: it shares its build folder with the shared-library one,
    # whose .config build_rootfs6.sh reads afterwards
    LINK=static ./build/build_busybox.sh mips
    ./build/build_busybox.sh mips
    ./build/build_minimal_dropbear.sh
    bash build/build_wpa_supplicant.sh
    bash build/build_bluez_tools.sh
    bash build/build_e2fsprogs.sh
    # Both work folders stay in the container, not under the mounted repository: a Mac's disk
    # ignores case and would merge kernel sources such as xt_DSCP.c and xt_dscp.c, and Finder
    # can drop a .DS_Store into the folder while the script deletes it.
    step "Linux 6.18 kernel"; WORK=/var/tmp/kwork bash build/build_kernel6.sh
    step "Root file system image"; STAGE=/var/tmp/rootfs6 bash build/build_rootfs6.sh
}
build_webui() {
    step "Remote screen renderer (WebAssembly)"
    tools/remote_render/build.sh --wasm android-app/public/assets
    step "Web UI (legacy) and the new app (/app/)"
    python3 build/build_webui.py --ui legacy
}

case "$what" in
    all) build_remote; build_remote_kernel; build_hub; build_kernel; build_webui ;;
    remote) build_remote ;;
    remote-kernel) build_remote_kernel ;;
    hub) build_hub ;;
    kernel) build_kernel ;;
    webui) build_webui ;;
    *) echo "unknown target: $what (all|hub|remote|remote-kernel|webui|kernel)" >&2; exit 2 ;;
esac
echo; echo "[+] Build '$what' finished. Output: build/output/ and payload/www/"
