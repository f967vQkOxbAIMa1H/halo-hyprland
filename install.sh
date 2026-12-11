#!/usr/bin/env bash
# install.sh - set up this Hyprland config on an Arch machine.
#
#   ./install.sh [--dry-run] [--yes] [--no-packages]
#
# What it does:
#   1. installs the packages the config uses (pacman, plus paru/yay for AUR when present)
#   2. creates hypr/hosts/<hostname>.lua from default.lua if this machine has none
#   3. backs up anything it would replace to ~/.config-backup-<timestamp>
#   4. symlinks the configs and scripts from this checkout into ~/.config and ~/.local
# Safe to run again. --dry-run only prints what it would do.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DRY=0
YES=0
PKGS=1

usage() {
  cat <<'EOF'
usage: install.sh [--dry-run] [--yes] [--no-packages]
  --dry-run       print every action, change nothing
  --yes           pass --noconfirm to pacman and the AUR helper
  --no-packages   skip the package step, only link the config
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run)     DRY=1 ;;
    --yes|-y)      YES=1 ;;
    --no-packages) PKGS=0 ;;
    -h|--help)     usage; exit 0 ;;
    *)             echo "unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# run a command, or just print it with --dry-run
act() {
  if [ "$DRY" = 1 ]; then printf '[dry-run] %s\n' "$*"; else "$@"; fi
}

[ -n "${HOME:-}" ] || die "HOME is not set"
[ "$(id -u)" -ne 0 ] || die "run this as your normal user, not root (sudo is used where needed)"

if ! command -v pacman >/dev/null 2>&1; then
  say "This installer supports Arch Linux and Arch-based distros (it needs pacman)."
  say "On another distro, install the tools listed in the README by hand and link or copy"
  say "config/ into ~/.config and bin/ into ~/.local/bin."
  exit 1
fi

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
SHARE="$HOME/.local/share"
HOST=${HALO_HOSTNAME:-$(tr -d '[:space:]' < /proc/sys/kernel/hostname 2>/dev/null || true)}
HOST=$(printf '%s' "$HOST" | tr '[:upper:]' '[:lower:]')
HOST=${HOST%%.*}
[ -n "$HOST" ] || HOST=default
HOSTS_DIR="$ROOT/config/hypr/hosts"
HOSTFILE="$HOSTS_DIR/$HOST.lua"
BK="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
BACKED=0
LINKED=0
SAME=0
TMPFILES=()
cleanup() { [ "${#TMPFILES[@]}" -eq 0 ] || rm -f "${TMPFILES[@]}"; }
trap cleanup EXIT

say "host: $HOST"
[ "$DRY" = 0 ] || say "dry run: nothing will be changed"

# ---------------------------------------------------------------- hardware
IS_LAPTOP=0
if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then IS_LAPTOP=1; fi

HAS_NVIDIA=0
if command -v lspci >/dev/null 2>&1; then
  if lspci 2>/dev/null | grep -Eiq '(vga|3d|display).*nvidia'; then HAS_NVIDIA=1; fi
elif grep -qs '^0x10de' /sys/bus/pci/devices/*/vendor 2>/dev/null; then
  HAS_NVIDIA=1
fi
say "laptop: $IS_LAPTOP, nvidia: $HAS_NVIDIA"

# ---------------------------------------------------------------- host file
# Draft host file for machines that have none: default.lua with detected flags switched on.
DRAFT=$(mktemp); TMPFILES+=("$DRAFT")
{
  printf '%s\n' "-- Host profile for $HOST. Created by install.sh from default.lua; edit it for this machine."
  cat "$HOSTS_DIR/default.lua"
} > "$DRAFT"
if [ "$IS_LAPTOP" = 1 ]; then
  sed -i -E 's/^([[:space:]]*laptop[[:space:]]*=[[:space:]]*)false/\1true/' "$DRAFT"
fi
if [ "$HAS_NVIDIA" = 1 ]; then
  sed -i -E 's/^([[:space:]]*nvidia[[:space:]]*=[[:space:]]*)false/\1true/' "$DRAFT"
fi

NEW_HOST=0
if [ -f "$HOSTFILE" ]; then
  FLAGFILE="$HOSTFILE"
else
  NEW_HOST=1
  FLAGFILE="$DRAFT"
  say "create $HOSTFILE (from default.lua)"
  act cp "$DRAFT" "$HOSTFILE"
fi

feature() { HALO_HOST_FILE="$FLAGFILE" "$ROOT/bin/halo-feature" "$1"; }

# ---------------------------------------------------------------- packages
# "a|b" means: either package works, use whichever is already installed or available.
BASE_PKGS=(
  hyprland xdg-desktop-portal-hyprland qt6-wayland hyprlock
  waybar "rofi-wayland|rofi" quickshell mako kitty starship cava
  awww mpvpaper
  pipewire pipewire-pulse wireplumber pavucontrol playerctl
  grim ffmpeg imagemagick wl-clipboard libnotify curl python pciutils
  bluez bluez-utils blueman brightnessctl thunar
  papirus-icon-theme inter-font ttf-jetbrains-mono-nerd
)
FEATURE_PKGS=()
if feature boot_windows; then FEATURE_PKGS+=(efibootmgr); fi
if feature wazuh;        then FEATURE_PKGS+=(docker); fi
if [ "$HAS_NVIDIA" = 1 ]; then FEATURE_PKGS+=(nvidia-utils egl-wayland libva-nvidia-driver); fi

install_packages() {
  local entry alt pick have
  local official=() aur=()
  for entry in "${BASE_PKGS[@]}" "${FEATURE_PKGS[@]}"; do
    have=0; pick=""
    IFS='|' read -r -a alts <<< "$entry"
    for alt in "${alts[@]}"; do
      if pacman -Qq "$alt" >/dev/null 2>&1; then have=1; break; fi
    done
    [ "$have" = 0 ] || continue
    for alt in "${alts[@]}"; do
      if pacman -Si "$alt" >/dev/null 2>&1; then pick=$alt; break; fi
    done
    if [ -n "$pick" ]; then official+=("$pick"); else aur+=("${alts[0]}"); fi
  done

  local yes_flag=()
  if [ "$YES" = 1 ]; then yes_flag=(--noconfirm); fi

  if [ "${#official[@]}" -gt 0 ]; then
    say "pacman: ${official[*]}"
    act sudo pacman -S --needed "${yes_flag[@]}" "${official[@]}"
  else
    say "pacman: nothing to install"
  fi

  if [ "${#aur[@]}" -gt 0 ]; then
    local helper=""
    if command -v paru >/dev/null 2>&1; then helper=paru
    elif command -v yay >/dev/null 2>&1; then helper=yay; fi
    if [ -n "$helper" ]; then
      say "AUR via $helper: ${aur[*]}"
      act "$helper" -S --needed "${yes_flag[@]}" "${aur[@]}"
    else
      say "AUR packages to install by hand (no paru or yay found): ${aur[*]}"
    fi
  fi

  if [ "$HAS_NVIDIA" = 1 ]; then
    if ! pacman -Qqs '^nvidia(-open)?(-dkms|-lts)?$' >/dev/null 2>&1; then
      say "note: no NVIDIA kernel driver package found. Install nvidia-open-dkms (Turing or newer)"
      say "      or nvidia-dkms, then reboot. Make sure nvidia-drm.modeset=1 is on the kernel command line."
    fi
  fi
}

if [ "$PKGS" = 1 ]; then install_packages; else say "skipping packages"; fi

# ---------------------------------------------------------------- linking
backup() {
  local rel=${1#"$HOME"/}
  act mkdir -p "$(dirname "$BK/$rel")"
  act mv "$1" "$BK/$rel"
  BACKED=1
}

link() {   # link SRC DST
  local src=$1 dst=$2
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    SAME=$((SAME + 1)); return 0
  fi
  if [ -f "$dst" ] && [ ! -L "$dst" ] && grep -qs 'halo-disabled-stub' "$dst"; then
    act rm -f "$dst"
  elif [ -e "$dst" ] || [ -L "$dst" ]; then
    backup "$dst"
  fi
  act mkdir -p "$(dirname "$dst")"
  act ln -s "$src" "$dst"
  LINKED=$((LINKED + 1))
  if [ "$DRY" = 0 ]; then say "link $dst"; fi
}

excluded() {   # excluded REL_PATH_UNDER_CONFIG: true when this file should not be linked
  case "$1" in
    hypr/projector.lua|hypr/hyprpaper.conf|waybar/laptop.json) return 0 ;;
    waybar/config.jsonc)
      if [ "$IS_LAPTOP" = 1 ] || feature laptop; then return 0; fi
      return 1 ;;
    pipewire/*|quickshell/eqpanel/*)
      if feature eq; then return 1; fi
      return 0 ;;
    hypr/shaders/*|quickshell/projdot/*)
      if feature projector; then return 1; fi
      return 0 ;;
  esac
  return 1
}

# config/ -> ~/.config (file by file, so other files in those folders are left alone)
while IFS= read -r -d '' f; do
  rel=${f#"$ROOT/config/"}
  if excluded "$rel"; then continue; fi
  link "$f" "$CFG/$rel"
done < <(find "$ROOT/config" -type f -print0 | sort -z)

# Waybar on a laptop: the base config plus battery and backlight modules
if [ "$IS_LAPTOP" = 1 ] || feature laptop; then
  WB=$(mktemp); TMPFILES+=("$WB")
  python3 - "$ROOT/config/waybar/config.jsonc" "$ROOT/config/waybar/laptop.json" > "$WB" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    base = json.load(f)
with open(sys.argv[2], encoding="utf-8") as f:
    lap = json.load(f)
for ins in lap["insert"]:
    mods = base[ins["group"]]["modules"]
    if ins["module"] in mods:
        continue
    mods.insert(mods.index(ins["before"]) if ins["before"] in mods else len(mods), ins["module"])
base.update(lap["modules"])
sys.stdout.buffer.write((json.dumps(base, indent=2, ensure_ascii=False) + "\n").encode("utf-8"))
PY
  dst="$CFG/waybar/config.jsonc"
  if [ -f "$dst" ] && [ ! -L "$dst" ] && cmp -s "$WB" "$dst"; then
    SAME=$((SAME + 1))
  else
    if [ -e "$dst" ] || [ -L "$dst" ]; then backup "$dst"; fi
    act mkdir -p "$CFG/waybar"
    act cp "$WB" "$dst"
    say "write $dst (battery + backlight modules; run install.sh again after editing the repo copy)"
  fi
fi

# bin/ -> ~/.local/bin
for f in "$ROOT"/bin/*; do
  link "$f" "$BIN/$(basename "$f")"
done

# share/halo-sched (the venv, tasks and cache beside it stay where they are)
link "$ROOT/share/halo-sched/halo_sched.py" "$SHARE/halo-sched/halo_sched.py"

# share/halo-quick commands: a real script when its feature is on, otherwise a stub that says why
cmd_feature() {
  case "$1" in
    01-*|02-*) echo boot_windows ;;
    03-*|04-*) echo jbl ;;
    07-*|08-*) echo wazuh ;;
    *)         echo "" ;;
  esac
}
for f in "$ROOT"/share/halo-quick/cmds/*; do
  name=$(basename "$f")
  feat=$(cmd_feature "$name")
  dst="$SHARE/halo-quick/cmds/$name"
  if [ -z "$feat" ] || feature "$feat"; then
    link "$f" "$dst"
  else
    stub="# halo-disabled-stub
echo \"Not enabled on this machine: set $feat = true in hypr/hosts/$HOST.lua, then run install.sh again.\""
    if [ -f "$dst" ] && [ ! -L "$dst" ] && [ "$(cat "$dst")" = "$stub" ]; then
      SAME=$((SAME + 1)); continue
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then backup "$dst"; fi
    act mkdir -p "$(dirname "$dst")"
    if [ "$DRY" = 1 ]; then
      printf '[dry-run] write stub %s\n' "$dst"
    else
      printf '%s\n' "$stub" > "$dst"
    fi
    if [ "$DRY" = 0 ]; then say "stub $dst ($feat is off)"; fi
  fi
done

# ---------------------------------------------------------------- state and extras
act mkdir -p "$CFG/halo-sched"

if feature projector && [ ! -e "$CFG/hypr/projector.lua" ]; then
  # projector-mode writes this file; empty means the projector is off
  act mkdir -p "$CFG/hypr"
  act touch "$CFG/hypr/projector.lua"
fi

if [ ! -d "$SHARE/icons/HaloCircle" ]; then
  say "build cursor theme"
  act python3 "$ROOT/bin/halo-cursor-build"
fi

# ---------------------------------------------------------------- summary
say ""
say "done: $LINKED linked, $SAME already in place"
if [ "$BACKED" = 1 ]; then say "replaced files were moved to $BK"; fi
say ""
say "next:"
if [ "$NEW_HOST" = 1 ]; then
  say "  - edit $HOSTFILE (monitors and feature flags) and run this script again"
fi
say "  - the config now points into this folder ($ROOT), so keep it where it is"
say "  - Tasksheet: put your iCal link in $CFG/halo-sched/ics_url (never commit it)"
if feature eq; then
  say "  - EQ: check the sink name in $CFG/pipewire/pipewire.conf.d/60-halo-eq.conf, then"
  say "    systemctl --user restart pipewire pipewire-pulse wireplumber"
fi
if [ "$IS_LAPTOP" = 1 ]; then
  say "  - laptop: set HandleLidSwitch in /etc/systemd/logind.conf if you want a different lid behaviour"
fi
say "  - log out and pick Hyprland, or run: hyprctl reload"
