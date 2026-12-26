#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias bye='shutdown now'

alias gs='git status'
alias gd='git diff'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias glo='git log --oneline --graph --decorate'
alias gl='git log --graph --decorate'
alias gp='git push'
alias gpl='git pull'

alias l='ls -l --color=auto'
alias ll='ls -la --color=auto'
alias c='clear'

alias t='task'
alias hr='herdr'
alias tm='tmux'
alias tma='tmux attach'

alias v='nvim'
alias z='zeditor'
alias zed='zeditor'

alias ls='ls --color=auto'
alias grep='grep --color=auto'

tmm() {
  if command -v tmux &>/dev/null && [ -z "$TMUX" ]; then
      if tmux has-session -t MAIN 2>/dev/null; then
          tmux attach-session -t MAIN
      else
          tmux new-session -s MAIN
      fi
  fi
}

eval "$(starship init bash)"

# opencode
export PATH=/home/kyriakossdr/.opencode/bin:$PATH

# pnpm
export PNPM_HOME="/home/kyriakossdr/.local/share/pnpm"

case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

. "$HOME/.local/bin/env"

complete -C /usr/bin/terraform terraform

/usr/bin/keychain --quiet ~/.ssh/github ~/.ssh/solodev ~/.ssh/handle ~/.ssh/ieee
source ~/.keychain/atlas-sh

# fluttersdk
export PATH="/home/kyriakossdr/flutter/bin:$PATH"
source <(kubectl completion bash)

# nexus
export NEXUS_ROOT="/home/kyriakossdr/nexus"
