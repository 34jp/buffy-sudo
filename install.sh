#!/usr/bin/env bash
# buffy-sudo installer - (c) 2026 34 & Buffy - GPL-3.0-or-later
#
#   sudo bash install.sh            install
#   sudo bash install.sh --remove   remove everything again
#
# Installs /usr/local/bin/buffy-sudo (+ temp-sudo), the root runner in
# /usr/local/lib/buffy-sudo/run and the one-line sudoers rule. No ticket is
# opened by this; run `sudo buffy-sudo 15` afterwards.
set -euo pipefail

BIN_DIR=${BIN_DIR:-/usr/local/bin}
HELPER_DIR=${HELPER_DIR:-/usr/local/lib/buffy-sudo}
HELPER=$HELPER_DIR/run
SUDOERS=${SUDOERS:-/etc/sudoers.d/buffy-sudo}
TICKET_DIR=${TICKET_DIR:-/run/buffy-sudo}
REPO_RAW=${REPO_RAW:-https://raw.githubusercontent.com/femboyss/buffy-sudo/main}
SELF_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# The account is needed for the local sudoers line; it is never printed.
USER_NAME=${SUDO_USER:-$(id -un)}

die() { printf 'install: %s\n' "$*" >&2; exit 1; }

SCRATCH=
tmp=
cleanup() { [[ -n $tmp ]] && rm -f "$tmp"; [[ -n $SCRATCH ]] && rm -rf "$SCRATCH"; return 0; }
trap cleanup EXIT

(( EUID == 0 )) || die "run this with sudo: sudo bash $0"

if [[ ${1:-} == "--remove" || ${1:-} == "--uninstall" ]]; then
    rm -f "$SUDOERS" "$TICKET_DIR/expiry" "$BIN_DIR/buffy-sudo" "$BIN_DIR/temp-sudo"
    rm -rf "$HELPER_DIR"
    rmdir "$TICKET_DIR" 2>/dev/null || true
    echo "install: buffy-sudo removed"
    exit 0
fi

# Started from a pipe, a lone download or a one-liner: fetch the pieces first.
if [[ ! -f $SELF_DIR/buffy-sudo || ! -f $SELF_DIR/lib/run ]]; then
    command -v curl >/dev/null || die "curl is required to fetch buffy-sudo"
    SCRATCH=$(mktemp -d) || die "cannot create a temporary directory"
    for f in buffy-sudo lib/run; do
        install -d "$SCRATCH/$(dirname "$f")"
        curl -fsSL "$REPO_RAW/$f" -o "$SCRATCH/$f" || die "download failed: $REPO_RAW/$f"
    done
    SELF_DIR=$SCRATCH
fi

install -d -m 0755 "$BIN_DIR" "$HELPER_DIR" "$TICKET_DIR"
install -m 0755 "$SELF_DIR/lib/run" "$HELPER"
install -m 0755 "$SELF_DIR/buffy-sudo" "$BIN_DIR/buffy-sudo"
ln -sf buffy-sudo "$BIN_DIR/temp-sudo"

tmp=$(mktemp)
printf '%s ALL=(root) NOPASSWD: %s\n' "$USER_NAME" "$HELPER" >"$tmp"
visudo -cf "$tmp" >/dev/null || die "generated sudoers rule is invalid"
install -m 0440 -o root -g root "$tmp" "$SUDOERS"

echo "install: done"
echo "  $BIN_DIR/buffy-sudo  (+ temp-sudo)"
echo "  $HELPER"
echo "  $SUDOERS  -> passwordless for the runner only, never for sudo itself"
echo
echo "Now open a ticket when it is needed:  sudo buffy-sudo 15"
