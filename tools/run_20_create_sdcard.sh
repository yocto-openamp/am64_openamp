#!/usr/bin/env bash
#
# Write the installer and the RAUC image to a MicroSD card.
# ALL DATA ON THE DEVICE WILL BE ERASED!
#
# Usage:
#   sudo ./tools/run_20_create_sdcard.sh /dev/sda    # find the card with lsblk
set -euo pipefail

die() { echo "ERROR: $*" >&2; exit 1; }

DEVICE="${1:-}"
case "$DEVICE" in
  /dev/sda|/dev/sdb|/dev/sdc) ;;
  *) die "Usage: sudo $0 /dev/sda | /dev/sdb | /dev/sdc" ;;
esac
[ "$(id -u)" -eq 0 ] || die "Must be run as root: sudo $0 $DEVICE"
[ -b "$DEVICE" ] || die "Not found: $DEVICE"

BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/yocto-workdir/build"
IMAGE=images/phyboard-electra-am64xx-2/phytec-headless-image-phyboard-electra-am64xx-2.rootfs
WIC="$BUILD_DIR/deploy-ampliphy/$IMAGE.wic.xz"
PARTUP="$BUILD_DIR/deploy-ampliphy-rauc/$IMAGE.partup"
[ -f "$WIC" ] || die "Not found, build it first: $WIC"
[ -f "$PARTUP" ] || die "Not found, build it first: $PARTUP"

lsblk -o NAME,SIZE,VENDOR,MODEL,LABEL,MOUNTPOINTS "$DEVICE"
read -r -p "Erase ALL data on $DEVICE? Type 'yes': " answer
[ "$answer" = yes ] || die "Aborted"

echo "--- Write the installer"
umount "$DEVICE"?* 2>/dev/null || true    # fails if not mounted
xzcat "$WIC" | dd of="$DEVICE" bs=4M conv=fsync status=progress
partprobe "$DEVICE"
udevadm settle

echo "--- Copy the RAUC image onto the card"
MNT="$(mktemp -d)"
trap 'umount "$MNT" 2>/dev/null || true; rmdir "$MNT"' EXIT
mount "${DEVICE}2" "$MNT"
cp "$PARTUP" "$MNT/root/rauc.partup"
umount "$MNT"

umount "$DEVICE"?* 2>/dev/null || true    # the desktop may have mounted the card
echo "Done, remove the card."
