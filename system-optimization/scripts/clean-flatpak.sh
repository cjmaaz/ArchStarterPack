#!/usr/bin/env bash

# Flatpak Cleanup
# Removes Flatpak runtimes and extensions that no installed app uses.
# Changes: uninstalls unused runtimes only (apps and their data are untouched).
# Runs as your normal user; Flatpak asks for a password for system-wide runtimes.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: clean-flatpak.sh [--dry-run] [--yes]

  --dry-run   Only show installed runtimes and disk usage
  --yes       Do not ask for confirmation
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi
if [ "$EUID" -eq 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
    exec sudo -u "$SUDO_USER" bash "$0" "$@"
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

echo -e "${BLUE}=== Flatpak Cleanup ===${NC}"

if ! command -v flatpak >/dev/null 2>&1; then
    echo "  Flatpak is not installed. Nothing to do."
    exit 0
fi

echo "  System installs: $(du -sh /var/lib/flatpak 2>/dev/null | cut -f1 || echo N/A)"
echo "  User installs:   $(du -sh "$HOME/.local/share/flatpak" 2>/dev/null | cut -f1 || echo N/A)"
echo "  Installed runtimes: $(flatpak list --runtime --columns=application 2>/dev/null | wc -l)"
echo ""

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY-RUN: would run 'flatpak uninstall --unused' (it lists the runtimes before removing them)${NC}"
    exit 0
fi

if [ "$ASSUME_YES" = true ]; then
    flatpak uninstall --unused -y --noninteractive
else
    # Flatpak shows the list of unused runtimes and asks before removing anything
    flatpak uninstall --unused
fi
echo -e "${GREEN}✓ Flatpak cleanup finished${NC}"
