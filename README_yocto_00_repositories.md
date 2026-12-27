# Repositories required

The repos follow [torizon_openamp](https://github.com/yocto-openamp/torizon_openamp), shown in brackets.

* https://github.com/yocto-openamp/am64_openamp
  (https://github.com/yocto-openamp/torizon_openamp)
  * This repo
  * Documentation, `run-container.sh`
  * `yocto-workdir/` is created by `repo`, it is not tracked in git

* https://github.com/yocto-openamp/am64_openamp_manifest
  (https://github.com/yocto-openamp/torizon_openamp_manifest)
  * The `repo` manifest: the bootstrap of the Yocto build
  * `default.xml`: PHYTEC's `BSP-Yocto-Ampliphy-AM64x-PD26.1.0.xml` plus `meta-productxy`
  * `upstream/`: unchanged copy of the PHYTEC manifest from `git://git.phytec.de/phy2octo`, branch `am64x`
  * Unlike torizon_openamp_manifest, this is not a clone of the whole vendor manifest repo:
    the PHYTEC release manifest includes no other files, so one file is enough.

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
  │   │                                   this repo, documentation
  │   └── yocto-workdir/                  created by: repo init -u .../am64_openamp_manifest
  │       ├── .repo/manifests/            am64_openamp_manifest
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
