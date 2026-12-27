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

All scripts live in [`scripts/`](scripts/). Each **single-purpose script does one job**, previews what it will change, and asks first. The two **all-in-one scripts** only call the single-purpose ones in order, so every step can be answered separately.

**Copy-paste style (bash, zsh, fish):** every command below downloads the script to `/tmp` and runs it with `bash`. Run them as your normal user, **without `sudo`**; scripts that need root re-run themselves with sudo. Why this form, and all scripts in the repo: [SCRIPTS.md](../SCRIPTS.md).

| Script | Does | Root | Asks first |
| ------ | ---- | ---- | ---------- |
| [`check-optimization.sh`](scripts/check-optimization.sh) | Read-only health report | No | — |
| [`clean-pacman-cache.sh`](scripts/clean-pacman-cache.sh) | Old cached package versions (`paccache`) | Auto | Yes |
| [`clean-paru-cache.sh`](scripts/clean-paru-cache.sh) | AUR build clones in `~/.cache/paru/clone` | No | Yes |
| [`clean-flatpak.sh`](scripts/clean-flatpak.sh) | Unused Flatpak runtimes | No | Yes (Flatpak) |
| [`clean-journal.sh`](scripts/clean-journal.sh) | Journal logs older than N days | Auto | Yes |
| [`clean-tmp.sh`](scripts/clean-tmp.sh) | Stale `/tmp` entries | Auto | Yes |
| [`remove-orphans.sh`](scripts/remove-orphans.sh) | Orphaned packages (+ package-list backup) | Auto | Yes (pacman) |
| [`update-system.sh`](scripts/update-system.sh) | pacman, AUR and Flatpak updates | pacman via sudo | Yes (pacman/paru) |
| [`refresh-databases.sh`](scripts/refresh-databases.sh) | `pacman -Fy` and `updatedb` | Auto | No (harmless) |
| [`cleanup-cache.sh`](scripts/cleanup-cache.sh) | **All-in-one:** the five `clean-*` scripts | Per step | Per step |
| [`system-maintenance.sh`](scripts/system-maintenance.sh) | **All-in-one:** update → orphans → caches → databases → report | Per step | Per step |

Every script accepts `--help`. The ones that change things also accept `--dry-run` (preview only) and `--yes` (skip prompts).

---

## check-optimization.sh

**Purpose:** Check system health and optimization status without making changes. Safe to run anytime, no root needed.

```bash
# Health report
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh -o /tmp/check-optimization.sh && bash /tmp/check-optimization.sh
```

From a clone: `bash system-optimization/scripts/check-optimization.sh`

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

**5. Flatpak size:**

- **What:** Size of system Flatpak installs and per-app data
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
Flatpak installs: 1.2G (app data: 300M)
Journal logs: 800M

Packages:
Orphaned packages: 5
Available updates: 12

Boot Time:
Startup finished in 3.2s (kernel) + 12.4s (userspace) = 15.6s
```

### When to Run

- Daily or weekly for monitoring
- Before running cleanup scripts
- After system changes
- When troubleshooting performance issues

---

## Single-Purpose Cleanup Scripts

Run only the cleanup you need. Each shows sizes or the list of files first.

### clean-pacman-cache.sh

Keeps the newest 2 versions of every installed package (so you can still downgrade) and removes cached packages that are no longer installed. Falls back to `pacman -Sc` if `pacman-contrib` is missing.

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh
# Keep 3 versions
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh --keep 3
```

### clean-paru-cache.sh

Deletes AUR build clones (they are re-downloaded on the next build). Runs as your user; if started with sudo it switches back to you.

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-paru-cache.sh -o /tmp/clean-paru-cache.sh && bash /tmp/clean-paru-cache.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-paru-cache.sh -o /tmp/clean-paru-cache.sh && bash /tmp/clean-paru-cache.sh
```

### clean-flatpak.sh

Runs `flatpak uninstall --unused`; Flatpak itself lists the runtimes and asks. Installed apps and their data are untouched.

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-flatpak.sh -o /tmp/clean-flatpak.sh && bash /tmp/clean-flatpak.sh --dry-run
# Clean (Flatpak asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-flatpak.sh -o /tmp/clean-flatpak.sh && bash /tmp/clean-flatpak.sh
```

### clean-journal.sh

Shows `journalctl --disk-usage`, then deletes archived logs older than the limit. To cap the size permanently, see [Cache Cleanup → Set Journal Size Limit](CACHE_CLEANUP.md#set-journal-size-limit).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh --dry-run
# Keep 7 days (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh
# Keep 14 days
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh --days 14
```

### clean-tmp.sh

Lists top-level `/tmp` entries not modified for 7+ days and removes them after confirmation. X11/ICE sockets and `systemd-private-*` folders are always kept.

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-tmp.sh -o /tmp/clean-tmp.sh && bash /tmp/clean-tmp.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-tmp.sh -o /tmp/clean-tmp.sh && bash /tmp/clean-tmp.sh
```

---

## remove-orphans.sh

**Purpose:** Remove packages that were installed as dependencies and are no longer needed (`pacman -Qdtq`).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh --dry-run
# Remove (pacman shows the list and asks)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh
```

**Flow:** lists each orphan with its size → saves `~/package-backups/packages-<date>.txt` → pacman prints the removal summary and asks `[Y/n]`.

**Warning:** Review the list before confirming. Never remove kernel headers (`linux-cachyos-*-headers`) while a DKMS driver like `nvidia-580xx-dkms` is installed. See [Package Cleanup](PACKAGE_CLEANUP.md).

---

## update-system.sh

**Purpose:** Update official packages, AUR packages and Flatpak apps in the right order.

```bash
# List available updates only
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh --dry-run
# Update everything
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh
# Official packages only
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh --no-aur --no-flatpak
```

**What it does:**

1. `pacman -Syu` through `sudo`. If it fails or you cancel, the script stops so AUR packages are not built against a half-updated system.
2. `paru -Sua` as your user (paru refuses to run as root).
3. `flatpak update`.

It never upgrades without a terminal (timers/cron skip it), because Arch updates should be reviewed. Afterwards, merge new config files with `sudo pacdiff`.

---

## refresh-databases.sh

**Purpose:** Refresh the pacman file database (`pacman -Fy`, used by `pacman -F <file>`) and the `locate` database (`updatedb`). Rebuilds indexes only.

```bash
# Refresh
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/refresh-databases.sh -o /tmp/refresh-databases.sh && bash /tmp/refresh-databases.sh
```

---

## cleanup-cache.sh

**Purpose:** Run all five `clean-*` scripts in order: pacman cache → paru cache → Flatpak → journal → `/tmp`. Each step previews and asks on its own.

```bash
# Preview every step
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --dry-run
# Run every step (each asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh
# Only some steps
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --only pacman,journal
# Skip a step
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --skip flatpak
```

Options `--keep N` and `--days N` are passed on to the pacman, journal and `/tmp` steps.

---

## system-maintenance.sh

**Purpose:** Full maintenance by calling the single-purpose scripts in order.

```bash
# Preview every step
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh --dry-run
# Full run (each step asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh
# Cleanup only, no updates
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh --no-update
```

### What It Does

1. **Updates:** [`update-system.sh`](#update-systemsh) (skip with `--no-update`)
2. **Orphans:** [`remove-orphans.sh`](#remove-orphanssh)
3. **Caches:** [`cleanup-cache.sh`](#cleanup-cachesh)
4. **Databases:** [`refresh-databases.sh`](#refresh-databasessh)
5. **Health report:** [`check-optimization.sh`](#check-optimizationsh)

A step that fails or that you decline is reported, and the script continues with the next step. There is no automatic rollback, so take a snapshot first on BTRFS (Snapper / btrfs-assistant).

**Unattended runs (timer, cron):** use `--no-update --yes`. Without a terminal, prompts count as "no", the update step skips itself, and user-only steps (paru cache) are skipped when running as plain root.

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
ExecStart=/usr/bin/bash /path/to/ArchStarterPack/system-optimization/scripts/system-maintenance.sh --no-update --yes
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
0 2 * * 1 bash /path/to/ArchStarterPack/system-optimization/scripts/system-maintenance.sh --no-update --yes >> /var/log/maintenance.log 2>&1

# Daily health check (every day at 6 AM)
0 6 * * * bash /path/to/ArchStarterPack/system-optimization/scripts/check-optimization.sh >> /var/log/health-check.log 2>&1

# Monthly cache cleanup (1st of month at 3 AM)
0 3 1 * * bash /path/to/ArchStarterPack/system-optimization/scripts/cleanup-cache.sh --yes >> /var/log/cache-cleanup.log 2>&1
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
bash scripts/system-maintenance.sh 2>&1 | tee maintenance-$(date +%Y%m%d).log

# Or redirect to log file
bash scripts/system-maintenance.sh >> ~/maintenance.log 2>&1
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
bash scripts/system-maintenance.sh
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

**Copy-paste (bash, zsh, fish; run without `sudo`):**

```bash
# Health check (read-only)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh -o /tmp/check-optimization.sh && bash /tmp/check-optimization.sh

# Preview full maintenance
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh --dry-run

# Full maintenance (every step asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh

# All caches (every step asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh

# Orphaned packages
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh

# Updates only
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh
```

Single-purpose cleanups (`clean-pacman-cache.sh`, `clean-paru-cache.sh`, `clean-flatpak.sh`, `clean-journal.sh`, `clean-tmp.sh`): see [Single-Purpose Cleanup Scripts](#single-purpose-cleanup-scripts). Every script in the repo: [SCRIPTS.md](../SCRIPTS.md).

**From a clone (inside `system-optimization/`):**

```bash
bash scripts/check-optimization.sh
bash scripts/system-maintenance.sh --dry-run
bash scripts/cleanup-cache.sh --only pacman,journal
```

**Schedule (root crontab, from a clone):**

```bash
sudo crontab -e
# Add: 0 2 * * 1 bash /path/to/ArchStarterPack/system-optimization/scripts/system-maintenance.sh --no-update --yes
```

---

**Next Steps:**

- Review individual optimization guides:
  - [Package Cleanup](PACKAGE_CLEANUP.md)
  - [Cache Cleanup](CACHE_CLEANUP.md)
  - [Memory Optimization](MEMORY_OPTIMIZATION.md)
  - [Speed Optimization](SPEED_OPTIMIZATION.md)
  - [QOL & Performance Tips](QOL_AND_PERFORMANCE_TIPS.md)
