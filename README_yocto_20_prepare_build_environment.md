# Yocto - Prepare build environment

The Yocto workspace `yocto-workdir` is created by `repo` from our manifest
[default.xml](default.xml), which is part of this repo.
See [README_yocto_00_repositories.md](README_yocto_00_repositories.md) for the repositories involved.

All commands run in the PHYTEC build container. It already contains `repo`, `phyLinux` and `kas`,
nothing has to be installed on the host except Docker.

## Versions

| Item | Choice |
|---|---|
| BSP release | `BSP-Yocto-Ampliphy-AM64x-PD26.1.0` (2026-09-30) |
| Yocto | 6.0.3 Wrynose, bitbake 2.18 |
| Kernel / U-Boot | v6.18.35-phy3 / v2026.01-phy3 |
| Machine | `phyboard-electra-am64xx-2` |
| Distro | `ampliphy` |
| Build container | `phybuilder/yocto-ubuntu-26.04:phy1`, as named by `build_container` in the release manifest ([sources](https://github.com/phytec/phybuilder-container)) |

## Host prerequisites

* Docker, with the user in the `docker` group.
* Git identity (`repo` needs it):

  ```bash
  git config --global user.name "Your Name"
  git config --global user.email "email@example.com"
  ```

* About 100 GB of free disk space for one image build.

## Clone this repo

```bash
git clone https://github.com/yocto-openamp/am64_openamp.git
cd am64_openamp
```

## Build container

[run-container.sh](run-container.sh) starts the container:

```bash
./run-container.sh                      # interactive shell
./run-container.sh <command> [args...]  # one-shot command
```

* It runs as the calling user, because bitbake refuses to run as root.
* Only `$HOME` and the working directory are mounted. git config, ssh keys and the ssh agent are available.
* `YOCTO_WORKDIR` selects another working directory (default `./yocto-workdir`).
* `PHYBUILDER_IMAGE` selects another image (default: `phy1`, pinned by digest).

## Initialize the yocto-workdir

```bash
mkdir -p yocto-workdir
./run-container.sh repo init \
    -u https://github.com/yocto-openamp/am64_openamp.git -b main \
    --repo-url=https://git.phytec.de/git/git-repo --repo-branch=stable
./run-container.sh repo sync
```

* `--repo-url`: use PHYTEC's fork of `repo`, the same one `phyLinux` uses.
* `repo` clones this repo a second time, into `yocto-workdir/.repo/manifests/`, and reads `default.xml` from there.
  Never edit that copy: `repo` manages it.
* `repo sync` clones all layers into `yocto-workdir/sources/`:
  `oe-core` (with `bitbake`), `meta-yocto`, `meta-openembedded`, `meta-arm`, `meta-ti`, `meta-rauc`, `meta-virtualization`, `meta-security`,
  `meta-linux-mainline`, `meta-phytec`, `meta-ampliphy` and our layer `meta-productxy`.
* `repo sync` also copies `sources/meta-phytec/scripts/init` to `tools/init`.

## Create the build directory

```bash
./run-container.sh env MACHINE=phyboard-electra-am64xx-2 DISTRO=ampliphy ./tools/init
```

This creates `yocto-workdir/build/conf/local.conf` and `bblayers.conf` from the PHYTEC templates.
`tools/init` creates `bblayers.conf` from the projects in the manifest, so `meta-productxy` is included
without editing it by hand.

Project settings do not belong into `local.conf`: put them into `meta-productxy`
(for example `recipes-images/images/phytec-headless-image.bbappend`). `local.conf` and `bblayers.conf`
are generated and not tracked in git.

`tools/init` refuses to run if `build/conf/bblayers.conf` already exists.
To regenerate the configuration, delete `yocto-workdir/build/conf/` first.

## Update the workspace

After the manifest changed (new BSP release or new `meta-productxy` revision):

```bash
./run-container.sh repo sync
```

`repo` reads the manifest from GitHub: a change in `default.xml` has no effect until it is pushed.

## Change the manifest

New revision of `meta-productxy`: push `am64_openamp_productxy`, then set its commit as `revision` in
[default.xml](default.xml), commit and push.

New BSP release:

1. Compare the old and the new PHYTEC release manifest and apply the changes to `default.xml`:

   ```bash
   git clone -b am64x git://git.phytec.de/phy2octo /tmp/phy2octo
   diff /tmp/phy2octo/BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml /tmp/phy2octo/<new release>.xml
   ```

2. Update the links to PHYTEC in [README_yocto_00_repositories.md](README_yocto_00_repositories.md).
3. Keep the `yocto-openamp` remote and the `am64_openamp_productxy` project.
4. Update the image in [run-container.sh](run-container.sh) if `build_container` changed.

## FAQ: Start from scratch

`yocto-workdir` can be deleted at any time and recreated with the steps above.
Keep `yocto-workdir/build/downloads/` and `yocto-workdir/build/sstate-cache/` to save hours of build time:
move them into the new `yocto-workdir/build/` before running `tools/init`.

## Next step

[README_yocto_40_build.md](README_yocto_40_build.md)
