# Speed Optimization Guide

**Improve boot time, optimize databases, and tune filesystem performance.**

This guide covers boot time optimization, database optimization, filesystem tuning, and performance improvements for Arch/CachyOS systems.

## What Is Speed Optimization?

### Definition

**Speed optimization** is the process of improving system performance by reducing boot times, optimizing databases, tuning filesystem settings, and improving overall responsiveness.

### Why Speed Optimization Exists

**The problem:** Systems can be slow:

- **Slow boot:** Long startup times
- **Slow databases:** Package/file databases not optimized
- **Slow filesystem:** Disk I/O not optimized
- **Slow responsiveness:** System feels sluggish

**The solution:** Speed optimization:

- **Faster boot:** Reduces startup time
- **Optimized databases:** Faster database queries
- **Tuned filesystem:** Better disk performance
- **Better responsiveness:** System feels faster

**Real-world analogy:**

- **Speed optimization = Tuning a car** (improve performance)
- **Boot time = Starting engine** (faster startup)
- **Databases = Engine components** (optimize for speed)
- **Filesystem = Transmission** (smooth operation)
- **Result = Faster, more responsive system**

### How Speed Optimization Works

**Step-by-step process:**

1. **Measure performance:** Analyze current speed
2. **Identify bottlenecks:** Find what's slow
3. **Optimize components:** Improve each area
4. **Measure improvements:** Verify speed gains
5. **Maintain optimizations:** Keep system fast

---

## Boot Time Optimization

### What Is Boot Time Optimization?

**Definition:** **Boot time optimization** is the process of reducing the time it takes for your system to start up and become usable.

**Why it matters:**

- **User experience:** Faster boot = better experience
- **Productivity:** Less waiting = more work time
- **Efficiency:** Quick startup = efficient system
- **Responsiveness:** System ready faster

**Faster boot times improve system responsiveness and user experience.**

**Real-world impact:**

- **30 second boot:** Wait 30 seconds every startup
- **15 second boot:** Wait 15 seconds (50% faster) ✅
- **Time saved:** 15 seconds per boot
- **Over year:** Saves hours of waiting time

### Analyze Boot Time

**What this does:** Measures how long your system takes to boot.

**Why it's useful:**

- **Baseline:** Know current boot time
- **Identify slow services:** Find what's slowing boot
- **Measure improvements:** See if optimizations worked
- **Troubleshooting:** Diagnose boot problems

**How it works:**

- **systemd tracks:** Systemd records boot times
- **Analyzes services:** Measures each service's boot time
- **Reports results:** Shows total and per-service times
- **Identifies bottlenecks:** Highlights slow services

```bash
# Analyze boot time
systemd-analyze

# Output example:
# Startup finished in 3.234s (kernel) + 12.456s (userspace) = 15.690s

# Detailed boot time breakdown
systemd-analyze blame

# Shows services sorted by boot time:
#   5.234s NetworkManager-wait-online.service
#   2.123s systemd-udev-settle.service
#   1.456s systemd-journald.service
```

**What each command does:**

**`systemd-analyze`:**

- **What:** Shows total boot time breakdown
- **Output:** Kernel time + userspace time = total time
- **Use:** Quick overview of boot performance

**Understanding output:**

- **`3.234s (kernel)`:** Time for kernel to initialize
- **`12.456s (userspace)`:** Time for services to start
- **`15.690s`:** Total boot time

**`systemd-analyze blame`:**

- **What:** Shows each service's boot time
- **Output:** Services sorted by boot time (slowest first)
- **Use:** Identify which services are slow

**Understanding output:**

- **`5.234s NetworkManager-wait-online.service`:** This service took 5.2 seconds
- **`2.123s systemd-udev-settle.service`:** This service took 2.1 seconds
- **Slowest first:** Services listed from slowest to fastest

**Real-world example:**

**Before optimization:**

```bash
$ systemd-analyze
Startup finished in 3.2s (kernel) + 25.4s (userspace) = 28.6s
```

- ❌ **Slow boot:** 28.6 seconds
- ❌ **Slow services:** Userspace taking 25.4 seconds

**After optimization:**

```bash
$ systemd-analyze
Startup finished in 3.2s (kernel) + 12.1s (userspace) = 15.3s
```

- ✅ **Faster boot:** 15.3 seconds (46% faster)
- ✅ **Faster services:** Userspace reduced to 12.1 seconds

### Identify Slow Services

```bash
# Services taking more than 1 second
systemd-analyze blame | grep -E '[0-9]+\.[0-9]+s' | head -10

# Services taking more than 5 seconds
systemd-analyze blame | awk '$1 ~ /^[5-9]/ || $1 ~ /^[0-9][0-9]/'

# Critical path (slowest chain)
systemd-analyze critical-chain

# Plot boot timeline (requires systemd-analyze plot)
systemd-analyze plot > boot-time.svg
```

### Disable Unnecessary Services

**List enabled services:**

```bash
# List all enabled services
systemctl list-unit-files --state=enabled

# List running services
systemctl list-units --type=service --state=running

# Check service status
systemctl status service-name
```

**Common services to disable (if not needed):**

```bash
# Bluetooth (if not using)
sudo systemctl disable bluetooth.service

# Print services (if not using printer)
sudo systemctl disable cups.service
sudo systemctl disable cups-browsed.service

# Network wait (can slow boot)
sudo systemctl disable NetworkManager-wait-online.service

# Example: Disable service
sudo systemctl disable service-name.service
sudo systemctl stop service-name.service
```

**Warning:** Only disable services you understand. Some services are required for system functionality.

### Optimize Service Timeouts (Optional)

Systemd always starts services in parallel; there is nothing to enable. What you can tune is how long systemd waits for a hung service, which mainly shortens slow shutdowns ("A stop job is running...").

**Warning:** Timeouts that are too short can kill services before they finish starting or saving data. Keep values conservative.

```bash
# Create a drop-in instead of editing /etc/systemd/system.conf
sudo mkdir -p /etc/systemd/system.conf.d
sudo nano /etc/systemd/system.conf.d/timeouts.conf

# Add:
[Manager]
DefaultTimeoutStopSec=15s

# Apply
sudo systemctl daemon-reexec
```

### Disable Unnecessary Kernel Modules

```bash
# List loaded modules
lsmod

# Blacklist unnecessary modules
sudo nano /etc/modprobe.d/blacklist.conf

# Example: Blacklist Bluetooth (if not using)
blacklist btusb
blacklist bluetooth
```

---

## Database Optimization

Optimize package and file databases for faster queries.

### Pacman Database Optimization

```bash
# Refresh package database and upgrade (never use -Sy alone: partial upgrades break systems)
sudo pacman -Syu

# Refresh file database (for pacman -F)
sudo pacman -Fy
```

**Note:** Pacman's database needs no manual optimization (`pacman-optimize` was removed in pacman 5.0).

### Locate Database Optimization

The `locate` command uses a database to find files quickly.

```bash
# Check if locate is installed
which locate

# Install plocate and enable its shipped daily update timer
sudo pacman -S plocate && sudo systemctl enable --now plocate-updatedb.timer

# Update locate database immediately
sudo updatedb
```

**On BTRFS:** Exclude snapshots so `locate` doesn't index every snapshot copy. Add `.snapshots` to `PRUNENAMES` in `/etc/updatedb.conf`:

```bash
# /etc/updatedb.conf
PRUNENAMES = ".git .hg .svn .snapshots"
```

---

## Filesystem Optimization

Optimize filesystem performance and enable TRIM for SSDs.

### TRIM for SSDs

TRIM helps maintain SSD performance by marking deleted blocks for garbage collection.

**Check if TRIM is enabled:**

```bash
# Check filesystem type
df -T /

# Check if TRIM is supported
lsblk -o NAME,DISC-MAX

# Check TRIM status
systemctl status fstrim.timer
```

**Enable TRIM:**

```bash
# Run TRIM manually
sudo fstrim -av

# Enable automatic TRIM (systemd timer)
sudo systemctl enable fstrim.timer
sudo systemctl start fstrim.timer

# Check timer status
systemctl status fstrim.timer

# List timer schedule
systemctl list-timers fstrim.timer
```

**Manual TRIM schedule:**

```bash
# Add to crontab (weekly TRIM)
sudo crontab -e

# Add:
0 0 * * 0 /usr/bin/fstrim -av
```

### Mount Options Optimization

Optimize mount options for better performance.

**Check current mount options:**

```bash
# Check mount options
mount | grep -E '^/dev'

# Check /etc/fstab
cat /etc/fstab
```

**Optimize /etc/fstab:**

For SSDs on ext4, add these options:

```bash
# Edit fstab
sudo nano /etc/fstab

# Example optimized ext4 entry:
UUID=xxxx-xxxx / ext4 defaults,noatime 0 1

# Options explained:
# - noatime: Don't update access time (faster, less writes)
# - discard: Continuous TRIM (usually better to use fstrim.timer instead)
# - relatime (kernel default): Update access time only if it is older than mtime/ctime or older than 24h
```

**BTRFS (CachyOS default):** CachyOS's installer already mounts BTRFS with `noatime` and `compress=zstd`, so there is usually nothing to add. Since kernel 6.2, BTRFS enables `discard=async` automatically on SSDs, which makes `fstrim.timer` optional/redundant. Check what is active:

```bash
# Show mount options for BTRFS mounts
findmnt -t btrfs -o TARGET,OPTIONS
```

**Warning:** Be careful editing `/etc/fstab`. Incorrect entries can prevent boot.

### I/O Scheduler Optimization

I/O scheduler controls how the kernel handles disk I/O requests.

**Check current scheduler:**

```bash
# Check scheduler for each disk
cat /sys/block/sda/queue/scheduler

# Output example:
# [mq-deadline] kyber bfq none
# (mq-deadline is active)
```

**Set I/O scheduler:**

For SSDs (recommended: `none` or `mq-deadline`):

```bash
# Set scheduler temporarily
echo mq-deadline | sudo tee /sys/block/sda/queue/scheduler

# Or for NVMe SSDs:
echo none | sudo tee /sys/block/nvme0n1/queue/scheduler
```

**Set scheduler permanently:**

**On CachyOS, check first:** `cachyos-settings` already ships `/usr/lib/udev/rules.d/60-ioschedulers.rules`. A file with the same name in `/etc/udev/rules.d/` overrides it completely, so review the shipped rules before creating your own:

```bash
cat /usr/lib/udev/rules.d/60-ioschedulers.rules
```

Create `/etc/udev/rules.d/60-ioschedulers.rules` (use `mq-deadline`, not plain `deadline`, which no longer exists on multi-queue kernels):

```bash
# For SSDs
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"

# For NVMe
ACTION=="add|change", KERNEL=="nvme[0-9]n[0-9]", ATTR{queue/scheduler}="none"

# For HDDs
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
```

**Reload udev rules:**

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

---

## CPU Governor Optimization

CPU governor controls CPU frequency scaling. See [CachyOS Configuration](../cachy_os_config/asus_x_507_uf_readme.md) for detailed power management.

**Quick CPU governor check:**

```bash
# Check current governor
cpupower frequency-info

# List available governors
cpupower frequency-info -g

# Set governor
sudo cpupower frequency-set -g performance  # Maximum performance
sudo cpupower frequency-set -g powersave    # Power saving (dynamic scaling, not "always slow")
```

**Note:** With `intel_pstate` in active mode (i5-8250U default), only `performance` and `powersave` are available; `ondemand`/`schedutil` won't work. Fine-tune the balance with the energy performance preference instead:

> **Other systems:** AMD Zen 2+ with `amd-pstate` in active mode behaves the same way, and the EPP commands below work unchanged. Older AMD (`acpi-cpufreq`) and `intel_pstate=passive` do offer `schedutil`/`ondemand`. Check your driver with `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver`.

```bash
# Show current and available preferences
cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference
cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_available_preferences

# Example: balance_performance on all cores
echo balance_performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference
```

---

## Kernel Parameters

Kernel parameters can improve performance. See [GRUB Parameters](../cachy_os_config/GRUB_PARAMETERS.md) for detailed kernel tuning.

**Common performance parameters:**

```bash
# Edit GRUB config
sudo nano /etc/default/grub

# Add to GRUB_CMDLINE_LINUX:
# - quiet: Reduce boot messages
# - splash: Show boot splash
# - zswap.enabled=0: Disable zswap when using zram (CachyOS default)
#
# Note: zswap is a compressed cache in front of a disk swap device; it is
# not zram. CachyOS uses zram and sets zswap.enabled=0 to avoid
# compressing pages twice.

# Update GRUB
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

---

## Network Optimization

Optimize network performance for faster downloads and connections.

### DNS Optimization

**Warning:** If you run the repo's [Pi-hole module](../pi-hole/README.md), switching to 1.1.1.1/8.8.8.8 bypasses Pi-hole and its ad blocking. Keep your Pi-hole as the DNS server and set upstream resolvers in Pi-hole instead.

```bash
# Check current DNS
cat /etc/resolv.conf

# Use faster DNS servers (edit NetworkManager or systemd-resolved)
# Google DNS: 8.8.8.8, 8.8.4.4
# Cloudflare DNS: 1.1.1.1, 1.0.0.1
```

**For NetworkManager:**

```bash
# Edit connection
nmcli connection edit connection-name

# Set DNS
set ipv4.dns "1.1.1.1 1.0.0.1"
save
quit
```

### TCP Optimization

```bash
# Check current TCP settings
sysctl -a | grep net.ipv4.tcp_

# Optimize TCP (add to /etc/sysctl.d/99-sysctl.conf)
sudo nano /etc/sysctl.d/99-sysctl.conf

# Add:
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr

# Apply
sudo sysctl -p /etc/sysctl.d/99-sysctl.conf
```

**Note:** BBR requires kernel 4.9+ and may need to be enabled:

```bash
# Check if BBR is available
modprobe tcp_bbr

# Enable BBR
echo 'tcp_bbr' | sudo tee -a /etc/modules-load.d/bbr.conf
```

---

## Application-Specific Optimization

### Browser Optimization

Current Firefox enables WebRender and VA-API hardware video decoding by default, so no prefs are usually needed. Check what is active instead:

```bash
# Firefox: open about:support and check the "Graphics" section
# - Compositing: WebRender
# - HARDWARE_VIDEO_DECODING: available/enabled

# To override a pref, put it in user.js in your profile directory
# (prefs.js is rewritten by Firefox and edits are lost):
# ~/.mozilla/firefox/<profile>/user.js
user_pref("media.ffmpeg.vaapi.enabled", true);
```

### File Manager Optimization

```bash
# Disable file previews (faster navigation)
# KDE Dolphin: Settings > Configure Dolphin > General > Previews
# Disable: Images, Videos, Documents
```

---

## Speed Optimization Workflow

```mermaid
flowchart TD
    Start([Optimize Speed]) --> AnalyzeBoot[Analyze Boot Time<br/>systemd-analyze blame]
    AnalyzeBoot --> DisableServices[Disable Unnecessary Services]
    DisableServices --> OptimizeDB[Optimize Databases<br/>pacman -Fy, updatedb]
    OptimizeDB --> CheckSSD{Using SSD?}
    CheckSSD -->|Yes| EnableTRIM[Enable TRIM<br/>fstrim.timer]
    CheckSSD -->|No| OptimizeMount[Optimize Mount Options]
    EnableTRIM --> OptimizeMount
    OptimizeMount --> SetScheduler[Set I/O Scheduler]
    SetScheduler --> OptimizeNetwork[Optimize Network<br/>DNS, TCP]
    OptimizeNetwork --> SetGovernor[Set CPU Governor<br/>See cachy_os_config]
    SetGovernor --> Verify[Verify Improvements<br/>systemd-analyze]
    Verify --> End([Optimized])

    style Start fill:#e1f5ff
    style AnalyzeBoot fill:#fff3cd
    style DisableServices fill:#f8d7da
    style EnableTRIM fill:#d1ecf1
    style Verify fill:#d1ecf1
    style End fill:#c8e6c9
```

---

## Step-by-Step Optimization Process

### Step 1: Analyze Current Performance

```bash
# Boot time
systemd-analyze blame > boot-analysis.txt

# Disk I/O
iostat -x 1 5

# CPU usage
top -bn1 | head -20
```

### Step 2: Optimize Boot Time

```bash
# Identify slow services
systemd-analyze blame | head -10

# Disable unnecessary services
sudo systemctl disable service-name.service

# Verify boot time improved
systemd-analyze
```

### Step 3: Optimize Databases

```bash
# Refresh pacman file database
sudo pacman -Fy

# Update locate database
sudo updatedb

# Set up automatic updates (see above)
```

### Step 4: Optimize Filesystem

```bash
# Enable TRIM (if SSD)
sudo systemctl enable fstrim.timer

# Optimize mount options (edit /etc/fstab carefully)
# Add noatime option

# Set I/O scheduler
echo mq-deadline | sudo tee /sys/block/sda/queue/scheduler
```

### Step 5: Optimize Network

```bash
# Set faster DNS
# Edit NetworkManager connection

# Optimize TCP settings
sudo sysctl -p /etc/sysctl.d/99-sysctl.conf
```

### Step 6: Verify Improvements

```bash
# Check boot time
systemd-analyze

# Test disk speed
hdparm -tT /dev/sda

# Monitor system
htop
```

---

## Troubleshooting

### "Boot time didn't improve"

**Check:**

- Are services actually disabled? `systemctl is-enabled service-name`
- Check critical path: `systemd-analyze critical-chain`
- Check for errors: `journalctl -b -p err`

**Solution:**

- Some services are required and can't be disabled
- Hardware limitations (slow disk, old CPU)
- Kernel/initramfs size

### "TRIM not working"

**Check:**

```bash
# Verify filesystem supports TRIM
lsblk -o NAME,DISC-MAX

# Check fstrim timer
systemctl status fstrim.timer
```

**Solution:**

- Ensure filesystem supports TRIM (ext4, btrfs, xfs)
- Enable discard mount option or use fstrim timer
- Check SSD supports TRIM

### "I/O scheduler not applying"

**Check:**

```bash
# Verify scheduler
cat /sys/block/sda/queue/scheduler

# Check udev rules
cat /etc/udev/rules.d/60-ioschedulers.rules
```

**Solution:**

- Reload udev rules: `sudo udevadm control --reload-rules`
- Reboot to apply udev rules
- Check disk name matches rule (sda vs nvme0n1)

---

## Best Practices

1. **Measure Before Optimizing:** Always check current performance first
2. **One Change at a Time:** Make one optimization, test, then proceed
3. **Backup Configs:** Backup `/etc/fstab`, `/etc/default/grub` before changes
4. **Monitor Performance:** Use `systemd-analyze`, `htop`, `iostat` regularly
5. **Document Changes:** Note what optimizations you applied

---

## Quick Reference

```bash
# Analyze boot time
systemd-analyze blame

# Disable service
sudo systemctl disable service-name.service

# Enable TRIM
sudo systemctl enable fstrim.timer

# Run TRIM manually
sudo fstrim -av

# Refresh pacman file database
sudo pacman -Fy

# Update locate database
sudo updatedb

# Set I/O scheduler
echo mq-deadline | sudo tee /sys/block/sda/queue/scheduler

# Check CPU governor
cpupower frequency-info
```

---

**Next Steps:**

- Optimize memory: [Memory Optimization Guide](MEMORY_OPTIMIZATION.md)
- Clean caches: [Cache Cleanup Guide](CACHE_CLEANUP.md)
- Power management: [CachyOS Configuration](../cachy_os_config/asus_x_507_uf_readme.md)
- Quick wins & QOL tweaks: [QOL & Performance Tips](QOL_AND_PERFORMANCE_TIPS.md)
