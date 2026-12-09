systemctl --user restart pipewire pipewire-pulse wireplumber && echo "Audio restarted"
sleep 2; wpctl status | sed -n '/Sinks:/,/Sources:/p'
