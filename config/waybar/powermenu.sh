#!/usr/bin/env bash
# powermenu: dropdown with confirm for log out / restart / shut down
THEME="$HOME/.config/rofi/dropdown.rasi"
row() { printf '%s\0icon\x1f%s\n' "$1" "$2"; }
ask() { [ "$( { row "Yes, $1" "$2"; row "Cancel" window-close; } | rofi -dmenu -p confirm -theme "$THEME" -kb-element-prev w -kb-element-next s -kb-accept-entry space -no-custom)" = "Yes, $1" ]; }

choice=$( { row "Lock" system-lock-screen; row "Sleep" system-suspend; row "Log out" system-log-out
            row "Restart" system-reboot; row "Shut down" system-shutdown; } |
          rofi -dmenu -i -p power -theme "$THEME" -kb-element-prev w -kb-element-next s -kb-accept-entry space -no-custom ) || exit 0
case "$choice" in
  Lock)        if command -v hyprlock >/dev/null; then hyprlock; else loginctl lock-session; fi ;;
  Sleep)       systemctl suspend ;;
"Log out") ask "log out" system-log-out && loginctl terminate-session "$(loginctl show-user "$USER" -p Display --value)" ;;
  Restart)     ask "restart" system-reboot && systemctl reboot ;;
  "Shut down") ask "shut down" system-shutdown && systemctl poweroff ;;
esac
