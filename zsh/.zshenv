# Read by EVERY zsh, including non-interactive ones. .zshrc is not: it is
# interactive-only, so `ssh host node -v` finds nothing even when mise has
# node installed. That breaks any tool that shells out over ssh — murmur's
# collector runs `ssh <target> murmur export` with no tty and no login shell.
#
# mise ships shims for exactly this case: a directory of thin wrappers that
# resolve the active version without needing `mise activate`. Putting them on
# PATH here is enough for non-interactive use, and harmless for interactive
# shells, where .zshrc's `mise activate` later takes precedence.
#
# Keep this file minimal. It runs for every zsh invocation, including scripts,
# so anything slow here is paid constantly. No `eval "$(mise activate)"`: that
# is what .zshrc is for.

_dotfiles_mise_shims="$HOME/.local/share/mise/shims"
if [[ -f /etc/NIXOS ]]; then
  path=("${(@)path:#$_dotfiles_mise_shims}")
  # Agent shells can inherit the NixOS setup flag with a stripped PATH.
  for _dotfiles_nix_bin in /run/current-system/sw/bin /run/wrappers/bin; do
    case ":$PATH:" in
      *":$_dotfiles_nix_bin:"*) ;;
      *) path=("$_dotfiles_nix_bin" "${path[@]}") ;;
    esac
  done
  unset _dotfiles_nix_bin
elif [[ -d "$_dotfiles_mise_shims" ]]; then
  case ":$PATH:" in
    *":$_dotfiles_mise_shims:"*) ;;
    *) export PATH="$_dotfiles_mise_shims:$PATH" ;;
  esac
fi
unset _dotfiles_mise_shims

export NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-$HOME/.local}"

# Locally installed binaries (cargo, pipx, mise itself).
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
  esac
fi
