#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
export PATH="$HOME/.npm-global/bin:$PATH"
. "$HOME/.cargo/env"

. "$HOME/.local/bin/env"
export PICO_SDK_PATH=$HOME/pico-sdk

# iNiR environment
# Terminal colors (Material You from the wallpaper) and the prompt only where someone types: ssh commands, scp and
# scripts that read this file get clean output
case $- in *i*)
  if [ -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt ]; then
    cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
  fi
  # Starship prompt (fish is wired via config.fish; bash needs its own init)
  if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
  fi
  ;;
esac
# end iNiR

# iNiR launcher PATH
case ":$PATH:" in
  *:"$HOME/.local/bin":*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
# end iNiR launcher PATH
