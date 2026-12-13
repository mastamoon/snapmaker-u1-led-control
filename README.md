# Snapmaker U1 LED Control

Smooth 30 FPS chamber LED (`cavity_led` / `PA10`) pulse animations and instant stop/mode switching for the Snapmaker U1 running Klipper.

## What's Included
- `config/cavity_led_pulse.cfg`: Klipper `display_template` and G-code macros (`PULSE_FAST_BELL`, `PULSE_SLOW_BELL`, `PULSE_HEARTBEAT`, `TUNE_LED_PULSE`, `START_LED_PULSE`, `STOP_LED_PULSE`).
- `klipper/led.py`: Reference copy of the patched Klipper `led.py` (`RENDER_TIME = 0.033`, `PIN_MIN_TIME = 0.025`, `eventtime` template context injection, and `unregister_timer` fix).
- `install.sh`: Deploys `cavity_led_pulse.cfg`, patches `/home/lava/klipper/klippy/extras/led.py`, and restarts `/etc/init.d/S60klipper`.

## Usage
Run `./install.sh root@192.168.1.128` and ensure `[include cavity_led_pulse.cfg]` is in `printer.cfg`.
