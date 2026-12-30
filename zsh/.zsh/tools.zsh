if [[ ! -f /etc/NIXOS ]]; then
  if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
  elif [[ -x "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate zsh)"
  fi
fi

autoload -Uz colors && colors
setopt prompt_subst

prompt_dir_color="%F{#7287fd}"
prompt_accent_color="%F{#df8e1d}"
prompt_error_color="%F{#d20f39}"
prompt_git_dirty_color="%F{#8839ef}"
prompt_muted_color="%F{#9ca0b0}"
prompt_reset="%f"
prompt_context=""

PROMPT="${prompt_dir_color}%3~${prompt_reset} ${prompt_accent_color}>${prompt_reset} "

if [[ -n "${SSH_CONNECTION:-}" ]]; then
  prompt_context="${prompt_muted_color}%m${prompt_reset}"
fi

# Git diff returns 1 for changes and a higher status for errors.
_prompt_git_dirty() {
  GIT_OPTIONAL_LOCKS=0 command git diff --quiet --no-ext-diff --ignore-submodules 2>/dev/null
  case $? in
    1) return 0 ;;
    0)
      GIT_OPTIONAL_LOCKS=0 command git diff --cached --quiet --no-ext-diff --ignore-submodules 2>/dev/null
      [[ $? == 1 ]]
      ;;
    *) return 1 ;;
  esac
}

# Keep the result of the last direnv load. A failed load still exports
# DIRENV_DIR, and subsequent exports for that directory can be no-ops.
if (( $+functions[_direnv_hook] )) && prompt_direnv_executable=$(whence -p direnv); then
  prompt_direnv_executable=${prompt_direnv_executable:a}
  _direnv_hook() {
    setopt localoptions localtraps
    [[ -o interactive && $ZSH_SUBSHELL -eq 0 ]] || return 0

    local changes failed=0
    changes=$("$prompt_direnv_executable" export zsh) || failed=1
    trap '' INT
    eval "$changes"
    trap - INT
    # Preserve the result across no-op exports and nested interactive shells.
    if [[ -n "$changes" ]] || (( failed )); then
      export prompt_direnv_failed=$failed
    fi
  }
fi

# Render after direnv's precmd hook so entering or leaving a shell updates it.
_prompt_rprompt() {
  local -a parts=()
  (( $1 != 0 )) && parts+=("${prompt_error_color}x${prompt_reset}")
  if _prompt_git_dirty; then
    parts+=("${prompt_git_dirty_color}${prompt_reset}")
  fi
  if [[ -n "${DIRENV_DIR:-}" && ( "${prompt_direnv_failed:-0}" == 1 || -n "${NIX_DIRENV_DID_FALLBACK:-}" ) ]]; then
    parts+=("${prompt_error_color}${prompt_reset}")
  elif [[ -n "${DIRENV_DIR:-}" || -n "${IN_NIX_SHELL:-}" ]]; then
    parts+=("${prompt_dir_color}${prompt_reset}")
  fi
  [[ -n "$prompt_context" ]] && parts+=("$prompt_context")
  printf '%s' "${(j: :)parts}"
}
RPROMPT='$(_prompt_rprompt $?)'
