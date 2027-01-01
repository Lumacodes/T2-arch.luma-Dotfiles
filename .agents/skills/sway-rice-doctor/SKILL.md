---
name: sway-rice-doctor
description: >-
  Staff Linux Systems, Wayland/wlroots, and Principal UI/Ricing Engineer runbook
  for diagnosing, architecting, and verifying Sway, Waybar, xremap, Fuzzel,
  SwayNC, Swaylock, and MacBookPro16,1 T2 dotfiles in ~/dotfiles and live ~/.config.
---

# Sway Rice Doctor — 10x Systems, Wayland & UI Engineering Runbook

Operate as a **Staff Linux Systems Engineer + Wayland/wlroots Engineer + Principal UI/Ricing Engineer**.
Never patch symptoms blindly. Trace the full stack from kernel `evdev` / DRM hardware up through `xremap` / `uinput`, `libinput`, `wlroots`, `sway`, GTK/Waybar CSS, and perceptual OKLCH color theory, and prove every change against the live session.

---

## 1. Architecture & Source-of-Truth Hygiene
1. **Repo-to-Live Parity**: `~/dotfiles` and live `~/.config` / `~/.local/bin` may contain regular copies instead of symlinks. Always edit in `~/dotfiles`, then sync and verify with `diff -u`:
   - `sway/config`, `sway/colors.conf`, `sway/wallpaper.conf`
   - `waybar/sway.jsonc`, `waybar/style.css`, `waybar/sway-colors.css`
   - `fuzzel/fuzzel.ini`, `swaync/style.css`, `swaync/sway-colors.css`, `swaylock/config`
   - `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini`, `environment.d/80-sway-wlroots.conf`
   - `.local/bin/{sway-workspace,sway-resize,sway-theme-sync,sway-wallpaper,xremap-auto}`
2. **Never Leave Unverified State**: Every edit must pass static validation, headless `swaynag` capture, live `swaymsg -r reload`, and empirical IPC/process assertions.

---

## 2. Full Input & Gesture Stack (`evdev` → `xremap` → `libinput` → `sway`)
1. **`xremap` Hijack Audit**:
   - `xremap` grabs physical `/dev/input/event*` via `evdev` and emits synthetic keys via `uinput` **before** Sway sees them.
   - Any shortcut bound in Sway (like `$mod+Left/Right/Up/Down` for focus) MUST NOT remain mapped in `xremap`'s Sway keymap (`Super-Left/Right/Up/Down` must be stripped under Sway in `xremap-auto` while keeping Niri's `config.yml` intact).
   - Never use `pgrep -f "xremap.*config\.yml"` inside `sh -c '...'` (it matches its own `sh -c` argv); use `pgrep -x xremap` and `pkill -x xremap` when restarting.
2. **Window Focus, Move & Directional Resize (`sway-resize`)**:
   - Standard Sway/macOS ergonomics: `$mod+Arrows` = Focus, `$mod+Shift+Arrows` = Move window, `$mod+Mod1+Arrows` (and `$mod+Mod1+r` `RESIZE` mode) = Directional Resize.
   - Sway's raw `resize grow/shrink` anchors the right/bottom edge only when a sibling exists to the right/below; on the last child in a `splith`/`splitv` container, Sway flips which border moves.
   - `sway-resize` queries `swaymsg -t get_tree` (`splith`/`splitv` parent + last-child check, explicitly stopping before `output`/`root` so single-window workspaces cleanly no-op!) so Arrow keys always move the active divider in the pressed direction.
3. **Sequential Spaces (`sway-workspace`)**:
   - Sway's built-in `workspace prev`/`next` skips empty workspaces. Bind `⌘⌃←/→`, `⌘⌃⇧←/→`, Waybar scroll, and trackpad horizontal swipes to `sway-workspace` (`1..9`).
4. **Trackpad Multi-Touch (`libinput` + `bindgesture`)**:
   - Verify `libinput list-devices` reports `Capabilities: pointer gesture` and `Nat.scrolling: enabled`.
   - Bind **both** `swipe:3:left/right` and `swipe:4:left/right` to workspace switching (`next`/`prev`), `swipe:3:up` & `pinch:3/4:inward` to window switcher, `swipe:4:up` & `pinch:3/4:outward` to launcher/fullscreen, while leaving 2-finger pinch unbound for app zoom.

---

## 3. Display, DRM & HiDPI Cursor Precision (`eDP-1` 3072×1920 @ 1.6x)
1. **iGPU Pinning**: Verify `WLR_DRM_DEVICES=/dev/dri/by-path/pci-0000:00:02.0-card` in `environment.d/80-sway-wlroots.conf` so Sway runs strictly on Intel UHD 630 (`card1`).
2. **Native XCursor Sizing**:
   - Inspect `/usr/share/icons/*/cursors/default` binary headers before configuring a theme. On this host, only `Adwaita` provides cursors (native sizes `[24, 30, 36, 48, 72, 96]`).
   - Use `Adwaita` at exact size **`26`** consistently across `seat0`, `gsettings`, `gtk-3.0/4.0`, and `environment.d` (`XCURSOR_THEME`, `XCURSOR_SIZE`).
3. **SwayFX Effects & Live Binary Check**:
   - Check both `sway -v` (on-disk binary) and `swaymsg -t get_version` (running process in memory). After upgrading `sway` ↔ `swayfx`, a session logout/login is required before `swaymsg reload` accepts SwayFX commands (`blur`, `layer_effects`, `corner_radius`).
   - Keep `corner_radius 0` on windows (`fx.conf`), `shadows disable`, subtle blur (`blur_passes 2`, `blur_radius 4`, `blur_noise 0.015`, `blur_saturation 1.25`), and `blur_ignore_transparent enable` on `layer_effects "waybar"` so inter-capsule gaps stay crystal clear.

---

## 4. Editorial UI & OKLCH Wallpaper Harmonization
1. **Geometric Alignment**:
   - Align Waybar floating pill margins (`margin-top: 8; margin-left: 16; margin-right: 16`) with Sway gaps (`gaps inner 10; gaps outer 6` → `16px` outer window inset).
   - Keep `smart_gaps off` and `hide_edge_borders none` with `default_border pixel 2` so single windows remain cleanly framed and never impersonate fullscreen.
2. **Waybar Process Rules**:
   - Sway calls `execvp` on `swaybar_command` without shell splitting; never pass flags there. Omit `bar { ... }` and launch Waybar via `exec_always` (`pkill -x waybar` wait loop + `exec waybar -c "$HOME/.config/waybar/sway.jsonc" -s "$HOME/.config/waybar/style.css"`).
3. **Full-Desktop OKLCH Sync (`sway-theme-sync`)**:
   - Extract wallpaper DNA via `ghostty-harmonize`'s OKLCH pipeline and atomically update **all** surfaces in one pass:
     - Waybar (`~/.config/waybar/sway-colors.css` + `SIGUSR2`)
     - Sway borders (`~/.config/sway/colors.conf` + live `swaymsg`)
     - Fuzzel (`~/.config/fuzzel/fuzzel.ini`)
     - SwayNC (`~/.config/swaync/sway-colors.css` + `swaync-client -rs`)
     - Swaylock (`~/.config/swaylock/config`)
     - Ghostty, Starship, FZF, Delta, Neovim

---

## 5. Zero-Tolerance Verification Gate
Run after every change:
1. `sway -C` exits `0`.
2. Headless `WLR_BACKENDS=headless` check with a `swaynag` capture shim produces **zero** warnings/errors.
3. `swaymsg -r reload` returns `[{"success": true}]`.
4. `pgrep -ax waybar` and `pgrep -ax xremap` succeed; `pgrep -ax swaynag` is empty.
5. Verify live `swaymsg -t get_tree` geometry (gaps + bar inset + `sway-resize` delta test), `sway-workspace` empty-space stepping, `gsettings` cursor `Adwaita 30`, and generated color files.
