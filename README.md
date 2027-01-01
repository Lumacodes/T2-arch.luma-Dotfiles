# T2 Arch + Niri Dotfiles

Public dotfiles for a **MacBook (T2 Arch Linux)** setup running **Niri**, **DankMaterialShell (DMS)**, **Ghostty**, and **Luma Vibe**.

## What's Included

### Window Manager & Shell
- **Niri** (`.config/niri/`): Scrollable-tiling Wayland compositor configuration.
- **DankMaterialShell / Quickshell** (`.config/dms/`): Status bar, control center, and custom `lumaMediaVibe` widget.
- **Waybar** (`.config/waybar/`) & **Fuzzel** (`.config/fuzzel/`): Bar & app launcher configs.
- **Matugen** (`.config/matugen/`): Material You / wallpaper-driven color generation.

### Terminal & Editor
- **Ghostty** (`.config/ghostty/`) + **Starship** (`.config/starship.toml`): Terminal & clean prompt config.
- **Neovim** (`.config/nvim/`): Editor configuration.
- **Fastfetch** (`.config/fastfetch/`) & **Cava** (`.config/cava/`): System info & audio visualizer.
- **xremap** (`.config/xremap/`): Key remapping.

### Custom Scripts (`.local/bin/`)
- `luma-vibe` (+ `.config/luma-vibe/`): PipeWire/CAVA 60fps audio-reactive vibe engine for DMS.
- `ghostty-harmonize`: Syncs Ghostty & Starship colors with the current theme.
- `t2-pinch-overview`: Touchpad pinch gesture for Niri overview.
- `t2-gpu-status` / `t2-gpu-toggle`: T2 MacBook GPU status & switching helpers.

## Installation

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

> Existing configs in `~/.config/` are backed up with a `.bak` suffix before symlinking.
