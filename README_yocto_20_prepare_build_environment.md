# Yocto - Prepare build environment

The Yocto workspace `yocto-workdir` is created by `repo` from our manifest
[am64_openamp_manifest](https://github.com/yocto-openamp/am64_openamp_manifest).
See [README_yocto_00_repositories.md](README_yocto_00_repositories.md) for the repositories involved.

All commands run in the PHYTEC build container, see [README_yocto_01_environment.md](README_yocto_01_environment.md).
`repo` is part of the container, nothing has to be installed on the host except Docker.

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

## Initialize the yocto-workdir

```bash
mkdir -p yocto-workdir
./run-container.sh repo init \
    -u https://github.com/yocto-openamp/am64_openamp_manifest.git -b main \
    --repo-url=https://git.phytec.de/git/git-repo --repo-branch=stable
./run-container.sh repo sync
```

* `--repo-url`: use PHYTEC's fork of `repo`, the same one `phyLinux` uses.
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

## Check

```bash
./run-container.sh bash -c '. sources/oe-core/oe-init-build-env >/dev/null && bitbake-layers show-layers | grep productxy'
./run-container.sh bash -c '. sources/oe-core/oe-init-build-env >/dev/null && bitbake-layers show-appends | grep -A1 phytec-headless-image'
```

## Build

See [README_yocto_01_environment.md](README_yocto_01_environment.md#build).

## Update the workspace

After the manifest changed (new BSP release or new `meta-productxy` revision):

```bash
./run-container.sh repo sync
```

## Work on meta-productxy

The manifest pins `meta-productxy` to a commit, so `repo sync` checks it out as a detached HEAD.

```bash
cd yocto-workdir/sources/meta-productxy
git switch -c main --track yocto-openamp/main   # or: repo start main sources/meta-productxy
# edit, build, commit, push
```

Then update `revision="..."` of `am64_openamp_productxy` in
`am64_openamp_manifest/default.xml` to the new commit and push the manifest.
Other users get the change with `repo sync`.

Do not commit or switch branches in a layer while bitbake is running.

## Upgrade from PD25.2.0

PD26.1.0 replaces `poky` by `oe-core`, `bitbake` and `meta-yocto`, and uses another build container.
Do not reuse the old build directory. Start with an empty workspace, as described in "FAQ: Start from scratch".
`downloads/` can be kept, `sstate-cache/` of PD25.2.0 is of no use.

To keep the old workspace, select another directory (below `$HOME`) for the new one:

```bash
export YOCTO_WORKDIR=$HOME/yocto-workdir-pd26.1.0
```

If disk space is limited, add `INHERIT += "rm_work"` to `build/conf/local.conf`.

## FAQ: Start from scratch

`yocto-workdir` can be deleted at any time and recreated with the steps above.
Keep `yocto-workdir/build/downloads/` and `yocto-workdir/build/sstate-cache/` to save hours of build time:
move them into the new `yocto-workdir/build/` before running `tools/init`.

## How the workspace was created

SKIP THIS SECTION! This was done once, with PD25.2.0.

* The manifest repo was created from PHYTEC's `git://git.phytec.de/phy2octo`, branch `am64x`:
  `upstream/BSP-Yocto-Ampliphy-AM64x-PD25.2.0.xml` is an unchanged copy,
  `default.xml` is the same file plus the `yocto-openamp` remote and the `am64_openamp_productxy` project.
  `fetch="."` resolves relative to the manifest URL, to `https://github.com/yocto-openamp/`.
* The layer was created with
  `bitbake-layers create-layer --priority 30 .../am64_openamp_productxy`,
  the collection renamed to `productxy` and the example recipe removed.
* Before, `yocto-workdir` was created with PHYTEC's `phyLinux`, which runs `repo init` on `phy2octo`
  and `repo sync`:

  ```bash
  ./run-container.sh phyLinux init --no-init -p am64x -r BSP-Yocto-Ampliphy-AM64x-PD25.2.0
  ```

  This still works for a pure PHYTEC BSP without `meta-productxy`.
