#!/usr/bin/env bash

# Pacman Cache Cleanup
# Removes old package versions from /var/cache/pacman/pkg with paccache.
# Changes: deletes cached package files only (installed packages are untouched).
# Needs root: re-runs itself with sudo.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: clean-pacman-cache.sh [--keep N] [--dry-run] [--yes]

  --keep N    Versions of each installed package to keep (default: 2)
  --dry-run   Only list what would be removed
  --yes       Do not ask for confirmation
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi
ORIG_ARGS=("$@")
KEEP=2
DRY_RUN=false
ASSUME_YES=false
while [ $# -gt 0 ]; do
    case "$1" in
        --keep) KEEP="${2:-}"; shift ;;
        --dry-run|-n) DRY_RUN=true ;;
        --yes|-y) ASSUME_YES=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done
[[ "$KEEP" =~ ^[0-9]+$ ]] || { echo -e "${RED}--keep needs a number${NC}"; exit 2; }

if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}Root needed for /var/cache/pacman; re-running with sudo...${NC}"
    exec sudo bash "$0" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
fi

confirm() {
    [ "$ASSUME_YES" = true ] && return 0
    local reply
    { read -r -p "$1 [y/N]: " reply </dev/tty; } 2>/dev/null || return 1
    [[ "$reply" =~ ^[Yy]$ ]]
}

CACHE=/var/cache/pacman/pkg
echo -e "${BLUE}=== Pacman Cache Cleanup ===${NC}"
echo "  Cache size: $(du -sh "$CACHE" 2>/dev/null | cut -f1)"
echo ""

if ! command -v paccache >/dev/null 2>&1; then
    echo -e "${YELLOW}paccache not found. Install it with: sudo pacman -S pacman-contrib${NC}"
    echo "Falling back to 'pacman -Sc' (removes cached versions of packages that are not installed)."
    if [ "$DRY_RUN" = true ]; then
        echo -e "${YELLOW}DRY-RUN: would run pacman -Sc${NC}"
        exit 0
    fi
    if [ "$ASSUME_YES" = true ]; then pacman -Sc --noconfirm; else pacman -Sc; fi
    exit 0
fi

echo -e "${GREEN}Old versions (keeping ${KEEP} per installed package):${NC}"
paccache -dk"$KEEP" || true
echo -e "${GREEN}Packages that are no longer installed:${NC}"
paccache -duk0 || true
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: nothing removed${NC}"
    exit 0
fi

if ! confirm "Remove these cached packages?"; then
    echo "Skipped."
    exit 0
fi

paccache -rk"$KEEP" || true
paccache -ruk0 || true
echo -e "${GREEN}✓ Done. Cache size now: $(du -sh "$CACHE" 2>/dev/null | cut -f1)${NC}"
