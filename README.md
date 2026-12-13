# Snapmaker U1 LED Control

Smooth 30 FPS chamber LED (`cavity_led` / `PA10`) pulse animations, instant mode switching, and automatic print-complete notifications for the Snapmaker U1 running Klipper.

## Features

- **True 30 FPS Fading:** Patches Klipper's `led.py` (`RENDER_TIME = 0.033`, `PIN_MIN_TIME = 0.025`, live `eventtime` injection, and `unregister_timer` fix) to eliminate the stock 2 FPS stepping.
- **Zero Stock Config Edits:** Automatically hooks into `PRINT_END` via `_PRINT_END_LED_PULSE` and stops when tapping **Done** on the LCD (or **Clear** in Mainsail) via `SDCARD_RESET_FILE`.
- **Reboot Persistent:** Installs `/etc/init.d/S59led-control` on the ext4 overlay so `led.py` is re-patched before `S60klipper` starts on every boot.

## Installation

    ./install.sh root@<printer-ip>

The installer:
1. Copies `config/cavity_led_pulse.cfg` to `/home/lava/printer_data/config/`.
2. Adds `[include cavity_led_pulse.cfg]` to `printer.cfg` (if not already present).
3. Installs `/etc/init.d/S59led-control`, applies the `led.py` patch, and restarts `/etc/init.d/S60klipper`.

## Uninstallation

    ./uninstall.sh root@<printer-ip>

Removes `cavity_led_pulse.cfg`, strips the include line from `printer.cfg`, deletes `/etc/init.d/S59led-control`, restores stock `led.py` timings, and restarts Klipper.

## Macros

| Macro | Description |
| :--- | :--- |
| `START_LED_PULSE` | Starts the active LED pulse animation. |
| `STOP_LED_PULSE` | Immediately stops the animation, unregisters the render timer, and turns `cavity_led` off. |
| `PULSE_FAST_BELL` | Switches to a faster, smooth bell-curve breathing animation. |
| `PULSE_SLOW_BELL` | Switches to a slower, relaxed bell-curve breathing animation. |
| `PULSE_HEARTBEAT` | Switches to a double-pulse heartbeat pattern. |
| `TUNE_LED_PULSE` | Live-tunes pulse parameters (e.g., `TUNE_LED_PULSE MIN=0.12`). |
| `_PRINT_END_LED_PULSE` | Auto-called by `fluidd.cfg`'s `PRINT_END` loop to start pulsing when a print finishes. |
| `SDCARD_RESET_FILE` | Wraps `SDCARD_RESET_FILE_BASE` to automatically run `STOP_LED_PULSE` when dismissing a finished print. |

## Repository Layout

- `config/cavity_led_pulse.cfg` — Klipper `display_template` and G-code macros.
- `scripts/S59led-control` — Init script that re-applies the `led.py` patch before Klipper boots.
- `klipper/led.py` — Reference copy of the patched Klipper `led.py`.
- `install.sh` / `uninstall.sh` — One-command deployment and rollback scripts.

## License

MIT — see [LICENSE](LICENSE).
