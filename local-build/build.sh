#!/bin/bash
# Build Harmony-NG on macOS (OrbStack or Docker Desktop) or Linux, in an amd64 Ubuntu container.
# Usage: local-build/build.sh [all|hub|remote|remote-kernel|webui|kernel]   (default: all)
# The first run builds the image (toolchains, Emscripten, kernel source): expect 10-20 minutes.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
IMAGE="${HARMONY_BUILD_IMAGE:-harmony-ng-build:latest}"

command -v docker >/dev/null || { echo "Docker not found. Install OrbStack (https://orbstack.dev) or Docker Desktop." >&2; exit 1; }
docker build --platform linux/amd64 -t "$IMAGE" "$HERE"
docker run --rm --platform linux/amd64 -v "$REPO":/src "$IMAGE" "${1:-all}"
