#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-root@192.168.1.128}"
LED_PY="/home/lava/klipper/klippy/extras/led.py"
CFG_DST="/home/lava/printer_data/config/cavity_led_pulse.cfg"

echo "Deploying cavity_led_pulse.cfg to ${HOST}..."
scp config/cavity_led_pulse.cfg "${HOST}:${CFG_DST}"

echo "Patching ${LED_PY} on ${HOST}..."
ssh "${HOST}" "python3 -c '
p = \"${LED_PY}\"
s = open(p).read()
s = s.replace(\"reactor.register_timer(self.render_timer)\", \"reactor.unregister_timer(self.render_timer)\")
s = s.replace(\"RENDER_TIME = 0.500\", \"RENDER_TIME = 0.033\")
s = s.replace(\"RENDER_TIME = 0.040\", \"RENDER_TIME = 0.033\")
s = s.replace(\"PIN_MIN_TIME = 0.200\", \"PIN_MIN_TIME = 0.025\")
if \"context[\\\"eventtime\\\"]\" not in s:
    s = s.replace(\"context = self.create_template_context(eventtime)\", \"context = self.create_template_context(eventtime)\\n        context[\\\"eventtime\\\"] = eventtime\")
open(p, \"w\").write(s)
' && /etc/init.d/S60klipper restart"

echo "Done. Ensure [include cavity_led_pulse.cfg] is present in printer.cfg."
