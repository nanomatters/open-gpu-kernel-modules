#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo 'Usage: ./install.sh [--build-only]'
}

build_only=0
case "$#:$*" in
    0:) ;;
    1:--build-only) build_only=1 ;;
    1:-h|1:--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
    echo 'Run ./install.sh as your regular user. The package manager requests privileges when needed.' >&2
    exit 1
fi

cd -- "$(dirname -- "$0")"
export SRCDEST="$PWD/sources" PKGDEST="$PWD/packages"
mkdir -p "$SRCDEST" "$PKGDEST"

args=()
if [[ -r /etc/os-release ]] && ( . /etc/os-release && [[ ${ID:-} == devario ]] ); then
    if ! command -v shelly >/dev/null; then
        echo 'Devario requires shelly to build packages.' >&2
        exit 1
    fi
    (( build_only )) || args=(--sync-deps --install)

    # Shelly builds and caches downloads beside the PKGBUILD. Keep the
    # temporary recipe two levels below the checkout for _stage_modules.
    work=$(mktemp -d "$SRCDEST/nvidia-build.XXXXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    cp packaging/arch/{*.conf,*.rules,*.sysusers,*.install,*.patch} \
       packaging/arch/{limit-vram-usage,cuda-no-stable-perf-limit} "$work/"
    cat packaging/arch/PKGBUILD packaging/arch/devario.sh > "$work/PKGBUILD"
    installer=NVIDIA-Linux-x86_64-$(awk '$1 == "NVIDIA_VERSION" {print $3}' version.mk).run
    if [[ -f $SRCDEST/$installer ]]; then
        cp --reflink=auto "$SRCDEST/$installer" "$work/"
    fi
    cd "$work"
    shelly build --reviewed --package-destination "$PKGDEST" "${args[@]}"
    if [[ -f $installer && ! -e $SRCDEST/$installer ]]; then
        mv "$installer" "$SRCDEST/"
    fi
else
    (( build_only )) || args=(--syncdeps --install)
    BUILDDIR=$(mktemp -d "${TMPDIR:-/var/tmp}/nvidia-build.XXXXXXXX")
    export BUILDDIR
    trap 'rm -rf -- "$BUILDDIR"' EXIT

    cd packaging/arch
    makepkg --clean --force "${args[@]}"
fi
