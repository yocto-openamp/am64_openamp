# README_yocto_01_environment

Build environment for the PHYTEC phyCORE-AM64x Yocto BSP, see [AGENT.md](AGENT.md).

## Decisions

| Item | Choice |
|---|---|
| BSP release | `BSP-Yocto-Ampliphy-AM64x-PD26.1.0` (2026-09-30) |
| Yocto | 6.0.3 Wrynose, bitbake 2.18 |
| Kernel / U-Boot | v6.18.35-phy3 / v2026.01-phy3 |
| Machine | `phyboard-electra-am64xx-2` |
| Distro | `ampliphy` |
| Build container | `phybuilder/yocto-ubuntu-26.04:phy1` (Docker Hub, by PHYTEC) |

Why this container: the release manifest names it, see `build_container="phybuilder/yocto-ubuntu-26.04:phy1"` in
`.repo/manifests/BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml`. PHYTEC built and tested the release with this image,
so we use the same one. The container sources are at https://github.com/phytec/phybuilder-container.

The image already contains `phyLinux`, `repo` and `kas`. Nothing needs to be installed on the host except Docker.

> AGENT.md links the PD23.2.0 docs (Kirkstone). We use the newer release PD26.1.0.
> `BSP-Yocto-Ampliphy-AM64x-PD26.1.y.xml` in phy2octo is the moving nightly manifest of the same line:
> it follows branches instead of pinned commits, so we use the release PD26.1.0.

## Host prerequisites

See [README_yocto_20_prepare_build_environment.md](README_yocto_20_prepare_build_environment.md).

## run-container.sh

[run-container.sh](run-container.sh) starts the container:

* The image is pinned by digest (`phy1`). To override it, set `PHYBUILDER_IMAGE`.
* The container runs as the calling user, because bitbake refuses to run as root and the image defines no user.
  `/etc/passwd` and `/etc/group` are mounted read-only so that the user ID resolves to a name.
* `$HOME` is mounted, as in PHYTEC's own podman recipe, so git config, ssh keys and the ssh agent are available.
* The working directory is `./yocto-workdir`. To change it, set `YOCTO_WORKDIR`.

```bash
./run-container.sh                      # interactive shell
./run-container.sh <command> [args...]  # one-shot command
```

## Fetch the BSP

See [README_yocto_20_prepare_build_environment.md](README_yocto_20_prepare_build_environment.md):
`repo init` with our manifest, `repo sync`, `tools/init`.

## Build

```bash
./run-container.sh
# inside the container
source sources/oe-core/oe-init-build-env
bitbake phytec-headless-image
```

`phytec-headless-image` is the smallest tested image and the base for OpenAMP experiments.
`phytec-container-image` is the default image for `phyboard-electra-am64xx-2` in the release notes.

`DL_DIR` and `SSTATE_DIR` default to `build/downloads` and `build/sstate-cache`.
To share them between builds, set them in `build/conf/local.conf` to a directory inside `yocto-workdir` or `$HOME`,
because only those paths are mounted.

## Notes for the OpenAMP step

`meta-ti` already provides:

* `meta-ti-bsp/recipes-bsp/zephyr-fw/zephyr-openamp-rsc-table-fw.bb`, Zephyr firmware for the remote cores.
* `meta-ti-bsp/recipes-ti/ti-rpmsg-char/ti-rpmsg-char_git.bb`, the rpmsg char library for Linux.
  The examples (`rpmsg_char_simple`, `rpmsg_char_benchmark`) are its subpackage `ti-rpmsg-char-examples`.
