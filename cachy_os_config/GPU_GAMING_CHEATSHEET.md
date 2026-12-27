# CachyOS GPU, Gaming & Video Acceleration Cheat Sheet

**Last Updated:** December 2026
**Hardware Profile:** ASUS X507UF — Intel i5-8250U, Intel UHD 620 (Kabylake Gen9) iGPU + NVIDIA GeForce MX130 (Maxwell GM108, 2 GB VRAM)
**Software:** CachyOS, KDE Plasma (Wayland), BTRFS, `nvidia-580xx-dkms`, `nvidia-prime`
**Difficulty:** Beginner to Intermediate

Quick, copy-paste reference for running games on the NVIDIA dGPU, keeping the browser's video decoding on the Intel iGPU, and fixing slow or laggy game launches under Proton.

**Related guides:**

- [ASUS X507UF Performance & Power Guide](asus_x_507_uf_readme.md) — TLP, governors, NVIDIA power settings
- [GRUB Parameters](GRUB_PARAMETERS.md) — kernel flags used on this machine
- [Installed Packages & Recommendations](../linux-packages/PACKAGES.md) — what is installed and what to add
- [QOL & Performance Tips](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md) — why BTRFS is slow with constant writes, finding GPU hogs, taming `steamwebhelper`, more gaming tweaks

---

## Which GPU Does What

| Workload                         | GPU                 | Why                                                                     |
| -------------------------------- | ------------------- | ----------------------------------------------------------------------- |
| Desktop, KWin, browsers, YouTube | Intel UHD 620       | Has a hardware video decoder (H.264, HEVC, VP9); low power              |
| Games, Blender viewport, CUDA    | NVIDIA MX130        | Faster 3D; run with `prime-run`                                         |
| Video decoding on NVIDIA         | **Not available**   | GM108 has no NVDEC/NVENC block, so `libva-nvidia-driver` does nothing   |

Rule of thumb: **only games and 3D apps go on NVIDIA**. Forcing a browser onto the MX130 just heats it up and falls back to CPU decoding.

> **Other systems:** Check your GPUs with `lspci -k | grep -A3 -E "VGA|3D"`. Intel + AMD or AMD + AMD hybrids use `DRI_PRIME=1 <app>` (or `switcherooctl launch <app>`) instead of `prime-run`. A desktop or single-GPU laptop needs neither. NVIDIA GTX 10xx/16xx and newer do have NVDEC, so `libva-nvidia-driver` is useful there.

---

## 1. American Truck Simulator: Resolution & Launch Options

### Best 16:10 resolutions (no black bars or stretching)

- **1080p equivalent:** `1920 x 1200 (8:5)`
- **Lower for higher FPS:** `1680 x 1050 (8:5)` → `1440 x 900 (8:5)` → `1280 x 800 (8:5)`

Pick the 8:5 entries in the in-game dropdown; 16:9 modes (`1920 x 1080`) letterbox or stretch on a 16:10 panel.

> **Other systems:** Find your panel's native mode with `kscreen-doctor -o` and keep the same aspect ratio when going lower. For a 16:9 panel: `1920 x 1080` → `1600 x 900` → `1366 x 768` / `1280 x 720`.

### Steam launch options

_Right-click American Truck Simulator → Properties → General → Launch Options_

```text
prime-run %command% -mm_pool_size 1024 -nointro
```

- `prime-run` — runs the game on the NVIDIA MX130 instead of the Intel iGPU (provided by `nvidia-prime`).
- `-mm_pool_size 1024` — sets the SCS engine's memory-manager pool (in MB). It is a common tweak for low-memory systems; compare load times and stutter with and without it, because its effect on VRAM use is not documented by SCS.
- `-nointro` — skips intro videos for faster startup.

> **Other systems:** On Intel + AMD or AMD + AMD hybrids replace `prime-run` with `DRI_PRIME=1`. On a single-GPU machine drop it and start the line with `%command%`. With 4 GB+ VRAM, `-mm_pool_size` can be dropped or raised (e.g. `2048`).

With `gamemode` and `mangohud` installed (see [PACKAGES.md](../linux-packages/PACKAGES.md#recommended-additions)), the full line becomes:

```text
prime-run gamemoderun mangohud %command% -mm_pool_size 1024 -nointro
```

### Recommended in-game settings for 2 GB VRAM

- **Scaling:** 75% or 100% (never above 100%)
- **Texture quality:** Medium
- **Vegetation / grass density:** Low to Medium — recent ATS updates raised vegetation memory use, and overflowing 2 GB into system RAM causes slideshow lag

> **Other systems:** With 4 GB VRAM, High textures and Medium vegetation are usually fine; with 6 GB+, start at High/Ultra and lower only if MangoHud shows VRAM near full. Integrated-only GPUs share system RAM, so stay at Low/Medium and 75% scaling.

### Steam UI VRAM fix

Open **Steam → Settings → Interface** and turn **off** _"Enable GPU accelerated rendering in web views"_. This stops the Steam client from holding ~370 MiB of NVIDIA VRAM at idle. More Steam client tweaks (Low Performance Mode, `-silent`, not launching Steam itself with `prime-run`): [QOL Tips → Steam & steamwebhelper](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md#4-steam--steamwebhelper). On GPUs with 4 GB+ VRAM this matters less; leave it on if the Steam UI feels sluggish.

---

## 2. Clearing Game & Shader Caches (When Laggy or Slow to Boot)

**Close Steam completely before running these.** ATS's Steam app ID is `270880`.

> **Other systems / other games:** Replace `270880` with the game's app ID (it is the number in the game's Steam store URL, or `ls ~/.local/share/Steam/steamapps/compatdata`). Euro Truck Simulator 2 is `227300`. Flatpak Steam keeps everything under `~/.var/app/com.valvesoftware.Steam/.local/share/Steam/` instead of `~/.local/share/Steam/`.

```bash
ATS_PFX=~/.local/share/Steam/steamapps/compatdata/270880/pfx
ATS_DOCS="$ATS_PFX/drive_c/users/steamuser/Documents/American Truck Simulator"
```

> Fish shell (CachyOS default): use `set ATS_PFX ~/.local/share/Steam/steamapps/compatdata/270880/pfx` and `set ATS_DOCS "$ATS_PFX/drive_c/users/steamuser/Documents/American Truck Simulator"` instead.

**Delete Steam's compiled shader cache for ATS:**

```bash
rm -rf ~/.local/share/Steam/steamapps/shadercache/270880
```

**Delete ATS's internal game cache (keeps save profiles):**

```bash
rm -rf "$ATS_DOCS/cache"
```

**Reset the Proton prefix if startup stays broken (back up `profiles` first):**

```bash
cp -a "$ATS_DOCS/profiles" ~/ats-profiles-backup-$(date +%Y%m%d)
rm -rf ~/.local/share/Steam/steamapps/compatdata/270880
```

Steam rebuilds the prefix on next launch. A `C:\windows\system32\explorer.exe` process in `nvidia-smi` or `btop` during that first launch is Proton initialising the new prefix — the first boot after a reset is slow, later boots are normal.

**Check the game log for which GPU was used and any startup errors:**

```bash
grep -iE "gfx|dx11|adapter|error|warning" "$ATS_DOCS/game.log.txt"
```

Under `[dx11]` it should name **NVIDIA GeForce MX130**. If it says Intel UHD/HD Graphics or `llvmpipe`, `prime-run` is not reaching the game — re-check the launch options.

### BTRFS: disable Copy-on-Write on the shader cache

BTRFS slows down when Proton/DXVK writes thousands of small shader-cache files. `chattr +C` only applies to files created **after** it is set, so clear the cache first, then set the attribute on the empty directory:

```bash
rm -rf ~/.local/share/Steam/steamapps/shadercache/*
chattr +C ~/.local/share/Steam/steamapps/shadercache
lsattr -d ~/.local/share/Steam/steamapps/shadercache   # should show the 'C' flag
```

`+C` disables compression and checksums for those files, which is fine for a disposable cache. Do not set it on directories holding data you care about. Why CoW hurts constantly rewritten files, and other folders worth flagging: [QOL Tips → BTRFS & Storage](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md#2-btrfs--storage).

> **Other systems:** Only BTRFS needs this. On ext4 or XFS skip `chattr +C` — check your filesystem with `findmnt -no FSTYPE ~`.

### Proton version

If a `proton-cachyos` or Proton Experimental build makes the game slower or crash, pin a stable release (Properties → Compatibility → _Force the use of a specific Steam Play compatibility tool_) such as **Proton 9.0** or **10.0**. Use `protonup-qt` to install GE-Proton builds if needed.

---

## 3. NVIDIA MX130 Monitoring & Power

**Temperature, VRAM, and processes using the GPU:**

```bash
nvidia-smi
```

**Live view every 2 seconds while gaming:**

```bash
watch -n 2 nvidia-smi
```

`nvtop` (see recommended packages) shows the Intel and NVIDIA GPUs together with history graphs. While driving, confirm `amtrucks.exe` is listed and GPU temperature stays **below 85 °C**.

**Persistence daemon (faster GPU wake-up, fewer first-frame stalls):**

```bash
sudo systemctl enable --now nvidia-persistenced
```

Trade-off: persistence keeps the driver initialised, so the dGPU draws a little power even when idle. On this laptop the [TLP config](01-custom.conf) already excludes the NVIDIA GPU from runtime PM, so the extra battery cost is small. Disable it (`sudo systemctl disable --now nvidia-persistenced`) if you mostly run on battery.

> **Maxwell note:** `nvidia.NVreg_DynamicPowerManagement=3` in the [GRUB config](grub) only powers the GPU fully off on Turing (GTX 16xx/RTX 20xx) and newer. On the MX130 it has no effect, which is expected — not a misconfiguration.

**Run any program on the NVIDIA GPU:**

```bash
prime-run <program-name>
```

**Verify which GPU a program gets:**

```bash
glxinfo -B | grep "OpenGL renderer"             # Intel (default)
prime-run glxinfo -B | grep "OpenGL renderer"   # should say NVIDIA GeForce MX130
prime-run vulkaninfo --summary | grep deviceName
```

(`glxinfo` is in `mesa-utils`, `vulkaninfo` in `vulkan-tools`.)

**Driver branch:** NVIDIA 590+ dropped Maxwell/Pascal support, which is why this machine uses `nvidia-580xx-dkms`. Do not switch to `nvidia-open` or the regular `nvidia-dkms` — they will not drive the MX130.

> **Other systems:** Pick the driver by GPU generation (`lspci -nn | grep -i nvidia`, then look the chip up):
>
> - Turing (GTX 16xx / RTX 20xx) and newer → `nvidia-open-dkms` (CachyOS: `chwd` / `cachyos-kernel-manager` picks it automatically)
> - Maxwell / Pascal (GTX 9xx / 10xx, MX1xx/MX2xx/MX3xx) → `nvidia-580xx-dkms`
> - Kepler (GTX 6xx/7xx) and older → `nvidia-470xx-dkms` from the AUR, or the in-kernel `nouveau` driver
> - AMD → nothing to install; Mesa (`mesa`, `vulkan-radeon`) is the driver

---

## 4. Intel iGPU: Hardware Video Acceleration (YouTube / Brave)

**Install the Intel VA-API driver and tools:**

```bash
sudo pacman -S --needed intel-media-driver libva-utils intel-gpu-tools
```

> **Other systems:**
>
> - Intel Broadwell (5th gen) and newer → `intel-media-driver` (iHD)
> - Intel Haswell (4th gen) and older → `libva-intel-driver` (i965) and `LIBVA_DRIVER_NAME=i965`
> - AMD → VA-API ships with `mesa` (`LIBVA_DRIVER_NAME=radeonsi`); monitor with `nvtop` or `radeontop` instead of `intel_gpu_top`
> - NVIDIA-only GTX 10xx/16xx and newer → `libva-nvidia-driver` (`LIBVA_DRIVER_NAME=nvidia`)

**Verify VA-API is active:**

```bash
vainfo
```

Look for `Driver version: Intel iHD driver` and profiles such as `VAProfileH264Main`, `VAProfileHEVCMain`, `VAProfileVP9Profile0`.

If `vainfo` picks the NVIDIA VA-API driver or fails, force the Intel driver system-wide:

```bash
echo 'LIBVA_DRIVER_NAME=iHD' | sudo tee -a /etc/environment
```

Log out and back in for it to apply.

**Monitor the iGPU engines live (watch the `Video` row during playback):**

```bash
sudo intel_gpu_top
```

`Video 0.00%` while a YouTube video plays means decoding is happening on the CPU.

### Enable VA-API in Brave on Wayland

Create or edit `~/.config/brave-flags.conf`:

```bash
nano ~/.config/brave-flags.conf
```

Paste (one flag per line):

```text
--enable-features=VaapiVideoDecoder,VaapiVideoEncoder,VaapiIgnoreDriverChecks,AcceleratedVideoDecodeLinuxGL
--ozone-platform-hint=auto
```

Save (`Ctrl+O`, `Enter`), exit (`Ctrl+X`), then fully restart Brave:

```bash
killall brave
```

> **Other systems:** Chromium reads `~/.config/chromium-flags.conf` and Google Chrome reads `~/.config/chrome-flags.conf`, with the same lines. Firefox needs no flags — VA-API is on by default; check `about:support` → _Media_. On an X11 session drop the `--ozone-platform-hint=auto` line.

Verify:

- `brave://version` → **Command Line** should include the flags above. If not, your Brave package reads a different flags file (check the package's launcher script with `pacman -Ql <brave-package> | grep bin/`).
- `brave://gpu` → **Video Decode** should read _Hardware accelerated_.

### Block AV1 on YouTube

Kabylake decodes H.264, HEVC and VP9 in hardware but **not AV1**. If YouTube serves AV1, Brave falls back to CPU decoding even with VA-API working.

Install the **enhanced-h264ify** extension and tick **Block AV1** only. Leave VP9 unblocked so 1080p60/1440p still decode in hardware.

> **Other systems:** Intel Tiger Lake (11th gen) / Arc and newer, AMD RX 6000 / Ryzen 6000 and newer, and NVIDIA RTX 30xx and newer decode AV1 in hardware. Skip this step on those — check with `vainfo | grep -i av1`.

After restarting Brave, play a video and re-check `sudo intel_gpu_top` — the `Video` row should rise above 0% and CPU usage should drop.

---

## 5. Package Management Quick Reference

| Command                         | Shows                                                                      |
| ------------------------------- | -------------------------------------------------------------------------- |
| `pacman -Qe`                    | All explicitly installed packages                                          |
| `pacman -Qet`                   | Explicit packages that nothing else depends on (your top-level choices)    |
| `pacman -Qm`                    | Foreign packages — AUR or manually built, not in any configured repo       |
| `pacman -Qqen`                  | Explicit packages from official/CachyOS repos, names only                  |
| `pacman -Q`                     | Every installed package, including dependencies                            |
| `pacman -Q \| grep -i <word>`   | Search installed packages by keyword (or `pacman -Qs <word>`)              |
| `pacman -Qi <pkg>`              | Details, including **Required By** and install reason                      |

**Save the package list into this repo** (writes `linux-packages/package-lists/`):

```bash
bash linux-packages/scripts/save-package-list.sh        # from the repo root
```

Without a clone (writes to `~/package-lists`):

```bash
# Save package lists
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/linux-packages/scripts/save-package-list.sh -o /tmp/save-package-list.sh && bash /tmp/save-package-list.sh
```

See [Installed Packages & Recommendations](../linux-packages/PACKAGES.md) for the full inventory, restore commands, and suggested additions/removals.

---

## Quick Troubleshooting

| Symptom                                   | Check                                                                      |
| ----------------------------------------- | -------------------------------------------------------------------------- |
| Game runs at iGPU-level FPS               | `game.log.txt` adapter line; launch options contain `prime-run %command%`  |
| Huge stutter after driving a few minutes  | VRAM full in `nvidia-smi` → lower textures/vegetation, disable Steam web-view GPU rendering |
| First launch takes minutes                | Normal after cache/prefix reset; shader cache is rebuilding                |
| YouTube CPU usage high                    | `intel_gpu_top` Video row, `brave://gpu`, AV1 blocked                      |
| `vainfo` errors                           | `intel-media-driver` installed? `LIBVA_DRIVER_NAME=iHD` set?               |
