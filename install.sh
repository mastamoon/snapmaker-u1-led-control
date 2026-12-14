#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-root@192.168.1.128}"

if ssh "${HOST}" 'command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q "\"state\": *\"printing\""'; then
  echo "Error: A print is currently in progress on ${HOST}. Please wait until it finishes." >&2
  exit 1
fi
CFG_DST="/home/lava/printer_data/config/cavity_led_pulse.cfg"
PRINTER_CFG="/home/lava/printer_data/config/printer.cfg"
INIT_DST="/etc/init.d/S59led-control"
WEB_DIR="/usr/local/led-control/html"
NGINX_DST="/etc/nginx/fluidd.d/led-control.conf"
TAG='<script defer src="/led-control-sidebar.js"></script>'

ssh "${HOST}" "mkdir -p '${WEB_DIR}'"
scp config/cavity_led_pulse.cfg "${HOST}:${CFG_DST}"
scp klipper/led.py "${HOST}:/home/lava/klipper/klippy/extras/led.py"
scp scripts/S59led-control "${HOST}:${INIT_DST}"
scp web/index.html "${HOST}:${WEB_DIR}/index.html"
scp web/led-control-sidebar.js "${HOST}:${WEB_DIR}/led-control-sidebar.js"
scp nginx/led-control.conf "${HOST}:${NGINX_DST}"

ssh "${HOST}" "chmod +x '${INIT_DST}' && chmod -R a+rX /usr/local/led-control && \
  (grep -qxF '[include cavity_led_pulse.cfg]' '${PRINTER_CFG}' || sed -i '1i [include cavity_led_pulse.cfg]' '${PRINTER_CFG}') && \
  for idx in /home/lava/mainsail/index.html /home/lava/fluidd/index.html; do
    [ -f \"\$idx\" ] && ! grep -q 'led-control-sidebar.js' \"\$idx\" && sed -i \"s|</body>|${TAG}</body>|\" \"\$idx\" || true
  done && \
  '${INIT_DST}' start && /etc/init.d/S50nginx reload && /etc/init.d/S60klipper restart"

echo "Install complete. Open http://${HOST#*@}/led-control/"
