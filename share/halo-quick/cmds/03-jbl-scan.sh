echo "Scanning 45s..."; bluetoothctl --timeout 45 scan on | grep -i -E 'jbl|charge|NEW.*Device'
MAC=$(bluetoothctl devices | grep -i -E 'jbl|charge' | awk '{print $2}' | head -n1)
echo "JBL MAC: ${MAC:-NOT FOUND}"
if [ -n "$MAC" ]; then
  bluetoothctl pair "$MAC"
  bluetoothctl trust "$MAC"
  bluetoothctl connect "$MAC"
  sleep 3
  bluetoothctl info "$MAC" | grep -E 'Name|Paired|Connected'
fi
echo "== sinks =="; wpctl status | sed -n '/Sinks:/,/Sources:/p'
