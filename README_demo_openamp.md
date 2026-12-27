# demo_openamp

How https://github.com/yocto-openamp/demo_openamp is used on the phyBOARD-Electra AM64x.

The folder `demo_rpmsg_am64` is for this board. The other demos are for the Verdin i.MX8M Plus.
On the PC, the repo is expected in `../demo_openamp`.

**Instructions to build, deploy and run:**
[demo_rpmsg_am64/README.md](https://github.com/yocto-openamp/demo_openamp/blob/main/demo_rpmsg_am64/README.md)

## Big picture

| Part | Runs on | Built / prepared on | Location on the board |
|---|---|---|---|
| Zephyr application `demo_rpmsg.elf` | M4F | PC, in a container | `/home/app/firmware` |
| Python application `demo_rpmsg_am64` | A53, Linux | board, `git clone` and `uv` | `/home/app/demo_openamp` |

Both locations are on the persistent partition: They survive a RAUC update.

`run_2_start.sh` on the board

1. stops the firmware running on the M4F
2. loads and starts `demo_rpmsg.elf` using remoteproc
3. starts the python application, which communicates with the M4F by RPMsg

From the PC:

```bash
ssh -t app@am64xx.local 'cd /home/app/demo_openamp/demo_rpmsg_am64 && ./run_2_start.sh'
```

## Relation to the image

* The image contains the "PHYTEC Demo Firmware" (`mcu-plus-sdk-firmware`). Linux starts it on boot on the M4F
  and on all R5F cores. `run_2_start.sh` replaces it on the M4F only, and only until the next reboot.
* `git` is required on the board to clone the repo.
* The python of the image is not complete (`tomllib` is missing). Therefore `uv` installs its own python in `/home/app`.
