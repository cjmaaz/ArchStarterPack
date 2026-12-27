#!/usr/bin/env bash

# System Maintenance (runs the single-purpose scripts in order)
#   1. update-system.sh      pacman, AUR and Flatpak updates   (skip with --no-update)
#   2. remove-orphans.sh     unused dependency packages
#   3. cleanup-cache.sh      pacman/paru/Flatpak/journal//tmp cleanup
#   4. refresh-databases.sh  pacman -Fy and updatedb
#   5. check-optimization.sh read-only health report
# Every step shows what it will change and asks first, unless --yes is given.
# Run it as your normal user; steps that need root ask for sudo themselves.

set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: system-maintenance.sh [--dry-run] [--yes] [--no-update]

  --dry-run     Show what each step would do, change nothing
  --yes         Do not ask for confirmation (pacman/paru still confirm upgrades)
  --no-update   Skip the update step (recommended for timers/cron)
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi

RAW_BASE="https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

COMMON=()
SKIP_UPDATE=false
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) COMMON+=(--dry-run) ;;
        --yes|-y) COMMON+=(--yes) ;;
        --no-update) SKIP_UPDATE=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done

if [ -f "$SCRIPT_DIR/../MAINTENANCE_SCRIPTS.md" ]; then
    STEP_DIR="$SCRIPT_DIR"
else
    STEP_DIR="$(mktemp -d)"
    chmod 755 "$STEP_DIR"
    trap 'rm -rf "$STEP_DIR"' EXIT
fi

fetch() {
    local file="$1"
    [ -f "$STEP_DIR/$file" ] && return 0
    curl -fsSL "$RAW_BASE/$file" -o "$STEP_DIR/$file" || { echo -e "${RED}Could not download $file${NC}"; return 1; }
    chmod 644 "$STEP_DIR/$file"
}

run_step() {
    local title="$1" file="$2"; shift 2
    echo ""
    echo -e "${BLUE}--- ${title} ---${NC}"
    fetch "$file" || return 0
    bash "$STEP_DIR/$file" "$@" || echo -e "${YELLOW}$file did not finish (exit $?); continuing${NC}"
}

echo -e "${BLUE}=== System Maintenance ===${NC}"

if [ "$SKIP_UPDATE" = true ]; then
    echo -e "${YELLOW}Step 1/5 skipped (--no-update)${NC}"
else
    run_step "Step 1/5: Updates" update-system.sh ${COMMON[@]+"${COMMON[@]}"}
fi
run_step "Step 2/5: Orphaned packages" remove-orphans.sh ${COMMON[@]+"${COMMON[@]}"}

ASP_STEP_DIR="$STEP_DIR" run_step "Step 3/5: Caches" cleanup-cache.sh ${COMMON[@]+"${COMMON[@]}"}
run_step "Step 4/5: Databases" refresh-databases.sh ${COMMON[@]+"${COMMON[@]}"}
run_step "Step 5/5: Health check" check-optimization.sh

echo ""
echo -e "${BLUE}=== Maintenance Complete ===${NC}"
