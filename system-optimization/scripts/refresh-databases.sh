#!/usr/bin/env bash

# Database Refresh
# Refreshes the pacman file database (pacman -F) and the locate database (updatedb).
# Changes: rebuilds search indexes only; no packages or files are modified.
# Needs root: re-runs itself with sudo.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: refresh-databases.sh [--dry-run]

  --dry-run   Only show what would be refreshed
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi

DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=true ;;
        --yes|-y) ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $arg${NC}"; usage; exit 2 ;;
    esac
done

if [ "$DRY_RUN" = false ] && [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}Root needed; re-running with sudo...${NC}"
    exec sudo bash "$0" "$@"
fi

echo -e "${BLUE}=== Database Refresh ===${NC}"
if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would run 'pacman -Fy' and 'updatedb'${NC}"
    exit 0
fi

pacman -Fy && echo -e "${GREEN}✓ pacman file database refreshed (search with: pacman -F <file>)${NC}"

if command -v updatedb >/dev/null 2>&1; then
    updatedb && echo -e "${GREEN}✓ locate database updated${NC}"
else
    echo "  updatedb not found (install plocate), skipping"
fi
