#!/usr/bin/env bash

# ============================================
# ArchStarterPack Prerequisites Checker
# ============================================
# Last Updated: December 2026
# Purpose: Validate system compatibility before applying configurations

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Inside a clone only modules present on disk are checked; a downloaded copy checks all of them.
STANDALONE=false
[ -d "$SCRIPT_DIR/cachy_os_config" ] || STANDALONE=true
has_module() { [ "$STANDALONE" = true ] || [ -d "$SCRIPT_DIR/$1" ]; }

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASS=0
WARN=0
FAIL=0

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  ArchStarterPack Prerequisites Checker${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Function to check and report
check_pass() {
    echo -e "${GREEN}✓${NC} $1"
    PASS=$((PASS + 1))
}

check_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    WARN=$((WARN + 1))
}

check_fail() {
    echo -e "${RED}✗${NC} $1"
    FAIL=$((FAIL + 1))
}

# Check 1: Operating System
echo -e "\n${BLUE}[1] Checking Operating System...${NC}"
if [ -f /etc/os-release ]; then
    . /etc/os-release
    if [[ "$ID" == "arch" ]] || [[ "$ID_LIKE" == *"arch"* ]]; then
        check_pass "Running Arch-based distribution: $NAME"
    else
        check_warn "Not running Arch-based distribution: $NAME (some configurations may need adaptation)"
    fi
else
    check_fail "Cannot determine OS distribution"
fi

# Check 2: Package Manager
echo -e "\n${BLUE}[2] Checking Package Manager...${NC}"
if command -v pacman &> /dev/null; then
    check_pass "pacman package manager found"
else
    check_fail "pacman not found - this project is designed for Arch-based systems"
fi

# Check 3: Shell Environment
echo -e "\n${BLUE}[3] Checking Shell Environment...${NC}"
if command -v bash &> /dev/null; then
    check_pass "bash shell available"
fi
if command -v fish &> /dev/null; then
    check_pass "fish shell available (required for Node.js setup module)"
else
    check_warn "fish shell not found (install if using Node.js setup: sudo pacman -S fish)"
fi

# Check 4: Root/Sudo Access
echo -e "\n${BLUE}[4] Checking Privileges...${NC}"
if sudo -n true 2>/dev/null; then
    check_pass "Passwordless sudo configured"
elif sudo -v &>/dev/null; then
    check_pass "sudo access available"
else
    check_fail "sudo access required for system configuration"
fi

# Check 5: Essential Tools
echo -e "\n${BLUE}[5] Checking Essential Tools...${NC}"
essential_tools=("git" "systemctl" "grep" "sed")
for tool in "${essential_tools[@]}"; do
    if command -v "$tool" &> /dev/null; then
        check_pass "$tool found"
    else
        check_fail "$tool not found"
    fi
done
editor_found=""
for editor in nano micro vim nvim; do
    if command -v "$editor" &> /dev/null; then
        editor_found="$editor"
        break
    fi
done
if [ -n "$editor_found" ]; then
    check_pass "terminal editor found ($editor_found)"
else
    check_warn "no terminal editor found (guides use nano: sudo pacman -S nano)"
fi

# Check 6: Hardware Detection Tools
echo -e "\n${BLUE}[6] Checking Hardware Detection Tools...${NC}"
hw_tools=("lspci" "lsusb" "lsmod" "sensors" "dmidecode")
for tool in "${hw_tools[@]}"; do
    if command -v "$tool" &> /dev/null; then
        check_pass "$tool available"
    else
        check_warn "$tool not installed (recommended: install pciutils, usbutils, lm_sensors, dmidecode)"
    fi
done

# Check 7: Module-Specific Prerequisites
echo -e "\n${BLUE}[7] Checking Module-Specific Prerequisites...${NC}"

# CachyOS Module
if has_module cachy_os_config; then
    echo -e "${BLUE}  CachyOS Configuration Module:${NC}"
    cachy_tools=("thermald" "cpupower" "nvidia-smi" "prime-run")
    for tool in "${cachy_tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool installed"
        else
            check_warn "  $tool not installed (install before applying CachyOS configs)"
        fi
    done
    tlp_active=false
    ppd_active=false
    systemctl is-enabled --quiet tlp 2>/dev/null && tlp_active=true
    systemctl is-active --quiet power-profiles-daemon 2>/dev/null && ppd_active=true
    if [ "$tlp_active" = true ] && [ "$ppd_active" = true ]; then
        check_warn "  Both TLP and power-profiles-daemon are running (they conflict; keep one)"
    elif [ "$tlp_active" = true ]; then
        check_pass "  Power manager: TLP (matches asus_x_507_uf_readme.md)"
    elif [ "$ppd_active" = true ]; then
        check_pass "  Power manager: power-profiles-daemon (CachyOS default; TLP guide optional)"
    else
        check_warn "  No power manager active (install tlp or power-profiles-daemon)"
    fi
fi

# LogiOps Module
if has_module logiops; then
    echo -e "${BLUE}  LogiOps Module:${NC}"
    logiops_tools=("cmake" "make" "gcc" "g++")
    for tool in "${logiops_tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (required for building LogiOps: sudo pacman -S base-devel cmake)"
        fi
    done
fi

# Node.js Module
if has_module node_started; then
    echo -e "${BLUE}  Node.js Setup Module:${NC}"
    if command -v fish &> /dev/null; then
        check_pass "  fish shell installed"
    else
        check_warn "  fish shell not installed (required: sudo pacman -S fish)"
    fi
    if [ -f /usr/share/nvm/init-nvm.sh ]; then
        check_pass "  nvm installed via pacman"
    else
        check_warn "  nvm not installed (install: sudo pacman -S nvm)"
    fi
fi

# Brother Printer Module
if has_module brother_dcp-t820dw; then
    echo -e "${BLUE}  Brother Printer Setup Module:${NC}"
    printer_tools=("cups" "avahi-daemon")
    for tool in "${printer_tools[@]}"; do
        if command -v "$tool" &> /dev/null || systemctl list-unit-files | grep -q "$tool"; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (install: sudo pacman -S cups avahi)"
        fi
    done
fi

# Linux Packages Module
if has_module linux-packages; then
    echo -e "${BLUE}  Linux Packages Module:${NC}"
    for tool in paru flatpak; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (sudo pacman -S $tool)"
        fi
    done
    if pacman -Q fuse2 &> /dev/null; then
        check_pass "  fuse2 installed (AppImage support)"
    else
        check_warn "  fuse2 not installed (needed by many AppImages: sudo pacman -S fuse2)"
    fi
fi

# System Optimization Module
if has_module system-optimization; then
    echo -e "${BLUE}  System Optimization Module:${NC}"
    for tool in paccache expac; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (sudo pacman -S pacman-contrib expac)"
        fi
    done
fi

# Networking & Pi-hole Modules
if has_module networking; then
    echo -e "${BLUE}  Networking Module:${NC}"
    for tool in dig ip nmcli; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (dig: sudo pacman -S bind)"
        fi
    done
fi

# Android Module
if has_module android; then
    echo -e "${BLUE}  Android Module:${NC}"
    if command -v adb &> /dev/null; then
        check_pass "  adb available"
    else
        check_warn "  adb not installed (sudo pacman -S android-tools)"
    fi
fi

# VM Module
if has_module vm; then
    echo -e "${BLUE}  Virtualization Module:${NC}"
    if grep -qE '(vmx|svm)' /proc/cpuinfo 2>/dev/null; then
        check_pass "  CPU virtualization extensions present"
    else
        check_warn "  CPU virtualization (VT-x/AMD-V) not detected (enable it in BIOS)"
    fi
    for tool in virsh qemu-system-x86_64; do
        if command -v "$tool" &> /dev/null; then
            check_pass "  $tool available"
        else
            check_warn "  $tool not installed (sudo pacman -S libvirt qemu-full)"
        fi
    done
fi

# Check 8: Hardware Compatibility (if on ASUS X507UF)
echo -e "\n${BLUE}[8] Checking Hardware Compatibility...${NC}"
if command -v dmidecode &> /dev/null; then
    system_model=$(sudo dmidecode -s system-product-name 2>/dev/null || echo "Unknown")
    if [[ "$system_model" == *"X507"* ]]; then
        check_pass "Running on ASUS X507 series - fully compatible"
    else
        check_warn "Running on: $system_model (configurations optimized for ASUS X507UF, may need adaptation)"
        echo "       Follow the 'Other systems' notes in cachy_os_config/ and replace PCI/USB IDs with your own"
    fi
else
    check_warn "Cannot detect system model (dmidecode not available)"
fi

# Check 9: Disk Space
echo -e "\n${BLUE}[9] Checking Disk Space...${NC}"
available_space=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
if [ "$available_space" -gt 5 ]; then
    check_pass "Sufficient disk space: ${available_space}GB available"
elif [ "$available_space" -gt 2 ]; then
    check_warn "Limited disk space: ${available_space}GB available"
else
    check_fail "Insufficient disk space: ${available_space}GB available (need at least 2GB)"
fi

# Check 10: Backup Tools
echo -e "\n${BLUE}[10] Checking Backup Capabilities...${NC}"
if command -v btrfs &> /dev/null && [ "$(findmnt -no FSTYPE /)" = "btrfs" ]; then
    if command -v snapper &> /dev/null || command -v timeshift &> /dev/null; then
        check_pass "BTRFS root with snapshot tool installed"
    else
        check_warn "BTRFS root without snapper/timeshift (snapshots make rollbacks easy)"
    fi
fi
if command -v cp &> /dev/null && command -v rsync &> /dev/null; then
    check_pass "Backup tools available (cp, rsync)"
elif command -v cp &> /dev/null; then
    check_pass "Basic backup tool available (cp)"
    check_warn "rsync not installed (optional, but recommended for backups)"
fi

# Summary
echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}  Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}✓ Passed:${NC} $PASS"
echo -e "${YELLOW}⚠ Warnings:${NC} $WARN"
echo -e "${RED}✗ Failed:${NC} $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}System is ready for ArchStarterPack configuration!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Review the README.md for module descriptions"
    echo "2. Choose the configuration module you want to apply"
    echo "3. Read the module's documentation thoroughly"
    echo "4. Create backups before making changes"
    echo "5. Follow the instructions step-by-step"
elif [ $FAIL -le 2 ]; then
    echo -e "${YELLOW}System has minor issues. Review failures above before proceeding.${NC}"
    echo ""
    echo "You may proceed with caution, but address the failed checks first."
else
    echo -e "${RED}System has significant issues. Address failures before proceeding.${NC}"
    echo ""
    echo "Install missing dependencies and re-run this script."
fi

if [ $WARN -gt 0 ]; then
    echo ""
    echo -e "${YELLOW}Note:${NC} Warnings indicate missing optional tools or potential compatibility issues."
    echo "Review warnings to ensure you have everything needed for your chosen modules."
fi

echo ""
echo "For detailed system diagnostics, run:"
echo "  bash cachy_os_config/diagnostics.sh"
echo ""
