#!/usr/bin/env bash

# Paru Build Cache Cleanup
# Removes AUR build clones in ~/.cache/paru/clone (re-downloaded on the next build).
# Changes: deletes files in your own home directory only.
# Runs as your normal user (never as root).

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: clean-paru-cache.sh [--dry-run] [--yes]

  --dry-run   Only show what would be removed
  --yes       Do not ask for confirmation
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi
if [ "$EUID" -eq 0 ]; then
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
        exec sudo -u "$SUDO_USER" bash "$0" "$@"
    fi
    echo -e "${YELLOW}Run this as your normal user, not root. Skipping.${NC}"
    exit 0
fi

DRY_RUN=false
ASSUME_YES=false
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) DRY_RUN=true ;;
        --yes|-y) ASSUME_YES=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done

confirm() {
    [ "$ASSUME_YES" = true ] && return 0
    local reply
    { read -r -p "$1 [y/N]: " reply </dev/tty; } 2>/dev/null || return 1
    [[ "$reply" =~ ^[Yy]$ ]]
}

CLONE_DIR="$HOME/.cache/paru/clone"
echo -e "${BLUE}=== Paru Build Cache Cleanup ===${NC}"

if [ ! -d "$CLONE_DIR" ] || [ -z "$(ls -A "$CLONE_DIR" 2>/dev/null)" ]; then
    echo "  Nothing to clean ($CLONE_DIR is empty or missing)"
    exit 0
fi

echo "  $CLONE_DIR: $(du -sh "$CLONE_DIR" | cut -f1) in $(find "$CLONE_DIR" -mindepth 1 -maxdepth 1 | wc -l) package folder(s)"

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would delete everything inside $CLONE_DIR${NC}"
    exit 0
fi

if ! confirm "Delete the paru build clones?"; then
    echo "Skipped."
    exit 0
fi

find "$CLONE_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
echo -e "${GREEN}✓ Paru build clones removed${NC}"
