# OpenAMP ping-pong: layer survey and first image change

State as of 2026-12-10. The configuration was changed (see "Changes"), but no image was built and nothing was tested on the target.

## Question

The goal of the image is to test OpenAMP. Do the current layers already include OpenAMP? Is there a layer with an OpenAMP ping-pong sample?

## Summary

The Linux side of OpenAMP is in place: the kernel's remoteproc/RPMsg drivers, the device tree for all R5F cores and the M4F, and `ti-rpmsg-char`. There is no `meta-openamp` layer, so the `open-amp` and `libmetal` userspace libraries are missing. They are not needed when Linux is the host.

There are ready-made ping-pong (echo) pairs, but on AM64x the Linux-side test program `rpmsg_char_simple` was not installed. It has now been added to the image.

## Findings

### Already in `phytec-headless-image`

`phytec-headless-image.bb` includes `packagegroup-coprocessor`. For K3 / AM64x that pulls in:

- `mcu-plus-sdk-firmware` (meta-ampliphy, `github.com/phytec/mcu-plus-sdk-firmware`, SRCREV `f7b2d4e4`).
  It installs prebuilt firmware directly as `/lib/firmware/am64-main-r5f{0,1}_{0,1}-fw` and `am64-mcu-m4f0_0-fw`,
  so the kernel loads it at boot. It is not yet confirmed which MCU+ SDK example these are. Most likely the IPC
  RPMsg echo demo: check that repo's README.
- `ti-rpmsg-char`: the library for the Linux side (from a bbappend in meta-ampliphy).
- `pru-icss`.

Kernel config (`linux-phytec` 6.12.8-phy7, from the existing build tree):

```
CONFIG_REMOTEPROC=y
CONFIG_RPMSG_VIRTIO=y
CONFIG_TI_K3_R5_REMOTEPROC=m
CONFIG_TI_K3_M4_REMOTEPROC=m
CONFIG_RPMSG_CHAR=m
CONFIG_RPMSG_CTRL=m
CONFIG_OMAP2PLUS_MBOX=m
# CONFIG_REMOTEPROC_CDEV is not set
# CONFIG_SAMPLES is not set
```

Device tree: `k3-am64-phycore-som.dtsi` sets the reserved memory (`0xa0000000`–`0xa4100000`) and mailboxes for
`main_r5fss0/1_core0/1` and `mcu_m4fss`.

### Available in the layers but not installed

| Recipe | Layer | What it is |
|---|---|---|
| `ti-rpmsg-char-examples` | meta-ti-bsp | `rpmsg_char_simple`, the Linux side of the ping-pong. The packagegroup adds it only for J721S2, J722S and AM62P, not for AM64x. **Now added, see below.** |
| `ti-rtos-echo-test-fw` | meta-ti-bsp | TI's prebuilt `ipc_echo_test` firmware for R5F/M4F (`/lib/firmware/ti-ipc/am64xx`, update-alternatives). It may conflict with `mcu-plus-sdk-firmware` over the `am64-*-fw` names. |
| `zephyr-openamp-rsc-table-fw` | meta-ti-bsp | A Zephyr firmware for the M4F that uses the OpenAMP library on the remote side. See [2026-12-09_zephyr_evaluation.md](2026-12-09_zephyr_evaluation.md). |

The kernel's own ping-pong sample (`rpmsg_client_sample`, `CONFIG_SAMPLE_RPMSG_CLIENT`) is not enabled, because `CONFIG_SAMPLES` is off.

## Changes

> Superseded on 2026-12-19: `ti-rpmsg-char-examples` moved to `meta-productxy`
> (`recipes-images/images/phytec-headless-image.bbappend`), and `local.conf`/`bblayers.conf` are no longer tracked.
> See [README_yocto_20_prepare_build_environment.md](../README_yocto_20_prepare_build_environment.md).

1. Added to `yocto-workdir/build/conf/local.conf`:

   ```
   # OpenAMP test: Linux side of the RPMsg ping-pong (rpmsg_char_simple)
   IMAGE_INSTALL:append = " ti-rpmsg-char-examples"
   ```

2. Changed `.gitignore` so that `local.conf` and `bblayers.conf` are tracked, while the rest of `yocto-workdir`
   (about 110 GB of build output, plus `sources`) stays ignored. Git cannot re-include a file whose parent directory
   is ignored, so each level is opened explicitly:

   ```gitignore
   downloads/phyCORE-AM64x.zip
   yocto-workdir/*
   !yocto-workdir/build/
   yocto-workdir/build/*
   !yocto-workdir/build/conf/
   yocto-workdir/build/conf/*
   !yocto-workdir/build/conf/local.conf
   !yocto-workdir/build/conf/bblayers.conf
   ```

   Both files contain no host-specific paths or secrets. `bblayers.conf` uses paths relative to `${TOPDIR}`.

3. `README_yocto_01_environment.md`: added a note that both conf files are tracked. If `tools/init` overwrites them,
   restore them with `git checkout yocto-workdir/build/conf/`.

## Next steps

- Build: `bitbake phytec-headless-image`.
- Check the README of `phytec/mcu-plus-sdk-firmware`, to find out whether the R5F firmware exposes TI's
  `rpmsg_chrdev` echo endpoint.
- On the target, run (`-r` is the remote core ID; check `rpmsg_char_simple -h`):

  ```sh
  rpmsg_char_simple -r 2 -n 10
  ```

- If the remote side should run OpenAMP code itself, use `zephyr-openamp-rsc-table-fw` on the M4F instead
  (watch the firmware-name collision with `mcu-plus-sdk-firmware`).
