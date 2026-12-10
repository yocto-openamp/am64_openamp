# README_yocto_01_environment

Build environment for the PHYTEC phyCORE-AM64x Yocto BSP, see [AGENT.md](AGENT.md).

## Decisions

| Item | Choice |
|---|---|
| BSP release | `BSP-Yocto-Ampliphy-AM64x-PD25.2.0` (2025-09-30) |
| Yocto | 5.0.12 Scarthgap, bitbake 2.8.0 |
| Kernel / U-Boot | v6.12.8-phy7 / v2025.07-phy5 |
| Machine | `phyboard-electra-am64xx-2` |
| Distro | `ampliphy` |
| Build container | `phybuilder/yocto-ubuntu-22.04:phy5` (Docker Hub, by PHYTEC) |

Why this container: the release manifest names it, see `build_container="phybuilder/yocto-ubuntu-22.04:phy5"` in
`.repo/manifests/BSP-Yocto-Ampliphy-AM64x-PD25.2.0.xml`. PHYTEC built and tested the release with this image,
so we use the same one. The container sources are at https://github.com/phytec/phybuilder-container.

The image already contains `phyLinux`, `repo` and `kas`. Nothing needs to be installed on the host except Docker.

> AGENT.md links the PD23.2.0 docs (Kirkstone). The newer release PD26.1.0 (Wrynose, Ubuntu 26.04 container)
> exists too. We stay on Scarthgap.

## Host prerequisites

* Docker, with the user in the `docker` group.
* Git identity in `~/.gitconfig` (`repo` needs it):
  `git config --global user.name ...` and `git config --global user.email ...`
* About 100 GB of free disk space for one image build.

## run-container.sh

[run-container.sh](run-container.sh) starts the container:

* The image is pinned by digest (`phy5`). To override it, set `PHYBUILDER_IMAGE`.
* The container runs as the calling user, because bitbake refuses to run as root and the image defines no user.
  `/etc/passwd` and `/etc/group` are mounted read-only so that the user ID resolves to a name.
* `$HOME` is mounted, as in PHYTEC's own podman recipe, so git config, ssh keys and the ssh agent are available.
* The working directory is `./yocto-workdir`. To change it, set `YOCTO_WORKDIR`.

```bash
./run-container.sh                      # interactive shell
./run-container.sh <command> [args...]  # one-shot command
```

## Fetch the BSP

```bash
./run-container.sh phyLinux init --no-init -p am64x -r BSP-Yocto-Ampliphy-AM64x-PD25.2.0
```

Fetched layers: `poky`, `meta-phytec`, `meta-ampliphy`, `meta-ti`, `meta-arm`, `meta-openembedded`,
`meta-rauc`, `meta-security`, `meta-virtualization`, `meta-linux-mainline`.

`--no-init` skips the interactive machine and distro menu. Initialize the build directory non-interactively:

```bash
./run-container.sh env MACHINE=phyboard-electra-am64xx-2 DISTRO=ampliphy ./tools/init
```

This creates `yocto-workdir/build/conf/{local.conf,bblayers.conf}`.

Both files are tracked in git (the rest of `yocto-workdir` is ignored). `local.conf` contains project additions,
e.g. `ti-rpmsg-char-examples` for the OpenAMP test. If `tools/init` overwrites them, restore them with
`git checkout yocto-workdir/build/conf/`.

## Check

```bash
./run-container.sh bash -c '. sources/poky/oe-init-build-env >/dev/null && bitbake-layers show-layers && bitbake --version'
```

## Build

```bash
./run-container.sh
# inside the container
source sources/poky/oe-init-build-env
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
* `meta-ti-bsp/recipes-ti/ipc/ti-rpmsg-char*.bb`, the rpmsg char library and examples for Linux.
