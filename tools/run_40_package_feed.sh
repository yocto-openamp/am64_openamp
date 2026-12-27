#!/usr/bin/env bash
#
# Install additional tools on the board with dnf, without a new image.
# Builds the recipes, serves the packages to the board by a ssh tunnel and opens a shell on the board.
#
# Usage:
#   ./tools/run_40_package_feed.sh strace gdb    # build these recipes first
#   ./tools/run_40_package_feed.sh               # only packages which are already built
#   BOARD=app@192.168.1.225 ./tools/run_40_package_feed.sh strace
#
# Then on the board, until 'exit':
#   sudo dnf --refresh install strace
set -euo pipefail

BOARD="${BOARD:-app@am64xx.local}"
PORT=8000    # as PACKAGE_FEED_URIS in phytec-headless-image.bbappend

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# shellcheck disable=SC2016
./run-container.sh bash -c '
  source sources/oe-core/oe-init-build-env build >/dev/null    # "build": otherwise it takes $1
  export DISTRO=ampliphy-rauc
  if [ $# -gt 0 ]; then bitbake "$@" || exit 1; fi
  bitbake package-index' bash "$@"

# Only reachable from this PC, the board uses the ssh tunnel
python3 -m http.server "$PORT" --bind 127.0.0.1 \
  --directory yocto-workdir/build/deploy-ampliphy-rauc/rpm >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null || true' EXIT
sleep 1
kill -0 $SERVER 2>/dev/null || { echo "ERROR: Port $PORT is already used on this PC" >&2; exit 1; }

echo "--- On the board: sudo dnf --refresh install <package>    ('exit' stops the feed)"
ssh -o ExitOnForwardFailure=yes -R "127.0.0.1:$PORT:127.0.0.1:$PORT" "$BOARD"
