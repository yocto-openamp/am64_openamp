#!/usr/bin/env bash
#
# Start the PHYTEC phyBUILDER container for BSP-Yocto-Ampliphy-AM64x-PD25.2.0
# (Yocto 5.0 Scarthgap, build host Ubuntu 22.04).
#
# Usage:
#   ./run-container.sh                 # interactive shell in yocto-workdir
#   ./run-container.sh <command...>    # run a command, e.g. ./run-container.sh bitbake --version
#
# The container runs as the calling user (bitbake refuses root). Like PHYTEC's
# podman recipe, $HOME is mounted so git config, ssh keys and ~/.repoconfig work.
set -euo pipefail

IMAGE="${PHYBUILDER_IMAGE:-phybuilder/yocto-ubuntu-22.04@sha256:0068b2c7d20ec0fcaa58769143ff29484eb04851773687d7777a87bbc12e5100}"  # tag phy5, as named by build_container in the PD25.2.0 manifest

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKDIR="${YOCTO_WORKDIR:-$SCRIPT_DIR/yocto-workdir}"
mkdir -p "$WORKDIR"

TTY_ARGS=(-i)
[ -t 0 ] && TTY_ARGS=(-it)
[ $# -eq 0 ] && set -- bash

exec docker run --rm "${TTY_ARGS[@]}" \
  --name "phybuilder-am64-$$" \
  --user "$(id -u):$(id -g)" \
  -v /etc/passwd:/etc/passwd:ro \
  -v /etc/group:/etc/group:ro \
  -v "$HOME:$HOME" \
  -v "$WORKDIR:$WORKDIR" \
  -v "${SSH_AUTH_SOCK:-/dev/null}:/ssh-agent" -e SSH_AUTH_SOCK=/ssh-agent \
  -e USER -e HOME \
  --workdir "$WORKDIR" \
  --pids-limit=-1 \
  "$IMAGE" "$@"
