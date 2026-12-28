#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo 'Usage: ./install.sh [--build-only]'
}

args=(--syncdeps --install)
case "$#:$*" in
    0:) ;;
    1:--build-only) args=() ;;
    1:-h|1:--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
    echo 'Run ./install.sh as your regular user. makepkg requests privileges when needed.' >&2
    exit 1
fi

cd -- "$(dirname -- "$0")"
export SRCDEST="$PWD/sources" PKGDEST="$PWD/packages"
mkdir -p "$SRCDEST" "$PKGDEST"
BUILDDIR=$(mktemp -d "${TMPDIR:-/var/tmp}/nvidia-build.XXXXXXXX")
export BUILDDIR
trap 'rm -rf -- "$BUILDDIR"' EXIT

cd packaging/arch
makepkg --clean --force "${args[@]}"
