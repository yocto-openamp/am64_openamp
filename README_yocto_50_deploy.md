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

Find the card with `lsblk` and replace `sdX`. **All data on this device will be erased!**

```bash
cd yocto-workdir/build
IMAGE=images/phyboard-electra-am64xx-2/phytec-headless-image-phyboard-electra-am64xx-2.rootfs

# Write the installer
sudo umount /dev/sdX?*
xzcat deploy-ampliphy/$IMAGE.wic.xz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
sudo partprobe /dev/sdX

# Copy the RAUC image onto the card
sudo mount /dev/sdX2 /mnt
sudo cp deploy-ampliphy-rauc/$IMAGE.partup /mnt/root/rauc.partup
sudo umount /mnt
```

### Flash the eMMC (on the board)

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

## For customers: USB Stick
