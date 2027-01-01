# T2 Arch + Niri Dotfiles (`MacBookPro16,1`)

Dotfiles, rice, custom DMS widgets, Firefox theme, and T2 MacBook Pro hardware tweaks for **Arch Linux (T2)** running **Niri**, **DankMaterialShell (DMS)**, **Ghostty**, and **Firefox**.

---

## Screenshots

| Desktop & DMS Bar | Niri Overview |
| :---: | :---: |
| ![Desktop & DMS Bar](assets/desktop-clean.png) | ![Niri Overview](assets/niri-overview.png) |

| Ghostty + Fastfetch + Starship | Firefox (Obsidian Sage Rice) |
| :---: | :---: |
| ![Ghostty Terminal](assets/ghostty-terminal.png) | ![Firefox Rice](assets/firefox-rice.png) |

<p align="center">
  <strong>DMS Top Bar — <code>lumaMediaVibe</code> + <code>t2GpuSwitch</code> (ECO / dGPU Live Telemetry)</strong><br/>
  <img src="assets/dms-bar-gpuswitch.png" alt="DMS Bar with lumaMediaVibe and t2GpuSwitch"/>
</p>

---

## Stack Overview

| Component | Details |
| :--- | :--- |
| **Hardware** | MacBook Pro 16,1 (T2 chip, `3072x1920 @ 1.6x` -> `1920x1200` logical, Intel iGPU + AMD Radeon Pro 5300M) |
| **Compositor** | [Niri](https://github.com/YaLTeR/niri) (daily scrollable-tiling) + [Sway](https://swaywm.org/) (ultra-lightweight iGPU-only battery mode) |
| **Shell / Bar / Greeter** | [DankMaterialShell (DMS)](https://github.com/AvengeMedia/DankMaterialShell) + `dms-greeter` via `greetd` + custom Quickshell plugins |
| **Terminal & Prompt** | [Ghostty](https://ghostty.org/) (`BlexMono Nerd Font`, frosted `0.80` opacity) + [Starship](https://starship.rs/) + `bash` |
| **Browser Rice** | Firefox custom `userChrome.css`, `userContent.css`, and `user.js` (*Obsidian Sage Editorial* palette synced to DMS/Matugen) |
| **Color Engine** | [Matugen](https://github.com/InioX/matugen) (`dankcolors` across Ghostty, GTK 3/4, Qt6, Firefox, Neovim, FZF, Niri) |
| **Editor** | [Neovim](https://neovim.io/) (`craftzdog`-inspired config with LSP, Treesitter, dashboard, and `dankcolors`) |
| **Input & Touch Bar** | `xremap` (system-wide macOS `⌘` shortcuts outside terminals) + `tiny-dfr` Touch Bar layout + 4/5-finger pinch Overview (`t2-pinch-overview`) |

---

## Repository Structure

```text
.
├── .config/
│   ├── cava/                 # Audio visualizer shaders & themes
│   ├── dgop/                 # DMS system monitor color palette
│   ├── dms/                  # DankMaterialShell settings, profiles, and plugins:
│   │   ├── plugins/lumaMediaVibe/  # Unified MPRIS media + FFT visualizer + Vibe toggle
│   │   ├── plugins/t2GpuSwitch/    # Top-bar iGPU / dGPU switcher widget
│   │   └── plugins/dankActions     # Custom DMS actions plugin
│   ├── fastfetch/            # System info config
│   ├── fuzzel/               # App launcher config
│   ├── ghostty/              # Ghostty config + dankcolors / solarized-osaka themes
│   ├── gtk-3.0/ & gtk-4.0/   # Matugen GTK theming (dank-colors.css)
│   ├── luma-vibe/            # Luma Vibe Engine config & Quickshell overlay
│   ├── matugen/              # Wallpaper-driven color generation templates
│   ├── niri/                 # Niri config.kdl + DMS modular KDL includes
│   ├── nvim/                 # Neovim config (plugins, LSP, keymaps, dankcolors)
│   ├── mpv/                  # VA-API Intel iGPU hardware-accelerated video config
│   ├── qt6ct/                # Qt6 Obsidian Sage palette & configuration
│   ├── sakura/               # Fallback terminal config
│   ├── starship.toml         # Clean emoji-free Starship prompt
│   ├── sway/                 # Battery-first, iGPU-only Sway config with macOS shortcuts
│   ├── swaylock/             # Minimalist Obsidian Sage lockscreen
│   ├── swaync/               # Obsidian Sage Control Center (sliders, MPRIS, DND)
│   ├── systemd/user/         # User services (xremap.service, t2-pinch-overview.service)
│   ├── waybar/               # Floating pill Waybar (sway.jsonc + config.jsonc + Obsidian Sage CSS)
│   └── xremap/               # macOS Command (Super) keybindings for GUI apps
├── .local/bin/
│   ├── ghostty-harmonize     # Syncs Ghostty & Starship palettes with DMS/Matugen
│   ├── luma-vibe             # PipeWire + CAVA 16-band 60fps FFT + kick/beat DSP daemon
│   ├── sway-bt-menu          # Fuzzel Bluetooth power & device menu
│   ├── sway-cliphist         # Fuzzel clipboard history picker (cliphist)
│   ├── sway-eco-init         # Enforces Intel iGPU-only, RAPL 35W/60W & balanced EPP
│   ├── sway-idle-dim         # Safe 2m display dim (never brightens dim screens)
│   ├── sway-idle-suspend     # Battery-only 15m auto-suspend (skips when on AC)
│   ├── sway-powermenu        # Obsidian Sage fuzzel power menu
│   ├── sway-shot             # macOS-style screenshots (full / region / window)
│   ├── sway-wallpaper        # Fuzzel wallpaper picker for Sway
│   ├── sway-window-switcher  # macOS Cmd+Tab / Opt+Tab window switcher via fuzzel
│   ├── t2-gpu-status         # Reports active iGPU/dGPU state, max temp & SMC watts
│   ├── t2-gpu-toggle         # Switches environment.d GPU preference (iGPU / dGPU)
│   ├── t2-pinch-overview     # libinput 4/5-finger pinch gesture -> Niri overview
│   └── xremap-auto           # Auto-selects xremap-niri or xremap-wlroots per session
├── firefox/
│   ├── chrome/
│   │   ├── userChrome.css    # Obsidian Sage vertical tabs, floating/clean URL bar & toolbar
│   │   └── userContent.css   # Matching dark new-tab & internal pages styling
│   └── user.js               # Smooth MSD trackpad physics, WebRender, compact UI, no clutter
├── scripts/                  # T2 MacBook Pro Arch Linux setup & optimization scripts
│   ├── fix-network.sh        # Jio NAT64 IPv6 priority + BCM4364 Wi-Fi powersave off
│   ├── fix-touchbar.sh       # USB reset helper for 05ac:8302 appletbdrm Touch Bar
│   ├── optimize-arch.sh      # Arch/T2 system optimizations
│   ├── setup-all-extras.sh   # Installs wl-clip-persist/yazi/btop & enables T2 Touch ID
│   ├── setup-mbp16-extras.sh # Thunderbolt idle power + MBP16,1 community tweaks
│   ├── setup-plymouth.sh     # Installs Obsidian Sage Retina Plymouth boot theme
│   ├── setup-tiny-dfr.sh     # Touch Bar tweaks (no outlines + double-tap Fn flip)
│   ├── setup-uinput.sh       # Grants input-group /dev/uinput access for xremap
│   └── thermal-fix.sh        # Thermal/RAPL/fan tuning helper for MBP16,1
├── system/                   # Reference /etc and /usr/local/bin configs for T2 Arch
│   ├── etc/
│   │   ├── greetd/           # dms-greeter + niri-greeter.kdl
│   │   ├── modprobe.d/       # apple-gmux, i915, thunderbolt idle power
│   │   ├── systemd/system/   # rapl-limit, touchbar-fix, t2fanrd & tiny-dfr drop-ins
│   │   ├── tiny-dfr/         # Touch Bar button layout (config.toml)
│   │   └── udev/rules.d/     # NVMe scheduler & AMDGPU power management rules
│   ├── plymouth/obsidian-sage/ # Custom Retina Obsidian Sage boot splash theme
│   └── usr/local/bin/        # fix-touchbar.sh, set-rapl-limits.sh, t2-thermal-mode
├── .bashrc                   # Mac-sharp bash config (live T2 GPU env sync, eza/bat/zoxide/starship)
├── .bash_profile             # Login shell environment
└── install.sh                # Automated symlink installer (backs up existing files to *.bak)
```

---

## Highlights & Custom Features

### 1. Firefox Bar & UI Rice (`firefox/`)
- **Obsidian Sage Editorial** theme matched to DMS/Matugen and Ghostty (`#0b0f0c` / `#aeceb8`).
- Tuned for `3072x1920 @ 1.6x` HiDPI scaling using `Inter` + `IBM Plex Mono`.
- Snappy expand-on-hover vertical tabs (`110ms`), macOS-style spring trackpad overscroll physics (`apz.overscroll.enabled`, `msdPhysics`), GPU WebRender, and stripped telemetry/sponsored clutter.

### 2. Custom DMS Bar Widgets & Luma Vibe (`.config/dms/plugins/`, `.local/bin/`)
- **Luma Media & Vibe (`lumaMediaVibe`)**: Unified MPRIS media pill with album art aura, live PipeWire + CAVA 16-band FFT visualizer, and quick mouse gestures (right-click toggles Vibe Mode, middle-click play/pause, scroll skips tracks).
- **T2 GPU Switch (`t2GpuSwitch`)**: Live top-bar telemetry (`ECO` / `dGPU` / `AUTO`, max CPU/GPU temp °C, and Apple SMC `PSTR` system power in Watts) with one-click switching between **ECO** (Intel iGPU routing, AMD DPM `low`, runtime PM `auto`, RAPL `35W/60W`, `power-saver`/`balanced`) and **PERF / dGPU** (AMD Radeon Pro 5300M DPM `high`, RAPL `45W/75W`, `performance` profile, and `DRI_PRIME` / `MESA_VK_DEVICE_SELECT` / `VK_ICD_FILENAMES` via `~/.config/environment.d/90-t2-gpu.conf`, auto-synced into shells by `.bashrc`).

### 3. macOS Muscle Memory on Niri (`.config/xremap/`, `.config/ghostty/`, `.local/bin/t2-pinch-overview`)
- **`xremap`**: Maps `Super+C/V/X/Z/A/F/T/W/L/R/...` to standard Linux app shortcuts in GUI apps while **excluding terminals** so Ghostty keeps native `super+*` splits/tabs and Unix `Ctrl+C`.
- **Touchpad & Touch Bar**: `t2-pinch-overview` binds 4/5-finger pinch gestures to Niri's Overview (`Mission Control`), alongside `tiny-dfr` Touch Bar configuration and `appletbdrm` wake/init fixes.

---

## Installation

### 1. User Dotfiles & Firefox Rice
```bash
git clone https://github.com/Lumacodes/T2-arch.luma-Dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

`install.sh` safely backs up any existing non-symlinked configs to `*.bak`, links `.bashrc`, `.bash_profile`, `.config/*`, `.local/bin/*`, user systemd units, and automatically detects your Firefox `*.default*` profile under `~/.config/mozilla/firefox` or `~/.mozilla/firefox`.

### 2. Enable User Services
```bash
systemctl --user enable --now xremap.service t2-pinch-overview.service
```

### 3. Optional: T2 MacBook Pro (`MacBookPro16,1`) System Tweaks
Review the scripts in `scripts/` and files in `system/` before applying—they are **not** installed automatically by `install.sh` since they modify `/etc` and `/usr/local/bin` for T2 hardware (Touch Bar `appletbdrm`, `t2fanrd`, RAPL limits, `apple-gmux`, `amdgpu` PM, and `greetd`).
