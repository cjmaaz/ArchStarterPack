# Changelog

All notable changes to ArchStarterPack will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added

- **Shell Commands interactive practice** - 393 auto-validated exercises across 36 command files with progress tracking
- **System Optimization module** (`system-optimization/`) - package/cache cleanup, memory and speed guides, maintenance scripts
- **Linux Packages module** (`linux-packages/`) - AppImage, Flatpak sandboxing, AUR, and Wayland/X11 compatibility guides
- **Networking module** (`networking/`) with Steam Link streaming guide, and **Keyboards** (`keyboards/via-webhid.md`)
- `check-prerequisites.sh` checks for linux-packages, system-optimization, networking, android and vm modules, and reports the active power manager
- Markdown link check and shellcheck in CI (`.github/workflows/lint.yml`)
- **Copy-paste script runner docs** (`SCRIPTS.md`) - one `curl ... -o /tmp/x.sh && bash /tmp/x.sh` line per script that works in bash, zsh and fish
- **Single-purpose maintenance scripts** - `clean-pacman-cache.sh`, `clean-paru-cache.sh`, `clean-flatpak.sh`, `clean-journal.sh`, `clean-tmp.sh`, `remove-orphans.sh` (replaces `cleanup-packages.sh`), `update-system.sh`, `refresh-databases.sh`; `cleanup-cache.sh` and `system-maintenance.sh` now just run them in order with per-step confirmation, `--only`/`--skip`, and download missing steps when run outside a clone
- **QOL & Performance Tips** (`system-optimization/QOL_AND_PERFORMANCE_TIPS.md`) - BTRFS copy-on-write and constant writes, GPU usage checks, `steamwebhelper`/Steam client tweaks, gaming, KDE, browser, pacman QOL and myths to avoid; linked from related guides
- **GPU, Gaming & Video Acceleration Cheat Sheet** (`cachy_os_config/GPU_GAMING_CHEATSHEET.md`) - `prime-run` launch options, Proton/shader cache cleanup, BTRFS CoW tuning, NVIDIA monitoring, Intel VA-API in Brave on Wayland
- **Installed package list** (`linux-packages/package-lists/`) with `save-package-list.sh` to regenerate it, and `linux-packages/PACKAGES.md` with a categorized inventory, restore commands, and recommended additions/removals for the X507UF
- **Pi-hole Network DNS Module** (`pi-hole/`) with quick start guide, router/DHCP wiring, and advanced docs for Unbound, IPv6-safe setup, and hardcoded DNS/DoH blocking.
- **Android Debloating & Privacy Module** (`android/`) with an ADB-based investigation workflow, safe debloat model, and starter telemetry domains + Pi-hole regex deny examples.
- **Virtualization Module** (`vm/`) - Complete KVM/QEMU/libvirt learning path
  - Structured documentation (`vm/docs/`) covering virtualization basics, installation, networking, performance, video/display, storage, advanced topics, and troubleshooting
  - Practice drills (`vm/practice/`) for setup verification, networking, performance tuning, and virsh command practice
  - Command documentation for virsh, lscpu, lsmod, dmesg, systemctl, usermod, groups, nmcli, resolvectl, ufw
  - Cross-integration with networking module for foundational concepts
- **Brother Printer Setup Module** - Complete guide for Brother DCP-T820DW
  - USB and WiFi network printing setup
  - Scanner configuration with SANE
  - digiKam photo management integration
  - Photo layouting and editing recommendations
  - Document management tools
  - Troubleshooting for printer and scanner issues
- **DRM and power diagnostics script** (`drm-power-diagnostics.sh`) - Specialized DRM/power/USB troubleshooting
  - DRM connector and EDID analysis
  - USB device and power management diagnostics
  - PCI graphics device information
  - TLP and runtime PM configuration
  - systemd/udev logs
  - Multiple organized output files
  - Command visibility for transparency
  - `--redact` flag to mask personal information (IPs, MACs, hostnames, serials, SSIDs, UUIDs)
- **TLP custom configuration example** (`01-custom.conf`) with hardware detection instructions
- Comprehensive FAQ document
- Troubleshooting guide with solutions to common issues
- Glossary of technical terms
- GRUB kernel parameters detailed explanation guide
- Prerequisites checker script (`check-prerequisites.sh`)
- System diagnostics script (`diagnostics.sh`) with command visibility
- Backup and rollback instructions in all guides
- Enhanced inline comments in configuration files
- Difficulty level and time estimates for each module
- GitHub issue and PR templates
- Learning resources document with curated materials

### Changed

- Renamed `asus_x_507_uf_nvidia_depricated.md` to `asus_x_507_uf_nvidia_deprecated.md` (fixed typo)
- Added deprecation warning banner to external monitor-only NVIDIA guide
- Updated main README with proper section anchors and links
- Fixed `gksudo` → `sudo` in CachyOS configuration guide (gksudo is deprecated)
- Updated `node_started/` Fish + NVM setup to split the wrapper (`nvm.fish`) from the environment loader (`nvm-load.fish`) and documented Fish `nvm use` limitations.
- Improved LogiOps configuration with comprehensive CID explanations
- Added metadata (Last Updated, Difficulty, Time Required) to major guides

### Fixed

- TLP config: invalid `schedutil` governor under `intel_pstate`, unknown keys (`NVIDIA_ASPM`, `USB_AUTOSUSPEND_ON_*`), renamed `RUNTIME_PM_DENYLIST`, ignored ASUS start-charge threshold
- GRUB: `i915.enable_guc=3` → `2` (GuC submission unsupported on Kaby Lake), removed installer-only `nvme_load=YES`, clarified that RTD3 power management does nothing on Maxwell
- NVIDIA install advice now uses the legacy `nvidia-580xx` branch required by the MX130
- `check-prerequisites.sh` exited after the first check (`set -e` with `((count++))`)
- `diagnostics.sh` silently dropped kernel-module and NVIDIA log output from the log file (`|| true | tee` precedence) and ran `dmesg` without the needed `sudo`
- `drm-power-diagnostics.sh` crashed outside a graphical session (unset `XDG_SESSION_*`/`DISPLAY` under `set -u`)
- `check-optimization.sh` misreported memory percentages, read `~/.cache/paru` of root under sudo, and counted updates from a stale database (`pacman -Qu` → `checkupdates`)
- `save-package-list.sh` and `check-prerequisites.sh` now work when downloaded on their own (outside a clone)
- Script docs used `bash <(curl ...)` (not supported by fish) and `curl ... | bash` (breaks prompts)
- Cleanup scripts: no longer wipe `/tmp` session sockets, no longer run `paru` as root, prompt before removing orphans (`--yes` to skip), use `paccache` to keep 2 cached versions
- Docs: `pacman -Sc` does not keep 2 versions and its documented "dry run" deleted the cache; zswap/zram confusion; BTRFS swapfile steps; Flatpak IDs/flags; VIA `uaccess` rule ordering; Pi-hole v6 commands
- Removed 17 links to non-existent `*-solutions.md` files; fixed duplicate exercise numbering in `intermediate.md`
- Broken table of contents links in main README
- Missing rollback instructions in NVIDIA configuration guide
- Incomplete troubleshooting steps in deprecated NVIDIA guide

---

## [1.0.0] - 2025-11-28

### Added

- Initial release
- CachyOS performance and power optimization guide for ASUS X507UF
- External monitor-only NVIDIA Optimus configuration guide
- Hardware diagnostics toolkit documentation with privacy redaction feature
- Optional diagnostics extensions guide
- GRUB configuration file with optimized kernel parameters
- LogiOps setup guide and MX Master 3S configuration
- Minimal NVM setup for Fish shell (no fisher/bass dependencies)
- Comprehensive README with module descriptions
- Project structure documentation
- Privacy-focused diagnostic scripts with `--redact` flag

### Hardware Support

- ASUS X507UF (Intel i5-8250U + Intel UHD 620 + NVIDIA MX130)
- Logitech MX Master 3S mouse
- Generic Arch-based system optimization

### Configurations

- TLP for AC/battery power management
- thermald for thermal management
- Intel P-State CPU governor optimization
- NVIDIA dynamic power management for Optimus
- Intel GuC/HuC firmware loading
- SmartShift and gesture configuration for Logitech mice
- Fish shell NVM integration

---

## Version History

- **1.0.0** (2025-11-28): Initial public release
- **Unreleased**: Major documentation improvements and tooling additions

---

## How to Read This Changelog

- **Added**: New features, files, or functionality
- **Changed**: Changes to existing features or documentation
- **Deprecated**: Features that will be removed in future versions
- **Removed**: Features that have been removed
- **Fixed**: Bug fixes and corrections
- **Security**: Security-related changes

---

## Future Plans

### Planned for Next Release

- Quick start guide for absolute beginners
- Alternative configuration examples for different use cases
- Validation scripts for configuration testing

### Under Consideration

- Support for additional hardware models
- Configurations for other desktop environments
- Additional peripheral configurations
- Automated installation script
- Video tutorials

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to contribute to this project and help expand the changelog.
