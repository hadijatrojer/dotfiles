# Dotfiles

GNU Stow-based Linux dotfiles with a Sway + Noctalia desktop stack.

## Repository Shape

- Shared shell and terminal packages:
  `btop`, `debrief`, `foot`, `nvim`, `ramble`, `vscode`, `zsh`
- Agent tooling:
  `pi` (pi coding-agent extensions), `skills` (portable agent skills)
- Desktop behavior:
  `nautilus`, `noctalia`, `sway`, `swayward`
- Helper scripts:
  `scripts`
- Fedora-only user assets:
  `nautilus`, `noctalia`, `systemd`

Most top-level directories are Stow packages. The main exception is `fedora/`,
which contains bootstrap scripts and package-list helpers rather than a Stow
package of its own.

## Stow

Use `./stow-all.py` to preview or apply the packages relevant to the current
system.

Examples:

```bash
./stow-all.py --check
./stow-all.py --apply
./stow-all.py --update
./stow-all.py --apply --target "$HOME/test-home"
```

The helper applies:

- Common packages:
  `btop`, `foot`, `pi`, `scripts`, `skills`, `sway`, `swayward`, `zsh`
- Fedora-only packages when running on Fedora:
  `nautilus`, `noctalia`, `systemd`

If you prefer raw GNU Stow commands:

```bash
stow -nv btop foot pi scripts skills sway swayward zsh
stow -nv nautilus noctalia systemd
```

The vscode directory contains portable editor settings for native VS Code.

## Development tools

The root flake provides this repo's language servers, formatters, and validation
tools. Enter with `nix develop`, or run `direnv allow` once in this checkout to
load them automatically in shells that have the direnv hook. Start Neovim from
that environment so it inherits the tools.

- `make`, `make all`, or `make check-all` runs tests, lint, formatting, and Nix checks.
- `make test` runs the Luciole clipboard tests. `make lint` checks Python, Bash,
  and Zsh.
- `make format-check` checks Python, shell, and Nix formatting. `make format`
  applies the formatters to tracked files.
- `make check-nix` runs nixfmt, Deadnix, Statix, and both flake checks, then
  builds gardenpc without activating it or updating either lock file.
- `make npm-check` checks the user-wide npm packages separately.

Run any target from the dev shell or use `nix develop --command make all`.

The system flake in `nix/` manages gardenpc on NixOS 26.11 stable. Codex,
Jujutsu, Neovim, uv, and Yazi use its separate `nixpkgs-unstable` input. Update
that pin independently with `nix flake update --flake ./nix nixpkgs-unstable`.
Other projects can declare their own language servers and tool versions in
their dev shells. Agent commands listed in `npm/globals.txt` remain available
through `~/.local/bin`.

## Setup Order

Typical Fedora + Sway flow:

1. `fedora/setup-base.sh`
2. `fedora/setup-sway.sh`
3. `fedora/setup-mise.sh`
4. `./stow-all.py --apply`
5. `systemctl --user daemon-reload`

For Fedora COSMIC Atomic, replace step 2 with
`fedora/setup-cosmic.sh`. COSMIC supplies its own terminal, shell, portals,
screenshot tool, and settings in the base image; the setup script adds only
the small set of required host integrations.

If you use a Fedora toolbox for development, also run `fedora/setup-toolbox.sh`
inside the toolbox.

The base host package set is intentionally small. Daily-driver desktop and
session packages live in `fedora/sway-packages.sh` instead of being bundled
into the base system bootstrap.

Screen sharing depends on the user session bringing up `graphical-session.target`
and the portal backends, which are wired through `systemd/.config/systemd/user/`.
The session target starts `noctalia.service` on both Sway and Swayward.
See [Noctalia setup and migration](noctalia/README.md).

## User Services

A few background user units run via `systemd/.config/systemd/user/` (timers
wired into `timers.target.wants/`):

- `sensor-logger.timer` (every 5 min) runs `scripts/sensor-logger.py` to log
  hardware sensor readings (CPU/GPU/DDR/SSD temps, power, voltages) into a
  SQLite DB at `~/.local/state/sensor-logger/sensors.db`. Old data is
  progressively downsampled rather than dropped, and hot temperatures raise
  tiered `notify-send` alerts (warning/critical/recovery); see
  [`scripts/SENSOR-LOGGER.md`](scripts/SENSOR-LOGGER.md).

## Agent Tooling

- `pi` symlinks pi coding-agent extensions into `~/.pi/agent/extensions/`, where
  pi auto-discovers them (with `/reload`). See [`pi/README.md`](pi/README.md).
  Set `BRAVE_SEARCH_API_KEY` in the shell profile to enable the `brave_search`
  tools.
- `skills` symlinks portable agent skills into `~/.agents/skills/`, read
  natively by pi and other Agent Skills-compatible agents.

## Notes

- `THEME.md` documents the Catppuccin Latte desktop palette, plus the Foot
  and Btop Mocha exceptions, and the synchronization points across the desktop stack.
- Package-specific setup notes live next to the package when the workflow is
  non-obvious.
