# Dotfiles

Gardenpc's NixOS configuration and GNU Stow dotfiles for Swayward, Sway, and Noctalia.

## Repository Shape

- Shared shell and terminal packages:
  `btop`, `debrief`, `foot`, `nvim`, `ramble`, `vscode`, `zsh`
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
The dev shell provides Node through `nodejs-slim` for its language servers.
For one-off tools in Zsh, use `n <package> [args…]`, such as `n tokei`.

- `make`, `make all`, or `make check-all` runs tests, lint, formatting, and Nix checks.
- `make test` runs the Luciole clipboard tests. `make lint` checks Python, Bash,
  and Zsh.
- `make format-check` checks Python, shell, and Nix formatting. `make format`
  applies the formatters to tracked files.
- `make check-nix` runs nixfmt, Deadnix, Statix, and both flake checks, then
  builds gardenpc without activating it or updating either lock file.

Run any target from the dev shell or use `nix develop --command make all`.

The system flake in `nix/` manages gardenpc on NixOS 26.11 stable. Codex,
Jujutsu, Neovim, Pi, uv, Yazi, and llama.cpp use its separate `nixpkgs-unstable`
input. Update that pin independently with `nix flake update --flake ./nix nixpkgs-unstable`.
Other projects can declare their own language servers and tool versions in
their dev shells.

## Gardenpc setup

1. Apply the system flake with `nh os switch "$HOME/dotfiles/nix"`.
2. Preview and apply the Stow packages. Set Luciole as the directory handler with
   `xdg-mime default dev.noctalia.luciole.desktop inode/directory`.

After the first switch, use `nix-sync` for later switches. It forwards options
such as `--dry` and `--update` to `nh os switch`, reports failed user units,
and flags Rex upgrades that may need a manual restart. For an authenticated
one-off fetch, use `gh-nix nix ...` or `gh-nix nh ...` from your normal shell.
The system flake also packages the headless T3 Code command as `t3`.
Run `make nix-bump-t3code` to refresh its pin and `make nix-bump-rex` to
refresh the Rex pin. Review the changes in `nix/manifests/` before building
or switching Gardenpc.

Luciole and Noctalia Greeter use explicit stable release tags in `nix/flake.nix`.
The lockfile records their exact sources. The Rex package records its stable
archive URL and SHA-256 in `nix/manifests/rex.json`.

The system flake installs mu3 for orchestration in T3 Code. The `crew-init`
user unit runs `mu3 init` at login and after crew upgrades, and registers the
Mule, Muzzle, and Museum extensions for Pi. Check setup with `mu3 doctor --deep`.
The `pi-local-model` user unit installs Pi's llama-swap discovery extension.
Pi reads the model catalog from `127.0.0.1:11435`, where llama-swap serves
Ornith-1.5-9B on demand. Use
`pi --provider llama-swap --model ornith-1.5-9b` to select it explicitly.

The NixOS desktop module supplies the portals, session target, Noctalia service,
and Cider watchdog. The [gardenpc host module](nix/hosts/gardenpc/default.nix)
defines the Dropbox and Google Drive mounts, Rex socket and service, and
sensor logger timer. Google Drive is enabled at graphical login and currently
needs reauthorization with `rclone config reconnect GDrive:`. Museum's
user-local timer is installed by `museum init` through `crew-init`.
See [Noctalia settings](noctalia/README.md) and the
[historical migration notes](docs/NIXOS-MIGRATION.md).

## Notes

- `THEME.md` documents the Catppuccin Latte desktop palette, plus the Foot
  and Btop Mocha exceptions, and the synchronization points across the desktop stack.
- Package-specific setup notes live next to the package when the workflow is
  non-obvious.
