#!/bin/bash

# Package List Snapshot Script
# Saves the current system's package lists into linux-packages/package-lists/
# so they can be committed and used to rebuild the system later.

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${1:-$SCRIPT_DIR/../package-lists}"

if ! command -v pacman >/dev/null 2>&1; then
    echo -e "${RED}Error: pacman not found. Run this on the Arch/CachyOS machine.${NC}"
    exit 1
fi

mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"

echo -e "${BLUE}=== Saving package lists to ${OUT_DIR} ===${NC}\n"

# Human-readable snapshot: explicit packages not required by anything else, with versions
pacman -Qet > "$OUT_DIR/installed-packages.txt"
echo -e "${GREEN}✓${NC} installed-packages.txt   (pacman -Qet, with versions)"

# Reinstallable lists: names only, split by source
pacman -Qqen > "$OUT_DIR/pkglist-native.txt"
echo -e "${GREEN}✓${NC} pkglist-native.txt       (pacman -Qqen, official/CachyOS repos)"

pacman -Qqem > "$OUT_DIR/pkglist-foreign.txt" || true
echo -e "${GREEN}✓${NC} pkglist-foreign.txt      (pacman -Qqem, AUR/manually built)"

if command -v flatpak >/dev/null 2>&1; then
    flatpak list --app --columns=application > "$OUT_DIR/flatpak-apps.txt"
    echo -e "${GREEN}✓${NC} flatpak-apps.txt         (flatpak list --app)"
else
    echo -e "${YELLOW}-${NC} flatpak not installed, skipping flatpak-apps.txt"
fi

echo ""
echo "Counts:"
echo "  Explicit (top-level): $(wc -l < "$OUT_DIR/installed-packages.txt")"
echo "  Native explicit:      $(wc -l < "$OUT_DIR/pkglist-native.txt")"
echo "  Foreign explicit:     $(wc -l < "$OUT_DIR/pkglist-foreign.txt")"
echo ""
echo -e "${BLUE}Next:${NC} review with 'git diff -- linux-packages/package-lists' and commit."
