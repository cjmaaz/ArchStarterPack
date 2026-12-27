#!/usr/bin/env bash

# System Update
# Updates official packages (pacman), AUR packages (paru) and Flatpak apps.
# Changes: installs package updates. pacman and paru show the update list and ask first.
# Run as your normal user: pacman is called through sudo, paru and Flatpak run as you.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    cat <<EOF
Usage: update-system.sh [--no-aur] [--no-flatpak] [--dry-run]

  --no-aur       Skip AUR updates (paru)
  --no-flatpak   Skip Flatpak updates
  --dry-run      Only list available updates
  --yes          Accepted for consistency; pacman/paru still ask before upgrading
EOF
}

if [ ! -f "$0" ]; then
    echo -e "${RED}Download the script to a file first, then run it with bash (see SCRIPTS.md).${NC}"
    exit 1
fi

DO_AUR=true
DO_FLATPAK=true
DRY_RUN=false
while [ $# -gt 0 ]; do
    case "$1" in
        --no-aur) DO_AUR=false ;;
        --no-flatpak) DO_FLATPAK=false ;;
        --dry-run|-n) DRY_RUN=true ;;
        --yes|-y) ;;
        -h|--help) usage; exit 0 ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage; exit 2 ;;
    esac
    shift
done

# Run privileged commands via sudo when started as a user, and user commands
# (paru refuses to run as root) via sudo -u when started with sudo.
as_root() { if [ "$EUID" -eq 0 ]; then "$@"; else sudo "$@"; fi; }
REAL_USER="${SUDO_USER:-$(id -un)}"
as_user() {
    if [ "$EUID" -ne 0 ]; then "$@"
    elif [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then sudo -u "$SUDO_USER" "$@"
    else return 99
    fi
}

echo -e "${BLUE}=== System Update ===${NC}"

if [ "$DRY_RUN" = true ]; then
    echo -e "${GREEN}Official repo updates:${NC}"
    if command -v checkupdates >/dev/null 2>&1; then
        rc=0
        checkupdates || rc=$?
        case "$rc" in
            0) ;;
            2) echo "  No updates available" ;;
            *) echo -e "${YELLOW}  checkupdates failed (exit $rc); it needs 'fakeroot' (sudo pacman -S base-devel) and reachable mirrors${NC}" ;;
        esac
    else
        echo "  Install pacman-contrib for 'checkupdates' (safe update check without -Sy)"
    fi
    if [ "$DO_AUR" = true ] && command -v paru >/dev/null 2>&1; then
        echo -e "${GREEN}AUR updates:${NC}"
        as_user paru -Qua || true
    fi
    if [ "$DO_FLATPAK" = true ] && command -v flatpak >/dev/null 2>&1; then
        echo -e "${GREEN}Flatpak updates:${NC}"
        flatpak remote-ls --updates 2>/dev/null || true
    fi
    echo -e "${YELLOW}DRY-RUN: nothing updated${NC}"
    exit 0
fi

if ! { : </dev/tty; } 2>/dev/null; then
    echo -e "${YELLOW}No terminal attached (timer/cron): skipping updates. Arch updates should be reviewed interactively.${NC}"
    exit 0
fi

if command -v paru >/dev/null 2>&1; then
    echo -e "${YELLOW}Tip: read Arch news before big updates with 'paru -Pw'${NC}"
fi

echo -e "${GREEN}[1/3] Official packages (pacman -Syu)${NC}"
if ! as_root pacman -Syu; then
    echo -e "${RED}pacman -Syu failed or was cancelled; fix that before updating AUR packages.${NC}"
    exit 1
fi

echo -e "${GREEN}[2/3] AUR packages (paru -Sua)${NC}"
if [ "$DO_AUR" = false ]; then
    echo "  Skipped (--no-aur)"
elif ! command -v paru >/dev/null 2>&1; then
    echo "  paru not installed, skipping"
else
    as_user paru -Sua || {
        rc=$?
        if [ "$rc" -eq 99 ]; then
            echo -e "${YELLOW}  Skipped: paru cannot run as root. Run this script as ${REAL_USER} instead.${NC}"
        else
            echo -e "${YELLOW}  AUR update failed or was cancelled${NC}"
        fi
    }
fi

echo -e "${GREEN}[3/3] Flatpak apps${NC}"
if [ "$DO_FLATPAK" = false ]; then
    echo "  Skipped (--no-flatpak)"
elif ! command -v flatpak >/dev/null 2>&1; then
    echo "  Flatpak not installed, skipping"
else
    flatpak update || echo -e "${YELLOW}  Flatpak update failed or was cancelled${NC}"
fi

echo -e "${GREEN}✓ Update finished.${NC} Merge any new config files with 'sudo pacdiff'."
