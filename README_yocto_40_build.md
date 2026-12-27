# Yocto - Build

Preparation: [README_yocto_20_prepare_build_environment.md](README_yocto_20_prepare_build_environment.md)

## Build the image

Copy the key to allow login as `app` without password.

```bash
cd ~/work_beampilot/am64/am64_openamp
grep APP_AUTHORIZED_KEYS yocto-workdir/build/conf/local.conf || echo "APP_AUTHORIZED_KEYS = \"$(cat ~/.ssh/id_rsa.pub)\"" >> yocto-workdir/build/conf/local.conf
```

```bash
./run-container.sh
```

Inside the container:

```bash
source sources/oe-core/oe-init-build-env

# Verify that our layer is selected
bitbake-layers show-layers | grep productxy
bitbake-layers show-appends | grep -A1 phytec-headless-image

# MicroSD: installer
time DISTRO=ampliphy bitbake phytec-headless-image

# eMMC: initial flashing (.partup) and update (.raucb)
time DISTRO=ampliphy-rauc bitbake phytec-headless-image phytec-headless-bundle
```

The images are written to `yocto-workdir/build/deploy-<distro>/images/phyboard-electra-am64xx-2/`.
Next step: [README_yocto_50_deploy.md](README_yocto_50_deploy.md)

The images are for a board with a **GP** chip, see [README_hardware_10_overview.md](README_hardware_10_overview.md).

Do not edit, commit, switch branches or run `repo sync` in the layers while bitbake is running.
