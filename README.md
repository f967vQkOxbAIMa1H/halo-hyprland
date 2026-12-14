# halo — Hyprland on Arch

Minimal aesthetic daily-driver desktop: black-and-white, translucent, snap-tile Hyprland setup with custom panels and scripts built on Quickshell, Waybar and Rofi.

<p align="center"><img src="assets/demo.gif" alt="halo demo" width="900"></p>
<p align="center"><a href="assets/demo.mp4">Full demo video (MP4)</a></p>

<p align="center"><img src="screenshots/desktop.png" width="100%"></p>

<table>
<tr><td align="center"><a href="screenshots/tasksheet.png"><img src="screenshots/thumbs/tasksheet.png" width="280"></a><br>Tasksheet</td><td align="center"><a href="screenshots/quick.png"><img src="screenshots/thumbs/quick.png" width="280"></a><br>Quick Commands</td><td align="center"><a href="screenshots/wallpaper.png"><img src="screenshots/thumbs/wallpaper.png" width="280"></a><br>Wallpaper picker</td></tr>
<tr><td align="center"><a href="screenshots/clock.png"><img src="screenshots/thumbs/clock.png" width="280"></a><br>Clock panel</td><td align="center"><a href="screenshots/media.png"><img src="screenshots/thumbs/media.png" width="280"></a><br>Media + EQ</td></tr>
</table>


> Hyprland 0.57 with a **Lua config** (`hypr/hyprland.lua`). Monitor names and audio devices are for my hardware — change them for yours.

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

## Install

There is no installer — copy what you want:

```bash
cp -r config/* ~/.config/
cp bin/* ~/.local/bin/
```

Then reload with `hyprctl reload`.

**Main dependencies:** hyprland, waybar, rofi-wayland, quickshell, mako, kitty, starship, awww, mpvpaper, pipewire, wireplumber, playerctl, cava, grim, ffmpeg, wl-clipboard, libnotify, python, papirus-icon-theme, Inter and JetBrainsMono Nerd Font.

## Not included

Wallpapers, personal tasks and calendar links, and anything private. The Tasksheet reads a calendar iCal link from `~/.config/halo-sched/ics_url` — add your own.

## Credits
- Wallpaper carousel inspired by 43pr's ["That one desktop setup"](https://www.youtube.com/watch?v=kYZ5mkGuQEg) ([dotfiles](https://github.com/43PR/dotfiles)).
- Carousel thumbnails use [hyprquickpaper](https://github.com/iamsurjog/hyprquickpaper) by iamsurjog (install it for `wallpick`).
