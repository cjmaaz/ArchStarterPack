#!/usr/bin/env bash

# Temporary Files Cleanup
# Deletes top-level entries in /tmp that have not changed for N days.
# Changes: removes stale /tmp entries; X11/ICE sockets and systemd private dirs are kept.
# Needs root (other users' files): re-runs itself with sudo.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: clean-tmp.sh [--days N] [--dry-run] [--yes]

  --days N    Only remove entries older than N days (default: 7)
  --dry-run   Only list what would be removed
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
    echo -e "${YELLOW}Root needed for other users' files in /tmp; re-running with sudo...${NC}"
    exec sudo bash "$0" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
fi

confirm() {
    [ "$ASSUME_YES" = true ] && return 0
    local reply
    { read -r -p "$1 [y/N]: " reply </dev/tty; } 2>/dev/null || return 1
    [[ "$reply" =~ ^[Yy]$ ]]
}

stale() {
    find /tmp -mindepth 1 -maxdepth 1 -mtime +"$((DAYS - 1))" \
        ! -name '.X*' ! -name '.ICE-unix' ! -name 'systemd-private-*' "$@"
}

echo -e "${BLUE}=== /tmp Cleanup (older than ${DAYS} days) ===${NC}"
COUNT=$(stale -print 2>/dev/null | wc -l)
if [ "$COUNT" -eq 0 ]; then
    echo "  Nothing to clean"
    exit 0
fi
stale -print 2>/dev/null | head -50 | sed 's/^/  - /'
[ "$COUNT" -gt 50 ] && echo "  ... and $((COUNT - 50)) more"
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would remove ${COUNT} entr(y/ies)${NC}"
    exit 0
fi

if ! confirm "Remove these ${COUNT} entr(y/ies)?"; then
    echo "Skipped."
    exit 0
fi

stale -exec rm -rf {} + 2>/dev/null || true
echo -e "${GREEN}✓ Stale /tmp entries removed${NC}"
