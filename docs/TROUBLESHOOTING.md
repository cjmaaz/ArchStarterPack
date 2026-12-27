# Troubleshooting Guide

**Last Updated:** December 2025

This guide covers common issues encountered when using ArchStarterPack configurations and their solutions.

---

## Table of Contents

- [Boot Issues](#boot-issues)
- [Display Issues](#display-issues)
- [Power Management Issues](#power-management-issues)
- [NVIDIA/Graphics Issues](#nvidiagraphics-issues)
- [LogiOps/Mouse Issues](#logiopsmouse-issues)
- [Node.js/NVM Issues](#nodejsnvm-issues)
- [General System Issues](#general-system-issues)
- [Pi-hole/DNS Issues](#pi-holedns-issues)
- [Recovery Procedures](#recovery-procedures)
- [Brother Printer/Scanner Issues](#brother-printerscanner-issues)

---

## Boot Issues

### System Won't Boot After GRUB Changes

**Symptoms:** Black screen, kernel panic, or system hangs during boot

**Causes:**

- Incorrect kernel parameters
- Missing initramfs modules
- Conflicting driver settings

**Solutions:**

**Quick Fix (Boot once):**

1. At GRUB menu, press `e` to edit
2. Find line starting with `linux` or `linuxefi`
3. Remove recently added parameters (especially `video=`, `i915.disable_display`). Keep `nvidia_drm.modeset=1` if you use a Wayland session (KDE Plasma 6 needs it).
4. Press `Ctrl+X` to boot

**Permanent Fix:**

```bash
# List available GRUB backups (created as grub.backup.YYYYMMDD)
ls /etc/default/grub.backup.*

# Restore the specific dated backup you want
sudo cp /etc/default/grub.backup.20251201 /etc/default/grub

# Regenerate GRUB config
sudo grub-mkconfig -o /boot/grub/grub.cfg

# Reboot
sudo reboot
```

---

### GRUB Menu Doesn't Appear

**Symptoms:** System boots directly without showing GRUB menu

**Solution:**

```bash
# Edit GRUB config
sudo nano /etc/default/grub

# Set timeout higher
GRUB_TIMEOUT=5

# Change timeout style
GRUB_TIMEOUT_STYLE=menu

# Regenerate
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

**Emergency:** Hold `Shift` or press `ESC` repeatedly during boot to show GRUB.

---

### Kernel Panic on Boot

**Symptoms:** System shows kernel panic message

**Common Causes:**

1. Missing kernel modules in initramfs
2. Wrong root filesystem parameter
3. Corrupted initramfs

**Solution:**

```bash
# Boot from live USB

# Identify root (btrfs) and EFI (vfat) partitions
lsblk -f

# Mount root filesystem (BTRFS: mount the @ subvolume, not the top level)
sudo mount -o subvol=@ /dev/nvme0n1pX /mnt   # or /dev/sdXY on SATA

# Mount the EFI system partition (check /mnt/etc/fstab for the mount point: /boot or /boot/efi)
sudo mount /dev/nvme0n1pY /mnt/boot/efi

# Arch-chroot into system
sudo arch-chroot /mnt

# Rebuild initramfs
mkinitcpio -P

# Check GRUB config
nano /etc/default/grub

# Regenerate GRUB
grub-mkconfig -o /boot/grub/grub.cfg

# Exit and reboot
exit
reboot
```

---

## Display Issues

### Black Screen After Applying NVIDIA Configuration

**Symptoms:** Screen goes black after login or during boot

**Causes:**

- `nvidia_drm.modeset=1` conflicts
- Missing NVIDIA modules in initramfs
- Display manager issues

**Solution 1 - Check KMS (do not remove it on Wayland):**

`nvidia_drm.modeset=1` is required for Wayland sessions (KDE Plasma 6 Wayland) and is enabled by default since driver 560. Removing it breaks Wayland, so don't use that as a troubleshooting step on Wayland.

```bash
# Verify KMS is active (should print Y)
sudo cat /sys/module/nvidia_drm/parameters/modeset
```

Only when debugging an X11-only session may you temporarily remove `nvidia_drm.modeset=1` (or set `nvidia_drm.modeset=0`) from `GRUB_CMDLINE_LINUX_DEFAULT` and run `sudo grub-mkconfig -o /boot/grub/grub.cfg`.

**Solution 2 - Rebuild initramfs:**

```bash
# Check if NVIDIA modules are loaded early
cat /etc/mkinitcpio.conf.d/nvidia.conf

# Should contain:
# MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)

# Rebuild
sudo mkinitcpio -P
sudo reboot
```

---

### Internal Display Not Working (After Deprecated Config)

**Symptoms:** Laptop screen is blank, only external monitor works

**Cause:** Applied `video=eDP-1:d` parameter

**Solution:**

```bash
# Edit GRUB
sudo nano /etc/default/grub

# Remove video=eDP-1:d from GRUB_CMDLINE_LINUX_DEFAULT

# Remove Xorg config
sudo rm /etc/X11/xorg.conf.d/20-disable-edp.conf

# Remove i915 display disable
sudo rm /etc/modprobe.d/i915-disable-display.conf

# Rebuild and regenerate
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo reboot
```

---

### Screen Tearing (X11 only)

**Symptoms:** Horizontal lines/tearing during video or scrolling

> **Note:** The fixes below apply to X11 sessions only. On KDE Plasma Wayland, KWin handles vsync itself; picom and Xorg config files have no effect there.

**Solution for Intel:**

```bash
# Create compositor config
mkdir -p ~/.config
nano ~/.config/picom.conf

# Add:
backend = "glx";
vsync = true;
```

**Solution for NVIDIA:**

```bash
# Create Xorg config
sudo nano /etc/X11/xorg.conf.d/20-nvidia.conf

# Add:
Section "Device"
    Identifier "NVIDIA Card"
    Driver "nvidia"
    Option "NoFlip" "false"
    Option "TripleBuffer" "true"
EndSection

Section "Screen"
    Identifier "NVIDIA Screen"
    Option "MetaModes" "nvidia-auto-select +0+0 { ForceFullCompositionPipeline = On }"
EndSection
```

---

## Power Management Issues

### TLP and power-profiles-daemon Conflict

**Symptoms:** Warning about conflicting services, unpredictable power behavior

**Cause:** Both services try to control power management

**Solution:**

```bash
# Check what's running
systemctl status tlp
systemctl status power-profiles-daemon

# Disable power-profiles-daemon (recommended)
sudo systemctl disable --now power-profiles-daemon
sudo systemctl enable --now tlp

# OR disable TLP (if you prefer power-profiles-daemon)
sudo systemctl disable --now tlp
sudo systemctl enable --now power-profiles-daemon
```

---

### Battery Not Charging Past Threshold

**Symptoms:** Battery stops charging at 75% or 90%

**Cause:** Battery care threshold configured in TLP

**This is normal!** The configuration limits charge to extend battery lifespan.

**To change thresholds:**

```bash
sudo nano /etc/tlp.d/01-custom.conf

# Modify (ASUS/asus_wmi supports only the stop threshold;
# START_CHARGE_THRESH_BAT0 is ignored):
STOP_CHARGE_THRESH_BAT0=90   # Stop charging at 90%

# Set to 100 to disable
STOP_CHARGE_THRESH_BAT0=100

# Restart TLP
sudo tlp start
```

> **Other systems:** ThinkPads, Dell, Huawei and LG laptops also honour `START_CHARGE_THRESH_BAT0` (e.g. `75`), and the battery may be `BAT1`. Run `sudo tlp-stat -b` to see what your laptop supports.

---

### CPU Not Reaching Max Frequency

**Symptoms:** CPU stuck at low frequencies even under load

**Check current governor:**

```bash
cpupower frequency-info
```

**Fix:**

```bash
# On AC power, set performance
sudo cpupower frequency-set -g performance

# Verify
cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor

# Check if turbo is enabled
cat /sys/devices/system/cpu/intel_pstate/no_turbo
# Should be 0 (turbo enabled)

# Enable turbo if disabled
echo 0 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo
```

---

### System Overheating

**Symptoms:** High temperatures, thermal throttling

**Check temperatures:**

```bash
sensors
watch -n1 sensors
```

**Solutions:**

1. **Verify thermald is running:**

   ```bash
   systemctl status thermald
   sudo systemctl enable --now thermald
   ```

2. **Clean dust from vents** (physical maintenance)

3. **Repaste thermal compound** (if old laptop)

4. **Limit max CPU frequency:**

   ```bash
   # Temporary
   sudo cpupower frequency-set --max 3.0GHz

   # Permanent - add to /etc/tlp.d/01-custom.conf:
   CPU_MAX_PERF_ON_AC=80
   CPU_MAX_PERF_ON_BAT=50
   ```

---

## NVIDIA/Graphics Issues

### NVIDIA Driver Not Loading

**Symptoms:** `nvidia-smi` shows error, no NVIDIA modules loaded

**Check:**

```bash
lsmod | grep nvidia
dmesg | grep -i nvidia
```

**Solution:**

```bash
# Reinstall NVIDIA driver (MX130 is Maxwell: needs the legacy 580xx branch;
# NVIDIA 590+ dropped Maxwell/Pascal, and nvidia-open does not support it)
sudo pacman -S nvidia-580xx-dkms nvidia-580xx-utils lib32-nvidia-580xx-utils

# Install headers for every installed CachyOS kernel
sudo pacman -S linux-cachyos-bore-headers linux-cachyos-lts-headers

# Rebuild initramfs
sudo mkinitcpio -P

# Reboot
sudo reboot
```

> **Other systems:** Turing (GTX 16xx / RTX 20xx) and newer use `nvidia-open-dkms nvidia-utils lib32-nvidia-utils`; on CachyOS `sudo chwd -a` picks the right branch. Install `<kernel>-headers` for the kernels you actually run (`pacman -Q | grep -E "^linux"`), e.g. `linux-cachyos-headers` or `linux-headers`.

---

### Poor GPU Performance

**Symptoms:** Low FPS, sluggish graphics

**Check GPU is being used:**

```bash
nvidia-smi
glxinfo | grep "OpenGL vendor"
```

**Solution:**

```bash
# Run app with NVIDIA (Optimus PRIME render offload)
prime-run your-application

# Optional: persistence mode (keeps driver state loaded; survives reboot via the service)
# Note: this keeps the dGPU awake and costs battery
sudo systemctl enable --now nvidia-persistenced
```

Don't set `__GLX_VENDOR_LIBRARY_NAME=nvidia` in `/etc/environment`: it forces every app onto NVIDIA and breaks Optimus. Use `prime-run` per app instead. See [GPU & Gaming Cheatsheet](../cachy_os_config/GPU_GAMING_CHEATSHEET.md). To find apps sitting on the dGPU (e.g. `steamwebhelper`), see [QOL Tips → GPU Usage](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md#3-gpu-usage--hybrid-graphics).

---

## LogiOps/Mouse Issues

### logid Service Fails to Start

**Symptoms:** `systemctl status logid` shows failed

**Check logs:**

```bash
journalctl -u logid -b
```

**Common causes:**

1. **Config syntax error:**

   ```bash
   # Test configuration
   sudo logid -t
   ```

   Fix any syntax errors in `/etc/logid.cfg`

2. **Mouse not detected:**

   ```bash
   # Run in debug mode
   sudo systemctl stop logid
   sudo logid -v
   ```

   Ensure mouse is powered on and connected

3. **Missing dependencies:**
   ```bash
   # Reinstall
   cd ~/logiops/build
   sudo make uninstall
   sudo make install
   ```

---

### Buttons Not Working as Configured

**Symptoms:** Button presses don't do what config specifies

**Debug:**

```bash
# Stop service
sudo systemctl stop logid

# Run in verbose mode
sudo logid -v

# Press buttons and observe CID codes in output
```

**Solution:**

- Update CID codes in `/etc/logid.cfg` to match observed values
- Verify button syntax in config
- Check that keyboard shortcuts exist in your DE

---

### Gestures Not Working

**Symptoms:** Swipes don't trigger actions

**Check:**

1. **KDE shortcuts exist:**
   System Settings → Shortcuts → Global Shortcuts

2. **Gesture button CID is correct:**

   ```bash
   sudo logid -v
   # Press gesture button and note CID
   ```

3. **Mode is correct:**
   Gestures need `mode = "OnRelease"` typically

**Example fix:**

```bash
sudo nano /etc/logid.cfg

# Verify gesture section has correct structure:
{
    cid = 0xc3;  # Your gesture button CID
    action = {
        type = "Gestures";
        gestures = (
            {
                direction = "Left";
                mode = "OnRelease";
                action = { ... };
            }
        );
    };
}

# Restart
sudo systemctl restart logid
```

---

## Node.js/NVM Issues

### `node` Command Not Found

**Symptoms:** After Fish setup, `node` isn't recognized

**Solution:**

```bash
# Load NVM manually
nvm-load

# Check
node -v
which node

# If still not working, set default version
bash -ic 'source /usr/share/nvm/init-nvm.sh && nvm install --lts && nvm alias default lts/*'

# Reload Fish
exec fish
```

---

### VSCode Terminal Shows NVM Errors

**Symptoms:** VSCode integrated terminal shows `csource` or `bass` errors

**Solution:**

```bash
# Check for conflicting config
cat ~/.config/fish/config.fish

# Remove any csource or bass references

# Ensure only our minimal config exists
cat ~/.config/fish/functions/nvm.fish

# Reload VSCode
# Command Palette → Reload Window
```

---

### NVM Version Doesn't Switch

**Symptoms:** `nvm use 16` runs but `node -v` shows different version

**Solution:**

```bash
# Our wrapper syncs environment - should work
# If not, re-sync PATH in the current shell (exec fish would revert to the default version)
nvm use 16
nvm-load
node -v

# See ../node_started/nvm-fish-readme.md

# Verify PATH
echo $PATH | tr ':' '\n' | grep nvm
```

---

## General System Issues

### Slow Boot Time

**Check boot time:**

```bash
systemd-analyze
systemd-analyze blame
```

**Common slow services:**

- NetworkManager-wait-online.service (can disable)
- plymouth (can disable if no splash needed)

**Disable unwanted services:**

```bash
sudo systemctl disable NetworkManager-wait-online.service
```

---

### High CPU Usage

**Check what's using CPU:**

```bash
top
htop  # If installed
```

**Common causes:**

- Runaway process
- Background indexing (baloo on KDE)
- System updates

**Solution:**

```bash
# Disable KDE indexing (Plasma 6; use balooctl on Plasma 5)
balooctl6 disable

# Kill problematic process
kill <PID>
```

Gentler Baloo options and other background-load fixes: [QOL Tips → KDE Plasma Desktop](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md#9-kde-plasma-desktop).

---

## Pi-hole/DNS Issues

### Ads not blocked / clients bypassing Pi-hole

**Checklist (in order):**

1. Router DHCP Primary DNS = Pi-hole IP; Secondary DNS empty/`0.0.0.0`.
2. Router DoH/DoT/Secure DNS = OFF.
3. Clients renewed lease (toggle Wi-Fi or reboot).
4. Pi-hole receiving queries (Dashboard increments).
5. If still leaking: block outbound DNS (53/853) to anything except Pi-hole. See [`pi-hole/docs/hardcoded-dns.md`](../pi-hole/docs/hardcoded-dns.md).

---

### SSH host key warning after reflashing Pi-hole

**Symptom:**

```
WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED
```

**Fix:**

```bash
ssh-keygen -R <pi-hole-ip>
```

Reconnect and accept the new host key.

---

### Pi-hole down = no internet

This is expected when DNS is centralized (good sign that Pi-hole is authoritative). Fix Pi-hole instead of adding fallback DNS in DHCP. Keep a DHCP reservation for Pi-hole so its IP does not change.

---

### IPv6 clients bypass Pi-hole

**Causes:** Router advertises public IPv6 DNS or Pi-hole lacks IPv6 address.
**Fix:**

1. Give Pi-hole a stable IPv6 address (reservation/static).
2. Set router RDNSS/DHCPv6 DNS to Pi-hole IPv6 only.
3. Retest: `dig AAAA example.com @<pi-hole-ipv6>`.
   See [`pi-hole/docs/ipv6.md`](../pi-hole/docs/ipv6.md) for details.

---

## Recovery Procedures

### Full System Restore from Backups

```bash
# Restore all backed-up configs (use the explicit dated GRUB backup)
ls /etc/default/grub.backup.*
sudo cp /etc/default/grub.backup.20251201 /etc/default/grub
sudo rm -rf /etc/modprobe.d
sudo cp -r /etc/modprobe.d.backup.* /etc/modprobe.d
sudo cp /etc/mkinitcpio.conf.backup.* /etc/mkinitcpio.conf

# Rebuild everything
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg

# Restore TLP (if modified)
[ -f /etc/tlp.conf.backup.* ] && sudo cp /etc/tlp.conf.backup.* /etc/tlp.conf
sudo rm /etc/tlp.d/01-custom.conf

# Restart services
sudo systemctl restart tlp thermald

# Reboot
sudo reboot
```

---

### Boot from Live USB and Repair

1. **Boot from Arch/CachyOS live USB**

2. **Mount your system:**

   ```bash
   # Find your root (btrfs) and EFI (vfat) partitions
   lsblk -f

   # Mount the BTRFS @ subvolume (nvme0n1pX on NVMe, sdXY on SATA)
   sudo mount -o subvol=@ /dev/nvme0n1pX /mnt

   # Mount EFI (if UEFI; check /mnt/etc/fstab for /boot vs /boot/efi)
   sudo mount /dev/nvme0n1pY /mnt/boot/efi
   ```

3. **Chroot into system:**

   ```bash
   sudo arch-chroot /mnt
   ```

4. **Fix configurations** (restore backups, edit files)

5. **Rebuild:**

   ```bash
   mkinitcpio -P
   grub-mkconfig -o /boot/grub/grub.cfg
   ```

6. **Exit and reboot:**
   ```bash
   exit
   reboot
   ```

---

### Create Emergency Backup Script

Save this as `emergency-backup.sh`:

```bash
#!/bin/bash
BACKUP_DIR="$HOME/archstarterpack-emergency-backup"
mkdir -p "$BACKUP_DIR"

sudo cp /etc/default/grub "$BACKUP_DIR/"
sudo cp -r /etc/modprobe.d "$BACKUP_DIR/"
sudo cp /etc/mkinitcpio.conf "$BACKUP_DIR/"
sudo cp -r /etc/X11/xorg.conf.d "$BACKUP_DIR/" 2>/dev/null
sudo cp /etc/tlp.conf "$BACKUP_DIR/" 2>/dev/null
cp -r ~/.config/fish "$BACKUP_DIR/" 2>/dev/null

echo "Backup created in $BACKUP_DIR"
ls -lh "$BACKUP_DIR/"
```

---

## Brother Printer/Scanner Issues

### Printer Not Detected on Network

**Symptoms:** `lpinfo -v` doesn't show printer

**Check Avahi:**

```bash
systemctl status avahi-daemon
ping BRWXXXX.local
```

**Solution:**

```bash
# Restart Avahi
sudo systemctl restart avahi-daemon

# Or use direct IP instead of .local
sudo lpadmin -p BrotherDCP -E -v "ipp://192.168.1.XXX/ipp" -m everywhere
```

---

### Scanner Not Working

**Symptoms:** `scanimage -L` shows no devices

**Solution:**

```bash
# Re-register scanner
brsaneconfig5 -d
brsaneconfig5 -a name="BrotherDCP" model=DCPT820DW ip=<PRINTER-IP>

# Restart CUPS
sudo systemctl restart cups

# Check again
scanimage -L
```

---

### Print Job Stuck in Queue

**Symptoms:** Jobs show as "processing" but don't print

**Solution:**

```bash
# Cancel all jobs
cancel -a

# Restart CUPS
sudo systemctl restart cups

# Check printer status
lpstat -p
```

---

### digiKam Issues

**digiKam won't start:**

```bash
# Reset configuration
mv ~/.config/digikamrc ~/.config/digikamrc.backup
digikam
```

**Database corruption:**

```bash
# Rebuild thumbnails database
digikam --rebuild-thumbnails
```

**Import issues:**

- Check file permissions on photo directories
- Ensure sufficient disk space
- Try smaller batch imports

---

## Getting More Help

If your issue isn't covered here:

1. **Run diagnostics (shows commands and output):**

   Copy-paste in bash, zsh or fish (no clone needed):

   ```bash
   # Full system diagnostics (redacts IPs, MACs, hostnames, serials)
   curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/diagnostics.sh -o /tmp/diagnostics.sh && bash /tmp/diagnostics.sh --redact

   # DRM/display, power management, USB (creates a folder with several files)
   curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/drm-power-diagnostics.sh -o /tmp/drm-power-diagnostics.sh && bash /tmp/drm-power-diagnostics.sh --redact
   ```

   **Use `--redact` flag to automatically mask personal information before sharing.**

2. **Check logs:**

   ```bash
   journalctl -b -p 3  # Boot errors
   dmesg | grep -i error  # Kernel errors
   ```

3. **Search existing issues:**
   [GitHub Issues](https://github.com/cjmaaz/ArchStarterPack/issues)

4. **Open a new issue** with:

   - Problem description
   - Steps to reproduce
   - Diagnostic output
   - System info from the [prerequisites check](../SCRIPTS.md#prerequisites-check--check-prerequisitessh)

5. **Community resources:**
   - [Arch Forums](https://bbs.archlinux.org/)
   - [Arch Wiki](https://wiki.archlinux.org/)
   - [CachyOS Discord](https://discord.gg/cachyos)

---

**Remember:** Most issues are reversible. Keep backups, stay calm, and work through solutions methodically.
