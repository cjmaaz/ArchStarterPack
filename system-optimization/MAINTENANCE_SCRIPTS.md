# Maintenance Scripts Guide

**Automate system maintenance with scripts and scheduled tasks.**

This guide covers using the provided maintenance scripts, scheduling automated tasks, and integrating maintenance into your workflow.

## What Are Maintenance Scripts?

### Definition

**Maintenance scripts** are automated programs that perform system maintenance tasks like checking health, cleaning caches, removing packages, and optimizing system settings.

### Why Maintenance Scripts Exist

**The problem:** Manual maintenance is:

- **Time-consuming:** Takes time to run commands
- **Easy to forget:** May forget to maintain system
- **Error-prone:** Can make mistakes
- **Inconsistent:** May not maintain regularly

**The solution:** Maintenance scripts:

- **Automate tasks:** Run maintenance automatically
- **Save time:** Faster than manual work
- **Reduce errors:** Scripts don't make mistakes
- **Ensure consistency:** Maintenance happens regularly

**Real-world analogy:**

- **Maintenance scripts = Automated cleaning** (like Roomba for your system)
- **Manual maintenance = Manual cleaning** (time-consuming, easy to skip)
- **Automation = Scheduled cleaning** (happens automatically)
- **Result = Cleaner system with less effort**

### How Maintenance Scripts Work

**Step-by-step process:**

1. **Script runs:** Executes maintenance commands
2. **Checks system:** Analyzes system state
3. **Performs tasks:** Cleans, optimizes, removes
4. **Reports results:** Shows what was done
5. **Logs activity:** Records maintenance actions

---

## Available Scripts

**What scripts provide:** Pre-built automation for common maintenance tasks.

**Why use scripts:**

- **Convenience:** No need to remember commands
- **Safety:** Built-in safety checks
- **Consistency:** Same process every time
- **Efficiency:** Faster than manual work

All scripts are located in the `scripts/` directory:

| Script                  | Purpose                  | Safety                          | Requires Root |
| ----------------------- | ------------------------ | ------------------------------- | ------------- |
| `check-optimization.sh` | System health check      | Read-only, safe                 | No            |
| `cleanup-packages.sh`   | Remove orphaned packages | Interactive, confirms           | Yes           |
| `cleanup-cache.sh`      | Clean all caches         | Shows what will be removed      | Yes           |
| `system-maintenance.sh` | Full system maintenance  | Comprehensive, includes updates | Yes           |

**Script purposes explained:**

**1. `check-optimization.sh`:**

- **What it does:** Checks system health without making changes
- **Safety:** Read-only, completely safe
- **Root needed:** No (reads system info only)
- **Use:** Monitor system, check before maintenance

**2. `cleanup-packages.sh`:**

- **What it does:** Removes orphaned packages
- **Safety:** Interactive, asks for confirmation
- **Root needed:** Yes (removes packages)
- **Use:** Clean up unused packages

**3. `cleanup-cache.sh`:**

- **What it does:** Cleans all caches (pacman, paru, flatpak, etc.)
- **Safety:** Shows what will be removed
- **Root needed:** Yes (cleans system caches)
- **Use:** Free up disk space

**4. `system-maintenance.sh`:**

- **What it does:** Full system maintenance (updates, cleanup, optimization)
- **Safety:** Comprehensive with safety checks
- **Root needed:** Yes (system-wide changes)
- **Use:** Complete system maintenance

---

## check-optimization.sh

**Purpose:** Check system health and optimization status without making changes.

### What This Script Does

**Definition:** **check-optimization.sh** is a read-only diagnostic script that analyzes your system's health and optimization status without modifying anything.

**Why it exists:**

- **Safe monitoring:** Check system without risk
- **Identify issues:** Find problems before they become serious
- **Baseline measurement:** Know current system state
- **Planning:** Understand what needs optimization

**How it works:**

- **Reads system info:** Gathers information from system
- **Analyzes data:** Processes information
- **Reports findings:** Shows system status
- **No changes:** Doesn't modify anything

**Real-world analogy:**

- **check-optimization.sh = Health checkup** (doctor checks your health)
- **System = Patient** (what's being checked)
- **Report = Health report** (shows what's found)
- **No treatment = Read-only** (just checks, doesn't fix)

### Usage

**Run from local directory:**

```bash
# Run health check
./scripts/check-optimization.sh

# Or from system-optimization directory
cd system-optimization
./scripts/check-optimization.sh
```

**What this does:**

- **`./scripts/check-optimization.sh`:** Runs script from current directory
- **Requires:** Script file in `scripts/` directory
- **Result:** System health report

**Run directly from GitHub (no download needed):**

```bash
# For Bash/Zsh
bash <(curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh)

# For Fish shell / universal method (works in any shell): download, then run
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh && bash ./check-optimization.sh
```

**What this does:**

- **Downloads script:** Fetches script from GitHub
- **Runs it:** Executes the downloaded copy
- **No clone needed:** No need to clone the whole repo
- **Always latest:** Uses latest version from GitHub

**How it works:**

1. **`curl -fsSL`:** Downloads script silently, failing on HTTP errors (`-O` saves it under its own name)
2. **`bash <(...)` or `bash ./script.sh`:** Runs script in bash
3. **Script executes:** Performs health check
4. **Shows results:** Displays system status

**Why not `curl ... | bash`:** Piping a script into `bash` makes the script's stdin the download instead of your terminal, so interactive `read` prompts break. It also runs without `sudo`, which the cleanup and maintenance scripts need. Download first (or run from the cloned repo) instead.

### What It Checks

**Why check these things:**

- **Disk usage:** Know if disk space is low
- **Memory usage:** See if memory is adequate
- **Cache sizes:** Identify large caches
- **Package status:** Find orphaned/outdated packages
- **System health:** Overall system status

**1. Disk usage (`df -h`):**

- **What:** Shows disk space usage
- **Why:** Identify low disk space
- **Use:** Know if cleanup needed

**2. Memory usage (`free -h`):**

- **What:** Shows RAM usage
- **Why:** Identify memory issues
- **Use:** Know if memory optimization needed

**3. Pacman cache size:**

- **What:** Size of pacman package cache
- **Why:** See if cache cleanup needed
- **Use:** Plan cache cleanup

**4. Paru cache size:**

- **What:** Size of AUR build cache
- **Why:** See if AUR cache cleanup needed
- **Use:** Plan AUR cache cleanup

**5. Flatpak cache size:**

- **What:** Size of Flatpak cache
- **Why:** See if Flatpak cleanup needed
- **Use:** Plan Flatpak cleanup

**6. Journal log size:**

- **What:** Size of systemd journal logs
- **Why:** See if log rotation needed
- **Use:** Plan log cleanup

**7. Orphaned packages count:**

- **What:** Number of orphaned packages
- **Why:** See if package cleanup needed
- **Use:** Plan package cleanup

**8. Outdated packages:**

- **What:** Packages with available updates
- **Why:** Know if updates available
- **Use:** Plan system updates

**9. Service status:**

- **What:** Status of system services
- **Why:** Identify service issues
- **Use:** Troubleshoot service problems

**10. Boot time analysis:**

- **What:** System boot time breakdown
- **Why:** Identify slow boot services
- **Use:** Plan boot optimization

### Output Example

```
=== System Health Check ===

Disk Usage:
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       100G   45G   50G  48% /

Memory Usage:
               total        used        free      shared  buff/cache   available
Mem:           15Gi       2.1Gi       8.5Gi       234Mi       4.8Gi        12Gi
Swap:         2.0Gi          0B       2.0Gi

Cache Sizes:
Pacman cache: 2.5G
Paru cache: 500M
Flatpak cache: 1.2G
Journal logs: 800M

Packages:
Orphaned packages: 5
Outdated packages: 12

Boot Time:
Startup finished in 3.2s (kernel) + 12.4s (userspace) = 15.6s
```

### When to Run

- Daily or weekly for monitoring
- Before running cleanup scripts
- After system changes
- When troubleshooting performance issues

---

## cleanup-packages.sh

**Purpose:** Safely remove orphaned and unused packages.

### Usage

**Run from local directory:**

```bash
# Run interactive cleanup
sudo ./scripts/cleanup-packages.sh

# Dry-run mode (shows what would be removed)
sudo ./scripts/cleanup-packages.sh --dry-run

# Skip the confirmation prompt
sudo ./scripts/cleanup-packages.sh --yes
```

**Run directly from GitHub (works in any shell, including Fish):**

```bash
# Download, then run with sudo
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-packages.sh && sudo bash ./cleanup-packages.sh

# Dry-run mode
sudo bash ./cleanup-packages.sh --dry-run
```

### Features

- Lists orphaned packages
- Shows package sizes
- Asks for confirmation before removal (unless `--yes` is passed)
- Supports dry-run mode
- Creates backup of package list

### Interactive Flow

```bash
=== Package Cleanup ===

Found 5 orphaned packages:
1. python-pip (12M)
2. python-setuptools (2M)
3. nodejs-npm (10M)
...

Total size: 62M

Remove these packages? [y/N]: y
Removing packages...
✓ Packages removed successfully
```

### Safety Features

- Confirmation prompt before removal (`--yes` skips it)
- Backup creation before removal
- Dry-run mode to preview changes
- Lists packages before removal

**Warning:** Review the list before confirming. Never remove kernel headers (`linux-cachyos-*-headers`) while a DKMS driver like `nvidia-580xx-dkms` is installed. See [Package Cleanup](PACKAGE_CLEANUP.md).

---

## cleanup-cache.sh

**Purpose:** Clean package manager caches and temporary files.

### Usage

**Run from local directory:**

```bash
# Run cache cleanup
sudo ./scripts/cleanup-cache.sh

# Dry-run mode
sudo ./scripts/cleanup-cache.sh --dry-run
```

**Run directly from GitHub (works in any shell, including Fish):**

```bash
# Download, then run with sudo
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh && sudo bash ./cleanup-cache.sh

# Dry-run mode
sudo bash ./cleanup-cache.sh --dry-run
```

### What It Cleans

- Pacman cache: `paccache -rk2` (keeps 2 most recent versions) and `paccache -ruk0` (drops uninstalled packages) when `pacman-contrib` is installed; otherwise falls back to `pacman -Sc` (removes cached packages that are no longer installed)
- Paru cache (in the invoking user's home, resolved via `$SUDO_USER`)
- Unused Flatpak runtimes
- Journal logs (keeps last 7 days)
- Temporary files in `/tmp/` older than 7 days (X11/ICE sockets excluded)

### Output Example

```
=== Cache Cleanup ===

Before cleanup:
Pacman cache: 2.5G
Paru cache: 500M
Flatpak cache: 1.2G
Journal logs: 800M

Cleaning caches...
✓ Pacman cache cleaned (freed 1.8G)
✓ Paru cache cleaned (freed 300M)
✓ Flatpak runtimes removed (freed 200M)
✓ Journal logs rotated (freed 500M)

Total space freed: 2.8G
```

### Safety Features

- Shows cache sizes before cleanup
- Keeps recent package versions
- Preserves important data
- Dry-run mode available

---

## system-maintenance.sh

**Purpose:** Comprehensive system maintenance including updates and cleanup.

### Usage

**Run from local directory:**

```bash
# Run full maintenance
sudo ./scripts/system-maintenance.sh

# Skip updates (cleanup only)
sudo ./scripts/system-maintenance.sh --no-update

# Dry-run mode
sudo ./scripts/system-maintenance.sh --dry-run

# Don't prompt before removing orphaned packages
sudo ./scripts/system-maintenance.sh --yes
```

**Run directly from GitHub (works in any shell, including Fish):**

```bash
# Download, then run with sudo
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh && sudo bash ./system-maintenance.sh

# Skip updates (cleanup only)
sudo bash ./system-maintenance.sh --no-update

# Dry-run mode
sudo bash ./system-maintenance.sh --dry-run
```

### What It Does

1. **System Updates**

   - Updates pacman packages (`pacman -Syu`, as root)
   - Updates AUR packages (`paru -Sua`) as the invoking user via `sudo -u "$SUDO_USER"`, only if `SUDO_USER` is set and `paru` is installed (paru refuses to run as root)
   - Updates Flatpak applications (`flatpak update`)

2. **Package Cleanup**

   - Removes orphaned packages (asks for confirmation unless `--yes` is passed)
   - Removes unused dependencies

3. **Cache Cleanup**

   - Cleans pacman cache (`paccache -rk2` and `paccache -ruk0` when available, otherwise `pacman -Sc`)
   - Cleans paru cache
   - Removes unused Flatpak runtimes
   - Rotates journal logs

4. **Database Optimization**

   - Refreshes pacman file database
   - Updates locate database

5. **System Health Check**
   - Reports disk usage
   - Reports memory usage
   - Shows boot time

### Output Example

```
=== System Maintenance ===

Step 1/5: Updating system...
✓ Pacman packages updated
✓ AUR packages updated
✓ Flatpak applications updated

Step 2/5: Cleaning packages...
✓ Removed 5 orphaned packages (freed 62M)

Step 3/5: Cleaning caches...
✓ Pacman cache cleaned (freed 1.8G)
✓ Paru cache cleaned (freed 300M)
✓ Flatpak runtimes removed (freed 200M)
✓ Journal logs rotated (freed 500M)

Step 4/5: Optimizing databases...
✓ Pacman file database refreshed
✓ Locate database updated

Step 5/5: System health check...
Disk usage: 45G / 100G (45%)
Memory usage: 2.1G / 15G (14%)
Boot time: 15.6s

=== Maintenance Complete ===
Total space freed: 2.8G
```

### Safety Features

- Confirmation prompt before removing orphaned packages (skipped with `--yes`)
- Keeps 2 cached versions of each package (`paccache -rk2`), so you can downgrade from cache
- Dry-run mode
- Error handling (a failed step is reported and the script continues); there is no automatic rollback

**Note:** For unattended runs (systemd timer, cron), pass `--yes`, otherwise the orphan-removal prompt has no terminal to answer it. AUR updates are skipped when there is no `SUDO_USER` (e.g. under a timer).

---

## Scheduling Maintenance

Automate maintenance tasks using systemd timers or cron.

### Using Systemd Timers (Recommended)

**Create timer file:**

```bash
sudo nano /etc/systemd/system/system-maintenance.timer
```

**Add:**

```ini
[Unit]
Description=System Maintenance Timer
Requires=system-maintenance.service

[Timer]
OnCalendar=Mon *-*-* 02:00:00
RandomizedDelaySec=1h
Persistent=true

[Install]
WantedBy=timers.target
```

**Create service file:**

```bash
sudo nano /etc/systemd/system/system-maintenance.service
```

**Add:**

```ini
[Unit]
Description=System Maintenance
After=network-online.target

[Service]
Type=oneshot
ExecStart=/path/to/system-optimization/scripts/system-maintenance.sh --yes
StandardOutput=journal
StandardError=journal
```

**Enable timer:**

```bash
# Reload systemd
sudo systemctl daemon-reload

# Enable timer
sudo systemctl enable system-maintenance.timer

# Start timer
sudo systemctl start system-maintenance.timer

# Check status
systemctl status system-maintenance.timer

# List timers
systemctl list-timers
```

### Using Cron

**Edit crontab:**

```bash
# Edit user crontab
crontab -e

# Or root crontab
sudo crontab -e
```

**Add entries:**

```bash
# Weekly maintenance (Monday 2 AM)
0 2 * * 1 /path/to/system-optimization/scripts/system-maintenance.sh --yes >> /var/log/maintenance.log 2>&1

# Daily health check (every day at 6 AM)
0 6 * * * /path/to/system-optimization/scripts/check-optimization.sh >> /var/log/health-check.log 2>&1

# Monthly cache cleanup (1st of month at 3 AM)
0 3 1 * * /path/to/system-optimization/scripts/cleanup-cache.sh >> /var/log/cache-cleanup.log 2>&1
```

---

## Maintenance Schedule Recommendations

### Daily

- Health check (`check-optimization.sh`)
- Monitor disk space
- Monitor memory usage

### Weekly

- Full maintenance (`system-maintenance.sh`)
- Package updates
- Cache cleanup

### Monthly

- Deep cache cleanup
- Package cleanup
- Review orphaned packages

### Quarterly

- Review system configuration
- Check boot time
- Optimize services

---

## Maintenance Workflow

```mermaid
sequenceDiagram
    participant Timer as Systemd Timer/Cron
    participant CheckScript as check-optimization.sh
    participant MaintenanceScript as system-maintenance.sh
    participant CleanupScript as cleanup-cache.sh
    participant System as Arch System

    Timer->>CheckScript: Daily health check
    CheckScript->>System: Check disk, memory, packages
    CheckScript->>Timer: Report status

    Timer->>MaintenanceScript: Weekly maintenance
    MaintenanceScript->>System: Update packages
    MaintenanceScript->>System: Clean packages
    MaintenanceScript->>CleanupScript: Clean caches
    CleanupScript->>System: Remove old cache files
    MaintenanceScript->>System: Optimize databases
    MaintenanceScript->>Timer: Report completion

    Timer->>CleanupScript: Monthly cache cleanup
    CleanupScript->>System: Deep cache cleanup
    CleanupScript->>Timer: Report space freed
```

---

## Customizing Scripts

### Modify Script Behavior

Edit scripts to customize behavior:

```bash
# Edit script
nano scripts/system-maintenance.sh

# Common customizations:
# - Change cache retention (default: paccache -rk2, keeps 2 versions)
# - Change journal retention (default: 7 days)
# - Add/remove cleanup steps
# - Change notification method
```

### Add Notifications

Add email or desktop notifications:

```bash
# Add to script:
# Email notification
echo "Maintenance complete" | mail -s "System Maintenance" user@example.com

# Desktop notification (if notify-send available)
notify-send "System Maintenance" "Maintenance complete. Freed 2.8G"
```

---

## Logging

### Enable Logging

Scripts can log output to files:

```bash
# Run with logging
./scripts/system-maintenance.sh 2>&1 | tee maintenance-$(date +%Y%m%d).log

# Or redirect to log file
./scripts/system-maintenance.sh >> /var/log/maintenance.log 2>&1
```

### View Logs

```bash
# View recent logs
tail -f /var/log/maintenance.log

# View logs with journalctl (if using systemd service)
journalctl -u system-maintenance.service

# View logs by date
journalctl -u system-maintenance.service --since "2024-01-01"
```

---

## Troubleshooting

### "Script permission denied"

**Error:**

```
bash: ./scripts/check-optimization.sh: Permission denied
```

**Solution:**

```bash
# Make script executable
chmod +x scripts/check-optimization.sh

# Or run with bash
bash scripts/check-optimization.sh
```

### "Script not found"

**Error:**

```
bash: scripts/check-optimization.sh: No such file or directory
```

**Solution:**

```bash
# Check current directory
pwd

# Navigate to script directory
cd /path/to/system-optimization

# Or use full path
/path/to/system-optimization/scripts/check-optimization.sh
```

### "Timer not running"

**Check:**

```bash
# Check timer status
systemctl status system-maintenance.timer

# Check if enabled
systemctl is-enabled system-maintenance.timer

# Check timer list
systemctl list-timers
```

**Solution:**

- Ensure timer file syntax is correct
- Reload systemd: `sudo systemctl daemon-reload`
- Enable timer: `sudo systemctl enable system-maintenance.timer`

### "Script fails during execution"

**Check logs:**

```bash
# Check script output
journalctl -u system-maintenance.service

# Check system logs
journalctl -p err -b

# Run script manually to see errors
./scripts/system-maintenance.sh
```

**Common issues:**

- Missing dependencies
- Permission issues
- Network connectivity (for updates)
- Disk space (for cleanup)

---

## Best Practices

1. **Test Scripts First:** Run scripts manually before scheduling
2. **Use Dry-Run:** Test with `--dry-run` flag first
3. **Monitor Logs:** Check logs regularly for errors
4. **Backup Before Automation:** Ensure backups are in place
5. **Start Conservative:** Begin with less frequent schedules
6. **Review Regularly:** Check what scripts are doing

---

## Quick Reference

**Run scripts directly from GitHub:**

```bash
# Download, then run (works in any shell, including Fish)

# Health check (no sudo needed)
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh && bash ./check-optimization.sh

# Clean packages (interactive, requires sudo)
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-packages.sh && sudo bash ./cleanup-packages.sh

# Clean caches (requires sudo)
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh && sudo bash ./cleanup-cache.sh

# Full maintenance (requires sudo)
curl -fsSLO https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh && sudo bash ./system-maintenance.sh
```

**Or run from local directory:**

```bash
# Run health check
./scripts/check-optimization.sh

# Clean packages (interactive)
sudo ./scripts/cleanup-packages.sh

# Clean caches
sudo ./scripts/cleanup-cache.sh

# Full maintenance
sudo ./scripts/system-maintenance.sh
```

**Schedule with systemd timer:**

```bash
sudo systemctl enable system-maintenance.timer
sudo systemctl start system-maintenance.timer
```

**Schedule with cron:**

```bash
crontab -e
# Add: 0 2 * * 1 /path/to/scripts/system-maintenance.sh --yes
```

---

**Next Steps:**

- Review individual optimization guides:
  - [Package Cleanup](PACKAGE_CLEANUP.md)
  - [Cache Cleanup](CACHE_CLEANUP.md)
  - [Memory Optimization](MEMORY_OPTIMIZATION.md)
  - [Speed Optimization](SPEED_OPTIMIZATION.md)
  - [QOL & Performance Tips](QOL_AND_PERFORMANCE_TIPS.md)
