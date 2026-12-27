#!/usr/bin/env bash

# Orphan Package Removal
# Removes packages that were installed as dependencies but are no longer needed (pacman -Qdtq).
# Changes: saves a package-list backup to ~/package-backups, then uninstalls the orphans.
# Needs root: re-runs itself with sudo. pacman shows the list and asks before removing.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: remove-orphans.sh [--dry-run] [--yes]

  --dry-run   Only list orphaned packages
  --yes       Remove without asking (pacman --noconfirm)
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi
ORIG_ARGS=("$@")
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

if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}Root needed to remove packages; re-running with sudo...${NC}"
    exec sudo bash "$0" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
fi

echo -e "${BLUE}=== Orphan Package Removal ===${NC}"

ORPHANED=$(pacman -Qdtq 2>/dev/null || true)
if [ -z "$ORPHANED" ]; then
    echo -e "  ${GREEN}No orphaned packages found${NC}"
    exit 0
fi

COUNT=$(echo "$ORPHANED" | wc -l)
echo "  Found ${COUNT} orphaned package(s):"
while IFS= read -r pkg; do
    SIZE=$(pacman -Qi "$pkg" 2>/dev/null | awk -F': ' '/^Installed Size/ {print $2}')
    echo "  - $pkg (${SIZE:-unknown})"
done <<< "$ORPHANED"
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would remove ${COUNT} package(s)${NC}"
    exit 0
fi

TARGET_USER="${SUDO_USER:-root}"
USER_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
BACKUP_DIR="${USER_HOME:-/root}/package-backups"
mkdir -p "$BACKUP_DIR"
BACKUP_FILE="$BACKUP_DIR/packages-$(date +%Y%m%d-%H%M%S).txt"
pacman -Qqe > "$BACKUP_FILE"
chown -R "$TARGET_USER": "$BACKUP_DIR" 2>/dev/null || true
echo "  Package list backup: $BACKUP_FILE"
echo ""

# pacman prints the full removal list and asks [Y/n] itself unless --yes was given
if [ "$ASSUME_YES" = true ]; then
    echo "$ORPHANED" | xargs pacman -Rns --noconfirm
elif { : </dev/tty; } 2>/dev/null; then
    # shellcheck disable=SC2086
    pacman -Rns $ORPHANED </dev/tty
else
    echo -e "${YELLOW}No terminal to confirm in; re-run with --yes to remove without asking. Skipped.${NC}"
    exit 0
fi
echo -e "${GREEN}✓ Orphan removal finished${NC}"
