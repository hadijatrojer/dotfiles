if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto'
  alias ll='eza -l --icons=auto --group-directories-first'
  alias la='eza -a --icons=auto'
  alias lt='eza --tree'
  alias l='eza -lahG --icons=auto --no-permissions --no-user'
fi

# Let jq finish reading before less takes control of the terminal.
_jq_less() {
  local output
  output=$(mktemp) || return
  {
    jq -C . > "$output" || return
    if [[ -s "$output" ]]; then
      less -RF "$output"
    fi
  } always {
    rm -f -- "$output"
  }
}

# Prefix global aliases so ordinary arguments stay literal.
alias -g ,f='| fzf'
alias -g ,h='| head'
alias -g ,t='| tail'
alias -g ,g='| grep --color=auto'
alias -g ,j='| _jq_less'
alias -g ,l='| less -RF'
alias -g ,ll='2>&1 | less -RF'
alias -g ,ne='2> /dev/null'
alias -g ,nul='> /dev/null 2>&1'

alias port_forward='ssh -L 8081:localhost:8081 dev'
alias serve='python3 -m http.server 8081'

# Common `less` misspellings
alias lees='less'
alias elss='less'
alias sless='less'

# Markdown reader and diff review.
alias m='ramble'
alias d='debrief'

n() {
  if (( $# == 0 )); then
    print -u2 'usage: n <package> [args...]'
    return 1
  fi
  local package=$1
  shift
  command nix run "nixpkgs#$package" -- "$@"
}
