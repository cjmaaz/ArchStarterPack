# GRUB Kernel Parameters Explained

**Last Updated:** November 2025
**Applicable To:** CachyOS, Arch Linux, and Arch-based distributions
**Hardware Context:** ASUS X507UF (Intel i5-8250U + Intel UHD 620 + NVIDIA MX130)

> **Other systems:** Each parameter below lists the hardware it needs. As a rule, Intel-only parameters (`intel_pstate`, `i915.*`) are dropped on AMD, `nvidia*` parameters are dropped without an NVIDIA GPU, and `video=eDP-1:d` is only for laptops that run lid-closed on an external monitor. CachyOS installs using systemd-boot or Limine set the same parameters in `/etc/sdboot-manage.conf` or `/etc/default/limine` instead of `/etc/default/grub`.

---

## Overview

This guide explains each kernel parameter used in the ArchStarterPack GRUB configurations. Understanding these parameters helps you make informed decisions about system optimization and troubleshooting.

## Table of Contents

- [Performance Parameters](#performance-parameters)
- [Power Management Parameters](#power-management-parameters)
- [Graphics Parameters](#graphics-parameters)
- [Display Parameters](#display-parameters)
- [Logging Parameters](#logging-parameters)
- [Quick Reference Table](#quick-reference-table)

---

## Performance Parameters

### `intel_pstate=active` Explained

**Purpose:** Activates Intel P-State driver for CPU frequency scaling

**What it does:** Enables Intel's native CPU frequency scaling driver with hardware-managed P-states

**Why it exists:**

- **Problem:** Legacy ACPI CPUFreq driver is generic and less efficient
- **Solution:** Intel P-State uses CPU-specific features for better control
- **Benefit:** Better performance and power efficiency on Intel CPUs

**How it works:**

- **Intel P-State:** Intel's native CPU frequency driver
- **Hardware P-States:** CPU manages frequencies in hardware (more efficient)
- **Active mode:** Driver actively manages frequencies using hardware features
- **HWP support:** Hardware-managed P-states (Skylake and newer)

**Effect:** Better CPU performance management with hardware P-States

**Performance impact:**

- **Better efficiency:** Hardware-managed frequencies are more efficient
- **Faster response:** Hardware responds faster than software
- **Better performance:** Optimized frequency scaling for Intel CPUs

**Use Case:** Intel CPUs, especially 6th gen (Skylake) and newer with HWP

**Compatibility:**

- **Intel 6th gen (Skylake) and newer:** Full support including HWP (hardware P-states)
- **Intel 2nd–5th gen (Sandy Bridge–Broadwell):** Supported without HWP
- **Older Intel CPUs:** Use ACPI CPUFreq instead
- **AMD CPUs:** Not applicable (AMD uses different driver)

**Details:**

- Intel P-State is Intel's native CPU frequency driver
- Provides finer control over CPU frequencies than legacy ACPI CPUFreq
- Supports hardware-managed P-states (HWP) for better efficiency
- Essential for modern Intel CPUs (Skylake and newer)

**Available governors in active mode:** only `performance` and `powersave`. `powersave` still scales frequency dynamically; the energy/performance preference (EPP — set by TLP's `CPU_ENERGY_PERF_POLICY_*` or power-profiles-daemon) decides how aggressively. `schedutil`, `ondemand` and `conservative` exist only in passive mode or with `acpi-cpufreq`.

```bash
cpupower frequency-info -g          # list available governors
cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference
```

**Alternatives:**

- **`intel_pstate=passive`:** Runs as `intel_cpufreq` and exposes the generic governors (`schedutil` etc.)
- **Omitting parameter:** On HWP-capable CPUs like the i5-8250U the kernel already picks active mode, so the parameter mainly documents intent and guards against distro defaults changing

> **Other systems:** On AMD Zen 2 and newer, use `amd_pstate=active` instead (the default on kernel 6.5+ for most Zen 3+/Zen 4 systems; check with `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver`). It provides the same `performance`/`powersave` governors and EPP values, so the TLP config works unchanged. Pre-Zen 2 AMD uses `acpi-cpufreq` and needs no parameter.

**Real-world example:**

**With `intel_pstate=passive` or `acpi-cpufreq`:**

- The kernel's software governor picks frequencies
- Slower response to load changes than HWP
- Example: CPU takes longer to boost frequency under load

**With `intel_pstate=active`:**

- CPU uses Intel-specific driver
- Hardware-managed frequencies
- Faster response to load changes
- Example: CPU boosts frequency immediately when needed

**Troubleshooting:**

**Problem:** CPU frequency not scaling properly

**Check:**

```bash
cpupower frequency-info
# Should show: "driver: intel_pstate"
```

**If wrong driver:** Add `intel_pstate=active` to GRUB parameters

**Learn More:**

- [Linux kernel documentation](https://www.kernel.org/doc/html/latest/admin-guide/pm/intel_pstate.html)
- [Arch Wiki: CPU frequency scaling](https://wiki.archlinux.org/title/CPU_frequency_scaling)

---

### `nowatchdog` Explained

**Purpose:** Disables hardware watchdog timers

**What it does:** Turns off hardware watchdog timers that monitor system health

**Why it exists:**

- **Problem:** Watchdog timers add overhead (CPU wakeups, interrupts)
- **Solution:** Disable watchdogs on desktop systems (not needed)
- **Benefit:** Slight performance improvement, reduced overhead

**How it works:**

- **Watchdog timer:** Hardware timer that monitors system health
- **Function:** If system hangs, watchdog triggers automatic reboot
- **`nowatchdog`:** Disables all watchdog timers
- **Result:** No automatic reboot on hang, but less overhead

**Effect:** Slight performance improvement, reduced overhead

**Performance impact:**

- **Fewer interrupts:** Watchdog timers cause periodic interrupts
- **Lower CPU wakeups:** Less CPU time spent on watchdog checks
- **Slight improvement:** Usually <1% performance gain, but measurable

**Use Case:** Desktop/laptop systems where automatic reboot on hang isn't needed

**When to use:**

- **Desktop systems:** Watchdog not needed (you can manually reboot)
- **Laptop systems:** Watchdog not needed (battery-powered, manual control)
- **Performance optimization:** Want maximum performance

**When NOT to use:**

- **Servers:** Need automatic recovery from hangs
- **Embedded systems:** Need watchdog for reliability
- **Critical systems:** Need automatic recovery

**Details:**

- Watchdog timers monitor system health and trigger reboot if system hangs
- Useful for servers, unnecessary for desktops
- Reduces CPU wakeups and power consumption slightly
- Disabled in most performance-focused configurations

**Trade-offs:**

- **Pro:** Lower system overhead, fewer interrupts, slight performance gain
- **Con:** No automatic recovery from system hangs (manual reboot needed)

**Real-world example:**

**Without `nowatchdog`:**

- Watchdog timer active, checking system health periodically
- Causes periodic interrupts (overhead)
- If system hangs, automatic reboot after timeout
- Example: Server system needs automatic recovery

**With `nowatchdog`:**

- No watchdog overhead
- Slight performance improvement
- If system hangs, must manually reboot
- Example: Desktop system, you can manually reboot if needed

**Troubleshooting:**

**Problem:** System has periodic stutters

**Check:** Remove `nowatchdog` temporarily to see if watchdog was causing issues

**Note:** Usually `nowatchdog` improves performance, but test if you have issues

---

## Power Management Parameters

### `nvidia.NVreg_DynamicPowerManagement=3`

**Purpose:** Enables NVIDIA dynamic power management (Optimus laptops)
**Effect:** GPU powers down when not in use, saves battery
**Use Case:** NVIDIA Optimus laptops (hybrid graphics)

**Details:**

- Mode 3 = "Fine-Grained Power Management" (RTD3: GPU fully powered off when idle)
- Requires a **Turing (GTX 16xx / RTX 20xx) or newer** GPU and a supporting laptop firmware
- **No effect on the MX130 (Maxwell)** used in this repo — kept in the [`grub`](grub) file only because it is harmless
- Works with NVIDIA driver 450+ and kernel 5.5+

**Power Modes:**

- `0` = Disabled (GPU always powered)
- `1` = Coarse-grained (deprecated)
- `2` = Fine-grained (older)
- `3` = Fine-grained with runtime D3 (recommended)

**Learn More:**

- [NVIDIA Official Documentation](https://download.nvidia.com/XFree86/Linux-x86_64/latest/README/dynamicpowermanagement.html)

---

### `nvidia.NVreg_UsePageAttributeTable=1`

**Purpose:** Enables PAT (Page Attribute Table) support for NVIDIA driver
**Effect:** Improves memory performance, better cache utilization
**Use Case:** Most NVIDIA GPU configurations

**Details:**

- PAT allows more precise control over memory caching
- Improves performance in memory-intensive operations
- Generally safe and recommended for modern systems
- May improve VRAM access patterns

---

## Graphics Parameters

### `i915.enable_guc=2` Explained

**Purpose:** Loads the Intel HuC (HEVC/H.265 micro-controller) firmware
**Effect:** Lets the media engine use HuC for bitrate control when **encoding** H.264/HEVC through VA-API (screen recording, OBS, video export)
**Use Case:** Intel Gen9+ graphics (Skylake, Kaby Lake, Coffee Lake) that want hardware encoding

**How the value works (bitmask):**

- **`0`:** Disabled
- **`1`:** GuC submission — the GuC micro-controller schedules GPU work. Only supported on Gen12+ (Tiger Lake / Alder Lake and newer); the kernel refuses it on Gen9
- **`2`:** HuC firmware loading (GuC is loaded only to authenticate HuC) ← meaningful value for Kaby Lake
- **`3`:** Both — on Gen9 the submission bit is rejected, so this behaves like `2` plus a warning in `dmesg`

**What it does not do:**

- It does not enable hardware video **decoding** — VA-API decode works without it. Decoding needs `intel-media-driver` (see [GPU & Gaming Cheat Sheet](GPU_GAMING_CHEATSHEET.md#4-intel-igpu-hardware-video-acceleration-youtube--brave))
- It does not change GPU power management on Gen9

**Compatibility:**

- **Gen9 / Gen9.5 (Skylake–Comet Lake, incl. UHD 620):** use `2`
- **Gen11:** `2`; **Gen12+:** GuC/HuC are enabled by default, no parameter needed
- **NVIDIA/AMD GPUs:** Not applicable

**Verify:**

```bash
sudo cat /sys/kernel/debug/dri/0/gt/uc/huc_info    # "status: RUNNING" (path may be dri/1 on hybrid laptops)
dmesg | grep -iE "guc|huc"
```

**Solution if firmware fails to load:** make sure `linux-firmware` (or `linux-firmware-intel`) is installed and regenerate the initramfs (`sudo mkinitcpio -P`).

**Learn More:**

- [Arch Wiki: Intel graphics — GuC/HuC](https://wiki.archlinux.org/title/Intel_graphics#Enable_GuC_/_HuC_firmware_loading)

---

### `nvidia_drm.modeset=1`

**Purpose:** Enables NVIDIA DRM kernel mode setting
**Effect:** Better Wayland support, smoother display management
**Use Case:** NVIDIA GPUs with modern display servers

**Details:**

- KMS = Kernel Mode Setting (display initialization in kernel space)
- Required for Wayland compositors with NVIDIA
- Enables early console framebuffer (splash screens work)
- Allows NVIDIA GPU to drive displays from boot

**Requirements:**

- NVIDIA driver 364.12 or newer
- Add nvidia modules to initramfs for early loading

---

## Display Parameters

### `video=eDP-1:d`

**Purpose:** Disables internal laptop display (eDP-1)
**Effect:** Internal screen remains off, external display becomes primary
**Use Case:** Desktop-replacement mode, docking stations

**Details:**

- eDP = Embedded DisplayPort (internal laptop screen connector)
- `:d` = disable flag
- Prevents internal display from initializing
- Useful when permanently using external monitors

**Syntax:**

- `video=<connector>:d` - Disable display
- `video=<connector>:e` - Enable display
- `video=<connector>:<resolution>` - Force resolution

**Common Connectors:**

- `eDP-1` - Internal laptop screen
- `HDMI-A-1` - HDMI port
- `DP-1` - DisplayPort

> **Other systems:** Connector names vary (`eDP-2`, `LVDS-1` on older laptops, `DP-3` on docks). List yours with `ls /sys/class/drm/ | grep -- -` or `kscreen-doctor -o`, and use the name without the `cardN-` prefix.

**⚠️ Warning:** Only use if you're certain you don't need the internal display. Can make troubleshooting difficult.

---

## Storage Parameters

### `nvme_load=YES`

**Not a kernel parameter.** It comes from the Arch/CachyOS installer ISO's boot entry, where the live-boot scripts read it. The installed system's kernel ignores it — NVMe support is loaded by the `autodetect`/`block` hooks in `mkinitcpio` regardless. It was removed from this repo's [`grub`](grub) file and is safe to delete from yours.

---

### `zswap.enabled=0`

**Purpose:** Disables zswap (a compressed cache in front of a disk swap device)
**Effect:** Swap goes straight to the configured swap device — on CachyOS that is **zram**
**Use Case:** Systems using zram (CachyOS default)

**Details:**

- zswap compresses pages *before* they hit a disk swap partition/file
- zram is a compressed block device in RAM used *as* swap
- Running both compresses pages twice for no benefit, so CachyOS ships `zswap.enabled=0`
- Re-enable zswap only if you replace zram with a disk swap partition/file

**Learn More:**

- [Arch Wiki: Zswap](https://wiki.archlinux.org/title/Zswap) · [Arch Wiki: Zram](https://wiki.archlinux.org/title/Zram)

---

## Logging Parameters

### `quiet`

**Purpose:** Reduces kernel boot messages
**Effect:** Cleaner boot screen, shows only critical errors
**Use Case:** Normal desktop usage

**Details:**

- Suppresses non-critical kernel messages during boot
- Doesn't affect logging (messages still go to journal)
- Remove during troubleshooting to see detailed boot messages

---

### `splash`

**Purpose:** Shows graphical splash screen during boot
**Effect:** Pretty boot screen instead of text scrolling
**Use Case:** User-friendly desktop systems

**Details:**

- Works with plymouth or other splash screen systems
- Requires proper theme configuration
- Can be disabled if you prefer seeing boot messages

---

### `loglevel=3`

**Purpose:** Sets kernel log verbosity level
**Effect:** Shows only errors and critical messages
**Use Case:** Reduce boot noise, faster boot

**Levels:**

- `0` = Emergency (system unusable)
- `1` = Alert (action must be taken)
- `2` = Critical (critical conditions)
- `3` = Error (error conditions)
- `4` = Warning (warning conditions)
- `5` = Notice (normal but significant)
- `6` = Informational (informational messages)
- `7` = Debug (debug-level messages)

**Troubleshooting:** Change to `loglevel=7` when debugging boot issues.

---

### `rd.udev.log_priority=3`

**Purpose:** Sets udev log level during early boot (initramfs)
**Effect:** Quieter boot process, fewer udev messages
**Use Case:** Clean boot screens

**Details:**

- `rd.` prefix means "initramfs/early boot"
- Controls device discovery messages
- Same priority levels as loglevel

---

## Quick Reference Table

| Parameter                               | Purpose                 | Impact                | When to Use           |
| --------------------------------------- | ----------------------- | --------------------- | --------------------- |
| `intel_pstate=active`                   | Intel P-State driver    | Better CPU management | Intel 2nd gen+ CPUs   |
| `nowatchdog`                            | Disable watchdog        | Lower overhead        | Desktop systems       |
| `i915.enable_guc=2`                     | Intel HuC firmware      | HW encode bitrate ctl | Intel Gen 9–11        |
| `nvidia.NVreg_DynamicPowerManagement=3` | NVIDIA RTD3 power-off   | Battery savings       | Turing+ Optimus       |
| `nvidia_drm.modeset=1`                  | NVIDIA KMS              | Wayland support       | NVIDIA GPUs           |
| `video=eDP-1:d`                         | Disable internal screen | External only         | Docking station use   |
| `zswap.enabled=0`                       | Disable zswap           | No double compression | Systems using zram    |
| `quiet splash`                          | Quiet boot              | Clean UI              | Normal use            |
| `loglevel=3`                            | Reduce logging          | Faster boot           | Normal use            |

---

## Configuration Examples

### Performance-Focused (AC Power)

```
GRUB_CMDLINE_LINUX_DEFAULT="intel_pstate=active i915.enable_guc=2 nowatchdog quiet splash loglevel=3"
```

**Use when:** Maximum performance on desktop/plugged laptop

---

### Battery-Optimized (Laptop)

```
GRUB_CMDLINE_LINUX_DEFAULT="intel_pstate=active i915.enable_guc=2 quiet splash"
```

**Use when:** Balancing performance and battery life

---

### External Monitor Only (Docking Station)

```
GRUB_CMDLINE_LINUX_DEFAULT="intel_pstate=active nvidia_drm.modeset=1 video=eDP-1:d quiet splash"
```

**Use when:** Laptop permanently docked with external display

---

### Troubleshooting/Debug

```
GRUB_CMDLINE_LINUX_DEFAULT="intel_pstate=active i915.enable_guc=2 loglevel=7"
```

**Use when:** Debugging boot or hardware issues (verbose output)

---

## How to Apply Changes

1. **Edit GRUB configuration:**

   ```bash
   sudo nano /etc/default/grub
   ```

2. **Modify the line:**

   ```
   GRUB_CMDLINE_LINUX_DEFAULT="<your parameters here>"
   ```

3. **Apply changes:**

   ```bash
   sudo grub-mkconfig -o /boot/grub/grub.cfg
   ```

4. **Reboot:**

   ```bash
   sudo reboot
   ```

5. **Verify active parameters:**
   ```bash
   cat /proc/cmdline
   ```

---

## Troubleshooting

### Boot Issues After Adding Parameters

**Problem:** System doesn't boot or boots to black screen

**Solution:**

1. Boot into GRUB menu (press ESC during boot)
2. Press 'e' to edit boot entry
3. Remove problematic parameters
4. Press Ctrl+X to boot
5. Once booted, fix `/etc/default/grub` and regenerate

### Parameters Not Taking Effect

**Problem:** Changes don't seem to apply

**Solution:**

```bash
# Verify GRUB was regenerated
ls -l /boot/grub/grub.cfg

# Check current parameters
cat /proc/cmdline

# Ensure you ran grub-mkconfig
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

### Performance Not Improved

**Problem:** Added performance parameters but no change

**Solution:**

- Parameters affect kernel behavior, not always user-visible
- Check with specific tools (e.g., `cpupower frequency-info` for P-State)
- Combine with userspace tools (TLP, thermald) for best results

---

## Additional Resources

### Official Documentation

- [Linux Kernel Parameters](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html)
- [GRUB Documentation](https://www.gnu.org/software/grub/manual/)

### Arch Linux Resources

- [Arch Wiki: GRUB](https://wiki.archlinux.org/title/GRUB)
- [Arch Wiki: Kernel parameters](https://wiki.archlinux.org/title/Kernel_parameters)
- [Arch Wiki: Power management](https://wiki.archlinux.org/title/Power_management)

### Hardware-Specific

- [Intel Graphics Documentation](https://01.org/linuxgraphics/documentation)
- [NVIDIA Linux Driver Documentation](https://download.nvidia.com/XFree86/Linux-x86_64/latest/README/)

---

**Note:** Always backup your GRUB configuration before making changes:

```bash
sudo cp /etc/default/grub /etc/default/grub.backup
```
