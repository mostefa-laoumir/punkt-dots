# Punkt

My Arch + Hyprland desktop. Black, white, one red, dot-matrix type, and a light
variant one key away. Built on top of the JaKooLit Hyprland dots
(Hyprland 0.57, Lua config).

![Desktop: the wallpaper is a live clock with date and weather](screenshots/desktop.png)

The rings are a clock: the inner ring fills every minute, the next every hour
(the red dot is the current minute), the third over the day. Time, date and
weather sit in the middle.

| | |
| --- | --- |
| ![Launcher](screenshots/launcher.png) Launcher, `Super + D` | ![Actions menu](screenshots/actions.png) Actions menu, `Super + X` |
| ![Control centre](screenshots/control-centre.png) Control centre, `Super + Shift + N` | ![Shortcut sheet](screenshots/shortcuts.png) Shortcut sheet, `Super + H` |
| ![Calendar](screenshots/calendar.png) Calendar, click the clock | ![Power menu](screenshots/power-menu.png) Power menu |
| ![Lock screen](screenshots/lock.png) Lock screen | ![Terminal](screenshots/terminal.png) Terminal |

The terminal logo morphs through a name and back, forever, without blocking the prompt:

![Animated dot logo](screenshots/logo.gif)

### Light

`Super + T` flips everything.

![Light desktop](screenshots/light-desktop.png)

| | |
| --- | --- |
| ![Light launcher](screenshots/light-launcher.png) | ![Light control centre](screenshots/light-control-centre.png) |

## Install on a fresh Arch

```sh
sudo pacman -S git
git clone https://github.com/mostefa-laoumir/punkt-dots.git ~/punkt-dots
cd ~/punkt-dots
./install.sh
```

Then log out and back in. The installer:

1. installs the packages in `packages/` (official repos, then the AUR through `yay`),
2. copies `config/` into `~/.config` (anything it replaces is moved to `~/.config/pre-punkt-backup-<date>/`),
3. installs the Doto font, the wallpapers, the zsh prompt and `~/.zshrc`,
4. downloads Papirus icons and switches their folders to grey,
5. installs the login-screen theme (needs sudo).

Options: `--no-packages`, `--no-sddm`, `--no-icons`. Run `./install.sh --help`.

The installer has not been run on a clean machine yet. Read it before you trust it.

## Using it

| Key | What |
| --- | --- |
| `Super + D` | app launcher |
| `Super + X` | actions menu (screenshot, record, Wi-Fi, Bluetooth, wallpaper, ...) |
| `Super + H` | shortcut sheet |
| `Super + T` | light / dark |
| `Super + W` | wallpaper menu (live clock, rings, grid, arc, own pictures) |
| `Super + Shift + N` | control centre |

Every item on the bar is a control: scroll `VOL` / `BRI`, click `NET` / `BT`,
click the clock for a calendar, the red dot for the power menu.

## What is where

See [`config/punkt/README.md`](config/punkt/README.md) for a file-by-file map.
Helper scripts are in `config/punkt/scripts/`.

## Machine-specific bits

- `config/hypr/monitors.lua` is my three-monitor layout; redo it with `nwg-displays`.
- `config/hypr/lua/monitor_fixes.lua` and `config/hypr/UserScripts/ResetDP1.sh`
  work around a USB-C monitor that freezes on NVIDIA. Harmless elsewhere.
- Battery `BAT1` and backlight `nvidia_0` are named in the Waybar and swaync configs.
- `packages/` is everything that was explicitly installed on my machine, not a minimal list.

## Credits

- Base configuration: [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots)
- Login theme: based on [Keyitdev/sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) (GPL-3.0-or-later; its licence is in `sddm/simple_sddm_2/`)
- Fonts: [Doto](https://fonts.google.com/specimen/Doto) (OFL, included), Space Grotesk, JetBrains Mono
- Icons: [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) (downloaded by the installer)
