#!/usr/bin/env bash

# Journal Cleanup
# Deletes archived systemd journal files older than N days.
# Changes: removes old logs only; the current boot's log is kept.
# Needs root: re-runs itself with sudo.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: clean-journal.sh [--days N] [--dry-run] [--yes]

  --days N    Keep logs from the last N days (default: 7)
  --dry-run   Only show current journal size
  --yes       Do not ask for confirmation
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi
ORIG_ARGS=("$@")
DAYS=7
DRY_RUN=false
ASSUME_YES=false
while [ $# -gt 0 ]; do
    case "$1" in
        --days) DAYS="${2:-}"; shift ;;
        --dry-run|-n) DRY_RUN=true ;;
        --yes|-y) ASSUME_YES=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done
[[ "$DAYS" =~ ^[1-9][0-9]*$ ]] || { echo -e "${RED}--days needs a number of 1 or more${NC}"; exit 2; }

if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}Root needed for the system journal; re-running with sudo...${NC}"
    exec sudo bash "$0" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
fi

confirm() {
    [ "$ASSUME_YES" = true ] && return 0
    local reply
    { read -r -p "$1 [y/N]: " reply </dev/tty; } 2>/dev/null || return 1
    [[ "$reply" =~ ^[Yy]$ ]]
}

echo -e "${BLUE}=== Journal Cleanup ===${NC}"
journalctl --disk-usage
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would delete journal files older than ${DAYS} days${NC}"
    exit 0
fi

if ! confirm "Delete journal logs older than ${DAYS} days?"; then
    echo "Skipped."
    exit 0
fi

journalctl --vacuum-time="${DAYS}d"
echo -e "${GREEN}✓ Done.${NC} To cap the size permanently, see CACHE_CLEANUP.md → Set Journal Size Limit."
