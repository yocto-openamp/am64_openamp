# AGENT instructions

## Connection

* TCP: am64xx.local (192.168.1.225)
* ssh: `ssh app@am64xx.local`
  * No password
  * sudo without password
  * Only ask once for fingerprint
* console
  ```bash
  ls -l /dev/serial/by-id/ | grep CP2105
  if00-port0 -> ../../ttyUSB0 # Linux console (A53), also U-Boot
  if01-port0 -> ../../ttyUSB1 # MCU domain (M4F)
  ```

## Build

Only if no other bitbake is running. From the top folder of this repo:

```bash
./run-container.sh bash -c 'source sources/oe-core/oe-init-build-env && DISTRO=ampliphy-rauc bitbake phytec-headless-image phytec-headless-bundle'
```

## Update

Installs the bundle by RAUC over ssh and reboots the board. `/home/app` is kept.

```bash
./tools/run_30_rauc_update.sh
ssh app@am64xx.local sudo rauc status    # after the reboot: booted from the other system
```
