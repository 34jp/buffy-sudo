#!/usr/bin/env bash
# buffy-sudo one-liner installer - (c) 2026 34 & Buffy - GPL-3.0-or-later
#
#   curl -fsSL https://raw.githubusercontent.com/femboyss/buffy-sudo/main/get.sh | sudo bash
#   curl -fsSL https://raw.githubusercontent.com/femboyss/buffy-sudo/main/get.sh | sudo bash -s -- --remove
#
# Downloads the repository archive, then hands over to install.sh.
set -euo pipefail

REPO=${REPO:-femboyss/buffy-sudo}
REF=${REF:-main}

die() { printf 'get.sh: %s\n' "$*" >&2; exit 1; }

(( EUID == 0 )) || die "run it with sudo: curl -fsSL https://raw.githubusercontent.com/$REPO/$REF/get.sh | sudo bash"
command -v curl >/dev/null || die "curl is required"
command -v tar >/dev/null || die "tar is required"

src=$(mktemp -d) || die "cannot create a temporary directory"
trap 'rm -rf "$src"' EXIT

url=https://codeload.github.com/$REPO/tar.gz/refs/heads/$REF
curl -fsSL "$url" | tar -xz -C "$src" --strip-components=1 || die "download failed: $url"
[[ -f $src/install.sh ]] || die "the archive from $url has no install.sh"

bash "$src/install.sh" "$@"
