# Scripts: Copy, Paste, Run

**Last Updated:** December 2026
**Works in:** bash, zsh and fish (3.0+), on CachyOS / Arch Linux

Every script in this repo can be run with **one copy-paste line** without cloning the repo. Each script does **one job**, shows what it is about to change, and asks before changing anything. The bigger "run everything" scripts only call the small ones in order, so you can always run just the step you want.

---

## Table of Contents

- [How the One-Liners Work](#how-the-one-liners-work)
- [Common Options](#common-options)
- [Read-Only Scripts (Safe to Run Anytime)](#read-only-scripts-safe-to-run-anytime)
- [Cleanup Scripts (One Job Each)](#cleanup-scripts-one-job-each)
- [Update & Refresh Scripts](#update--refresh-scripts)
- [All-in-One Scripts](#all-in-one-scripts)
- [Running from a Clone](#running-from-a-clone)
- [Scheduling (Timers / Cron)](#scheduling-timers--cron)
- [Script Summary](#script-summary)

---

## How the One-Liners Work

Every command on this page has the same shape:

```bash
curl -fsSL <script-url> -o /tmp/<script>.sh && bash /tmp/<script>.sh [options]
```

1. `curl -fsSL ... -o /tmp/<script>.sh` downloads the script to `/tmp` (and stops on download errors).
2. `&&` runs the next part only if the download worked. It works the same in bash, zsh and fish.
3. `bash /tmp/<script>.sh` runs it with bash, whatever your login shell is.

**Want to read it first?** Download, read, then run:

```bash
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh
less /tmp/clean-journal.sh
bash /tmp/clean-journal.sh --dry-run
```

**Why not `curl ... | bash` or `bash <(curl ...)`?**

- `curl ... | bash` feeds the script through stdin, so prompts (yours and pacman's `[Y/n]`) would read the script text instead of your keyboard. The scripts refuse to run this way.
- `bash <(curl ...)` is process substitution, which fish does not support.

**Do not prefix the one-liners with `sudo`.** Run them as your normal user. Scripts that need root re-run themselves with `sudo` (you'll see a password prompt). Scripts that must not run as root (paru, Flatpak user installs) switch back to your user automatically.

---

## Common Options

| Option         | Meaning                                                                 |
| -------------- | ----------------------------------------------------------------------- |
| `--dry-run`    | Show what would be changed, change nothing                              |
| `--yes`        | Do not ask for confirmation (pacman/paru still confirm upgrades)       |
| `--help`       | Show the script's options                                               |

Scripts that change things default to asking. Without a terminal (cron/timer) a prompt counts as **no**, so nothing happens unless you pass `--yes`.

---

## Read-Only Scripts (Safe to Run Anytime)

### Prerequisites check — [`check-prerequisites.sh`](check-prerequisites.sh)

Checks the OS, sudo, tools and per-module requirements. Changes nothing.

```bash
# Check system compatibility
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/check-prerequisites.sh -o /tmp/check-prerequisites.sh && bash /tmp/check-prerequisites.sh
```

### System health report — [`check-optimization.sh`](system-optimization/scripts/check-optimization.sh)

Disk, memory, cache sizes, orphans, available updates, boot time, failed services. Changes nothing. Guide: [Maintenance Scripts](system-optimization/MAINTENANCE_SCRIPTS.md#check-optimizationsh).

```bash
# Health report
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/check-optimization.sh -o /tmp/check-optimization.sh && bash /tmp/check-optimization.sh
```

### Hardware diagnostics — [`diagnostics.sh`](cachy_os_config/diagnostics.sh)

Collects hardware, driver, power and boot-error info into `diagnostics_<date>.log` in the current directory. Uses `sudo` for `lspci`, `lshw`, `dmidecode` and `dmesg`. Guide: [Diagnostics Toolkit](cachy_os_config/extract.md).

```bash
# Full log
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/diagnostics.sh -o /tmp/diagnostics.sh && bash /tmp/diagnostics.sh
# Personal info (IPs, MACs, serials, hostnames) masked — use this before sharing
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/diagnostics.sh -o /tmp/diagnostics.sh && bash /tmp/diagnostics.sh --redact
```

### Display / power / USB diagnostics — [`drm-power-diagnostics.sh`](cachy_os_config/drm-power-diagnostics.sh)

Writes several report files into `~/drm-power-diagnostics-<date>/`, including the PCI and USB IDs used in the TLP config. Guide: [DRM Power Diagnostics](cachy_os_config/DRM_POWER_DIAGNOSTICS.md).

```bash
# Full report
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/drm-power-diagnostics.sh -o /tmp/drm-power-diagnostics.sh && bash /tmp/drm-power-diagnostics.sh
# Personal info masked
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/cachy_os_config/drm-power-diagnostics.sh -o /tmp/drm-power-diagnostics.sh && bash /tmp/drm-power-diagnostics.sh --redact
```

### Save package lists — [`save-package-list.sh`](linux-packages/scripts/save-package-list.sh)

Writes `installed-packages.txt`, `pkglist-native.txt`, `pkglist-foreign.txt` and `flatpak-apps.txt`. Run outside a clone, they go to `~/package-lists` (or a folder you pass). Only writes those files. Guide: [Installed Packages](linux-packages/PACKAGES.md#keeping-the-list-up-to-date).

```bash
# Save to ~/package-lists
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/linux-packages/scripts/save-package-list.sh -o /tmp/save-package-list.sh && bash /tmp/save-package-list.sh
# Save somewhere else
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/linux-packages/scripts/save-package-list.sh -o /tmp/save-package-list.sh && bash /tmp/save-package-list.sh ~/Documents/package-lists
```

---

## Cleanup Scripts (One Job Each)

Each one previews first and asks before deleting. Start with `--dry-run` if you want to see the list without being asked.

### Pacman cache — [`clean-pacman-cache.sh`](system-optimization/scripts/clean-pacman-cache.sh)

Removes old package versions from `/var/cache/pacman/pkg` (keeps 2 per installed package) and cached packages that are no longer installed. **Root.** Guide: [Cache Cleanup → paccache](system-optimization/CACHE_CLEANUP.md#clean-old-versions-with-paccache-recommended).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh
# Keep 3 versions instead of 2
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-pacman-cache.sh -o /tmp/clean-pacman-cache.sh && bash /tmp/clean-pacman-cache.sh --keep 3
```

### Paru build cache — [`clean-paru-cache.sh`](system-optimization/scripts/clean-paru-cache.sh)

Deletes AUR build clones in `~/.cache/paru/clone`. **Your user only**, no root. Guide: [Cache Cleanup → Paru](system-optimization/CACHE_CLEANUP.md#paru-cache-cleanup).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-paru-cache.sh -o /tmp/clean-paru-cache.sh && bash /tmp/clean-paru-cache.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-paru-cache.sh -o /tmp/clean-paru-cache.sh && bash /tmp/clean-paru-cache.sh
```

### Unused Flatpak runtimes — [`clean-flatpak.sh`](system-optimization/scripts/clean-flatpak.sh)

Runs `flatpak uninstall --unused`, which lists the runtimes and asks before removing them. Apps and their data are untouched. Guide: [Cache Cleanup → Flatpak](system-optimization/CACHE_CLEANUP.md#flatpak-cache-cleanup).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-flatpak.sh -o /tmp/clean-flatpak.sh && bash /tmp/clean-flatpak.sh --dry-run
# Clean (Flatpak asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-flatpak.sh -o /tmp/clean-flatpak.sh && bash /tmp/clean-flatpak.sh
```

### Journal logs — [`clean-journal.sh`](system-optimization/scripts/clean-journal.sh)

Deletes systemd journal files older than 7 days (change with `--days`). **Root.** Guide: [Cache Cleanup → Journal](system-optimization/CACHE_CLEANUP.md#systemd-journal-cleanup).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh --dry-run
# Keep the last 7 days (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh
# Keep the last 14 days
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-journal.sh -o /tmp/clean-journal.sh && bash /tmp/clean-journal.sh --days 14
```

### Stale `/tmp` files — [`clean-tmp.sh`](system-optimization/scripts/clean-tmp.sh)

Lists, then removes, top-level `/tmp` entries unchanged for 7+ days. X11/ICE sockets and systemd private folders are always kept. **Root.**

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-tmp.sh -o /tmp/clean-tmp.sh && bash /tmp/clean-tmp.sh --dry-run
# Clean (asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/clean-tmp.sh -o /tmp/clean-tmp.sh && bash /tmp/clean-tmp.sh
```

### Orphaned packages — [`remove-orphans.sh`](system-optimization/scripts/remove-orphans.sh)

Lists unused dependency packages with sizes, saves a package-list backup to `~/package-backups/`, then lets pacman show the removal and ask. **Root.** Guide: [Package Cleanup](system-optimization/PACKAGE_CLEANUP.md).

```bash
# Preview
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh --dry-run
# Remove (pacman asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh
```

> Review the list before confirming. Never remove kernel headers while a DKMS driver (such as `nvidia-580xx-dkms` or `nvidia-open-dkms`) is installed.

---

## Update & Refresh Scripts

### System update — [`update-system.sh`](system-optimization/scripts/update-system.sh)

`pacman -Syu` (through sudo), then `paru -Sua` and `flatpak update` as your user. pacman and paru show the update list and ask before installing. It stops if pacman fails, and refuses to run without a terminal (no unattended upgrades).

```bash
# List available updates only (needs pacman-contrib for checkupdates)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh --dry-run
# Update everything
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh
# Official packages only
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/update-system.sh -o /tmp/update-system.sh && bash /tmp/update-system.sh --no-aur --no-flatpak
```

### Refresh search databases — [`refresh-databases.sh`](system-optimization/scripts/refresh-databases.sh)

`pacman -Fy` (so `pacman -F <file>` finds which package owns a file) and `updatedb` for `locate`. Rebuilds indexes only. **Root.**

```bash
# Refresh
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/refresh-databases.sh -o /tmp/refresh-databases.sh && bash /tmp/refresh-databases.sh
```

---

## All-in-One Scripts

These only call the scripts above, in order. Each step still previews and asks on its own, so you can say **no** to any step. Outside a clone they download the step scripts into a temporary folder that is deleted afterwards.

### All caches — [`cleanup-cache.sh`](system-optimization/scripts/cleanup-cache.sh)

Runs: pacman cache → paru cache → Flatpak → journal → `/tmp`.

```bash
# Preview every step
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --dry-run
# Run every step (each asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh
# Only some steps
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --only pacman,journal
# Everything except Flatpak
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/cleanup-cache.sh -o /tmp/cleanup-cache.sh && bash /tmp/cleanup-cache.sh --skip flatpak
```

### Full maintenance — [`system-maintenance.sh`](system-optimization/scripts/system-maintenance.sh)

Runs: updates → orphans → all caches → databases → health report. Guide: [Maintenance Scripts](system-optimization/MAINTENANCE_SCRIPTS.md#system-maintenancesh).

```bash
# Preview every step
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh --dry-run
# Full run (each step asks first)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh
# Cleanup only, no updates
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/system-maintenance.sh -o /tmp/system-maintenance.sh && bash /tmp/system-maintenance.sh --no-update
```

---

## Running from a Clone

If you cloned the repo, run the same scripts by path. The all-in-one scripts then use the local copies instead of downloading:

```bash
git clone https://github.com/cjmaaz/ArchStarterPack.git
cd ArchStarterPack
bash system-optimization/scripts/cleanup-cache.sh --dry-run
bash cachy_os_config/diagnostics.sh --redact
```

---

## Scheduling (Timers / Cron)

Use a clone (a fixed path), skip updates, and pass `--yes`, because there is no terminal to answer prompts:

```bash
# root crontab (sudo crontab -e): every Monday at 02:00
0 2 * * 1 bash /path/to/ArchStarterPack/system-optimization/scripts/system-maintenance.sh --no-update --yes >> /var/log/maintenance.log 2>&1
```

`update-system.sh` always skips itself without a terminal, and user-only steps (paru cache) are skipped when run as plain root. A systemd timer example is in [Maintenance Scripts → Scheduling](system-optimization/MAINTENANCE_SCRIPTS.md#scheduling-maintenance).

---

## Script Summary

| Script | Changes the system? | Root | Asks first |
| ------ | ------------------- | ---- | ---------- |
| [`check-prerequisites.sh`](check-prerequisites.sh) | No | Uses `sudo -v` / `dmidecode` | — |
| [`check-optimization.sh`](system-optimization/scripts/check-optimization.sh) | No | No | — |
| [`diagnostics.sh`](cachy_os_config/diagnostics.sh) | No (writes a log file) | Uses `sudo` for some reads | — |
| [`drm-power-diagnostics.sh`](cachy_os_config/drm-power-diagnostics.sh) | No (writes report files) | Uses `sudo` for some reads | — |
| [`save-package-list.sh`](linux-packages/scripts/save-package-list.sh) | No (writes list files) | No | — |
| [`clean-pacman-cache.sh`](system-optimization/scripts/clean-pacman-cache.sh) | Deletes cached packages | Yes (auto) | Yes |
| [`clean-paru-cache.sh`](system-optimization/scripts/clean-paru-cache.sh) | Deletes AUR build clones | No | Yes |
| [`clean-flatpak.sh`](system-optimization/scripts/clean-flatpak.sh) | Uninstalls unused runtimes | No (polkit for system) | Yes (Flatpak) |
| [`clean-journal.sh`](system-optimization/scripts/clean-journal.sh) | Deletes old logs | Yes (auto) | Yes |
| [`clean-tmp.sh`](system-optimization/scripts/clean-tmp.sh) | Deletes stale `/tmp` entries | Yes (auto) | Yes |
| [`remove-orphans.sh`](system-optimization/scripts/remove-orphans.sh) | Uninstalls orphan packages | Yes (auto) | Yes (pacman) |
| [`update-system.sh`](system-optimization/scripts/update-system.sh) | Installs updates | pacman via sudo | Yes (pacman/paru) |
| [`refresh-databases.sh`](system-optimization/scripts/refresh-databases.sh) | Rebuilds search indexes | Yes (auto) | No (harmless) |
| [`cleanup-cache.sh`](system-optimization/scripts/cleanup-cache.sh) | Runs the 5 cleanup scripts | Per step | Per step |
| [`system-maintenance.sh`](system-optimization/scripts/system-maintenance.sh) | Runs update/orphans/cleanup/refresh/report | Per step | Per step |

**Related:** [System Optimization](system-optimization/README.md) · [Maintenance Scripts guide](system-optimization/MAINTENANCE_SCRIPTS.md) · [QOL & Performance Tips](system-optimization/QOL_AND_PERFORMANCE_TIPS.md) · [Troubleshooting](docs/TROUBLESHOOTING.md)
