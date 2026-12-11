# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# adds extra completion definitions (like node, golang, httpie, wg-quick)
zinit light zsh-users/zsh-completions
# add auto suggestions
zinit light zsh-users/zsh-autosuggestions

# press ESC twice to add sudo to the start of the current command (empty line -> uses last command)
zinit snippet OMZP::sudo
# suggests a package to install if you type a command that is not installed
zinit snippet OMZP::command-not-found

# Load completions (full security check only if dump older than 24h)
autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit
  else
    compinit -C
  fi
}
# replaces standard tab completion with fzf-tab completion
zinit light Aloxaf/fzf-tab

zinit cdreplay -q

# Keybindings
bindkey -e  # Use Emacs keybindings as default
bindkey "^[[1;5C" forward-word  # Ctrl + Right Arrow
bindkey "^[[1;5D" backward-word # Ctrl + Left Arrow
# edit command in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

alias \
c="clear" \
v="nvim" \
j="just" \
cat="bat" \
l="lsd -lh --group-directories-first" \
ls="lsd -h --group-directories-first" \
la="lsd -lah --group-directories-first" \
grep="grep --color=auto" \
mv="mv -i" \
rm="rm -Iv" \
p="ps aux | grep" \
gc='git checkout' \
gn='git checkout -b' \
gds='git diff --staged --stat' \
gf='git fetch' \
gp='git push' \
gs='git status --short' \
gsb='git status --short --branch' \
gu='git pull' \
gsu='git submodule update' \
lg="lazygit" \
ld="lazydocker" \
doco="docker compose" \
up='sudo dnf update -y && flatpak update -y' \
open='xdg-open'

# History
HISTSIZE=50000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Shell integrations
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# zoxide
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# starship
if command -v starship >/dev/null 2>&1; then
  export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship/starship.toml"
  eval "$(starship init zsh)"
fi

# pnpm
export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# fnm
FNM_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env)"
  fi
fi

# colors command line (is supposed to load last)
zinit light zsh-users/zsh-syntax-highlighting
