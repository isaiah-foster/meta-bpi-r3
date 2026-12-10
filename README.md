# meta-bpi-r3

Yocto/OpenEmbedded BSP layer for the Banana Pi BPI-R3 (MediaTek MT7986 / Filogic 830).

## Estimated Layout

```md
meta-bpi-r3/                      (or meta-mediatek-filogic)
├── README.md
├── COPYING.MIT
├── conf/
│   ├── layer.conf                (LAYERSERIES_COMPAT, dependencies)
│   ├── machine/
│   │   ├── bananapi-r3.conf
│   │   └── include/
│   │       └── mt7986.inc        (shared SoC settings, reusable for the R3 Mini)
│   └── templates/default/        (bblayers.conf.sample, local.conf.sample)
├── recipes-bsp/
│   ├── trusted-firmware-a/       (BL2 / BL31 for MT7986)
│   ├── u-boot/                   (recipe, defconfigs, env)
│   └── bpi-r3-fip/               (packages BL2 + FIP per boot medium)
├── recipes-kernel/
│   └── linux/
│       ├── linux-bpi-r3.inc
│       ├── linux-bpi-r3_6.12.bb  (mainline LTS, pinned SRCREV)
│       └── files/
│           ├── bpi-r3.cfg        (config fragments)
│           └── patches/
│               └── 6.12/         (OpenWrt patches, one dir per kernel version)
├── recipes-core/
│   └── images/
│       └── bpi-r3-image-base.bb
├── wic/
│   ├── bpi-r3-sd.wks
│   └── bpi-r3-emmc.wks
├── classes/                      (only if you need custom image types)
├── kas/
│   └── kas-poky-bpi-r3.yml       (one-command reproducible build)
├── docs/                         (build guide, boot switch settings, contributing)
├── PATCHES.md                    (patch tracking, see below)
└── .github/workflows/            (CI build)
```

## License

Layer metadata: MIT (see COPYING.MIT). Patches and upstream sources keep their own licenses.
