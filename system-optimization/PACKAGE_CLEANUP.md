# Package Cleanup Guide

**Remove redundant, orphaned, and unused packages to free up space and reduce system bloat.**

This guide covers safe practices for identifying and removing unnecessary packages from your Arch/CachyOS system using `pacman`, `paru`, and `flatpak`.

## What Is Package Cleanup?

### Definition

**Package cleanup** is the process of identifying and removing packages that are no longer needed, freeing disk space and reducing system complexity.

### Why Package Cleanup Exists

**The problem:** Over time, systems accumulate:

- **Orphaned packages:** Installed as dependencies but no longer needed
- **Unused packages:** Installed but never used
- **Redundant packages:** Multiple packages doing the same thing
- **Old packages:** Replaced by newer versions

**The solution:** Package cleanup:

- **Removes bloat:** Eliminates unnecessary packages
- **Frees space:** Reclaims disk space
- **Simplifies system:** Fewer packages = simpler maintenance
- **Improves security:** Smaller attack surface

**Real-world analogy:**

- **Package cleanup = Decluttering** (remove unused items)
- **Orphaned packages = Leftover tools** (no longer needed)
- **Unused packages = Unused apps** (taking up space)
- **Result = Cleaner, faster system**

### How Package Cleanup Works

**Step-by-step process:**

1. **Identify packages:** Find orphaned/unused packages
2. **Review safely:** Check what can be removed
3. **Verify dependencies:** Ensure removal won't break system
4. **Remove packages:** Uninstall unnecessary packages
5. **Verify system:** Confirm system still works

---

## Safety First

### Why Safety Is Critical

**The problem:** Removing wrong packages can:

- **Break system:** Remove critical packages
- **Lose functionality:** Remove needed features
- **Cause errors:** Break dependencies
- **Require reinstall:** May need to reinstall system

**The solution:** Always follow safety practices.

**IMPORTANT:** Before removing packages:

**1. Review the list of packages to be removed**

**Why:** Understand what will be removed.

**How:**

- Read package names carefully
- Research packages you don't recognize
- Verify packages are safe to remove

**2. Understand dependencies - some packages may be required by others**

**Why:** Removing dependencies can break other packages.

**How:**

- Check what depends on package: `pacman -Qi <package>`
- Verify no other packages need it
- Understand dependency relationships

**3. Backup your system or at least your package list**

**Why:** Can restore if something breaks.

**How:**

- Create package list backup
- Backup important data
- Keep backups safe

**4. Test in a safe environment if possible**

**Why:** Test changes before applying to production.

**How:**

- Use virtual machine
- Test on non-critical system
- Verify changes work

### Create Package List Backup

**What backups do:** Create records of what's installed for recovery.

**Why backups matter:**

- **Recovery:** Can reinstall packages if needed
- **Documentation:** Know what was installed
- **Safety:** Protection against mistakes

```bash
# Backup installed packages list
pacman -Qqe > installed-packages-$(date +%Y%m%d).txt

# Backup AUR/foreign packages
pacman -Qqem > aur-packages-$(date +%Y%m%d).txt

# Backup Flatpak applications
flatpak list > flatpak-apps-$(date +%Y%m%d).txt
```

**What each command does:**

**`pacman -Qqe > installed-packages-$(date +%Y%m%d).txt`:**

- **`pacman -Qqe`:** Lists all explicitly installed packages
- **`>`:** Saves to file
- **`installed-packages-$(date +%Y%m%d).txt`:** Filename with date
- **Result:** Text file with package list

**`pacman -Qqem > aur-packages-$(date +%Y%m%d).txt`:**

- **`pacman -Qqem`:** Lists explicitly installed foreign (AUR/manually built) packages (`paru -Qqe` would list every explicit package, not just AUR ones)
- **`>`:** Saves to file
- **`aur-packages-$(date +%Y%m%d).txt`:** Filename with date
- **Result:** Text file with AUR package list

**`flatpak list > flatpak-apps-$(date +%Y%m%d).txt`:**

- **`flatpak list`:** Lists all Flatpak applications
- **`>`:** Saves to file
- **`flatpak-apps-$(date +%Y%m%d).txt`:** Filename with date
- **Result:** Text file with Flatpak app list

**Versioned in this repo:** [`../linux-packages/scripts/save-package-list.sh`](../linux-packages/scripts/save-package-list.sh) writes all of these into `linux-packages/package-lists/` so the list can be committed. See [Installed Packages & Recommendations](../linux-packages/PACKAGES.md).

---

## Finding Orphaned Packages

### What Are Orphaned Packages?

**Definition:** **Orphaned packages** are packages that were installed as dependencies but are no longer required by any installed package.

**Why they exist:**

- **Dependency removal:** When you remove a package, its dependencies may become orphaned
- **Automatic installation:** Dependencies installed automatically
- **Leftover packages:** Dependencies remain after package removal

**How they become orphaned:**

1. **Package A installed:** Requires Package B as dependency
2. **Package B installed:** Automatically installed for Package A
3. **Package A removed:** No longer needed
4. **Package B orphaned:** No package depends on it anymore

**Real-world analogy:**

- **Orphaned package = Leftover tool** (tool was needed for project, project finished, tool no longer needed)
- **Dependency = Helper tool** (installed to help main tool)
- **Orphaned = No longer needed** (nothing uses it anymore)

### Check for Orphaned Packages

**What this does:** Identifies packages that are no longer needed.

**Why it's useful:**

- **Find bloat:** Identify packages taking up space
- **Safe removal:** Orphaned packages are usually safe to remove
- **Free space:** Removing orphans frees disk space

**How it works:**

- **`pacman -Qdtq`:** Queries package database for orphaned packages
- **Checks dependencies:** Verifies no packages depend on them
- **Lists results:** Shows orphaned packages

```bash
# List all orphaned packages
pacman -Qdtq

# List orphaned packages with details
pacman -Qdt

# Count orphaned packages
pacman -Qdtq | wc -l
```

**What each command does:**

**`pacman -Qdtq`:**

- **`-Q`:** Query local package database
- **`-d`:** Show packages installed as dependencies
- **`-t`:** Show packages not required by any package
- **`-q`:** Quiet mode (package names only)
- **Result:** List of orphaned package names

**`pacman -Qdt`:**

- **Same as above but:** Shows detailed information
- **Result:** Orphaned packages with version, size, description

**`pacman -Qdtq | wc -l`:**

- **`pacman -Qdtq`:** List orphaned packages
- **`|`:** Pipe to next command
- **`wc -l`:** Count lines (number of packages)
- **Result:** Number of orphaned packages

**Real-world example:**

**Check for orphans:**

```bash
$ pacman -Qdtq
python-pip
nodejs-npm
python-wheel
```

**Analysis:**

- Found 3 orphaned packages
- These were dependencies but no longer needed
- Safe to remove after review ✅

### Understanding the Output

- `pacman -Qdtq` - Lists only package names (quiet mode)
- `pacman -Qdt` - Lists packages with version info
- `-Qdt` means: Query (`-Q`), Dependencies (`-d`), Unrequired (`-t`)

### Example Output

```bash
$ pacman -Qdtq
linux-cachyos-headers
python-setuptools
```

**Note:** Some packages may appear as orphaned but are actually needed. Always review before removal.

**Warning:** Never remove kernel headers (`linux-cachyos-*-headers`, `linux-headers`) while a DKMS driver such as `nvidia-580xx-dkms` is installed. DKMS needs them to rebuild the driver on every kernel update; without them the NVIDIA module won't build and the GPU stops working after the next kernel upgrade. Mark them as explicitly installed instead so they stop showing up as orphans:

```bash
sudo pacman -D --asexplicit linux-cachyos-headers
```

Also never remove core packages like `gcc-libs`; they are required by almost everything (pacman will refuse anyway).

---

## Finding Unused Dependencies

These are packages that were installed as dependencies but are no longer needed.

### Check Unused Dependencies

```bash
# List unused dependencies
pacman -Qdt

# More detailed view
pacman -Qdt | less
```

### Safe Removal of Orphaned Packages

```bash
# Step 1: Review the list
pacman -Qdtq

# Step 2: Remove specific packages (safer)
sudo pacman -Rns package-name

# Step 3: Remove all orphaned packages (use with caution!)
sudo pacman -Rns $(pacman -Qdtq)
```

**Warning:** The last command removes ALL orphaned packages. Review the list first!

---

## Finding Large Packages

Identify packages taking up the most disk space.

### List Largest Packages

```bash
# If expac is installed
expac -H M '%m\t%n' | sort -h | tail -20

# Install expac if needed
sudo pacman -S expac

# Alternative: using pacman query
pacman -Qi | awk '/^Name/ {name=$3} /^Installed Size/ {print $4$5, name}' | sort -h | tail -20
```

### Check Package Size Before Removal

```bash
# Get size of a specific package
pacman -Qi package-name | grep "Installed Size"

# Size of each orphaned package, in MiB (needs expac)
expac -H M '%m\t%n' $(pacman -Qqdt) | sort -h
```

**Why expac:** `pacman -Qi` prints sizes in mixed units (KiB, MiB, GiB), so summing its numbers directly gives wrong totals. `expac -H M` normalises every size to MiB.

---

## Removing AUR Packages

AUR packages installed via `paru` or `yay` require different handling.

### List AUR Packages

```bash
# List all AUR packages
paru -Qm

# List AUR packages with details
paru -Qm | xargs paru -Qi
```

### Remove AUR Packages

```bash
# Remove specific AUR package
paru -Rns package-name

# Remove AUR package and its dependencies
paru -Rns --aur package-name

# Remove multiple AUR packages
paru -Rns package1 package2 package3
```

### Find Orphaned AUR Dependencies

```bash
# Check for AUR packages that are dependencies
paru -Qdt

# This shows both regular and AUR orphaned packages
```

---

## Cleaning Build Dependencies

After building AUR packages, build dependencies may remain.

### Find Build Dependencies

```bash
# base-devel is a metapackage (not a group) since 2023, so
# `pacman -Qg base-devel` returns nothing. List its dependencies instead:
pacman -Qi base-devel | grep Depends

# Check if base-devel packages are still needed
# (Keep these if you regularly build AUR packages)
```

### Remove Build Dependencies (Careful!)

```bash
# Remove all orphaned packages (includes build deps if unused)
sudo pacman -Rns $(pacman -Qdtq)

# Remove specific build tools (only if not building packages)
sudo pacman -Rns gcc make cmake
```

**Note:** Removing `gcc` or `make` is blocked while `base-devel` is installed, because the metapackage depends on them. Remove `base-devel` first if you really want them gone.

**Important:** If you regularly build AUR packages, keep the `base-devel` metapackage installed. DKMS drivers like `nvidia-580xx-dkms` also need `gcc`/`make` to rebuild on kernel updates.

---

## Flatpak Package Cleanup

Clean up unused Flatpak runtimes and applications.

### List Flatpak Applications

```bash
# List installed applications
flatpak list

# List installed runtimes
flatpak list --runtime

# List unused runtimes
flatpak list --runtime --unused
```

### Remove Unused Flatpak Runtimes

```bash
# List unused runtimes (dry-run)
flatpak uninstall --unused --dry-run

# Remove unused runtimes
flatpak uninstall --unused

# Remove specific runtime
flatpak uninstall runtime-name
```

### Remove Flatpak Applications

```bash
# Remove specific application
flatpak uninstall app-id

# Example:
flatpak uninstall app.zen_browser.zen

# Remove application and its data
flatpak uninstall --delete-data app-id
```

### Clean Flatpak Cache

```bash
# Repair Flatpak installation
flatpak repair

# Clean Flatpak cache
flatpak uninstall --unused
```

---

## Interactive Package Cleanup Script

Use the provided script for safer, interactive cleanup:

```bash
# Preview orphaned packages
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh --dry-run

# Remove them (pacman shows the list and asks)
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/system-optimization/scripts/remove-orphans.sh -o /tmp/remove-orphans.sh && bash /tmp/remove-orphans.sh
```

Works in bash, zsh and fish; run it without `sudo` (it asks for sudo itself). From a clone: `bash system-optimization/scripts/remove-orphans.sh`. More: [Maintenance Scripts → remove-orphans.sh](MAINTENANCE_SCRIPTS.md#remove-orphanssh).

The script will:

- List orphaned packages
- Show package sizes
- Ask for confirmation before removal (pass `--yes` to skip the prompt)
- Provide dry-run mode

---

## Common Packages to Review

### Build Tools (Keep if building AUR packages)

- `base-devel` - Essential build tools
- `cmake` - Build system
- `gcc` - Compiler
- `make` - Build automation

**Decision:** Keep if you regularly install AUR packages, remove if you don't.

### Power Management (Keep if using)

- `thermald` - Thermal daemon
- `tlp` - Power management
- `powertop` - Power monitoring

**Decision:** Keep if you're using power management features (see `cachy_os_config`).

### Printer Setup (Keep if using printer)

- `cups` - Print system
- `avahi` - Network discovery
- `brother-dcpt820dw` - Printer driver (AUR)

**Decision:** Keep if you use a printer, remove if you don't.

### Development Tools

- `nvm` - Node version manager
- `nodejs` - JavaScript runtime
- `npm` - Package manager

**Decision:** Keep if doing development, remove if not.

---

## Safe Removal Workflow

```mermaid
flowchart TD
    Start([Start Cleanup]) --> Backup[Backup Package Lists]
    Backup --> CheckOrphaned[Check Orphaned Packages<br/>pacman -Qdtq]
    CheckOrphaned --> Review[Review Package List]
    Review --> Decision{Are packages safe<br/>to remove?}
    Decision -->|Yes| Remove[Remove Packages<br/>pacman -Rns]
    Decision -->|No| Keep[Keep Packages]
    Decision -->|Unsure| Research[Research Package Purpose]
    Research --> Decision
    Remove --> CheckAUR[Check AUR Packages<br/>paru -Qm]
    Keep --> CheckAUR
    CheckAUR --> ReviewAUR[Review AUR Packages]
    ReviewAUR --> RemoveAUR[Remove Unused AUR<br/>paru -Rns]
    RemoveAUR --> CheckFlatpak[Check Flatpak<br/>flatpak list]
    CheckFlatpak --> RemoveFlatpak[Remove Unused Runtimes<br/>flatpak uninstall --unused]
    RemoveFlatpak --> Verify[Verify System Still Works]
    Verify --> End([Cleanup Complete])

    style Start fill:#e1f5ff
    style Backup fill:#fff3cd
    style Remove fill:#f8d7da
    style Verify fill:#d1ecf1
    style End fill:#c8e6c9
```

---

## Step-by-Step Cleanup Process

### Step 1: Backup

```bash
# Create backup directory
mkdir -p ~/package-backups
cd ~/package-backups

# Backup package lists
pacman -Qqe > pacman-packages-$(date +%Y%m%d).txt
pacman -Qqem > aur-packages-$(date +%Y%m%d).txt
flatpak list > flatpak-apps-$(date +%Y%m%d).txt

echo "Backups created in ~/package-backups/"
```

### Step 2: Identify Orphaned Packages

```bash
# List orphaned packages
echo "=== Orphaned Packages ===" > cleanup-report.txt
pacman -Qdtq >> cleanup-report.txt

# Count them
echo "" >> cleanup-report.txt
echo "Total orphaned packages: $(pacman -Qdtq | wc -l)" >> cleanup-report.txt

# View the report
cat cleanup-report.txt
```

### Step 3: Review Each Package

```bash
# Check what a package does
pacman -Qi package-name

# Check if it's required by anything
pacman -Qi package-name | grep "Required By"

# Search for package info online
# Or check: https://archlinux.org/packages/
```

### Step 4: Remove Packages (One by One or All)

```bash
# Remove specific package
sudo pacman -Rns package-name

# Or remove all orphaned (after review!)
sudo pacman -Rns $(pacman -Qdtq)
```

### Step 5: Clean AUR Packages

```bash
# List AUR packages
paru -Qm

# Remove unused AUR packages
paru -Rns package-name
```

### Step 6: Clean Flatpak

```bash
# Remove unused runtimes
flatpak uninstall --unused

# List and remove unused applications
flatpak list --app
```

### Step 7: Verify System

```bash
# Check system still works
sudo pacman -Syu  # Update system
sudo systemctl status  # Check services

# Test critical applications
# (browser, terminal, file manager, etc.)
```

---

## Troubleshooting

### "Package is required by another package"

**Error:**

```
error: failed to prepare transaction (could not satisfy dependencies)
package-name is required by: other-package
```

**Solution:**

- Don't remove packages that are dependencies
- Check what requires it: `pacman -Qi package-name | grep "Required By"`
- Remove the parent package first if you want to remove both

### "Cannot remove package: file conflicts"

**Error:**

```
error: failed to commit transaction (conflicting files)
```

**Solution:**

- Check for file conflicts: `pacman -Qo /path/to/file`
- May need to force removal: `sudo pacman -Rdd package-name` (dangerous!)
- Or resolve conflicts manually

### "Removed package but system broke"

**Solution:**

- Reinstall the package: `sudo pacman -S package-name`
- Or restore from backup using split lists (a mixed list fails on AUR entries, since pacman can't find them):
  - Repo packages: `sudo pacman -S --needed - < pkglist-native.txt`
  - AUR packages: `paru -S --needed - < pkglist-foreign.txt`
  - Generate these lists with [`save-package-list.sh`](../linux-packages/scripts/save-package-list.sh); see [Installed Packages & Recommendations](../linux-packages/PACKAGES.md)
- Check logs: `journalctl -p err -b`

### "Can't find package in AUR"

**Error:**

```
error: target not found: package-name
```

**Solution:**

- Check if it's an AUR package: `paru -Ss package-name`
- Use paru for AUR packages: `paru -Rns package-name`
- Check if package was removed from AUR

---

## Best Practices

1. **Regular Cleanup:** Run cleanup monthly or quarterly
2. **Review Before Removal:** Always check what packages do
3. **Keep Backups:** Maintain package list backups
4. **Test After Cleanup:** Verify system still works
5. **Keep Build Tools:** If you build AUR packages, keep `base-devel`
6. **Document Removals:** Note why you removed packages

---

## Quick Reference

```bash
# Find orphaned packages
pacman -Qdtq

# Remove orphaned packages
sudo pacman -Rns $(pacman -Qdtq)

# Find large packages
expac -H M '%m\t%n' | sort -h | tail -20

# List AUR packages
paru -Qm

# Remove AUR package
paru -Rns package-name

# Remove unused Flatpak runtimes
flatpak uninstall --unused

# Backup package lists
pacman -Qqe > packages-backup.txt
```

---

**Next Steps:**

- After cleaning packages, clean caches: [Cache Cleanup Guide](CACHE_CLEANUP.md)
- Optimize memory: [Memory Optimization Guide](MEMORY_OPTIMIZATION.md)
- Automate cleanup: [Maintenance Scripts Guide](MAINTENANCE_SCRIPTS.md)
- Quick wins & QOL tweaks: [QOL & Performance Tips](QOL_AND_PERFORMANCE_TIPS.md)
