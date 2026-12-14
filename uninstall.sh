#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-root@192.168.1.128}"

if ssh "${HOST}" 'command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q "\"state\": *\"printing\""'; then
  echo "Error: A print is currently in progress on ${HOST}. Please wait until it finishes." >&2
  exit 1
fi
LED_PY="/home/lava/klipper/klippy/extras/led.py"

ssh "${HOST}" "rm -rf /usr/local/led-control /home/lava/printer_data/config/cavity_led_pulse.cfg \
  /home/lava/printer_data/config/led_pulse_vars.cfg /etc/init.d/S59led-control /etc/nginx/fluidd.d/led-control.conf && \
  sed -i '/^\[include cavity_led_pulse\.cfg\]$/d' /home/lava/printer_data/config/printer.cfg && \
  for idx in /home/lava/mainsail/index.html /home/lava/fluidd/index.html; do
    [ -f \"\$idx\" ] && sed -i 's|<script defer src=\"/led-control-sidebar.js\"></script>||g' \"\$idx\" || true
  done && \
  /etc/init.d/S50nginx reload"

ssh "${HOST}" "python3 -c '
p = \"${LED_PY}\"
s = open(p).read()
s = s.replace(\"RENDER_TIME = 0.033\", \"RENDER_TIME = 0.500\")
s = s.replace(\"PIN_MIN_TIME = 0.025\", \"PIN_MIN_TIME = 0.200\")
s = s.replace(\"        context[\\\"eventtime\\\"] = eventtime\\n\", \"\")
open(p, \"w\").write(s)
' && /etc/init.d/S60klipper restart"

echo "Uninstall complete."
