# AGENT instructions

## Connection

* TCP: am64xx.local (192.168.1.225)
* ssh: `ssh app@am64xx.local`  TODO
  * No password
  * sudo without password
  * Only ask once for fingerprint
* console
  ```bash
  ls -l /dev/serial/by-id/ | grep CP2105
  if00-port0 -> ../../ttyUSB0 # Linux console (A53), also U-Boot
  if01-port0 -> ../../ttyUSB1 # MCU domain (M4F)
  ```