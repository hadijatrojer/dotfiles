# Zsh

This package keeps the interactive shell config modular without depending on
`oh-my-zsh`.

## Layout

- `.zshrc`: native zsh startup, history, completion, and direct tool/plugin hooks
- `.zsh/exports.zsh`: PATH and environment variables
- `.zsh/tools.zsh`: tool bootstrap and prompt
- `.zsh/aliases.zsh`: aliases and global aliases
- `.zsh/git-aliases.zsh`: small curated git alias set

## Notes

- `fzf` and `zoxide` are initialized directly when installed.
- `./stow-all.py --apply` clones `zsh-autosuggestions` and
  `zsh-syntax-highlighting` into `~/.local/share/zsh-plugins/` at pinned
  versions.
- Those plugins are sourced directly if they exist under
  `~/.local/share/zsh-plugins/` or the legacy `~/.oh-my-zsh/custom/plugins/`
  path.
- The prompt uses Catppuccin Latte colors to stay aligned with `THEME.md`.
  A blue snowflake marks an active direnv or Nix environment. A red snowflake
  marks a blocked or failed direnv load, including a nix-direnv fallback.
- Global pipe aliases use a comma prefix. Use `,f`, `,h`, `,t`, and `,g` for
  fzf, head, tail, and grep. Use `,j` to page formatted JSON, `,l` to page
  stdout, and `,ll` to page stdout and stderr together. Use `,ne` to discard
  stderr and `,nul` to discard both streams.
