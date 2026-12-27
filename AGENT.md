# Yocto for AM64

## Links

* https://www.ti.com/tool/PHYTC-3P-KIT-AM64
* https://www.phytec.de/produkte/development-kits/phycore-am64x-rapid-development-kit/
* https://www.phytec.de/produkte/system-on-modules/phycore-am64x/
* https://docs.phytec.com/projects/yocto-phycore-am64x/en/bsp-yocto-ampliphy-am64x-pd23.2.0/quickstart/index.html


## Goal

Build a Yocto image which includes openamp and possibly the OpenAMP ping pong sample application.

Rationale: In the evaluation phase of this board, it is important to know how well the BSP is maintained and if the integration with OpenAMP is supported.

Eventually, the should be a documentation on how to build.
There might be some repos:
* yocto manifest
* meta_product_xy layer
* demo_openamp (OpenAMP sample applications)

In a later step, we also have to document the bring up of the board.

### Evaluate docker container

To build yocto, a docker container should be used.

If none is available, we should build one.

### Implementation: Build Yocto

These are instructions from Phytec.

https://docs.phytec.com/projects/yocto-phycore-am64x/en/bsp-yocto-ampliphy-am64x-pd23.2.0/developingwithyocto/buildBSP.html

Again, do not install the toolchain on the local computer but use the docker container.

### Reference build using torizon

In this repo `https://github.com/yocto-openamp/torizon_openamp` you see documents `README_yocto_xx_<topic>.md`.

I like this structure so far and I do not mind if you reuse the structure.

### FreeRTOS vs Zephyr

Phytec seems to be in favor of FreeRTOS.

For the OpenAMP pingpong sample, there may be FreeRTOS, but Zephyr would be better.

## Requirements

* Hardcoded hostname `am64xx`, reachable as `am64xx.local` (mDNS). Only one board per network.
* Hardcoded ssh host key: the fingerprint stays the same after reflashing and RAUC updates.
  * Board: private key `~/.ssh/am64xx_ssh_host_ecdsa_key`, set by `SSH_HOST_ECDSA_KEY_FILE` in `local.conf`
  * PC: public key `~/.ssh/am64xx_ssh_host_ecdsa_key.pub` in `~/.ssh/known_hosts`, so ssh never asks
* Hardcoded `authorized_keys` for user `app`: ssh login without password.
  Use `~/.ssh/id_rsa.pub`, set by `APP_AUTHORIZED_KEYS` in `local.conf`
* Never commit private keys to a repo.
