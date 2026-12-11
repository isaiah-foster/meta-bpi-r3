# Sources and findings (Phase 1)

Recorded 2026-12-10. Commit hashes are what `kas checkout` and `scripts/fetch-refs.sh`
ended up at on that date. Branch tips will move. Paths in the findings are relative to
the named checkout under `refs/` or `layers/`.

## 1. Yocto release

**Chosen: wrynose (Yocto 6.0, LTS), bitbake 2.18.**

Source: https://wiki.yoctoproject.org/wiki/Releases (read 2026-12-10, page last edited
2026-09-10):

| Codename | Version | Released | Support | BitBake |
|---|---|---|---|---|
| Blacksail | 6.1 | Oct 2026 | 6 months | 2.20 |
| **Wrynose** | **6.0** | Apr 2026 | **LTS until April 2030** | **2.18** |
| Whinlatter | 5.3 | Dec 2025 | EOL | 2.16 |
| Scarthgap | 5.0 | Apr 2024 | LTS until April 2028 | 2.8 |

Reason: wrynose is the newest LTS and has the longest support window. All layers we need
have a `wrynose` branch (checked with `git ls-remote`): openembedded-core, meta-yocto,
meta-openembedded, meta-arm. meta-linux-mainline has no release branches, and its
`master` declares `LAYERSERIES_COMPAT = "scarthgap wrynose blacksail"`.

Checked on the `wrynose` branches: OE-core `meta/conf/layer.conf` has
`LAYERSERIES_CORENAMES = "wrynose"`, `meta/conf/sanity.conf` has
`BB_MIN_VERSION = "2.18.0"`, bitbake branch `2.18` has `__version__ = "2.18.0"`, and
meta-yocto `meta-poky/conf/distro/poky.conf` has `DISTRO_VERSION = "6.0.5"`.

### Deviation from PLAN.md: no "poky" repository

PLAN.md asks for `poky` from git.yoctoproject.org. That repository has **no `wrynose`
branch**. Its last branches are `walnascar`/`styhead`, and `master` was frozen at
`5c2b3d184065b0a15695bad7db455ef65653e4c6` (2026-02-03). Its README says:

> The poky repository master branch is no longer being updated. You can either:
> a) switch to individual clones of bitbake, openembedded-core, meta-yocto and yocto-docs
> b) use the new bitbake-setup
>
> Note that "poky" the distro setting is still available in meta-yocto as before and we
> continue to use and maintain that.

The user chose option (a): separate bitbake, openembedded-core and meta-yocto repos in kas,
with `distro: poky` kept.

## 2. kas

- Installed: kas 5.5, "configuration format version 23" (`kas --version`, via
  `pyproject.toml`/uv).
- https://kas.readthedocs.io/en/latest/format-changelog.html lists 23 as the newest
  format version. `kas/kas-poky-bpi-r3.yml` uses `header: version: 23`.
- kas forwards `DL_DIR`, `SSTATE_DIR` (and `TMPDIR`, `SSTATE_MIRRORS`, hash server vars)
  from the environment by itself (`kas/libkas.py`, `get_build_environ`). Values in the
  `env:` section are **not** expanded, and kas does not export `KAS_WORK_DIR` to bitbake.
  So the cache default is computed in `local.conf` from `TOPDIR`
  (`${TOPDIR}/../srv/yocto-cache` = `${KAS_WORK_DIR}/srv/yocto-cache` with the default
  `build/` dir; `srv/` is git-ignored). `YOCTO_CACHE_DIR`, `DL_DIR` or `SSTATE_DIR` in the
  environment override it. Because `srv/` is inside the kas work dir, `kas-container`
  mounts it along with the repo (as `/work`), so the cache persists without extra env vars.
  (PLAN.md asked for `${KAS_WORK_DIR}/../yocto-cache`; changed to `srv/` at the user's
  request, 2026-12-10.)

## 3. Repositories

### Build layers (kas, `layers/`)

| Repo | URL | Branch | Commit |
|---|---|---|---|
| bitbake | https://git.openembedded.org/bitbake | 2.18 | 6e260eb6ab1631607ea414d9ff8ede1155faa5d9 |
| openembedded-core | https://git.openembedded.org/openembedded-core | wrynose | 1dc4b90903b014a610c753ce0cc65b343a17796b |
| meta-yocto | https://git.yoctoproject.org/meta-yocto | wrynose | e941c69844c28fc40c4f149251f7281207525abe |
| meta-openembedded | https://git.openembedded.org/meta-openembedded | wrynose | e720cf76b3437f106682805e21e9dfcd0558d6ea |

Layers used: `openembedded-core/meta`, `meta-yocto/meta-poky`,
`meta-openembedded/meta-oe`. The kas config does not pin commits yet (kas warns about
this). See open questions.

### Reference clones (`scripts/fetch-refs.sh`, `refs/`, depth 1)

| Name | URL | Ref | Commit | Commit date |
|---|---|---|---|---|
| openwrt | https://github.com/openwrt/openwrt.git | master | 8e7c59532fa938bfcc73c28368a4daf37bf54f3d | 2026-12-10 |
| linux | https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git | v6.18.66 | 2c7bb1d0212c23234a9f85123eb7a36eecc76776 | 2026-11-30 |
| trusted-firmware-a | https://git.trustedfirmware.org/TF-A/trusted-firmware-a.git | v2.16.0 | 87cc230066271910096e025cf07376dba6c361d8 | 2026-11-26 |
| arm-trusted-firmware-mtk | https://github.com/mtk-openwrt/arm-trusted-firmware.git | 476cf662… | 476cf6629f7675c9857b59458851dda64de88343 | 2026-05-21 |
| u-boot | https://git.u-boot-project.org/u-boot/u-boot.git | v2026.07 | ece349ade2973e220f524ce59e59711cc919263f | 2026-07-06 |
| meta-linux-mainline | https://github.com/unnecessary-abstraction/meta-linux-mainline.git | master | 74f27fe93aaa43847ca0e7da8976c6fa7796cb1d | 2026-12-07 |
| meta-arm | https://git.yoctoproject.org/meta-arm | wrynose | 673e8d7c5dcd14de58092eb73e6ecc5eee5c1735 | 2026-09-16 |

Notes on URLs:
- **U-Boot:** `https://source.denx.de/u-boot/u-boot.git` (named in PLAN.md) now redirects
  (`warning: redirecting to https://git.u-boot-project.org//u-boot/u-boot.git/`). Both
  give the same `v2026.07` tag object `5b7003b7dd0ffb2d98f46edae3d818d9d1adc2bf`. OpenWrt's
  `include/u-boot.mk` also lists `git.u-boot-project.org` first.
- **OpenWrt:** the GitHub repository `openwrt/openwrt` named in PLAN.md is used.
- **Linux:** the stable tree on kernel.org is used, because the chosen tag is a stable point
  release. See section 4.1.
- **TF-A fork:** taken from OpenWrt, not assumed. See section 4.3.

## 4. Findings

### 4.1 Kernel version in OpenWrt `target/linux/mediatek`

At openwrt `8e7c5953`:
- `target/linux/mediatek/Makefile`: `KERNEL_PATCHVER:=6.18`, subtargets
  `filogic mt7622 mt7623 mt7629`. No `KERNEL_TESTING_PATCHVER`.
- `target/linux/generic/kernel-6.18`: `LINUX_VERSION-6.18 = .66`, so **6.18.66**.
- The only version-specific directories are `patches-6.18/` (143 patches) and
  `files-6.18/`. A version-independent `files/` also exists.
  `target/linux/mediatek/filogic/config-6.18` is the kernel config.
- Generic patches applied to every target: `target/linux/generic/backport-6.18` (236),
  `pending-6.18` (274) and `hack-6.18` (77). Of these, 23, 48 and 8 mention
  MediaTek/mtk_eth/mt753x/mt79xx (rough grep). These also matter for Ethernet and
  switch support.

kernel.org `releases.json` on 2026-12-10: longterm `6.18.67`, `6.12.121`, `6.6.164`,
`6.1.194`. Stable is `7.3.8`, mainline `7.4-rc6`.

**Chosen kernel tag: `v6.18.66`** (stable tree, tag object
`d2199cda202ca66d86c51ae2b38f5c1d282669b1`, commit `2c7bb1d0…`). 6.18 is a current
longterm series, and .66 is exactly what OpenWrt's patches are made against.
meta-linux-mainline's `linux-stable_6.18.bb` is at 6.18.67
(`SRCREV 18432203ad73e7a43af5a25973d8c8f0746a8121` = `v6.18.67`).

BPI-R3 related patches in `target/linux/mediatek/patches-6.18/` (patch file and its
`Subject:`):

| Patch | Subject |
|---|---|
| 061-v6.19-arm64-dts-mediatek-mt7986-bpi-r3-Change-fan-PWM-valu.patch | arm64: dts: mediatek: mt7986-bpi-r3: Change fan PWM value (backport from 6.19) |
| 195-dts-mt7986a-bpi-r3-leds-port-names-and-wifi-eeprom.patch | mt7986a-bpi-r3: fix LED/LAN port naming and wire WiFi EEPROM |
| 196-dts-mt7986a-bpi-r3-use-all-ubi-nand-layout.patch | mt7986a-bpi-r3: add fitblk rootdisk for eMMC and NAND overlays |
| 864-arm64-dts-mt7986-add-sound-overlay-for-bpi-r3.patch | bananapi-r3: add overlay for ReSpeaker 2-mic hat |
| 955-dts-mt7968a-bpi-r3-add-label-to-gmac-for-sfp1-port.patch | filogic: bpi-r3: set netdev-name for sfp1 port |

MT7986 SoC patches (affect the R3 too):

| Patch | Subject |
|---|---|
| 070-v7.0-pinctrl-mediatek-enable-ies_present-flag-for-MT798x.patch | pinctrl: mediatek: enable ies_present flag for MT798x (backport from 7.0) |
| 194-dts-mt7986a-add-ramoops.patch | mt7986a: reserve memory for ramoops/pstore |
| 199-arm64-dts-mediatek-mt7986-increase-ATF-reserved-memo.patch | mt7986: increase ATF reserved memory |
| 862-arm64-dts-mt7986-add-afe.patch | mt7986: add afe |
| 863-arm64-dts-mt7986-add-sound-wm8960.patch | mt7986: add sound wm8960 |
| 941-, 945-, 946-arm64-dts-mt7986-move-{cpuboot,ilm,dlm}-in-a-dedicated-node.patch | mt7986: move cpuboot/ilm/dlm into dedicated nodes (net-next) |

`files-6.18/` has no BPI-R3 or MT7986 files. It has MT7981 RFB DTS only.

### 4.2 BPI-R3 device tree in `v6.18.66`

All present in `refs/linux/arch/arm64/boot/dts/mediatek/` at `v6.18.66`:
`mt7986a-bananapi-bpi-r3.dts`, `-emmc.dtso`, `-nand.dtso`, `-nor.dtso`, `-sd.dtso`, plus
`-sata.dtso` and `mt7986a-bananapi-bpi-r3-mini.dts`. The `Makefile` builds them as
`.dtb`/`.dtbo` (lines 15–21) and sets `DTC_FLAGS_mt7986a-bananapi-bpi-r3 := -@` for
overlay support. No pre-merged "base + overlay" DTBs are defined for the R3.

OpenWrt uses the base DTS plus overlays
`emmc nand nor sd respeaker-2mics` (`DEVICE_DTS_OVERLAY` in `filogic.mk`). The
`respeaker-2mics` overlay comes from patch 864 and is not in mainline.

### 4.3 How OpenWrt builds the R3 boot chain

`target/linux/mediatek/image/filogic.mk`, `define Device/bananapi_bpi-r3`:
- Kernel: `DEVICE_DTS := mt7986a-bananapi-bpi-r3`, `KERNEL_LOADADDR := 0x44000000`,
  `DEVICE_DTS_LOADADDR := 0x43f00000`, FIT image (`sysupgrade.itb`), FIT config
  `config-mt7986a-bananapi-bpi-r3`.
- Artifacts per boot medium: `{emmc,nor,snand}-preloader.bin` (BL2) and
  `{emmc,nor,snand}-bl31-uboot.fip`, plus `sdcard.img.gz`.
- `Build/mt7986-bl2` copies `mt7986-<variant>-bl2.img`. `Build/mt7986-bl31-uboot` copies
  `mt7986_<board>-u-boot.fip`. Both come from `STAGING_DIR_IMAGE`.
- `sdcard.img.gz` layout: GPT (`mt798x-gpt sdmmc`), BL2 at 17k, FIP at 6656k, optional
  recovery initramfs at 12M. Then installer copies for the other media: SNAND BL2/FIP at
  44M/45M, NOR at 49M/50M, eMMC at 51M/52M, and an eMMC GPT at 56M. Rootfs FIT at 64M.
- `Build/mt798x-gpt` (`ptgen`): `bl2` 4079k@17k (sdmmc only), `ubootenv` 512k@4M,
  `factory` 2M@4608k, `fip` 4M@6656k, `recovery` 32M@12M, `install` 20M@44M (sdmmc only),
  `production` @64M.

**BL2 + BL31: MediaTek TF-A fork.**
`package/boot/arm-trusted-firmware-mediatek/Makefile`:
`PKG_SOURCE_URL=https://github.com/mtk-openwrt/arm-trusted-firmware.git`,
`PKG_SOURCE_VERSION:=476cf6629f7675c9857b59458851dda64de88343` (2026-05-21). This is the
current tip of the fork's `mtksoc` branch. The fork reports `VERSION 2.14`.
R3 variants are `mt7986-{sdmmc,emmc,nor,spim-nand-ubi}-ddr4`
(`PLAT=mt7986`, `BOOT_DEVICE=…`, `DRAM_USE_DDR4=1`, `NAND_TYPE=spim:2k+64` and `UBI=1` for
SNAND). They are built with `USE_MKIMAGE=1 HAVE_DRAM_OBJ_FILE=yes … all`, and install
`build/mt7986/release/bl2.img` and `bl31.bin`.

**U-Boot: upstream release plus OpenWrt patches, not a git fork.**
`package/boot/uboot-mediatek/Makefile`: `PKG_VERSION:=2026.07`. The tarball comes from
`include/u-boot.mk` URLs, and there are 165 patches in `patches/`. R3 variants are
`U-Boot/mt7986_bananapi_bpi-r3-{emmc,sdmmc,snand,nor}` with
`UBOOT_CONFIG:=mt7986a_bpi-r3-{emmc,sd,snand,nor}`, `UBOOT_IMAGE:=u-boot.fip`, and they
depend on the matching TF-A variant. Patch `430-add-bpi-r3.patch` adds those 4 defconfigs
(note the dashed names), `defenvs/bananapi_bpi-r3_{sdmmc,emmc,nor,snand}_env`, and changes
`arch/arm/dts/mt7986a-bpi-r3-sd.dts`. Other relevant patches include
`103-03-mt7986-enable-pstore.patch`, `192-mediatek-mt7986-add-RNG-node.patch`,
`303-mt7986-generic-reset-button-ignore-env.patch` and `311-mt7986-select-rootdisk.patch`.

**FIP:** `Build/fip-image` runs
`fiptool create --soc-fw <bl31.bin> --nt-fw u-boot.bin u-boot.fip`. NOR uses
`FIP_COMPRESS` (xz with crc32 on both images). `fiptool` comes from
`arm-trusted-firmware-tools` (host).

Upstream U-Boot `v2026.07` already has `configs/mt7986a_bpir3_emmc_defconfig`,
`configs/mt7986a_bpir3_sd_defconfig`, and `arch/arm/dts/mt7986a-bpi-r3-{emmc,sd}.dts`,
plus `dts/upstream/src/arm64/mediatek/mt7986a-bananapi-bpi-r3*`. It has **no upstream NOR
or SNAND defconfig** for the R3.

### 4.4 Existing TF-A and U-Boot recipes

- **U-Boot:** OE-core wrynose has `meta/recipes-bsp/u-boot/u-boot_2026.01.bb`
  (`SRCREV 127a42c7257a6ffbbd1575ed1cbaa8f5408a44b3`) and `u-boot-tools_2026.01.bb`. This
  is a generic recipe with no machine-specific support, so the R3 needs `UBOOT_CONFIG` or
  `UBOOT_MACHINE` from a machine conf. Not checked: whether the `mt7986a_bpir3_*`
  defconfigs exist in 2026.01 (they do in 2026.07).
- **TF-A:** OE-core has no TF-A recipe. meta-arm wrynose
  (`meta-arm/recipes-bsp/trusted-firmware-a/`) has `trusted-firmware-a_{2.10.30,2.12.10,2.14.1,git}.bb`
  and `fiptool-native_{2.10.30,2.12.10,2.14.1}.bb`. The source is
  `gitsm://review.trustedfirmware.org/TF-A/trusted-firmware-a`, with
  `COMPATIBLE_MACHINE ?= "invalid"` and `TFA_PLATFORM`. A grep of meta-arm finds no
  `mediatek`/`mt7986` references.
- **Upstream TF-A has no MT7986 support.** `refs/trusted-firmware-a/plat/mediatek/` at
  `v2.16.0` has only `mt8173 … mt8196`. The fork's `plat/mediatek/` adds
  `apsoc_common mt7622 mt7629 mt7981 mt7986 mt7987 mt7988`. So BL2/BL31 for the R3 must
  come from the MediaTek fork. meta-arm's recipe structure (and `fiptool-native`) could
  still be reused with a different `SRC_URI`.
- meta-arm `meta-arm/conf/layer.conf` depends on `core` and `arm-toolchain`
  (`meta-arm-toolchain`). Both are compatible with `wrynose`.
- **Kernel:** meta-linux-mainline (`master`) provides `linux-stable_6.18.bb` (6.18.67),
  `linux-mainline.bb` and others, with `KBUILD_DEFCONFIG ?= "defconfig"`. It has kas
  snippets including `kernel-6.18.yml` and `release-wrynose.yml`.

### 4.5 Licenses and firmware blobs

| Source | License | Where checked |
|---|---|---|
| This layer (metadata) | MIT | `COPYING.MIT` (copied from OE-core wrynose `meta/COPYING.MIT`) |
| OpenWrt build system/patches | GPL-2.0-only (individual patches keep their upstream license) | `refs/openwrt/COPYING`, `LICENSES/` |
| Linux | GPL-2.0 WITH Linux-syscall-note | `refs/linux/COPYING` |
| TF-A upstream and MTK fork | BSD-3-Clause (some files dual GPL-2.0+/BSD-3-Clause) | `docs/license.rst`, SPDX headers in `plat/mediatek/mt7986` |
| U-Boot | GPL-2.0 (much of it GPL-2.0+) | `refs/u-boot/Licenses/README` |
| meta-arm | MIT | `refs/meta-arm/COPYING.MIT` |
| meta-linux-mainline | MIT (recipes), CC0-1.0 (generated), CC-BY-4.0 (docs) | `README.md` "License", `LICENSES/` |
| OE-core/bitbake/meta-yocto/meta-oe | MIT/GPL-2.0 per layer (standard Yocto) | not re-checked |

Firmware blobs:
- **MT7986 DRAM init (boot-critical):**
  `refs/arm-trusted-firmware-mtk/plat/mediatek/mt7986/drivers/dram/release/dram.a`
  (contains `mt7986-dram.o`) is linked into BL2 (`dram.mk`: `BL2_LIBS += …/dram.a`, or
  `dram-debug.a` when `DRAM_DEBUG_LOG=1`). Also linked: `drivers/efuse/release/plat_efuse.a`
  and `efuse_cmd.a`. The archive has no license text of its own (`strings` finds none),
  and no separate license file exists. The only license is the repo-wide BSD-3-Clause
  `docs/license.rst` and the BSD-3-Clause SPDX headers on the `.mk` files next to the
  blobs. **Redistribution terms for these binaries are not stated explicitly.** See open
  questions.
- **Wi-Fi (not needed for boot):** OpenWrt ships `mt7986-wo-firmware`
  (`mediatek/mt7986_wo_{0,1}.bin`, from linux-firmware, `LICENCE.mediatek`) and
  `kmod-mt7986-firmware` (from `https://github.com/openwrt/mt76` at
  `d51a5f8f10cf69823c7a7711f8b856d868edade4`, `PKG_LICENSE:=BSD-3-Clause-Clear`).
  linux-firmware `WHENCE` lists `mediatek/mt7986_{wm,wa,rom_patch,eeprom_*}.bin` and the
  WO files as "Redistributable. See LICENCE.mediatek". That licence allows use and
  redistribution "for the use with devices containing MediaTek chipsets, but not as part of
  the Linux kernel or in any other form which would require these files themselves to be
  covered by the terms of the GNU General Public License". OE-core's
  `linux-firmware_20260410.bb` packages these as `linux-firmware-mediatek`
  (`LICENSE = "Firmware-mediatek"`).

## 5. Not verified

- The redistribution terms of the MTK TF-A prebuilt archives (`dram.a`, `plat_efuse.a`,
  `efuse_cmd.a`). See above.
- Whether U-Boot **2026.01** (the OE-core wrynose version) already has the
  `mt7986a_bpir3_*` defconfigs. Only 2026.07 was checked.
- The exact list of MT7986 Wi-Fi files in OE-core's `linux-firmware_20260410` versus
  what OpenWrt's mt76 package installs.
- Which of the OpenWrt generic `backport/pending/hack-6.18` patches the R3 really needs.
  Only a rough count was taken.
- The end date of 6.18 longterm support. kernel.org lists it as longterm but no EOL date
  was read.

## 6. Open questions for Phase 2

1. **TF-A source:** use the MediaTek fork (`mtk-openwrt/arm-trusted-firmware`, `mtksoc`)
   pinned to OpenWrt's commit, with a recipe based on meta-arm's `trusted-firmware-a.inc`?
   Or write a standalone recipe so we don't depend on meta-arm and meta-arm-toolchain?
2. **DRAM blob:** is it acceptable to ship BL2 that links MediaTek's prebuilt `dram.a`?
   Do we need to ask MediaTek or the fork maintainers for explicit redistribution terms, or
   mark the recipe `LICENSE_FLAGS` "commercial"/restricted?
3. **U-Boot version:** OE-core's 2026.01 with the upstream `mt7986a_bpir3_{sd,emmc}`
   defconfigs, or a 2026.07 recipe matching OpenWrt plus selected patches from
   `430-add-bpi-r3.patch` (NOR/SNAND configs, default env)?
4. **Kernel recipe:** depend on meta-linux-mainline (`linux-stable_6.18`, which follows the
   latest 6.18.y, currently .67) or write our own recipe pinned to `v6.18.66` to match
   OpenWrt's patch base?
5. **Boot media for the first image:** SD only (per Phase 2), with BL2 at 17k and FIP at
   6656k in a GPT layout that matches OpenWrt's, so U-Boot env and partition offsets stay
   compatible with OpenWrt's installer? Or a simpler wic layout?
6. **Pinning:** add a kas lock file (`kas lock`) for reproducible checkouts? kas warns
   about branches without commits.
7. **DTB overlays:** apply the `-sd`/`-emmc` overlay at build time (fdtoverlay into one
   DTB) or at boot time in U-Boot/FIT configs, as OpenWrt does?
8. **Dropping the poky repo**, and the move of U-Boot hosting to `git.u-boot-project.org`,
   may need README updates beyond what Phase 1 changed.

## Validation (2026-12-10)

Host: Omarchy (Arch). Host packages added for bitbake's HOSTTOOLS check:
`chrpath diffstat rpcsvc-proto`, installed with `omarchy pkg add`.

- `kas checkout kas/kas-poky-bpi-r3.yml`: OK. kas warns "Using branch without commit"
  for the four upstream repos (open question 6).
- `kas shell kas/kas-poky-bpi-r3.yml -c "bitbake-layers show-layers"`: OK, no errors.
  bitbake 2.18 lists layers by collection name, so this layer shows as `bpi-r3`
  (path: repo root, priority 6), with `core`, `yocto` and `openembedded-layer`.
- `bitbake -p`: OK, exit 0. "Parsing of 2002 .bb files complete … 0 errors". One warning
  remains: the host distribution "omarchy" "has not been validated with this version of
  the build system". Two other warnings were fixed:
  - Hash equivalence DB inside the build dir: `BB_HASHSERVE_DB_DIR ?= "${SSTATE_DIR}"`
    was added to the kas `local_conf_header`.
  - "No bb files … matched BBFILE_PATTERN_bpi-r3": `BBFILE_PATTERN_IGNORE_EMPTY_bpi-r3`
    was added to `conf/layer.conf`, to be removed when recipes arrive.
- Cache paths (`bitbake-getvar`): `DL_DIR=<repo>/srv/yocto-cache/downloads`,
  `SSTATE_DIR=<repo>/srv/yocto-cache/sstate-cache`, `BB_HASHSERVE_DB_DIR` = `SSTATE_DIR`. Setting `YOCTO_CACHE_DIR` and/or `DL_DIR` in the
  environment overrides them (tested).
- `scripts/fetch-refs.sh`: ran cleanly twice in a row (exit 0). The first run took about
  1m45s. Re-runs take about 2s: tags and pinned commits already checked out are skipped,
  and branches are re-fetched. Also tested into an empty `REFS_DIR`. An unknown name
  exits 2.
- Not done (out of scope): no image build.
