# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Setup $PATH
if [[ "$OSTYPE" == darwin* ]]; then
  if [ -f /etc/profile ]; then

    # Setup PATH from scratch every time
    PATH=""
    MANPATH=""
    source /etc/profile

    eval "$(/opt/homebrew/bin/brew shellenv)"

    if hash gls 2> /dev/null; then
      # Overwrite builtins with homebrew-installed GNU ones
      for gnu in coreutils findutils grep gnu-sed gawk; do
        export PATH="$HOMEBREW_PREFIX/opt/$gnu/libexec/gnubin:$PATH"
        export MANPATH="$HOMEBREW_PREFIX/opt/$gnu/libexec/gnuman:$MANPATH"
      done
    fi

  fi
elif [[ "$OSTYPE" == linux* ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi
alias dbx-init="$HOME/dotfiles/misc/dbx-init"

# main zsh options  {{{1
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
DISABLE_AUTO_TITLE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

plugins=()

source $ZSH/oh-my-zsh.sh

# User configuration

# Preferred editor
export EDITOR='nvim'

# Print output in terminal, don't enter a pager
export PAGER=""

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Custom settings and alisases  {{{1
# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

bindkey "^N" history-beginning-search-forward
bindkey "^P" history-beginning-search-backward

export LESS_TERMCAP_mb=$'\E[01;31m'
export LESS_TERMCAP_md=$'\E[01;34m'
export LESS_TERMCAP_me=$'\E[0m'
export LESS_TERMCAP_se=$'\E[0m'
export LESS_TERMCAP_so=$'\E[01;44;33m'
export LESS_TERMCAP_ue=$'\E[0m'
export LESS_TERMCAP_us=$'\E[01;32m'

export CLICOLOR=1
export LSCOLORS=exfxcxdxbxegedabagacad
export LS_COLORS=$LS_COLORS:'di=0;34:ln=0;36:ex=0;35:ow=30;42:'
export JQ_COLORS='0;36:0;36:0;36:0;36:0;36:0;31:0;31'

eza_git_ls () {
  # switch between --git and --git-repos based on the presence of .git dir
  DIR="."
  for var in "$@"; do
    if [ -d "$var" ]; then
      DIR="$var"
    fi
  done
  if [ -d "$DIR"/.git ]; then
    eza --group-directories-first --icons --git "$@"
  else
    eza --group-directories-first --icons --git-repos "$@"
  fi
}

if hash eza 2> /dev/null; then
  export EZA_CONFIG_DIR="$HOME/.config/eza"
  alias ls="eza_git_ls -l --no-filesize --no-permissions --no-user --no-time"
  alias la="eza_git_ls -la --no-filesize --no-permissions --no-user --no-time"
  alias lt="eza_git_ls -l --no-filesize --no-permissions --no-user --no-time --tree --level=2"
  alias ll="eza_git_ls -l --total-size"
  alias lla="eza_git_ls -la --total-size"
  if hash gls 2> /dev/null; then
    alias lss="gls -F --color --group-directories-first"
  else
    alias lss="ls"
  fi
elif hash gls 2> /dev/null; then
  alias ll="gls -F --color --group-directories-first"
  alias ls="gls -Flh --color --group-directories-first"
  alias la="gls -Flha --color --group-directories-first"
  alias lt="tree -L 2 --dirsfirst"
else
  alias ll="ls -F"
  alias ls="ls -Flh"
  alias la="ls -Flha"
  alias lt="tree -L 2 --dirsfirst"
fi

if [[ "$OSTYPE" == linux* ]]; then
  alias trash="trash-put"
fi

ta () {
  if [[ $# == 1 ]]; then
    # if only one arg, assume it is for -t
    tmux attach -t $@
  else
    # else requires -t and all args are passed
    tmux attach $@
  fi
}

alias tl="tmux list-sessions"
alias exe="chmod u+x"
alias fold="fold -s"

# Set server-appropriate permissions on a directory (default: .):
#   directories -> 755 (rwxr-xr-x)
#   files       -> 644 (rw-r--r--)
#   owner       -> egserver:egserver
# No world-writable bits, no setgid, no server-specific groups.
fixperms() {
  if [[ $# -eq 0 ]]; then
    print -u2 "fixperms: missing directory argument"
    print -u2 "usage: fixperms <dir>"
    return 1
  fi
  local target="$1"
  if [[ ! -d "$target" ]]; then
    print -u2 "fixperms: '$target' is not a directory"
    return 1
  fi
  find "$target" -type d -exec chmod 755 {} +
  find "$target" -type f -exec chmod 644 {} +
  chown -R egserver:egserver "$target" 2>/dev/null || true
}

alias vl="pyenv virtualenvs"
alias va="pyenv activate"
alias vc="pyenv virtualenv"
alias vd="pyenv virtualenv-delete"

alias uvl="uv python list"
alias uvc="uv venv"
uva() { source "${1:-.}/.venv/bin/activate" }
alias uvd="deactivate"
# auto-activate .venv on cd
autoload -Uz add-zsh-hook
_venv_auto() {
  local dir="$PWD" target=""
  while [[ "$dir" != / ]]; do
    [[ -f "$dir/.venv/bin/activate" ]] && { target="$dir/.venv"; break; }
    dir="${dir:h}"
  done

  # Already in the right environment: nothing to do
  [[ -n "$target" && "$VIRTUAL_ENV" == "$target" ]] && return

  if [[ -n "$VIRTUAL_ENV" ]]; then
    if (( $+functions[deactivate] )); then
      deactivate
    else
      # Stale/inherited VIRTUAL_ENV: clean it up manually
      local old="$VIRTUAL_ENV"
      export PATH="${PATH//${old}\/bin:/}"
      export PATH="${PATH//:${old}\/bin/}"
      export PATH="${PATH//${old}\/bin/}"
      unset VIRTUAL_ENV VIRTUAL_ENV_PROMPT
    fi
  fi

  [[ -n "$target" ]] && source "$target/bin/activate"
}
add-zsh-hook chpwd _venv_auto
_venv_auto

alias gs="git status --short"
alias co="git checkout"
alias ga="git add"
alias gd="git diff"
alias gc="git commit"
alias gcm="git commit -m"
alias gca="git commit --amend"
alias czz="git stash save"
alias czp="git stash pop && gs"
alias glog="git log --oneline --date=short --format='%C(6)%cd %C(blue)[%h] %C(8){%an}%C(auto)%d %s'"
alias gl="glog --graph --topo-order -15"
alias gL="glog --graph --topo-order -30 --all"
alias grlog="git reflog --format='%C(6)%cr%C(auto) %h %C(9)%gD %C(auto)%gs %d'"
alias glr="grlog -15"
alias gR="git reset HEAD^ && gs"

alias Gl="$EDITOR -c 'Flog'"
alias GL="$EDITOR -c 'Flog -all'"
alias Gs="$EDITOR -c ':Gedit :'"
alias GS=Gs
alias nv="nvim -c 'FzfLua git_files'"

export FZF_DEFAULT_OPTS='--color 16,bg+:0,fg+:-1:regular,pointer:4'

# Use fzf's native completion directly with <Tab>.
# An empty trigger means fzf completion is invoked without requiring **.
export FZF_COMPLETION_TRIGGER=''
export FZF_COMPLETION_OPTS='--preview-window=right:50%:wrap'

# Show devicons in file/dir completion as colored-icon<TAB>path. The opts are
# scoped to path/dir completion only (other completion pickers have no icon
# field, and --accept-nth=2 would insert nothing there). Display and matching
# use both fields; only the path (field 2) is inserted on accept. --ansi
# renders the icon colors while leaving names plain for fzf's match
# highlighting (fzf-lua style).
export FZF_COMPLETION_PATH_OPTS="--ansi --delimiter='\t' --with-nth='{1} {2}' --accept-nth=2"
export FZF_COMPLETION_DIR_OPTS="$FZF_COMPLETION_PATH_OPTS"

# Preview files and directories in fzf completion.
_fzf_comprun() {
  local walker_root='.'
  local walker_types='file,dir'
  local argument
  local read_walker_types=false

  for argument in "$@"; do
    if $read_walker_types; then
      walker_types=$argument
      read_walker_types=false
      continue
    fi

    case "$argument" in
      --walker) read_walker_types=true ;;
      --walker-root=*) walker_root=${argument#--walker-root=} ;;
      --walker=*) walker_types=${argument#--walker=} ;;
    esac
  done

  local fd_types='--type f --type d'
  if [[ "$walker_types" == dir,* ]]; then
    fd_types='--type d'
  fi

  local quoted_root=${(q)walker_root}
  local root_args=''
  [[ "$walker_root" != . ]] && root_args=" $quoted_root"

  # Decoration appended to every fd source: icon colors from eza are kept,
  # names are reset to plain so fzf match highlighting shows through. Double
  # quotes only (no single quotes), because the sources are embedded in a
  # single-quoted printf argument inside the ctrl-r toggle action below.
  local icon_pipe='| xargs -r -d "\n" eza -1 --icons=always --color=always -d | sed -E "s/^((\x1b\[[0-9;]*m)*\S+) /\1\x1b[0m\t/; :a; s/(\t[^\x1b]*)\x1b\[[0-9;]*m/\1/; ta; s/\x1b\[[0-9;]*m$//"'

  local recursive_source="fd --hidden --follow --exclude .git $fd_types .$root_args$icon_pipe"
  local current_source="fd --hidden --follow --exclude .git --max-depth 1 $fd_types .$root_args$icon_pipe"
  local recursive_action="reload($recursive_source)"
  local current_action="reload($current_source)"
  local toggle_action

  toggle_action="case \"\$FZF_PROMPT\" in 'c>'*) printf '%s\\n' 'change-prompt(r> )+$recursive_action' ;; *) printf '%s\\n' 'change-prompt(c> )+$current_action' ;; esac"

  shift

  fzf \
    --preview 'if [ -d {2} ]; then eza -1 --color=always --group-directories-first --icons=always --git -- {2}; else bat --style=numbers --color=always --line-range :500 -- {2}; fi' \
    --prompt='c> ' \
    --bind="ctrl-r:transform:$toggle_action" \
    "$@"
}

# Generate completion candidates with fd instead of fzf's built-in walker,
# so the initial list and the reloaded lists come from the same source.
# Omitting the search path when the root is '.' keeps fd from prefixing
# entries with './'. Output is decorated as colored-icon<TAB>path (same
# pipeline as the reload sources above).
_fzf_decorate_icons() {
  xargs -r -d '\n' eza -1 --icons=always --color=always -d \
    | sed -E "s/^((\x1b\[[0-9;]*m)*\S+) /\1\x1b[0m\t/; :a; s/(\t[^\x1b]*)\x1b\[[0-9;]*m/\1/; ta; s/\x1b\[[0-9;]*m$//"
}

_fzf_compgen_path() {
  local root_args=()
  [[ "$1" != . ]] && root_args=("$1")
  fd --hidden --follow --exclude .git --max-depth 1 --type f --type d . "${root_args[@]}" | _fzf_decorate_icons
}

_fzf_compgen_dir() {
  local root_args=()
  [[ "$1" != . ]] && root_args=("$1")
  fd --hidden --follow --exclude .git --max-depth 1 --type d . "${root_args[@]}" | _fzf_decorate_icons
}

source $(brew --prefix)/opt/fzf/shell/key-bindings.zsh
source $(brew --prefix)/opt/fzf/shell/completion.zsh
export FZF_DEFAULT_COMMAND='
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 &&
  git ls-files --cached --others --exclude-standard ||
  fd --type f --hidden
'

zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*' menu no

# Change working dir in shell to last dir in lf on exit
lfcd () {
    tmp="$(mktemp)"
    lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir="$(cat "$tmp")"
        rm -f "$tmp"
        if [ -d "$dir" ]; then
            if [ "$dir" != "$(pwd)" ]; then
                cd "$dir"
            fi
        fi
    fi
}

# source other files  {{{1
function sourcex() { [ -f "$1" ] && source "$1" ; }
sourcex "$HOME/.bash_local"

export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/.cargo/bin"
[ -d "/Applications/Visual Studio Code.app/Contents/Resources/app/bin" ] &&
  export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

typeset -g POWERLEVEL9K_PYTHON_ICON='\UF0320'
