# Repositories required

The repos follow [torizon_openamp](https://github.com/yocto-openamp/torizon_openamp), shown in brackets.

* https://github.com/yocto-openamp/am64_openamp
  (https://github.com/yocto-openamp/torizon_openamp)
  * This repo
  * Documentation, `run-container.sh`
  * `yocto-workdir/` is created by `repo`, it is not tracked in git
  * Also contains the `repo` manifest: the bootstrap of the Yocto build
  * `default.xml`: PHYTEC's `BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml` plus `meta-productxy`
  * [PHYTEC manifest PD26.1.0](https://git.phytec.de/phy2octo/tree/BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml?h=am64x):
    `BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml` in `git://git.phytec.de/phy2octo`, branch `am64x`
  * [PHYTEC release notes PD26.1.0](https://git.phytec.de/phy2octo/tree/releasenotes/BSP-Yocto-Ampliphy-AM64x-PD26.1.0?h=am64x):
    `releasenotes/BSP-Yocto-Ampliphy-AM64x-PD26.1.0` in the same repo and branch
  * Unlike torizon_openamp, there is no separate manifest repo (torizon_openamp_manifest):
    the PHYTEC release manifest includes no other files, so one file is enough.
    The former repo am64_openamp_manifest is obsolete.

* https://github.com/yocto-openamp/am64_openamp_productxy
  (https://github.com/yocto-openamp/torizon_openamp_productxy)
  * The custom layer, checked out as `sources/meta-productxy`
  * Contains bitbake recipes and appends for openamp, rauc, etc.

* https://github.com/yocto-openamp/demo_openamp
  * Not created yet
  * A demo application consisting of
    * R5F/M4F Zephyr application
    * Python application running on Linux/A53
    * Make use of openamp

## How the repos fit together

```
am64
  ├── am64_openamp                        https://github.com/yocto-openamp/am64_openamp
  │   │                                   this repo, documentation and manifest
  │   ├── default.xml                     the manifest: edit it here
  │   └── yocto-workdir/                  created by: repo init -u .../am64_openamp
  │       ├── .repo/manifests/            second clone of am64_openamp, managed by repo: never edit
  │       ├── sources/
  │       │   ├── oe-core, meta-ti, ...   PHYTEC BSP PD26.1.0, pinned by the manifest
  │       │   ├── meta-phytec
  │       │   ├── meta-ampliphy
  │       │   └── meta-productxy          https://github.com/yocto-openamp/am64_openamp_productxy
  │       │                               pinned by the manifest
  │       ├── tools/init                  copied from meta-phytec, creates build/conf/
  │       └── build/
  └── demo_openamp                        https://github.com/yocto-openamp/demo_openamp
                                          Sample applications for A53 (python) and M7 (zephyr)
```

See [README_yocto_20_prepare_build_environment.md](README_yocto_20_prepare_build_environment.md).
