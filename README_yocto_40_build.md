# Yocto - Build

Preparation: [README_yocto_20_prepare_build_environment.md](README_yocto_20_prepare_build_environment.md)

## Build the image

```bash
./run-container.sh
```

Inside the container:

```bash
source sources/oe-core/oe-init-build-env

# Verify that our layer is selected
bitbake-layers show-layers | grep productxy
bitbake-layers show-appends | grep -A1 phytec-headless-image

time bitbake phytec-headless-image
```

The image is written to `yocto-workdir/build/deploy-ampliphy/images/phyboard-electra-am64xx-2/`.

Do not edit, commit, switch branches or run `repo sync` in the layers while bitbake is running.
