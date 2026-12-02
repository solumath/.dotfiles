# Powerlevel10k instant prompt. Keep close to the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
export DOTFILES="${HOME}/.dotfiles"
ZSH_THEME="powerlevel10k/powerlevel10k"
ZSH_CUSTOM="$DOTFILES/zsh/custom"

# Move zcompdump to cache dir, must be before sourcing oh-my-zsh.sh
mkdir -p "$HOME/.cache/zsh"
ZSH_COMPDUMP="${HOME}/.cache/zsh/.zcompdump-${(%):-%m}-${ZSH_VERSION}"

# Add specific ssh keys to agent
zstyle :omz:plugins:ssh-agent identities id_ed25519 github_solumath

# Fixes pasting URLs and other text
DISABLE_MAGIC_FUNCTIONS="true"

HISTSIZE=100000000
SAVEHIST=100000000
HIST_STAMPS="%d/%m/%Y %T"

# zsh-syntax-highlighting must be last
plugins=(
  git
  zsh-autosuggestions
  ssh-agent
  zsh-fzf-history-search
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

export EDITOR='nvim'
export VISUAL='nvim'

alias k="kubectl"
alias config_update="git -C $DOTFILES pull --recurse-submodules && git -C $DOTFILES submodule update --init --recursive && exec zsh"
alias config_push="git -C $DOTFILES add . && git -C $DOTFILES commit -m 'Update dotfiles' && git -C $DOTFILES push"
alias d="docker"
function dp() {
  if (( $# == 1 )) && [[ $1 == --help || $1 == -h ]]; then
    docker ps "$@"
    return
  fi

  setopt local_options pipefail
  docker ps "$@" --format '{{.Label "com.docker.compose.project"}}\t{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.CreatedAt}}\t{{.Status}}' \
    | sort -t $'\t' -k1,1 -k3,3 \
    | awk -F '\t' 'BEGIN { OFS="\t"; print "CONTAINER ID", "NAMES", "IMAGE", "CREATED AT", "STATUS" }
      !seen || $1 != stack { stack=$1; seen=1; label=stack == "" ? "standalone" : stack; print "├── " label, "", "", "", "" }
      { print "│ " $2, $3, $4, $5, $6 }' \
    | column -t -s $'\t' \
    | awk '/^├── / { if (seen++) print "" } { print }'
}
alias dc="docker compose"
alias dcrebuild="docker compose down && docker compose up --build -d"
alias dclogs="docker compose logs -ft"
alias n="nvim"
alias gt="g tree"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

typeset -U path   # dedupe PATH
path=("$HOME/bin" "$HOME/.local/bin" "$HOME/go/bin" $path)
export REGISTRY_AUTH_FILE="${HOME}/.docker/config.json"

bindkey '^H' backward-kill-word       # Ctrl+Backspace removes the word before the cursor
bindkey '^[[1;5C' forward-word        # Ctrl+Right
bindkey '^[[1;5D' backward-word       # Ctrl+Left
bindkey '^[[3;5~' kill-word           # Ctrl+Delete
bindkey '^I' menu-complete            # Tab key for completion
bindkey '^[[Z' reverse-menu-complete  # Shift+Tab for reverse completion

function backward-kill-full-word() {
  local WORDCHARS='*?_-.[]~=/&;!#$%^(){}<>|@'
  zle backward-kill-word
}
zle -N backward-kill-full-word        # Register Zsh Line Editor widget for the custom function
bindkey '^W' backward-kill-full-word

# https://github.com/jdx/mise
# a dev tool to manage version of go, python, npm, ...
if command -v mise > /dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# Completions generated at runtime, cached in ~/.cache/zsh/completions, regenerated when the binary is newer
_cached_completion() {
  local cmd=$1; shift
  local bin=$(command -v $cmd) || return
  local file="$HOME/.cache/zsh/completions/_$cmd"
  if [[ ! -s $file || $bin -nt $file ]]; then
    mkdir -p "${file:h}"
    "$bin" "$@" > "$file" 2>/dev/null || { rm -f "$file"; return }
  fi
  source "$file"
}
_cached_completion oc completion zsh
_cached_completion restic generate --zsh-completion /dev/stdout
_cached_completion kubectl completion zsh

# Load custom zshrc if exists, so every machine can have its own settings
[ -f ~/.zshrc_custom ] && source ~/.zshrc_custom
