#
# ~/.bash_profile: login environment. ly reads it once before starting Hyprland, so
# everything exported here reaches the whole session (terminals, launcher, keybinds).
#

export PNPM_HOME="$HOME/.local/share/pnpm"
export NEXUS_ROOT="$HOME/nexus"
export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket"  # systemd ssh-agent.socket

for p in "$HOME/flutter/bin" "$PNPM_HOME" "$HOME/.opencode/bin" "$HOME/.local/bin"; do
  case ":$PATH:" in *":$p:"*) ;; *) PATH="$p:$PATH" ;; esac
done
export PATH
export BASH_PROFILE_LOADED=1

[[ -f ~/.bashrc ]] && . ~/.bashrc
