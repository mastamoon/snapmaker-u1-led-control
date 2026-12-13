# Snapmaker U1 LED Control

Smooth 30 FPS chamber LED (`cavity_led` / `PA10`) pulse animations, a dedicated web control panel, Firmware Config integration, and automatic print-complete notifications for the Snapmaker U1 running Klipper.

## Screenshots

### Cavity LED Control Web UI (`/led-control/`)
![Cavity LED Control Web UI](docs/CLC.png)

### Mainsail / Fluidd Sidebar & Firmware Config Integration
| Sidebar Navigation | Firmware Config Toggle |
| :---: | :---: |
| ![LED Control Sidebar Link](docs/CLC_sidebar.png) | ![Firmware Config Enable LED Control](docs/CLC_fc.png) |

## Features

- **True 30 FPS Fading:** Patches Klipper's `led.py` (`RENDER_TIME = 0.033`, `PIN_MIN_TIME = 0.025`, live `eventtime` injection, and `unregister_timer` fix) to eliminate the stock 2 FPS stepping.
- **Web Control Panel (`/led-control/`):** Toggle the print-complete pulse mod ON/OFF, run live tests, switch presets (`Fast Bell`, `Slow Bell`, `Heartbeat`), fine-tune curve sliders (`Period`, `Width`, `Gamma`, `Min/Max Brightness`), and save custom profiles.
- **Sidebar & Firmware Config Integration:** Adds an **LED CONTROL** link to the Mainsail/Fluidd navigation drawer plus a **💡 LED Control** Quick Link and **Enable LED Control** toggle in Firmware Config.
- **Zero Stock Config Edits:** Automatically hooks into `PRINT_END` via `_PRINT_END_LED_PULSE` and stops when tapping **Done** on the LCD (or **Clear** in Mainsail) via `SDCARD_RESET_FILE`.
- **Reboot Persistent:** Installs `/etc/init.d/S59led-control` so `led.py` is re-patched and nginx routes are active before Klipper starts on every boot.

## Installation

    ./install.sh root@<printer-ip>

The installer:
1. Copies `config/cavity_led_pulse.cfg` to `/home/lava/printer_data/config/` and includes it in `printer.cfg` (if not already present).
2. Deploys the web UI and sidebar hook to `/usr/local/led-control/html/` and configures nginx routes under `/etc/nginx/fluidd.d/`.
3. Installs Firmware Config definitions (`12_links_led_control.yaml` and `22_settings_led_control.yaml`).
4. Installs `/etc/init.d/S59led-control`, applies the `led.py` patch, and restarts Klipper and nginx.

## Uninstallation

    ./uninstall.sh root@<printer-ip>

Removes `cavity_led_pulse.cfg`, strips the include line from `printer.cfg`, removes the web UI, nginx routes, Firmware Config entries, and `/etc/init.d/S59led-control`, restores stock `led.py` timings, and restarts Klipper.

## Macros

| Macro | Description |
| :--- | :--- |
| `START_LED_PULSE` | Starts the active LED pulse animation (when enabled). |
| `STOP_LED_PULSE` | Immediately stops the animation, unregisters the render timer, and turns `cavity_led` off. |
| `SET_LED_PULSE_ENABLED` | Enables (`ENABLED=1`) or disables (`ENABLED=0`) the pulse mod and persists state to `variables.cfg`. |
| `PULSE_FAST_BELL` | Switches to a faster, smooth bell-curve breathing animation (`4.2s`). |
| `PULSE_SLOW_BELL` | Switches to a slower, relaxed bell-curve breathing animation (`6.2s`). |
| `PULSE_HEARTBEAT` | Switches to a double-pulse heartbeat pattern (`3.2s`). |
| `TUNE_LED_PULSE` | Live-tunes pulse parameters (e.g., `TUNE_LED_PULSE PERIOD=4.2 WIDTH=2.8 GAMMA=2.2 MIN=0.02 MAX=1.00`). |
| `_PRINT_END_LED_PULSE` | Auto-called by `fluidd.cfg`'s `PRINT_END` loop to start pulsing when a print finishes. |
| `SDCARD_RESET_FILE` | Wraps `SDCARD_RESET_FILE_BASE` to automatically run `STOP_LED_PULSE` when dismissing a finished print. |

## Repository Layout

- `config/cavity_led_pulse.cfg` — Klipper `display_template` and G-code macros.
- `web/index.html` & `web/led-control-sidebar.js` — `/led-control/` web interface and Mainsail/Fluidd sidebar injector.
- `nginx/led-control.conf` — Nginx location block serving `/led-control/`.
- `firmware-config/` — Quick Link (`12_links_led_control.yaml`) and Settings toggle (`22_settings_led_control.yaml`).
- `scripts/S59led-control` — Init script that re-applies the `led.py` patch and sidebar hook on boot.
- `klipper/led.py` — Reference copy of the patched Klipper `led.py`.
- `docs/` — README screenshots (`CLC.png`, `CLC_sidebar.png`, `CLC_fc.png`).
- `install.sh` / `uninstall.sh` — One-command deployment and rollback scripts.

## License

MIT — see [LICENSE](LICENSE).
