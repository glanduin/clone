#!/usr/bin/env bash
# Portable Linux installer for clone: detects the distribution's package
# manager, installs runtime dependencies from its repositories, then installs
# the script.
set -euo pipefail
cd "$(dirname "$0")"

TOOL=clone
PREFIX=/usr/local
WITH_DEPS=1
DEPS_ONLY=0
DRY_RUN=0

usage() {
    cat <<EOF
Usage: ./install.sh [options]

Installs $TOOL to \$PREFIX/bin. Unless --no-deps is given, runtime
dependencies are installed from the current Linux distribution's repositories.

Options:
  --prefix DIR   install to DIR/bin (default: /usr/local)
  --user         install to ~/.local (no root needed)
  --no-deps      do not install dependencies
  --deps-only    install dependencies and exit
  --dry-run      print what would be done
  -h, --help     show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --prefix)    PREFIX=$2; shift 2 ;;
        --user)      PREFIX=$HOME/.local; shift ;;
        --no-deps)   WITH_DEPS=0; shift ;;
        --deps-only) DEPS_ONLY=1; shift ;;
        --dry-run)   DRY_RUN=1; shift ;;
        -h|--help)   usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
done

# clone partitions disks and rewrites bootloaders - it only makes sense on Linux.
if [ "$(uname -s)" != "Linux" ]; then
    echo "warning: clone is Linux-only; installing the script anyway" >&2
fi

# root/sudo: only needed outside the home directory
SUDO=""
case "$PREFIX" in
    "$HOME"/*) ;;
    *) [ "$(id -u)" -eq 0 ] || SUDO=$(command -v sudo || true) ;;
esac

detect_pm() {
    if   command -v pacman      >/dev/null; then echo pacman
    elif command -v apt-get     >/dev/null; then echo apt
    elif command -v dnf         >/dev/null; then echo dnf
    elif command -v zypper      >/dev/null; then echo zypper
    elif command -v apk         >/dev/null; then echo apk
    elif command -v xbps-install >/dev/null; then echo xbps
    elif command -v emerge      >/dev/null; then echo emerge
    else echo none; fi
}

deps() {
    case "$1" in
        pacman) echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps-ng" ;;
        apt)    echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps" ;;
        dnf)    echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps-ng" ;;
        zypper) echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps" ;;
        apk)    echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps" ;;
        xbps)   echo "bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps-ng" ;;
        emerge) echo "sys-apps/bash sys-apps/coreutils sys-apps/util-linux net-misc/rsync sys-fs/dosfstools sys-fs/e2fsprogs sys-apps/gawk sys-apps/sed sys-apps/grep sys-process/procps" ;;
        *)      echo "" ;;
    esac
}

install_pkgs() {
    pkgs=$1
    [ -n "$pkgs" ] || return 0
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "(dry-run) [$PM] install: $pkgs"
        return 0
    fi
    case "$PM" in
        pacman) $SUDO pacman -S --needed --noconfirm $pkgs ;;
        apt)    $SUDO apt-get update; $SUDO apt-get install -y $pkgs ;;
        dnf)    $SUDO dnf install -y $pkgs ;;
        zypper) $SUDO zypper --non-interactive install $pkgs ;;
        apk)    $SUDO apk add $pkgs ;;
        xbps)   $SUDO xbps-install -Sy $pkgs ;;
        emerge) $SUDO emerge --ask=n $pkgs ;;
        none)   echo "no supported package manager found; install manually: $pkgs" >&2; return 1 ;;
    esac
}

PM=$(detect_pm)
echo "detected package manager: $PM"

if [ "$WITH_DEPS" -eq 1 ] || [ "$DEPS_ONLY" -eq 1 ]; then
    install_pkgs "$(deps "$PM")"
fi

[ "$DEPS_ONLY" -eq 1 ] && exit 0

if [ "$DRY_RUN" -eq 1 ]; then
    echo "(dry-run) install $TOOL to $PREFIX/bin/$TOOL"
else
    $SUDO install -Dm755 "$TOOL" "$PREFIX/bin/$TOOL"
    echo "installed $PREFIX/bin/$TOOL"
fi

missing=""
for c in bash awk rsync sfdisk mkfs.ext4 mkfs.vfat lsblk findmnt blkid; do
    command -v "$c" >/dev/null || missing="$missing $c"
done
[ -z "$missing" ] || echo "warning: still missing commands:$missing" >&2
