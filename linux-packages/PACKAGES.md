# Installed Packages & Recommendations

**Last Updated:** December 2026
**System:** ASUS X507UF (i5-8250U, Intel UHD 620 + NVIDIA MX130 2 GB), CachyOS, KDE Plasma (Wayland), BTRFS

This page records which packages are installed on the main machine, groups them by purpose, and lists what to add, configure, or remove for better performance on this hardware.

> **Other systems:** The inventory is specific to this machine. The recommendations below each carry an **Other systems** note for AMD/other-NVIDIA hardware. Save your own lists with [`save-package-list.sh`](scripts/save-package-list.sh) rather than reusing `installed-packages.txt`.

**Files:**

| File                                                                         | Contents                                                  |
| ---------------------------------------------------------------------------- | --------------------------------------------------------- |
| [`package-lists/installed-packages.txt`](package-lists/installed-packages.txt) | Snapshot of `pacman -Qet` (top-level packages, with versions) |
| `package-lists/pkglist-native.txt`                                           | Repo packages, names only (created by the script)         |
| `package-lists/pkglist-foreign.txt`                                          | AUR/foreign packages, names only (created by the script)  |
| [`scripts/save-package-list.sh`](scripts/save-package-list.sh)               | Regenerates all of the above                              |

---

## Keeping the List Up to Date

Run on the CachyOS machine from the repo root after installing or removing software:

```bash
bash linux-packages/scripts/save-package-list.sh
git diff -- linux-packages/package-lists
git add linux-packages/package-lists && git commit -m "Update package lists"
```

Without a clone (bash, zsh, fish), the lists are written to `~/package-lists` (or pass another folder):

```bash
# Save package lists to ~/package-lists
curl -fsSL https://raw.githubusercontent.com/cjmaaz/ArchStarterPack/master/linux-packages/scripts/save-package-list.sh -o /tmp/save-package-list.sh && bash /tmp/save-package-list.sh
```

### Rebuilding a system from the lists

```bash
# Official + CachyOS repo packages
sudo pacman -S --needed - < linux-packages/package-lists/pkglist-native.txt

# AUR / foreign packages
paru -S --needed - < linux-packages/package-lists/pkglist-foreign.txt
```

If a package was renamed or dropped from the repos, pacman stops with `target not found`; remove that line and rerun.

### Important caveat about `pacman -Qet`

`-t` hides explicitly installed packages that another package depends on. For example, `steam`, `nvidia-580xx-utils` and `mesa` do not appear in the snapshot because `cachyos-gaming-applications` or `nvidia-580xx-dkms` pull them in. **"Not in the list" does not mean "not installed"** — check with:

```bash
pacman -Q <package>          # installed?
pacman -Qi <package> | grep -E "Install Reason|Required By"
```

---

## Inventory by Category

Snapshot of 155 top-level packages, grouped by purpose. Versions are in [`installed-packages.txt`](package-lists/installed-packages.txt).

**CachyOS base & boot:** `base`, `cachyos-fish-config`, `cachyos-grub-theme`, `cachyos-hello`, `cachyos-hooks`, `cachyos-kde-settings`, `cachyos-kernel-manager`, `cachyos-keyring`, `cachyos-micro-settings`, `cachyos-mirrorlist`, `cachyos-v3-mirrorlist`, `cachyos-v4-mirrorlist`, `cachyos-packageinstaller`, `cachyos-plymouth-bootanimation`, `cachyos-zsh-config`, `hwdetect`, `intel-ucode`, `linux-cachyos-bore-headers`, `linux-cachyos-lts-headers`, `grub-hook`, `grub-btrfs-support`, `efitools`, `rebuild-detector`, `reflector`, `octopi`, `man-pages`, `ex-vi-compat`

**Themes & fonts:** `cachyos-emerald-kde-theme-git`, `cachyos-iridescent-kde`, `cachyos-nord-kde-theme-git`, `awesome-terminal-fonts`, `cantarell-fonts`, `noto-color-emoji-fontconfig`, `ttf-fira-code`, `ttf-opensans`

**Graphics & GPU:** `nvidia-580xx-dkms`, `nvidia-prime`, `libva-nvidia-driver`, `intel-gpu-tools`

**Gaming:** `cachyos-gaming-applications`, `protonup-qt`

**Power & thermals:** `thermald`, `cpupower`, `powertop`

**Storage & filesystems:** `btrfs-assistant`, `gparted`, `fsarchiver`, `dmraid`, `duf`, `nfs-utils`, `ifuse`, `cdemu-daemon`, `mdf2iso`

**Monitoring & hardware info:** `btop`, `glances`, `hwinfo`, `lshw`, `lsscsi`, `sg3_utils`, `plasma-systemmonitor`, `pv`

**System services:** `haveged`, `ntp`, `profile-sync-daemon`

**Networking & VPN:** `netctl`, `networkmanager-openvpn`, `xl2tpd`, `bridge-utils`, `plasma-firewall`, `qbittorrent`

**Audio, Bluetooth & firmware:** `alsa-firmware`, `alsa-utils`, `sof-firmware`, `pavucontrol`, `bluez-hid2hci`, `bluez-utils`

**Printing (Brother DCP-T820DW):** `brother-dcpt820dw`, `cups-pdf`, `foomatic-db-engine`, `foomatic-db-nonfree`, `splix`, `system-config-printer` — see [Brother setup](../brother_dcp-t820dw/BROTHER_PRINTER_SETUP_README.md)

**KDE desktop & utilities:** `plasma-login-manager`, `kdeplasma-addons`, `kde-gtk-config`, `kwallet-pam`, `plasma-browser-integration`, `plasma-thunderbolt`, `dolphin`, `ark`, `gwenview`, `kcalc`, `kfind`, `spectacle`, `ffmpegthumbnailer`, `libgsf`, `qt6-wayland`, `libwnck3`, `xorg-xinit`, `xorg-xinput`, `xorg-xkill`

**Terminal & CLI tools:** `alacritty`, `yazi`, `lazygit`, `gitui`, `github-cli`, `tree-sitter-cli`, `libconfig` (used by [LogiOps](../logiops/readme.md))

**Browsers:** `brave-origin-bin`, `zen-browser-bin`, `ladybird`

**Communication & mail:** `discord`, `signal-desktop`, `thunderbird`

**Editors & IDEs:** `code`, `zed`, `intellij-idea-oss`, `pycharm-community-edition`, `netbeans`, `kdevelop`, `qtcreator`, `zeal`, `meld`, `qgit`

**Development toolchain:** `nvm` (see [Node setup](../node_started/README.md)), `maven`, `terraform`, `docker`, `docker-compose`, `dbeaver`, `pgadmin4`, `android-tools`, `arduino-cli`, `arduino-ide-bin`, `rpi-imager`

**Virtualization:** `virt-manager`, `virt-viewer` — see [VM module](../vm/README.md)

**Graphics, 3D & CAD:** `blender`, `freecad`, `kicad`, `krita`, `gimp`, `digikam`

**Video & media:** `davinci-resolve`, `kdenlive`, `shotcut`, `haruna`, `vlc`

**Notes, reading & productivity:** `obsidian`, `notion-app-electron`, `anki`, `apostrophe`, `calibre`, `xournalpp`, `z-library-bin`

---

## Recommended Additions

Check first with `pacman -Q <pkg>`; several of these may already be present as dependencies of `cachyos-gaming-applications` or CachyOS meta packages. `--needed` skips anything already installed. How to put these tools to use (GPU monitoring, GameMode/MangoHud, pacman QOL settings) is covered in [QOL & Performance Tips](../system-optimization/QOL_AND_PERFORMANCE_TIPS.md).

### Video acceleration & GPU tooling

```bash
sudo pacman -S --needed intel-media-driver libva-utils vulkan-intel lib32-vulkan-intel \
    mesa-utils vulkan-tools nvtop switcheroo-control
```

| Package                                 | Why on this laptop                                                                 |
| --------------------------------------- | ---------------------------------------------------------------------------------- |
| `intel-media-driver`                    | VA-API (iHD) driver for Kabylake — hardware H.264/HEVC/VP9 decoding in browsers and `haruna`/`vlc` |
| `libva-utils`                           | `vainfo` to verify VA-API works                                                    |
| `vulkan-intel`, `lib32-vulkan-intel`    | Vulkan on the iGPU; DXVK/Proton and 32-bit games need the lib32 variant            |
| `mesa-utils`, `vulkan-tools`            | `glxinfo` / `vulkaninfo` to verify which GPU `prime-run` selects                   |
| `nvtop`                                 | One live monitor for both the Intel and NVIDIA GPU                                 |
| `switcheroo-control`                    | Adds _"Launch using Dedicated Graphics Card"_ to KDE's right-click menu; enable with `sudo systemctl enable --now switcheroo-control` |

> **Other systems:**
>
> - AMD iGPU/dGPU: swap `intel-media-driver vulkan-intel lib32-vulkan-intel` for `vulkan-radeon lib32-vulkan-radeon` (VA-API comes with `mesa`).
> - Intel Haswell or older: use `libva-intel-driver` instead of `intel-media-driver`.
> - Single-GPU machines: `switcheroo-control` is not needed.

Also confirm the 32-bit NVIDIA userspace is present (Proton needs it for most games):

```bash
pacman -Q lib32-nvidia-580xx-utils || pacman -Ss nvidia-580xx
```

> **Other systems:** Turing+ NVIDIA uses `lib32-nvidia-utils`. AMD and Intel get 32-bit support from `lib32-mesa` plus the `lib32-vulkan-*` package above.

### Gaming

```bash
sudo pacman -S --needed gamemode lib32-gamemode mangohud lib32-mangohud
sudo usermod -aG gamemode "$USER"   # then log out and back in
```

- `gamemode` — while a game runs, switches the CPU to the performance governor and raises game priority. Works alongside TLP, unlike CachyOS's `game-performance` wrapper, which needs `power-profiles-daemon`.
- `mangohud` — FPS, frame-time, VRAM and temperature overlay. Use `mangohud %command%` in Steam launch options.

Combined ATS launch line: see [GPU & Gaming Cheat Sheet](../cachy_os_config/GPU_GAMING_CHEATSHEET.md#steam-launch-options).

### Power management: pick one manager

The [ASUS X507UF guide](../cachy_os_config/asus_x_507_uf_readme.md) and [`01-custom.conf`](../cachy_os_config/01-custom.conf) are written for **TLP**, but `tlp` is not in the snapshot, so the machine is probably running CachyOS's default `power-profiles-daemon`. Check:

```bash
pacman -Q tlp power-profiles-daemon
systemctl is-active tlp power-profiles-daemon
```

- To follow the ASUS guide: `sudo pacman -S --needed tlp tlp-rdw` (pacman will offer to remove `power-profiles-daemon` — accept), then apply `01-custom.conf`.
- To stay on `power-profiles-daemon`: skip TLP and use KDE's power profile switcher plus `game-performance %command%` in Steam instead of `gamemoderun`.

Running both at once makes them fight over the CPU governor and EPP settings.

### Process scheduling & BTRFS health

```bash
pacman -Q ananicy-cpp cachyos-ananicy-rules   # CachyOS usually ships these
sudo systemctl enable --now ananicy-cpp

sudo pacman -S --needed compsize
sudo compsize -x /                            # real on-disk size with zstd compression

sudo systemctl enable --now btrfs-scrub@-.timer   # monthly data-integrity scrub of /
sudo systemctl enable --now fstrim.timer           # weekly SSD TRIM
```

- `ananicy-cpp` with CachyOS rules lowers the priority of background work (compilers, indexers) so games and the desktop stay responsive.
- Monthly scrub detects silent corruption early; `btrfs-assistant` (already installed) shows the results.

> **Other systems:** On ext4/XFS skip `compsize` and the scrub timer (both are BTRFS-only); `fstrim.timer` still applies to any SSD. On Arch without CachyOS repos, install `ananicy-cpp` and `cachyos-ananicy-rules-git` from the AUR.

---

## Configure What Is Already Installed

These packages are installed but do nothing until enabled or configured.

| Package               | Action                                                                                         |
| --------------------- | ---------------------------------------------------------------------------------------------- |
| `profile-sync-daemon` | Keeps browser profiles in RAM (faster browser, fewer SSD writes). `psd` once to create `~/.config/psd/psd.conf`, set `BROWSERS=(brave)`, then `systemctl --user enable --now psd` |
| `thermald`            | `sudo systemctl enable --now thermald`                                                         |
| `cpupower`            | TLP and `power-profiles-daemon` already set the governor; `cpupower.service` (configured in `/etc/default/cpupower`) is only needed if neither runs |
| `nvidia-prime`        | Provides `prime-run`; nothing to enable                                                        |
| `docker`              | Prefer socket activation to save boot time and RAM: `sudo systemctl disable docker.service && sudo systemctl enable --now docker.socket` |
| `virt-manager`        | Same idea for libvirt: `sudo systemctl enable --now libvirtd.socket` instead of `libvirtd.service` |
| `cups` (via printing packages) | `sudo systemctl enable --now cups.socket` instead of `cups.service`                   |
| `btrfs-assistant`     | Set up Snapper snapshots for `/` so `grub-btrfs-support` can boot into a snapshot after a bad update |

Check what currently starts at boot and how long it takes:

```bash
systemd-analyze blame | head -20
systemctl list-unit-files --state=enabled
```

---

## Removal Candidates

Review before removing; `sudo pacman -Rns <pkg>` also removes their now-unused dependencies.

| Package               | Why it is likely unneeded                                                                         |
| --------------------- | ------------------------------------------------------------------------------------------------- |
| `libva-nvidia-driver` | VA-API via NVDEC, but the MX130 (GM108) has no NVDEC. It can also confuse VA-API driver selection |
| `haveged`             | Entropy daemon made redundant by the kernel's built-in jitter entropy (since 5.6)                 |
| `ntp`                 | `systemd-timesyncd` already syncs time; running both conflicts. If you keep `ntp`, disable timesyncd |
| `netctl`              | Alternative network manager; NetworkManager is in use (`networkmanager-openvpn`). Both active can fight over interfaces |
| `dmraid`              | Legacy BIOS fake-RAID support; not used on a single-SSD laptop                                    |
| `xorg-xinit`          | Only for `startx`; the session starts through `plasma-login-manager` on Wayland                   |

> **Other systems:** Keep `libva-nvidia-driver` on NVIDIA GTX 10xx/16xx and newer (they have NVDEC). Keep `dmraid` if you use BIOS fake-RAID, and `xorg-xinit` if you start an X11 window manager with `startx`.

Check before removing:

```bash
systemctl is-enabled haveged ntpd systemd-timesyncd
netctl list                     # no profiles listed = netctl unused
pacman -Qi libva-nvidia-driver | grep "Required By"
```

### Overlap worth reviewing

Not wrong, but each extra app costs disk space and update time:

- **IDEs:** `code`, `zed`, `intellij-idea-oss`, `pycharm-community-edition`, `netbeans`, `kdevelop`, `qtcreator`
- **Browsers:** `brave-origin-bin`, `zen-browser-bin`, `ladybird`
- **Video editors:** `davinci-resolve`, `kdenlive`, `shotcut` — Resolve needs a CUDA GPU with well over 2 GB VRAM and is several GB on disk; on the MX130, `kdenlive` (with VA-API on the iGPU) is usually the faster choice
- **Git GUIs:** `lazygit`, `gitui`, `qgit`
- **System monitors:** `btop`, `glances`, `plasma-systemmonitor`

Check disk usage of the big ones:

```bash
expac -H M '%m\t%n' davinci-resolve blender freecad kicad intellij-idea-oss pycharm-community-edition netbeans | sort -h
```

(`expac` is in the official repos.)
