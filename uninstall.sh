#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-root@192.168.1.128}"
LED_PY="/home/lava/klipper/klippy/extras/led.py"
CFG_DST="/home/lava/printer_data/config/cavity_led_pulse.cfg"
PRINTER_CFG="/home/lava/printer_data/config/printer.cfg"
INIT_DST="/etc/init.d/S59led-control"

echo "Removing config, include line, and boot hook on ${HOST}..."
ssh "${HOST}" "rm -f '${CFG_DST}' '${INIT_DST}' && sed -i '/^\[include cavity_led_pulse\.cfg\]$/d' '${PRINTER_CFG}'"

echo "Reverting ${LED_PY} to stock values on ${HOST}..."
ssh "${HOST}" "python3 -c '
p = \"${LED_PY}\"
s = open(p).read()
s = s.replace(\"RENDER_TIME = 0.033\", \"RENDER_TIME = 0.500\")
s = s.replace(\"PIN_MIN_TIME = 0.025\", \"PIN_MIN_TIME = 0.200\")
s = s.replace(\"        context[\\\"eventtime\\\"] = eventtime\\n\", \"\")
open(p, \"w\").write(s)
' && /etc/init.d/S60klipper restart"

echo "Uninstall complete."
