#!/usr/bin/env bash
#
# Update the board by RAUC over ssh and reboot it. /home/app is kept.
#
# Usage:
#   ./tools/run_30_rauc_update.sh                      # app@am64xx.local
#   ./tools/run_30_rauc_update.sh app@192.168.1.225    # other address
set -euo pipefail

BOARD="${1:-app@am64xx.local}"

cd "$(dirname "${BASH_SOURCE[0]}")/.."
BUNDLE=yocto-workdir/build/deploy-ampliphy-rauc/images/phyboard-electra-am64xx-2/phytec-headless-bundle-phyboard-electra-am64xx-2.raucb
[ -f "$BUNDLE" ] || { echo "ERROR: Not found, build it first: $BUNDLE" >&2; exit 1; }

ssh "$BOARD" sudo rauc status    # before: booted from system0 or system1
scp "$BUNDLE" "$BOARD":update.raucb
ssh "$BOARD" sudo rauc install /home/app/update.raucb
ssh "$BOARD" rm update.raucb
ssh "$BOARD" sudo reboot || true    # the board may close the connection

echo "Rebooting. Afterwards: ssh $BOARD sudo rauc status    # booted from the other system"
