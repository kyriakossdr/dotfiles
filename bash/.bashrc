#
# ~/.bashrc: interactive shells only. Environment (PATH, exports) lives in ~/.bash_profile.
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# A session started before ~/.bash_profile was loaded lacks its environment: load it
# (it sources this file again), then stop here so nothing runs twice.
if [[ -z $BASH_PROFILE_LOADED ]]; then . ~/.bash_profile; return; fi

# --- aliases ---
alias bye='shutdown now'

alias gs='git status'
alias gd='git diff'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias glo='git log --oneline --graph --decorate'
alias gl='git log --graph --decorate'
alias gp='git push'
alias gpl='git pull'

alias ls='ls --color=auto'
alias l='ls -l --color=auto'
alias ll='ls -la --color=auto'
alias grep='grep --color=auto'
alias c='clear'

alias t='task'
alias hr='herdr'
alias tm='tmux'
alias tma='tmux attach'

alias v='nvim'
alias z='zeditor'
alias zed='zeditor'

# --- functions ---
tmm() {
  if command -v tmux &>/dev/null && [ -z "$TMUX" ]; then
      if tmux has-session -t MAIN 2>/dev/null; then
          tmux attach-session -t MAIN
      else
          tmux new-session -s MAIN
      fi
  fi
}

# --- shell options ---
shopt -s autocd                         # type a folder name to cd into it
bind 'set completion-ignore-case on'    # Tab ignores upper/lower case

# --- history ---
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups        # no duplicates, no lines starting with a space
shopt -s histappend                     # panes append to the history instead of overwriting it

# --- prompt ---
_save_history() { history -a; }        # save each command right away (runs before every prompt)
starship_precmd_user_func=_save_history
eval "$(starship init bash)"

# Completions for kubectl, terraform, etc. load on demand from bash-completion.
