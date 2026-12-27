#!/usr/bin/env bash

# Cache Cleanup (runs the single-purpose cleanup scripts in order)
#   1. clean-pacman-cache.sh   old package versions          (root)
#   2. clean-paru-cache.sh     AUR build clones              (your user)
#   3. clean-flatpak.sh        unused Flatpak runtimes       (your user)
#   4. clean-journal.sh        journal logs older than N days (root)
#   5. clean-tmp.sh            stale /tmp entries            (root)
# Every step shows what it will remove and asks first, unless --yes is given.
# Run it as your normal user; steps that need root ask for sudo themselves.

set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: cleanup-cache.sh [--dry-run] [--yes] [--keep N] [--days N] [--only a,b] [--skip a,b]

  --dry-run      Show what each step would remove, change nothing
  --yes          Do not ask for confirmation in any step
  --keep N       Package versions to keep in the pacman cache (default: 2)
  --days N       Age limit for journal and /tmp cleanup (default: 7)
  --only LIST    Run only these steps (pacman,paru,flatpak,journal,tmp)
  --skip LIST    Skip these steps
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi

RAW_BASE="https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

COMMON=()
KEEP=2
DAYS=7
ONLY=""
SKIP=""
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run|-n) COMMON+=(--dry-run) ;;
        --yes|-y) COMMON+=(--yes) ;;
        --keep) KEEP="${2:-}"; shift ;;
        --days) DAYS="${2:-}"; shift ;;
        --only) ONLY="${2:-}"; shift ;;
        --skip) SKIP="${2:-}"; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done

# Inside a clone, use the sibling scripts; otherwise download them from GitHub.
if [ -n "${ASP_STEP_DIR:-}" ]; then
    STEP_DIR="$ASP_STEP_DIR"
elif [ -f "$SCRIPT_DIR/../MAINTENANCE_SCRIPTS.md" ]; then
    STEP_DIR="$SCRIPT_DIR"
else
    STEP_DIR="$(mktemp -d)"
    chmod 755 "$STEP_DIR"
    trap 'rm -rf "$STEP_DIR"' EXIT
fi

wanted() {
    local name="$1"
    if [ -n "$ONLY" ] && [[ ",$ONLY," != *",$name,"* ]]; then return 1; fi
    [[ ",$SKIP," != *",$name,"* ]]
}

run_step() {
    local file="$1"; shift
    if [ ! -f "$STEP_DIR/$file" ]; then
        curl -fsSL "$RAW_BASE/$file" -o "$STEP_DIR/$file" || {
            echo -e "${RED}Could not download $file${NC}"; return 0; }
        chmod 644 "$STEP_DIR/$file"
    fi
    echo ""
    bash "$STEP_DIR/$file" "$@" || echo -e "${YELLOW}$file did not finish (exit $?); continuing${NC}"
}

echo -e "${BLUE}=== Cache Cleanup ===${NC}"
wanted pacman  && run_step clean-pacman-cache.sh --keep "$KEEP" ${COMMON[@]+"${COMMON[@]}"}
wanted paru    && run_step clean-paru-cache.sh ${COMMON[@]+"${COMMON[@]}"}
wanted flatpak && run_step clean-flatpak.sh ${COMMON[@]+"${COMMON[@]}"}
wanted journal && run_step clean-journal.sh --days "$DAYS" ${COMMON[@]+"${COMMON[@]}"}
wanted tmp     && run_step clean-tmp.sh --days "$DAYS" ${COMMON[@]+"${COMMON[@]}"}

echo ""
echo -e "${BLUE}=== Cache Cleanup Complete ===${NC}"
