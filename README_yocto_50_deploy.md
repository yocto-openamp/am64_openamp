# Deployment

## Connectons

### ETH

* X6 is ETH0

### UART

Connect a micro-USB cable from X20 (the debug port on the board) to your PC.

```bash
ls -l /dev/serial/by-id/ | grep CP2105
if00-port0 -> ../../ttyUSB0 # Linux console (A53), also U-Boot
if01-port0 -> ../../ttyUSB1 # MCU domain (M4F)

tio /dev/ttyUSB0
```

## Intital deployment using MicroSD

The images are built for a board with a **GP** chip. They do not boot on a HS-FS chip,
see [README_hardware_10_overview.md](README_hardware_10_overview.md).

### Prepare the MicroSD (on the PC)

Build `phytec-headless-image` for both distros, see [README_yocto_40_build.md](README_yocto_40_build.md)
and [README_yocto_10_partitions_user.md](README_yocto_10_partitions_user.md).

Find the card with `lsblk` and replace `/dev/sda`. **All data on this device will be erased!**

```bash
sudo ./tools/run_20_create_sdcard.sh /dev/sda
```

The script writes the installer (`.wic.xz`) and copies the RAUC image to `/root/rauc.partup` on the card.

### Flash the eMMC (on the board)

![](https://docs.phytec.com/projects/yocto-phycore-am64x/en/bsp-yocto-ampliphy-am64x-pd26.1.0/_images/pb-07225_quickstart_bootup.webp)

Boot switches, change only with power off (`1` = ON, `S10` always ON):

| Boot from | S3 (1-8) | S4 (1-8) |
|---|---|---|
| MicroSD (default) | `1100 0010` | `0100 0000` |
| eMMC | `1101 0010` | `0000 0000` |

1. Insert the card, set the switches to MicroSD, power on.
2. Log in as `root` on the serial console (X20, 115200 baud).
3. Flash. **This erases the whole eMMC, including `/home/app`!**

   ```bash
   ls /dev/mmcblk*    # eMMC: mmcblk0 (has mmcblk0boot0), MicroSD: mmcblk1
   partup install /root/rauc.partup /dev/mmcblk0
   poweroff
   ```

4. Remove the card, set the switches to eMMC, power on.

Reference: PHYTEC [boot switches](https://docs.phytec.com/projects/yocto-phycore-am64x/en/latest/bootingessentials/index.html),
[flashing the eMMC](https://docs.phytec.com/projects/yocto-phycore-am64x/en/latest/bootingessentials/emmc.html)

## During development: ssh

Connect Ethernet to X6, in a network with a DHCP server. The board is reachable as `am64xx.local` (mDNS).
If this does not work, show the address on the serial console: `ip addr show end0`.

```bash
BOARD=app@am64xx.local
ssh $BOARD
```

Login as `app` requires the ssh key, see [README_yocto_10_partitions_user.md](README_yocto_10_partitions_user.md).
The fingerprint of the board is fixed, see the same document.

### Application only

`/home/app` is persistent, it survives a RAUC update.

```bash
rsync -av --delete my_app/ $BOARD:my_app/    # --delete: removes files on the board which are not on the PC
ssh $BOARD python3 my_app/main.py
```

### Additional tool on the fly: dnf

Builds the recipe on the PC, serves the packages by a ssh tunnel and opens a shell on the board:

```bash
./tools/run_40_package_feed.sh strace
```

In this shell on the board. The feed is available until you `exit`:

```bash
sudo dnf --refresh install strace
```

* Only recipes of the Yocto layers are available: `bitbake-layers show-recipes` in the container.
* The tool is lost with the next RAUC update. To keep it, add it to `IMAGE_INSTALL` in
  `yocto-workdir/sources/meta-productxy/recipes-images/images/phytec-headless-image.bbappend`.

### Complete system: RAUC update

Build the bundle, see [README_yocto_40_build.md](README_yocto_40_build.md). Then on the PC:

```bash
./tools/run_30_rauc_update.sh $BOARD    # default: app@am64xx.local
```

RAUC writes the system which is not running, the reboot switches to it. Afterwards:

```bash
ssh $BOARD sudo rauc status                  # after: booted from the other system
```

* Changes outside of `/home/app`, `/mnt/config` and `/mnt/artifacts` are lost, for example in `/etc`.
* Back to the previous system: `sudo rauc status mark-active other`, then `sudo reboot`.
* The bundle also updates the bootloader. Going back to the previous system does not bring back the previous bootloader.

## For customers: USB Stick

The image installs a RAUC bundle automatically when a USB stick is inserted (package `rauc-update-usb`).
Like an update by ssh, it writes the system which is not running. `/home/app` is kept.

### Prepare the USB stick (on the PC)

* One partition, formatted with FAT32. exFAT and NTFS are not supported.
* Exactly one `.raucb` file in the top folder. With several files, nothing is installed.

```bash
# Mount the stick first, for example using the file manager
cp yocto-workdir/build/deploy-ampliphy-rauc/images/phyboard-electra-am64xx-2/phytec-headless-bundle-phyboard-electra-am64xx-2.raucb /media/$USER/<stick>/update.raucb
sync
```

### Update (customer)

1. Switch on the board and wait until it has started.
2. Insert the USB stick into a USB type A socket.
3. Wait until the update is finished. **There is no indication on the board yet**, only in the log, see below.
4. **Remove the USB stick**, then switch the board off and on. The board does not restart by itself.
   If the stick stays inserted, the update is installed again after every start.

### Check (developer)

```bash
ssh $BOARD sudo journalctl -f -u "'update-usb@*'" -u rauc    # "Update successful."
ssh $BOARD sudo rauc status
```

### TODO before delivery to customers

* Sign with our own certificate: the bundle is signed with the public development certificate of PHYTEC,
  so a stick with a bundle from anybody would be installed.
* Set `RAUC_BUNDLE_VERSION`: with the default `r0`, older versions can be installed too.
* Remove the fixed ssh host key, so every board generates its own: remove `SSH_HOST_ECDSA_KEY_FILE` from `local.conf`.
* Close the login as `root` without password and change the password of `app`.
* Indicate progress and result, for example using a LED, and restart automatically.
