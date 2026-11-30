# Keep command-line tools available to non-interactive zsh processes.
# Conventions (see docs/adr/0002): $HOME-relative paths only, optional tools are
# guarded so a missing install never breaks startup, and PATH changes go through path_add.

# Every source prepends to PATH freely; this keeps the result free of duplicates.
typeset -U path PATH

# path_add <dir>... — prepend existing directories to PATH, preserving argument order.
path_add() {
  local -a dirs=()
  local dir
  for dir in "$@"; do
    [[ -d "$dir" ]] && dirs+=("$dir")
  done
  (( ${#dirs} )) && PATH="${(j/:/)dirs}:$PATH"
}

# rustup (may not be installed yet). Homebrew runs after this to keep priority over cargo.
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# pnpm
if [[ "$(uname -s)" == "Darwin" ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi

# User tool directories, highest priority first.
path_add "$HOME/.local/bin" "$HOME/.opencode/bin" "$HOME/.bun/bin" "$PNPM_HOME"

# Homebrew last so it stays ahead of cargo: Apple Silicon or Linuxbrew.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# fnm: node versions for non-interactive zsh too.
(( $+commands[fnm] )) && eval "$(fnm env --shell zsh)"
