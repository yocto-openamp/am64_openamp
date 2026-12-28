#!/usr/bin/env bash
#
# Start the PHYTEC phyBUILDER container for BSP-Yocto-Ampliphy-AM64x-PD26.1.0
# (Yocto 6.0 Wrynose, build host Ubuntu 26.04).
#
# Usage:
#   ./run-container.sh                 # interactive shell in yocto-workdir
#   ./run-container.sh <command...>    # run a command, e.g. ./run-container.sh bitbake --version
#
# The container runs as the calling user (bitbake refuses root). Like PHYTEC's
# podman recipe, $HOME is mounted so git config, ssh keys and ~/.repoconfig work.
set -euo pipefail

IMAGE="${PHYBUILDER_IMAGE:-phybuilder/yocto-ubuntu-26.04@sha256:92076537c1ff5ec60a90306baaa0d28956c9904a812452f61ec8a935db146747}"  # tag phy1, as named by build_container in the PD26.1.0 manifest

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
