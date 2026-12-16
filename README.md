# Halo - hyprland

My daily-driver Hyprland desktop on Arch: black and white, translucent glass, with snap-to-edge window sizing. The config is written in Lua (Hyprland 0.57) and the panels are custom Quickshell ones: a Tasksheet that syncs with Google Calendar, Quick Commands, a clock panel, and a media panel with a 6-band EQ. Waybar and Rofi handle the bar and menus, and wallpapers can be live videos. Everything machine-specific lives in one host file per machine, so it runs on other Arch installs, and `install.sh` sets it up in one command.

<p align="center"><img src="assets/demo.gif" alt="halo demo" width="900"></p>
<p align="center"><a href="assets/demo.mp4">Full demo video (MP4)</a></p>

<p align="center"><img src="screenshots/desktop.png" width="100%"></p>

<table>
<tr><td align="center"><a href="screenshots/tasksheet.png"><img src="screenshots/thumbs/tasksheet.png" width="280"></a><br>Tasksheet</td><td align="center"><a href="screenshots/quick.png"><img src="screenshots/thumbs/quick.png" width="280"></a><br>Quick Commands</td><td align="center"><a href="screenshots/wallpaper.png"><img src="screenshots/thumbs/wallpaper.png" width="280"></a><br>Wallpaper picker</td></tr>
<tr><td align="center"><a href="screenshots/clock.png"><img src="screenshots/thumbs/clock.png" width="280"></a><br>Clock panel</td><td align="center"><a href="screenshots/media.png"><img src="screenshots/thumbs/media.png" width="280"></a><br>Media + EQ</td></tr>
</table>


> Hyprland 0.57 with a **Lua config** (`hypr/hyprland.lua`). Everything machine-specific (monitors, audio devices, optional features) lives in one host file per machine, so the same config runs on my desktop and on other Arch installs.

## Features

- **Clean glass look** — frosted Waybar pills, Rofi menus and notifications, silver animated window borders, translucent kitty and a pill-style Starship prompt.
- **Live wallpapers** — `wall` handles images (fade transitions) and looping videos (auto-pause when covered), one per monitor, with a cover-flow picker.
- **Tasksheet panel** — tasks and integrated Google Calendar events in keybind activated floating panel, auto-synced every 5 minutes.
- **Quick Commands panel** — one-click command shortcuts for everyday system tasks (update, restart audio, reload bar, Bluetooth reconnect, backups).
- **Media + EQ** — a media HUD for currently playing audio and 6-band PipeWire equalizer with presets.
- **Smart window sizing** — step a window through preset sizes, drag to an edge or corner to snap, send windows to another workspace without following them.
- **Clock panel** — month calendar, weather, system stats and upcoming tasks from the central bar clock.
- **Better volume keys** — fine 1% steps with gradual speed multipliers when held, with a small on-screen indicator and an output switcher.
- **Custom cursor** — a glossy dot cursor with a light trail.
- **Projector mode** — a per-monitor colour/sharpness shader toggled with one key.
- **Built-in help** — a keybind cheat sheet generated live from the config, plus `learn`, a terminal trainer that teaches Linux commands through daily missions.

## Keybinds (main ones)

| Keys | Action |
|---|---|
| `SUPER + R` | App launcher |
| `SUPER + T` | Tasksheet |
| `SUPER + X` | Quick Commands |
| `SUPER + SHIFT + W` | Wallpaper picker |
| `SUPER + -` / `SUPER + =` | Step window size |
| `SUPER + drag` | Drag to an edge or corner to snap |
| `SUPER + V` | Float / tile |
| `SUPER + CTRL + 1–9` | Send window to workspace (stay here) |
| `SUPER + S` | Scratchpad |
| `SUPER + Z` | Audio visualizer |
| `SUPER + F1` | Keybind cheat sheet |
| `SUPER + F9` | Projector mode |

## Layout

```
config/hypr/         Hyprland (Lua), theme, shaders
config/hypr/hosts/   one file per machine: monitors + feature flags (default.lua, halo.lua)
config/waybar/       bar, styles, power menu
config/rofi/         launcher + dropdown themes
config/quickshell/   panels: tasksheet, quick commands, media, EQ, wallpaper picker, cursor trail
config/mako/         notifications
config/kitty/        terminal
config/cava/         visualizer
config/pipewire/     equalizer filter chain
config/starship.toml prompt
bin/                 scripts (wall, vol, quick, keyhelp, clockpanel, projector-mode, eqctl, learn ...)
share/               panel helpers
```

## Install on your own machine

Needs Arch Linux (or an Arch-based distro) with a working Hyprland 0.57+ setup. `install.sh` installs the packages the config uses (`pacman`, plus `paru` or `yay` for AUR packages if you have one — otherwise it lists them), backs up anything it would replace, then symlinks the configs and scripts from the checkout.

```bash
git clone -b portable https://github.com/f967vQkOxbAIMa1H/halo-hyprland.git
cd halo-hyprland
./install.sh --dry-run    # prints everything it would do, changes nothing
./install.sh
```

Options: `--dry-run`, `--yes` (no pacman prompts), `--no-packages` (link only). It is safe to run again. Replaced files go to `~/.config-backup-<timestamp>`. The links point into the checkout, so keep the folder where it is.

**Host file.** The first run creates `config/hypr/hosts/<your-hostname>.lua` from `default.lua`, with `laptop` and `nvidia` switched on if it finds a battery or an NVIDIA card. Edit it for your monitors (`hyprctl monitors` lists the names), then run `./install.sh` again. If no file matches your hostname, `hosts/default.lua` is used (one auto-placed monitor, every feature off).

**Feature flags** go in the host file, one `name = true/false` per line:

| Flag | Turns on |
|---|---|
| `projector` | SUPER+F9 projector shader and its monitor rule |
| `eq` | PipeWire EQ, EQ panel (set the output sink name in `config/pipewire`) |
| `jbl` | Bluetooth speaker quick commands |
| `boot_windows` | "Boot Windows" quick commands (`efibootmgr`) |
| `wazuh` | Wazuh lab quick commands (Docker) |
| `laptop` | touchpad settings, battery and backlight in Waybar |
| `nvidia` | NVIDIA Wayland environment variables |
| `wallpaper_engine` | reserved, nothing uses it yet |

Quick commands for a disabled feature stay in the list but just say how to enable them.

**Laptops.** Brightness and volume keys (`brightnessctl`, `wpctl`), tap-to-click and disable-while-typing, and battery and backlight modules in Waybar come with the `laptop` flag. For lid behaviour (suspend, ignore when docked) set `HandleLidSwitch` in `/etc/systemd/logind.conf`. NVIDIA needs a driver package (`nvidia-open-dkms` or `nvidia-dkms`) and `nvidia-drm.modeset=1`; the installer tells you if none is installed.

**Manual install.** Copy `config/*` into `~/.config/` and `bin/*` into `~/.local/bin/`, and write a `config/hypr/hosts/<hostname>.lua`. Main dependencies: hyprland, waybar, rofi, quickshell, mako, kitty, starship, awww, mpvpaper, pipewire, wireplumber, playerctl, cava, grim, ffmpeg, wl-clipboard, libnotify, python, brightnessctl, papirus-icon-theme, Inter and JetBrainsMono Nerd Font.

## Machines

- **halo** — desktop, two monitors plus a projector, PipeWire EQ, Bluetooth speaker, Windows dual-boot, Wazuh lab. Host file: `hosts/halo.lua`.
- **laptop** — next up; starts from `default.lua` with the `laptop` flag.

## Not included

Wallpapers, personal tasks and calendar links, and anything private. The Tasksheet reads a calendar iCal link from `~/.config/halo-sched/ics_url` — add your own. Scripts that live outside this repo (`screenclip`, `learn`, the wallpaper picker's thumbnail cache) are not installed, so those keys do nothing until you add them.

## Credits
- Wallpaper carousel inspired by 43pr's ["That one desktop setup"](https://www.youtube.com/watch?v=kYZ5mkGuQEg) ([dotfiles](https://github.com/43PR/dotfiles)).
- Carousel thumbnails use [hyprquickpaper](https://github.com/iamsurjog/hyprquickpaper) by iamsurjog (install it for `wallpick`).

## See also

Bilröst - hyprland, a colour-shifting sibling setup (coming soon).
