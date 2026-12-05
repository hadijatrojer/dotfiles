# Dotfiles

Gardenpc's NixOS configuration and GNU Stow dotfiles for Swayward, Sway, and Noctalia.

## Repository Shape

- Shared shell and terminal packages:
  `btop`, `debrief`, `foot`, `nvim`, `ramble`, `vscode`, `zsh`
- Agent tooling:
  `pi` (pi coding-agent extensions), `skills` (portable agent skills)
- Desktop behavior:
  `noctalia`, `sway`, `swayward`
- Helper scripts:
  `scripts`
- Host provisioning:
  `nix`

## Stow

Preview or apply the user dotfiles and pinned Zsh plugins:

```bash
./stow-all.py --check
./stow-all.py --apply
```

The helper also accepts `--target` for a separate home directory. Stow `sway`
and `swayward` together because both use the same scripts. The `vscode`
directory contains portable editor settings for native VS Code.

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

## Gardenpc setup

1. Apply the system flake with `nh os switch "$HOME/dotfiles/nix"`.
2. Preview and apply the Stow packages. Set Luciole as the directory handler with
   `xdg-mime default dev.noctalia.luciole.desktop inode/directory`.
3. Run `nix develop --command make npm-sync` to install the user-wide agent tools.

The NixOS desktop module supplies the portals, session target, Noctalia service,
and Cider watchdog. Gardenpc's Dropbox and sensor logger units are maintained
locally under `~/.config/systemd/user/`. See [Noctalia settings](noctalia/README.md) and the
[historical migration notes](docs/NIXOS-MIGRATION.md).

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
