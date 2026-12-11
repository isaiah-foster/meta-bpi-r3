# meta-bpi-r3

Yocto/OpenEmbedded BSP layer for the Banana Pi BPI-R3 (MediaTek MT7986 / Filogic 830).

**Status: early setup.** The repo currently only pulls in existing upstream code
(Yocto, OpenEmbedded, mainline Linux, OpenWrt for reference). There are no board
recipes yet. See [PLAN.md](PLAN.md).

## Goals

- Boot a Yocto-built image on the BPI-R3 from SD and eMMC.
- Use the mainline Linux kernel, with a small set of patches taken from OpenWrt
  only where a feature requires them.
- Keep the layer mostly metadata, in the style of meta-raspberrypi.

## Requirements

- Linux build host with tens of GB of free disk space and the usual Yocto host packages
- `git`, `python3`, `pip`
- `kas` (`pip3 install kas`)

## Quick start

```bash
git clone <this-repo-url> meta-bpi-r3
cd meta-bpi-r3

# Create a virtual environment for kas to use if you want to avoid polluting your system Python
uv sync
source .venv/bin/activate


kas-container checkout kas/kas-poky-bpi-r3.yml      # fetch layers only in a reproducible container (for compatability with any Linux host)
kas-container build kas/kas-poky-bpi-r3.yml       # full build (first run takes a while)
# kas-container build kas/kas-poky-bpi-r3.yml:kas/local.yml         # include any custom local configuration
```

For day-to-day work, use `kas-container shell kas/kas-poky-bpi-r3.yml` and run `bitbake` tasks directly.

Keep `SSTATE_DIR` and `DL_DIR` outside the build directory so rebuilds stay fast.

## Layout

```md
conf/        layer config (machine configs to come)
kas/         reproducible build configuration
scripts/     helper scripts (fetching reference sources)
docs/        notes, SOURCES.md
refs/        reference clones, not built (git-ignored)
```

## License

Layer metadata: MIT (see COPYING.MIT). Patches and upstream sources keep their own licenses.
