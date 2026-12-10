# Scripts

Repo-managed helper scripts used by desktop workflows and user services.

## Scripts

- `rclone-mount.sh`: standalone mount wrapper. Gardenpc's NixOS user services
  invoke `rclone` directly from the [host module](../nix/hosts/gardenpc/default.nix).
- Luciole context-menu scripts in `.local/share/luciole/scripts/`: copy a
  selected image as PNG or paste a clipboard image into the open folder.
  They use ImageMagick and `wl-clipboard`.
- `sensor-logger.py`: samples `sensors -j` and logs temps/power/voltage into a
  SQLite DB for later analysis. Driven by the `sensor-logger.timer` user unit
  (every 5 min); data lives at `~/.local/state/sensor-logger/sensors.db`.
  See [`SENSOR-LOGGER.md`](SENSOR-LOGGER.md) for the schema and query examples.
