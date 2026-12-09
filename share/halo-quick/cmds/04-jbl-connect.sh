bluetoothctl power on
bluetoothctl connect 78:66:F3:06:43:35
sleep 2; wpctl status | sed -n '/Sinks:/,/Sources:/p'
