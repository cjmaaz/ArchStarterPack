# Quality-of-Life & Performance Tips

**Last Updated:** December 2026
**Applicable To:** CachyOS, Arch Linux, and Arch-based distributions (KDE Plasma examples)
**Difficulty:** Beginner to Intermediate

A collection of small, high-value tweaks: things that make the system feel faster, run cooler, waste less disk/VRAM, or are simply nicer to live with. Some are already applied elsewhere in this repo (marked **In this repo**). The others are well-established community recommendations, mostly from the [Arch Wiki](https://wiki.archlinux.org/title/Improving_performance) and the [CachyOS Wiki](https://wiki.cachyos.org/).

**How to use this page:** Measure first, change one thing at a time, and keep what helps. Each tip links to the detailed guide when one exists.

**Related guides:**

- [System Optimization overview](README.md) — decision tree and quick reference
- [Speed Optimization](SPEED_OPTIMIZATION.md) · [Memory Optimization](MEMORY_OPTIMIZATION.md) · [Cache Cleanup](CACHE_CLEANUP.md) · [Package Cleanup](PACKAGE_CLEANUP.md) · [Maintenance Scripts](MAINTENANCE_SCRIPTS.md)
- [GPU, Gaming & Video Acceleration Cheatsheet](../cachy_os_config/GPU_GAMING_CHEATSHEET.md)
- [Installed Packages & Recommendations](../linux-packages/PACKAGES.md)
- [ASUS X507UF Performance & Power Guide](../cachy_os_config/asus_x_507_uf_readme.md)

---

## Table of Contents

- [1. Measure Before You Tweak](#1-measure-before-you-tweak)
- [2. BTRFS & Storage](#2-btrfs--storage)
- [3. GPU Usage & Hybrid Graphics](#3-gpu-usage--hybrid-graphics)
- [4. Steam & steamwebhelper](#4-steam--steamwebhelper)
- [5. Gaming](#5-gaming)
- [6. CPU, Power & Thermals](#6-cpu-power--thermals)
- [7. Memory & Swap](#7-memory--swap)
- [8. Browser & Electron Apps](#8-browser--electron-apps)
- [9. KDE Plasma Desktop](#9-kde-plasma-desktop)
- [10. Boot & Services](#10-boot--services)
- [11. Pacman, AUR & Updates](#11-pacman-aur--updates)
- [12. Network](#12-network)
- [13. Myths & Tweaks to Avoid](#13-myths--tweaks-to-avoid)
- [Quick Checklist](#quick-checklist)
- [Sources & Further Reading](#sources--further-reading)

---

## 1. Measure Before You Tweak

You can't tell if a tweak helped without a baseline.

| What                     | Command                                                         |
| ------------------------ | --------------------------------------------------------------- |
| CPU / RAM per process    | `btop` or `htop`                                                |
| GPU load (all vendors)   | `nvtop`                                                         |
| Disk I/O per process     | `sudo iotop -o` (only processes doing I/O)                      |
| Boot time                | `systemd-analyze` and `systemd-analyze blame`                   |
| Power draw (laptop)      | `sudo powertop` → _Overview_ tab                                |
| In-game FPS / frametimes | `mangohud %command%` in Steam launch options                    |
| Temperatures             | `sensors` (from `lm_sensors`)                                   |

See [Speed Optimization → Analyze Boot Time](SPEED_OPTIMIZATION.md#analyze-boot-time) and [Memory Optimization → Checking Memory Usage](MEMORY_OPTIMIZATION.md#checking-memory-usage) for more.

---

## 2. BTRFS & Storage

### Why constant small writes are slow on BTRFS

BTRFS is **copy-on-write (CoW)**: changing a block writes a new copy elsewhere and then updates the metadata that points to it. That gives snapshots and checksums almost for free, but files that are **rewritten in place over and over** suffer:

- **Fragmentation:** a 10 GB VM image or database that gets random writes ends up in thousands of scattered extents, so reads get slower over time.
- **Write amplification:** every small update also rewrites metadata, and with snapshots the old blocks can't be freed.
- **Stutter:** shader caches, game saves, torrents and browser databases issue many small writes, which shows up as hitching on slower SSDs.

Typical offenders: VM disk images (`/var/lib/libvirt/images`), database directories (PostgreSQL/MySQL/Docker volumes), shader caches, torrent download folders, and Steam's `compatdata` prefixes.

### Fix: disable CoW (`chattr +C`) on those directories

```bash
# Only affects files created AFTER the flag is set; empty or recreate the folder first
mkdir -p ~/VMs
chattr +C ~/VMs
lsattr -d ~/VMs        # shows a 'C' when set
```

To convert an existing folder, move the data out, set `+C` on the empty folder, and copy it back (`cp --reflink=never`).

**Trade-off:** `+C` files lose BTRFS checksums and compression. Use it for caches and images you can recreate or back up separately, not for documents.

**In this repo:** shader cache example → [GPU Cheatsheet → BTRFS: disable Copy-on-Write on the shader cache](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#btrfs-disable-copy-on-write-on-the-shader-cache). VM storage → [VM Performance → Disk Images on a BTRFS Host](../vm/docs/performance.md#disk-images-on-a-btrfs-host). Swap files must be NoCoW too → [Memory Optimization → Creating Swap File on BTRFS](MEMORY_OPTIMIZATION.md#creating-swap-file-on-btrfs).

**Bonus:** put large NoCoW data in its **own subvolume** (e.g. `@vms`, `@games`) so it is excluded from root snapshots. Snapshots of constantly changing files pin old blocks and eat space fast.

### Other BTRFS tips

| Tip | Why | How |
| --- | --- | --- |
| Check real compressed size | `du` lies on compressed BTRFS | `sudo compsize -x /` |
| Keep snapshot count modest | Hundreds of snapshots slow down balance, quota and deletion | In Snapper/btrfs-assistant keep e.g. 5 hourly, 7 daily, a few pre/post pairs |
| Watch quotas (qgroups) | Quotas with many snapshots can cause long stalls | `sudo btrfs qgroup show /`; disable with `sudo btrfs quota disable /` if you don't need Snapper's space-aware cleanup |
| Monthly scrub | Finds silent corruption early | `sudo systemctl enable --now btrfs-scrub@-.timer` ([PACKAGES.md](../linux-packages/PACKAGES.md#process-scheduling--btrfs-health)) |
| Check free space properly | `df` doesn't account for metadata | `sudo btrfs filesystem usage /` |
| Mount options | `noatime` stops a write on every read; `compress=zstd` saves space and often speeds up reads | CachyOS already sets both → [Speed Optimization → Mount Options](SPEED_OPTIMIZATION.md#mount-options-optimization) |
| Avoid `autodefrag` on SSD | It rewrites data on random writes, which breaks reflinks and adds wear | Leave it off; use `chattr +C` for hot files instead |

> **Other systems:** On ext4 or XFS none of the CoW issues apply, so skip `chattr +C`, `compsize` and scrub. Check with `findmnt -no FSTYPE /`.

### General storage tips

- **TRIM:** `sudo systemctl enable --now fstrim.timer`. See [Speed Optimization → TRIM for SSDs](SPEED_OPTIMIZATION.md#trim-for-ssds).
- **I/O scheduler:** CachyOS already ships good udev rules. See [Speed Optimization → I/O Scheduler](SPEED_OPTIMIZATION.md#io-scheduler-optimization).
- **Cap the journal:** `SystemMaxUse=200M` in `/etc/systemd/journald.conf.d/size.conf`. See [Cache Cleanup → Set Journal Size Limit](CACHE_CLEANUP.md#set-journal-size-limit).
- **Find what fills the disk:** `ncdu -x /` or `dust` (also `gdu`), which are much faster than clicking around in Dolphin.
- **Avoid indexing snapshots:** add `.snapshots` to `PRUNENAMES` for `plocate`. See [Speed Optimization → Locate Database](SPEED_OPTIMIZATION.md#locate-database-optimization).

---

## 3. GPU Usage & Hybrid Graphics

### See what is using the GPU

```bash
nvtop                                   # live load, VRAM and per-process usage (Intel, AMD, NVIDIA)
nvidia-smi                              # NVIDIA: processes holding VRAM, temperature, clocks
watch -n1 nvidia-smi                    # refresh every second
sudo intel_gpu_top                      # Intel iGPU engines (Render, Video = hardware decode)
sudo fuser -v /dev/nvidia*              # every process with the NVIDIA device open
sudo lsof /dev/dri/renderD*             # processes using any GPU render node
```

If `nvidia-smi` lists a browser, Discord or `steamwebhelper` while you are not gaming, that app is wasting VRAM and power on the dGPU. Usual causes:

- **The app was started with `prime-run`** (or a `.desktop` file with `PrefersNonDefaultGPU=true`). Start it normally.
- **Steam itself was launched with `prime-run`:** then every Steam child process, including `steamwebhelper`, ends up on NVIDIA. Launch Steam normally and put `prime-run` only in each **game's** launch options. See [Section 4](#4-steam--steamwebhelper).

**In this repo:** [GPU Cheatsheet → Which GPU Does What](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#which-gpu-does-what) and [NVIDIA Monitoring & Power](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#3-nvidia-mx130-monitoring--power).

### Check whether the dGPU actually sleeps

```bash
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status   # 'suspended' = powered down
```

Replace `01:00.0` with your dGPU's address (`lspci | grep -iE "vga|3d"`). Pre-Turing NVIDIA cards (like the MX130) and dGPUs in TLP's `RUNTIME_PM_DENYLIST` will always show `active`. That is expected. On Turing+ NVIDIA or AMD dGPUs, `active` while idle means some process is holding the GPU open; find it with the `fuser` command above.

### Video decoding on the right GPU

Hardware video decoding moves YouTube/Netflix playback off the CPU and is one of the biggest battery and heat wins on a laptop. Verify with `vainfo`, then watch the **Video** engine in `intel_gpu_top` (or the decoder column in `nvtop`) while a video plays.

**In this repo:** [GPU Cheatsheet → Intel iGPU: Hardware Video Acceleration](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#4-intel-igpu-hardware-video-acceleration-youtube--brave).

> **Other systems:** On AMD hybrids, `DRI_PRIME=1 <app>` replaces `prime-run`, and `nvtop` and `lsof /dev/dri/renderD*` work the same way. On a single-GPU desktop, skip the dGPU sleep check.

---

## 4. Steam & steamwebhelper

`steamwebhelper` is the Chromium (CEF) process that draws the Steam client's store, library and overlay. It can easily take 300–600 MB of RAM and a few hundred MB of VRAM, and it keeps running while you play.

### Steam client settings that help

| Setting | Where | Effect |
| ------- | ----- | ------ |
| Disable _GPU accelerated rendering in web views_ | Settings → Interface | Stops `steamwebhelper` holding VRAM (~370 MiB measured on the MX130). **In this repo:** [GPU Cheatsheet → Steam UI VRAM fix](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#steam-ui-vram-fix) |
| Disable _hardware video decoding_ | Settings → Interface | Keeps trailers and broadcasts off the GPU (optional) |
| Disable _smooth scrolling_ and _animated avatars/frames_ | Settings → Interface / Friends | Less CPU and GPU work in the client |
| _Low Performance Mode_ and _Low Bandwidth Mode_ | Settings → Library | Lighter library page, fewer animations and downloads |
| Disable _Run Steam when my computer starts_ | Settings → Interface | Faster login, ~0.5 GB RAM back until you need Steam |
| Shader Pre-Caching | Settings → Downloads | **Keep enabled** so shaders download instead of compiling while you play. On weak CPUs, untick _Allow background processing of Vulkan shaders_ if Steam pegs the CPU while idle |

### Launch tricks

```bash
steam -silent                  # start minimized to the tray
steam -cef-disable-gpu         # force steamwebhelper onto the CPU (fixes black/flickering Steam windows on hybrid laptops)
```

To make these permanent, copy the desktop file and edit its `Exec=` line:

```bash
cp /usr/share/applications/steam.desktop ~/.local/share/applications/
nano ~/.local/share/applications/steam.desktop   # e.g. Exec=/usr/bin/steam -silent %U
```

**Don't kill `steamwebhelper`:** Steam restarts it immediately, and killing it mid-game can break the overlay and achievements. Use the settings above instead.

> **Other systems:** Flatpak Steam (`com.valvesoftware.Steam`) takes the same options. Override the launch command with `flatpak override --user` or edit its exported desktop file under `~/.local/share/flatpak/exports/share/applications/`.

---

## 5. Gaming

| Tip | How | Notes |
| --- | --- | --- |
| Run the game on the dGPU | `prime-run %command%` (NVIDIA) / `DRI_PRIME=1 %command%` (AMD) | [GPU Cheatsheet → Steam launch options](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#steam-launch-options) |
| Feral GameMode | `gamemoderun %command%` | Raises CPU governor/priority while the game runs; needs the `gamemode` group ([PACKAGES.md → Gaming](../linux-packages/PACKAGES.md#gaming)) |
| FPS cap for cooler laptops | MangoHud `fps_limit=60` in `~/.config/MangoHud/MangoHud.conf` | A stable 40–60 FPS often plays better than an uncapped number that throttles; also cuts fan noise |
| MangoHud overlay | `mangohud %command%`, toggle with `Shift_R+F12` | Shows FPS, frametime graph, CPU/GPU load, VRAM, temperatures |
| Bigger NVIDIA shader cache | `__GL_SHADER_DISK_CACHE_SIZE=10737418240 __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1 %command%` | Stops the driver evicting compiled shaders, so fewer stutters on the next launch |
| Clean stale caches when a game turns laggy | Delete the game's `shadercache/<appid>` | [GPU Cheatsheet → Clearing Game & Shader Caches](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#2-clearing-game--shader-caches-when-laggy-or-slow-to-boot) |
| Alternative Proton builds | `proton-cachyos` (CachyOS repos), or Proton-GE via `protonup-qt` | Extra fixes and codecs; try per game in Properties → Compatibility |
| `vm.max_map_count` | `sysctl vm.max_map_count` | Should already be `1048576` (Arch's default since 2024); some games crash at lower values |
| Close the browser while gaming | — | On 8 GB RAM / 2 GB VRAM systems a browser with many tabs is the most common cause of stutter |

Combined example:

```text
prime-run gamemoderun mangohud %command%
```

> **Other systems:** Drop `prime-run` on single-GPU machines. The `__GL_*` variables only affect the NVIDIA driver; Mesa (AMD/Intel) manages its own cache in `~/.cache/mesa_shader_cache` and needs no tuning.

---

## 6. CPU, Power & Thermals

| Tip | Why | Where |
| --- | --- | --- |
| Use **one** power manager | TLP and power-profiles-daemon fight over the governor and EPP | [PACKAGES.md → Power management](../linux-packages/PACKAGES.md#power-management-pick-one-manager), [Troubleshooting → TLP/PPD conflict](../docs/TROUBLESHOOTING.md#tlp-and-power-profiles-daemon-conflict) |
| Tune EPP, not the governor | With `intel_pstate`/`amd-pstate` active, EPP is the real performance/battery dial | [Speed Optimization → CPU Governor](SPEED_OPTIMIZATION.md#cpu-governor-optimization) |
| Battery charge limit (e.g. 80%) | Much slower battery wear on a laptop that is mostly plugged in | [`01-custom.conf`](../cachy_os_config/01-custom.conf), [Troubleshooting → threshold](../docs/TROUBLESHOOTING.md#battery-not-charging-past-threshold) |
| `ananicy-cpp` + CachyOS rules | Background jobs (compilers, indexers) get lower priority automatically | [PACKAGES.md → Process scheduling](../linux-packages/PACKAGES.md#process-scheduling--btrfs-health) |
| sched-ext schedulers | CachyOS can switch the CPU scheduler live (e.g. `scx_lavd` for gaming/interactive work, `scx_bpfland` for responsiveness) without rebooting | CachyOS Kernel Manager → _sched-ext_ tab; try one, compare with MangoHud |
| `thermald` (Intel) | Throttles gently before the firmware's hard limit kicks in | [ASUS guide → Section 2](../cachy_os_config/asus_x_507_uf_readme.md#2-enable-system-services) |
| Clean the fan and repaste | On a 5+ year old laptop, dust and dry thermal paste cost more performance than any software tweak | Hardware maintenance |
| Use a laptop stand | Bottom intakes need clearance; a few mm of lift can drop temperatures by several °C | — |

> **Other systems:** `thermald` is Intel-only. On AMD laptops, `ryzenadj` (AUR) can adjust power limits on supported APUs, but it is advanced and unsupported, so use it carefully.

---

## 7. Memory & Swap

- **zram is the default on CachyOS:** compressed swap in RAM, typically a 2–3× compression ratio. Check it with `zramctl`. See [Memory Optimization → CachyOS ZRAM](MEMORY_OPTIMIZATION.md#cachyos-zram-configuration).
- **Keep swappiness high with zram:** CachyOS uses `vm.swappiness=100`. The common "set swappiness to 10" advice is for **disk** swap only. See [Memory Optimization → Swappiness](MEMORY_OPTIMIZATION.md#swappiness-tuning).
- **Use an early OOM killer, not a frozen desktop:** `systemd-oomd` (enabled on many setups) kills runaway processes before the kernel thrashes. See [Memory Optimization → systemd-oomd](MEMORY_OPTIMIZATION.md#systemd-oomd-userspace-oom-killer).
- **Find the real hog:** `ps aux --sort=-%mem | head`, or sort by memory in `btop`. Browsers, Electron apps and `steamwebhelper` are the usual suspects.
- **Don't drop caches:** "free" RAM is wasted RAM, and the kernel releases page cache instantly when needed. See [Section 13](#13-myths--tweaks-to-avoid).

---

## 8. Browser & Electron Apps

| Tip | How | Where |
| --- | --- | --- |
| Hardware video decode | VA-API flags in `~/.config/brave-flags.conf` (or `chromium-flags.conf` / `chrome-flags.conf`) | [GPU Cheatsheet → Enable VA-API in Brave](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#enable-va-api-in-brave-on-wayland) |
| Block AV1 when the GPU can't decode it | `enhanced-h264ify` → block AV1 | [GPU Cheatsheet → Block AV1](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#block-av1-on-youtube) |
| Browser profile in RAM | `profile-sync-daemon` (`psd`) keeps the profile in tmpfs and syncs it back to disk periodically | [PACKAGES.md → Configure What Is Already Installed](../linux-packages/PACKAGES.md#configure-what-is-already-installed) |
| Memory Saver / tab discarding | Brave/Chrome: Settings → System → Memory Saver; Firefox discards tabs automatically under memory pressure | Big win on 8 GB RAM |
| Stop background running | Untick _Continue running background apps when closed_ | Settings → System |
| Native Wayland for Electron apps | Add `--ozone-platform-hint=auto` to `~/.config/electron-flags.conf` | Sharper text on scaled displays, less XWayland overhead; recent Electron versions do this by default |
| Fewer extensions | Each extension is a process | `brave://extensions` |

---

## 9. KDE Plasma Desktop

- **Baloo file indexer:** it can hammer disk and CPU after big file moves. Limit it to file names or turn it off:

  ```bash
  balooctl6 status
  balooctl6 config set contentIndexing no   # index names only
  balooctl6 disable                          # or turn it off completely
  ```

  You can also exclude `~/.local/share/Steam`, VM and build folders under System Settings → Search → File Search.
- **Faster animations:** System Settings → Quick Settings → _Animation speed_ slider toward "Instant" makes the desktop feel snappier with no real cost.
- **Trim autostart:** System Settings → Autostart, plus `systemctl --user list-unit-files --state=enabled`. Remove what you don't use (e.g. KDE Connect, if you don't pair a phone).
- **Desktop effects:** turning off _Blur_ and _Background contrast_ under System Settings → Desktop Effects helps noticeably on weak iGPUs.
- **Night Light, not a blue-light app:** built into System Settings → Display & Monitor → Night Light.
- **Clipboard history:** Klipper is built in (`Meta+V`), so no extra app is needed.
- **KRunner plugins:** disable unused search plugins (System Settings → Search → Plasma Search) for faster `Alt+Space`.

---

## 10. Boot & Services

| Tip | Command | Where |
| --- | --- | --- |
| Find slow units | `systemd-analyze blame` · `systemd-analyze critical-chain` | [Speed Optimization → Boot Time](SPEED_OPTIMIZATION.md#boot-time-optimization) |
| Skip waiting for the network | `sudo systemctl disable NetworkManager-wait-online.service` | Safe on desktops/laptops that don't mount network shares at boot |
| Socket-activate heavy daemons | `sudo systemctl disable --now docker.service && sudo systemctl enable docker.socket` (same for `libvirtd`, `cups`) | [PACKAGES.md → Configure What Is Already Installed](../linux-packages/PACKAGES.md#configure-what-is-already-installed) |
| Shorter GRUB timeout | `GRUB_TIMEOUT=2` in `/etc/default/grub` | [GRUB Parameters](../cachy_os_config/GRUB_PARAMETERS.md) |
| Remove unused services | `systemctl list-unit-files --state=enabled` | [Speed Optimization → Disable Unnecessary Services](SPEED_OPTIMIZATION.md#disable-unnecessary-services) |

---

## 11. Pacman, AUR & Updates

| Tip | How | Why |
| --- | --- | --- |
| Parallel downloads | `ParallelDownloads = 5` (or higher) in `/etc/pacman.conf` | Much faster updates (CachyOS may already set this) |
| Nicer output | Uncomment `Color` and add `ILoveCandy` under `[options]` | Colour plus the Pac-Man progress bar |
| Fastest mirrors | `sudo cachyos-rate-mirrors` (CachyOS) or `reflector --latest 20 --sort rate --save /etc/pacman.d/mirrorlist` | Slow mirrors are the most common cause of "slow updates" |
| Automatic cache cleanup | `sudo systemctl enable --now paccache.timer` | Keeps the last 3 versions of each package, weekly ([Cache Cleanup → paccache](CACHE_CLEANUP.md#clean-old-versions-with-paccache-recommended)) |
| Faster AUR builds | In `~/.makepkg.conf`: `MAKEFLAGS="-j$(nproc)"` and `PKGEXT='.pkg.tar'` | Use all cores and skip compressing packages you install locally |
| Read news before updating | `paru -Pw` | Shows Arch news that need manual action |
| Merge config updates | `sudo pacdiff` (from `pacman-contrib`) | Handles `.pacnew` files instead of leaving them forever |
| Snapshot before every update | `snap-pac` + Snapper (BTRFS) | A bad update becomes a rollback from the boot menu (`grub-btrfs`) |
| Downgrade a broken package | `downgrade <pkg>` (AUR) or `sudo pacman -U /var/cache/pacman/pkg/<file>` | Quick recovery |
| Keep a package list | [`save-package-list.sh`](../linux-packages/scripts/save-package-list.sh) | Rebuild a system in minutes ([PACKAGES.md](../linux-packages/PACKAGES.md#keeping-the-list-up-to-date)) |
| Remove orphans regularly | `pacman -Qdtq` | [Package Cleanup](PACKAGE_CLEANUP.md) |

---

## 12. Network

- **TCP BBR** congestion control helps on lossy Wi-Fi. See [Speed Optimization → TCP Optimization](SPEED_OPTIMIZATION.md#tcp-optimization).
- **Network-wide ad blocking** makes pages lighter on every device. See [Pi-hole module](../pi-hole/README.md) and [Speed Optimization → DNS](SPEED_OPTIMIZATION.md#dns-optimization).
- **Wi-Fi power saving:** turn it off on AC for lower latency, and on for battery (TLP's `WIFI_PWR_ON_*`, see [`01-custom.conf`](../cachy_os_config/01-custom.conf)).
- **Stream games to the TV** from the laptop. See [Steam Link setup](../networking/SteamLinkSetup.md).
- **Understand what you change:** [Networking Fundamentals](../networking/README.md).

---

## 13. Myths & Tweaks to Avoid

| Tweak | Why to skip it |
| ----- | -------------- |
| `echo 3 > /proc/sys/vm/drop_caches` on a schedule | Throws away cached files the system will read again, making things **slower**. Only useful for benchmarks ([Memory Optimization → Clearing Page Cache](MEMORY_OPTIMIZATION.md#clearing-page-cache)) |
| `vm.swappiness=10` with zram | Fights zram's design; leave CachyOS's `100` |
| `mitigations=off` | A few % in some workloads at the cost of real CPU-vulnerability protection. Not worth it on a daily driver |
| `pacman -Scc` "to free space" | Removes every cached package, so you can't downgrade after a bad update. Use `paccache` |
| `preload` | Built for spinning disks; on an SSD it mostly wastes RAM |
| Performance governor on battery | Drains the battery and heats the laptop for little gain; EPP `balance_performance` is the better middle ground |
| Copy-pasted `sysctl` "gaming" lists | Many values are outdated or already CachyOS defaults; change only what you can measure |
| Killing `steamwebhelper`, `kwin_wayland` or `plasmashell` to "free RAM" | They restart or take the session down; fix the cause instead ([Section 4](#4-steam--steamwebhelper)) |
| Enabling `autodefrag` / defragmenting BTRFS on SSD | Breaks reflinks and snapshot sharing (disk usage can balloon); use `chattr +C` on hot files instead |

---

## Quick Checklist

**One-time setup (5–10 minutes):**

- [ ] `fstrim.timer`, `paccache.timer`, `btrfs-scrub@-.timer` enabled
- [ ] `chattr +C` on VM, shader-cache and download folders (BTRFS only)
- [ ] Steam: GPU-accelerated web views off, Low Performance Mode on, Steam **not** launched with `prime-run`
- [ ] Games: `prime-run gamemoderun mangohud %command%` (+ FPS cap on laptops)
- [ ] Browser: VA-API working (`vainfo`, `intel_gpu_top` shows Video load), Memory Saver on
- [ ] Baloo set to file names only (or disabled)
- [ ] `ParallelDownloads`, `Color` in `pacman.conf`; fastest mirrors ranked
- [ ] One power manager only; battery charge limit set
- [ ] Package list saved ([`save-package-list.sh`](../linux-packages/scripts/save-package-list.sh))

**Monthly:** run the [maintenance script](MAINTENANCE_SCRIPTS.md), check `sudo btrfs filesystem usage /`, clean old snapshots, and handle `.pacnew` files with `pacdiff`.

---

## Sources & Further Reading

- Arch Wiki: [Improving performance](https://wiki.archlinux.org/title/Improving_performance) · [Btrfs](https://wiki.archlinux.org/title/Btrfs) · [Gaming](https://wiki.archlinux.org/title/Gaming) · [Hardware video acceleration](https://wiki.archlinux.org/title/Hardware_video_acceleration) · [PRIME](https://wiki.archlinux.org/title/PRIME) · [Steam/Troubleshooting](https://wiki.archlinux.org/title/Steam/Troubleshooting) · [Power management](https://wiki.archlinux.org/title/Power_management) · [Zram](https://wiki.archlinux.org/title/Zram) · [Pacman/Tips and tricks](https://wiki.archlinux.org/title/Pacman/Tips_and_tricks) · [Baloo](https://wiki.archlinux.org/title/Baloo)
- [CachyOS Wiki](https://wiki.cachyos.org/): kernels, sched-ext, gaming
- [MangoHud](https://github.com/flightlessmango/MangoHud) · [GameMode](https://github.com/FeralInteractive/gamemode) · [nvtop](https://github.com/Syllo/nvtop)
- In this repo: [Troubleshooting](../docs/TROUBLESHOOTING.md) · [FAQ](../docs/FAQ.md) · [Glossary](../docs/GLOSSARY.md) · [Learning Resources](../docs/LEARNING_RESOURCES.md)
