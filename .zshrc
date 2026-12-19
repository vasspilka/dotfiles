###########################
# ZSH DEFAULTS
###########################

ZSH="$HOME/.oh-my-zsh"
ENABLE_CORRECTION="false"

# Platform detection
case "$(uname -s)" in
  Darwin) IS_MAC=true ;;
  Linux)  IS_LINUX=true ;;
esac

###############################
# Inits, sourcing and plugins
###############################
export EDITOR="nvim"
export ERL_AFLAGS="-kernel shell_history enabled"
export KERL_BUILD_DOCS=yes

# Path & Env Exports
if [ "$IS_MAC" = true ]; then
  if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -f /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  export PATH=$PATH:/Applications/Postgres.app/Contents/Versions/latest/bin
  export PATH="/usr/local/opt/libpq/bin:$PATH"
fi

eval "$(mise activate zsh)"
export PATH=$HOME/.cargo/bin:$PATH
export PATH=$HOME/.docker/bin:$PATH
export PATH=$HOME/.local/bin:$PATH

# Starship prompt
eval "$(starship init zsh)"
stty -ixon
autoload bashcompinit
bashcompinit
autoload -U compinit && compinit

# No autocorrect
unsetopt correct_all

## Plugins
source $HOME/antigen.zsh
source $HOME/.zprofile

antigen use oh-my-zsh
antigen bundle agkozak/zsh-z
antigen bundle zsh-users/zsh-syntax-highlighting
antigen bundle zsh-users/zsh-autosuggestions
antigen bundle git
antigen bundle mix
antigen bundle zsh-users/zsh-completions

antigen apply

source <(fzf --zsh)

#####################
## Aliases
#####################

# System
alias   e="nvim"
[ "$IS_LINUX" = true ] && alias pac="sudo pacman"

# JS
alias  yi="yarn install"
alias  ys="yarn start"
alias  yt="yarn test"
alias  yb="yarn build"

alias  szsh="nvim ~/.zshrc"
alias stmux="nvim ~/.tmux.conf"
alias  svim="nvim ~/.vimrc"

alias  note="nvim ~/notes/note.org"
alias bnote="nvim ~/notes/books.org"
alias dnote="nvim ~/notes/developer.org"

alias mine='sudo chown -R $USER'
[ "$IS_LINUX" = true ] && alias open='xdg-open'
alias tmux='tmux -u'

alias dk='docker'
alias dkc='docker-compose'
alias c='claude --dangerously-skip-permissions'


## Elixir Phoenix
alias  mt="mix test"
alias mixs='iex -S mix'
alias ms='mix phx.server'
alias mxs='iex -S mix phx.server'
alias mck='mix do format, credo, dialyzer, test'
alias killbeam="pkill -TERM -f beam"
alias ashremigrate='mix do ash_postgres.generate_migrations, ash_postgres.migrate'

## Git
alias gamend='git commit -a --amend'
alias gitdeletemerged='git branch --merged | egrep -v "(^\*|master|main|dev)" | xargs git branch -d'

# Move a branch out of its linked worktree into the main checkout, then delete the worktree.
# Usage: wt-adopt [branch]   (defaults to the branch of the worktree you're in)
wt-adopt() {
  emulate -L zsh

  local branch=${1:-$(git symbolic-ref --quiet --short HEAD 2>/dev/null)}
  if [[ -z $branch ]]; then
    print -u2 "usage: wt-adopt <branch>"
    return 2
  fi

  local porcelain
  porcelain=$(git worktree list --porcelain) || return 1

  # The first entry of `git worktree list` is always the main worktree.
  local line current main_wt wt_path
  for line in ${(f)porcelain}; do
    case $line in
      ("worktree "*)
        current=${line#worktree }
        [[ -z $main_wt ]] && main_wt=$current ;;
      ("branch refs/heads/$branch")
        wt_path=$current ;;
    esac
  done

  if [[ -z $wt_path ]]; then
    print -u2 "wt-adopt: no worktree has '$branch' checked out"
    return 1
  fi
  if [[ $wt_path == $main_wt ]]; then
    print -u2 "wt-adopt: '$branch' is already checked out in the main worktree ($main_wt)"
    return 1
  fi

  local dirty
  dirty=$(git -C $wt_path status --porcelain) || return 1
  if [[ -n $dirty ]]; then
    print -u2 "wt-adopt: $wt_path has uncommitted changes:"
    print -u2 -- $dirty
    return 1
  fi
  dirty=$(git -C $main_wt status --porcelain --untracked-files=no) || return 1
  if [[ -n $dirty ]]; then
    print -u2 "wt-adopt: the main worktree ($main_wt) has uncommitted changes:"
    print -u2 -- $dirty
    return 1
  fi

  # Don't stand in the directory we're about to delete.
  [[ ${PWD:A}/ == ${wt_path:A}/* ]] && cd $main_wt

  git worktree remove $wt_path || return 1
  git -C $main_wt switch $branch || return 1
  print "wt-adopt: '$branch' is now checked out in $main_wt; removed $wt_path"
}

# Tab-complete the branches checked out in linked worktrees.
_wt-adopt() {
  local -a branches
  local line n=0
  for line in ${(f)"$(git worktree list --porcelain 2>/dev/null)"}; do
    case $line in
      ("worktree "*) (( n++ )) ;;
      ("branch refs/heads/"*) (( n > 1 )) && branches+=(${line#branch refs/heads/}) ;;
    esac
  done
  compadd -a branches
}
# Antigen stubs compdef during startup and runs compinit at the first prompt, so register after it.
_wt-adopt-register() {
  compdef _wt-adopt wt-adopt
  add-zsh-hook -d precmd _wt-adopt-register
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _wt-adopt-register

## Places
alias Work="~/Work"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools

# Pi
export PATH="/Users/vasilisspilka/.local/share/mise/installs/node/24.18.0/bin:$PATH"
