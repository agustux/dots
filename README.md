# No Bloat Dotfiles
Minimal, lightweight Hyprland/Sway dotfiles for Arch, in Catppuccin Mocha.

- Portable: displays, GPU driver and undervolt support are detected at runtime, not hardcoded.
- NVIDIA support, including 580-series drivers when needed.
- Battery first: tlp, intel-undervolt and NVIDIA D3cold power-off.

## Requirements:
- (Minimal profile) Arch Linux
- Internet connection

This should preferably run after a clean arch install

## Quickstart:
```
curl -f https://raw.githubusercontent.com/agustux/dots/main/install.sh | bash -s -- <flags>
```
## Flags:
### Desktop environment
| Flag | Description |
|---|---|
| `--hypr` | Install Hyprland (default when neither `--gnome` nor `--sway` is given) |
| `--sway` | Install Sway; add `--hypr` to also install Hyprland |
| `--gnome` | Install GNOME (not included in `--extra`) and switch the display manager from ly to GDM<br>Add `--hypr`/`--sway` for a WM |

### Hardware / drivers
| Flag | Description |
|---|---|
| `--nvidia` | Install NVIDIA drivers/config even if no NVIDIA GPU is detected (auto-detected otherwise)<br>With `--update`, installs the NVIDIA config the same way |
| `--graphics` | Install Mesa/Vulkan + lib32 graphics stack (included in `--extra`) |

### Optional software
| Flag | Description |
|---|---|
| `--foot` | Install foot instead of Ghostty as the terminal |
| `--virt` | Install VirtualBox, DKMS host modules, Guest Additions ISO, and Oracle extension pack<br>+ Docker CLI (Compose, Buildx): socket-activated, published ports bind localhost by default |
| `--print` | Install CUPS printing and Avahi/mDNS discovery (not included in `--extra`) |
| `--extra` | Most things: `--sway --hypr --graphics --nvidia`<br>+ all-vendor GPU/microcode and extra tools<br>Skips the NVIDIA GPU checks: always installs the current driver |

### Install behavior
| Flag | Description |
|---|---|
| `--noswap` | Skip creating the 4GB swapfile, for really storage-constrained systems |
| `--update` | Only update dotfiles (for existing installs) |

The installer may modify your system configuration and will install
packages. Review install.sh before running it if you want to see exactly
what will be changed.

## Hyprland

The default session. Both WMs can be installed side by side (`--hypr --sway`); pick one at the display manager.

- Per-machine overrides (e.g. terminal) go in the untracked `~/.config/hypr/local.lua`, created by the installer.
- Only Hyprland has pseudotiling.

## Sway

Kept at parity with Hyprland where Sway allows it. Both configs are always deployed, even if only one WM is installed.

- Per-machine overrides (e.g. terminal) go in the untracked `~/.config/sway/local.conf`, created by the installer.
- `/usr/local/bin/sway` wraps the stock binary so ly's "Sway" entry gets the same GPU, VA-API, cursor and Qt env as Hyprland. If Sway is installed, `--update` updates the wrapper.
- Reload the config with `Super + Shift + R`.

## GPU detection

Both WMs source their GPU env from `~/.config/scripts/gpu-env.sh` at session start (Hyprland via `hyprland.lua`, Sway via `sway-session`).

- Render GPU: the card driving the connected internal panel (eDP/LVDS), else the `boot_vga` card, else the first card.
- Multi-GPU: the compositor is pinned to it (`AQ_DRM_DEVICES` / `WLR_DRM_DEVICES`).
- `LIBVA_DRIVER_NAME` follows the render GPU's vendor; unknown vendors (VMs) are left to autodetect.
- If NVIDIA is loaded but not rendering, EGL is pinned to Mesa so the dGPU can reach D3cold. Offload with `env -u __EGL_VENDOR_LIBRARY_FILENAMES prime-run <app>`.

## Keybinds

`Super` is the main modifier.

### Apps

| Keys | Action |
|---|---|
| `Super + Q` | Terminal (Ghostty, or foot if used `--foot`) |
| `Super + E` | File manager (Nautilus) |
| `Super + B` | Browser (Brave Origin) |
| `Super + R` | Launcher (rofi) |
| `Super + W` | Toggle Waybar |
| `Super + Shift + Q` | Lock session |
| `Super + M` | Exit Hyprland |
| `Super + Shift + R` | Reload config (Sway only; Hyprland reloads on save) |

### Screenshots

| Keys | Action |
|---|---|
| `Print` | Region |
| `Alt + Print` | Window |
| `Super + Print` | Primary output |
| `Super + Shift + P` | Region |
| `Super + Alt + P` | Window |
| `Super + Ctrl + P` | Primary output |

### Windows

| Keys | Action |
|---|---|
| `Super + C` | Close |
| `Super + P` | Pseudotile |
| `Super + T` | Toggle split |
| `Super + V` | Toggle floating |
| `Super + F` | Toggle fullscreen |
| `Super + H/J/K/L` | Focus left/down/up/right |
| `Super + Shift + H/J/K/L` | Swap window left/down/up/right |
| `Super + LMB drag` | Move |
| `Super + RMB drag` | Resize |
| `Super + Ctrl + R` | Resize mode: `H`/`L` shrink/grow width, `K`/`J` shrink/grow height, `Esc`/`Enter` exits |

### Workspaces

| Keys | Action |
|---|---|
| `Super + 1–0` | Switch to workspace 1–10 |
| `Super + Shift + 1–0` | Move window to workspace 1–10 |
| `Super + Scroll` | Cycle workspaces |
| 3-finger swipe | Switch workspace |
| `Super + S` | Toggle scratchpad |
| `Super + Shift + S` | Move window to scratchpad |

![Example of my rice](https://github.com/agustux/dots/blob/main/assets/2026-09-11-142304_hyprshot.png)
