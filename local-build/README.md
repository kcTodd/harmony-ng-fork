# Local build (macOS or Linux, in Docker)

Builds the Hub binaries, the Elite/touch remote binaries, the Linux 6.18 kernel and root file
system, and the web UI in an `linux/amd64` Ubuntu 24.04 container that mirrors the CI's build job.
The Bootlin toolchains are x86_64-only, so on an Apple Silicon Mac the container runs under
Rosetta (OrbStack or Docker Desktop with Rosetta enabled).

```sh
local-build/build.sh            # everything
local-build/build.sh hub        # only the Hub binaries (fast iteration)
local-build/build.sh remote     # only the remote binaries
local-build/build.sh remote-kernel  # the remote's Linux 6.18 kernel, root file system and tools
local-build/build.sh webui      # only the web UI
local-build/build.sh kernel     # kernel + root file system images
```

The first run builds the image (toolchains, Emscripten, kernel source) and takes a while; later
runs reuse it. Results land where the upstream tools expect them (`build/output/`, `payload/www/`),
so `python build/deploy_hub.py <HUB_IP>` and `python tools/install_kernel6.py <HUB_IP>` work from
the Mac afterwards (they need Python 3.13+ on the Mac).

The `remote-kernel` target also makes what `remote/setup_remote.py` and `remote/deploy_remote.py`
need from a git checkout: the static ARM BusyBox and the `dropbear`, `dropbearkey` and `scp` copies in
`remote/bin/`. Its output (`build/output/kernel6_remote/`) is what `tools/install_remote_kernel6.py` installs.

The root tool's stock-Hub BusyBox (`payload/bin/busybox_stock`) is built by the `hub` target.

Unlike `build/ci_build_all.sh`, this does not rewrite `VERSION`, so the working tree stays clean.
