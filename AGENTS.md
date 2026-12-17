# Repository Guidelines

## Layout

This is a GNU Stow dotfiles repo. Packages mirror paths under `$HOME`.
Use hidden-aware searches such as `rg --hidden --glob '!.git' '<pattern>'`.
See [README.md](README.md) for the module map. Stow `sway` and `swayward`
together because both use `sway/.config/sway/scripts/`. The gardenpc system
flake lives in `nix/`.

## Validation

- Run `nix develop --command make all` for tests, lint, formatting, and the
  NixOS build. Check the syntax of any touched shell or Python scripts.
- Preview Stow changes with `stow -nv <module>` before applying with
  `stow -v <module>`.
- Validate Sway with `sway -C -c sway/.config/sway/config` and Swayward with
  `swayward validate -c swayward/.config/swayward/config.kdl`. Reload the
  affected compositor or Noctalia and verify behavior. Open Foot to check
  changes to its appearance or behavior.
- For user units, run `systemd-analyze --user verify <unit-file>`. Check live
  enablement and the loaded unit path, reload with `systemctl --user daemon-reload`,
  and test the affected start or restart path.
- For tools outside the dev shell, check `mise ls`, `mise which <tool>`, and
  `mise registry <tool>`. Use `mise exec -- <command>` for configured tools
  and `mise x <tool>@latest -- <command>` for one-offs. Keep one-off tools
  out of global mise config.

## Sensor logger

Read [scripts/SENSOR-LOGGER.md](scripts/SENSOR-LOGGER.md) before changing the
logger or interpreting its data. Gardenpc's NixOS host module defines the
five-minute user timer. The database is
`${XDG_STATE_HOME:-$HOME/.local/state}/sensor-logger/sensors.db`.

Investigate with read-only queries via `nix shell nixpkgs#sqlite -c sqlite3 -readonly`.
Raw readings normally cover 14 days. For hourly and daily rollups, compute
averages as `sm / cnt`. Timestamps are UTC Unix seconds. Use SQLite's
`'localtime'` modifier to compare readings with local desktop events. Hardware
readings alone cannot attribute changes to a process.

## Style and theming

- Match surrounding indentation and naming. Use two spaces where established
  in shell, JSONC, and INI-style files, and four in Python. Use lowercase, descriptive,
  hyphenated script names and short comments where needed. Use Bash shebangs
  and `set -euo pipefail` for non-trivial shell scripts. Follow PEP 8, prefer
  small functions, and add type hints where useful.
- Read [THEME.md](THEME.md) before changing color, opacity, or typography.
  `sway/.config/sway/theme.conf` is the Latte palette source. Keep Swayward's
  inline values and Zsh prompt accents aligned. Foot and Btop use Mocha.
  Document semantic visual changes where they live.

## Changes and commits

- Keep flake inputs locked. During every flake maintenance task, check the latest
  stable releases of [Luciole](https://github.com/noctalia-dev/luciole/releases)
  [Noctalia Greeter](https://github.com/noctalia-dev/noctalia-greeter/releases),
  and [Rex](https://blob.superlogical.com/api/releases/rex/stable)
  against the versions gardenpc actually builds. Tell the user when an
  upstream release is newer, including the installed and upstream versions and
  relevant release notes. Check other inputs involved in the task against their
  configured upstream refs or release feeds and report newer revisions as well.
  Update the relevant refs, lock entries, or Rex archive URL and SHA-256
  when the user asks for an update.
- Keep credentials out of Git. Parameterize or document host-specific paths,
  wallpapers, and outputs. Prefer user services and repo-managed overrides,
  with relative symlinks in `*.target.wants/` where practical.
- Group related changes and use short, imperative commit subjects. Include the
  purpose, affected modules, verification steps, and screenshots of visible
  changes in PRs.
