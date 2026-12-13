#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-root@192.168.1.128}"
CFG_DST="/home/lava/printer_data/config/cavity_led_pulse.cfg"
PRINTER_CFG="/home/lava/printer_data/config/printer.cfg"
INIT_DST="/etc/init.d/S59led-control"

echo "Deploying cavity_led_pulse.cfg and boot hook to ${HOST}..."
scp config/cavity_led_pulse.cfg "${HOST}:${CFG_DST}"
scp scripts/S59led-control "${HOST}:${INIT_DST}"

echo "Enabling boot hook, patching led.py, and restarting Klipper..."
ssh "${HOST}" "chmod +x '${INIT_DST}' && \
  (grep -qxF '[include cavity_led_pulse.cfg]' '${PRINTER_CFG}' || sed -i '1i [include cavity_led_pulse.cfg]' '${PRINTER_CFG}') && \
  '${INIT_DST}' start && \
  /etc/init.d/S60klipper restart"

echo "Install complete."
