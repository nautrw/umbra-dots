# terminal-wakatime setup
export PATH="$HOME/.wakatime:$PATH"
if command -v terminal-wakatime &>/dev/null; then
    eval "$(terminal-wakatime init)"
fi

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"

# misc. variables
export PATH="$PATH:$HOME/.local/bin:$HOME/.cargo/bin"
export EDITOR=nvim

# keybinds
bindkey '^[[1;5D' backward-word # ctrl+left
bindkey '^[[1;5C' forward-word # ctrl+right
bindkey '^H' backward-kill-word # ctrl+backspace

# history
export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=5000
export SAVEHIST=5000
setopt EXTENDED_HISTORY
setopt SHARE_HISTORY

# aliases
alias ls="eza"
alias rlzsh="source ~/.zshrc"

# plugins
source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
source /usr/share/zsh/plugins/zsh-vi-mode/zsh-vi-mode.plugin.zsh

function zvm_vi_yank() {
    zvm_yank
    print -rn -- "$CUTBUFFER" | wl-copy
}

# starship
eval "$(starship init zsh)"

### Python Venvs
autoload -Uz add-zsh-hook
add-zsh-hook precmd automatically_activate_python_venv

function automatically_activate_python_venv() {
  if [[ -z $VIRTUAL_ENV ]]; then
    activate_venv
  else
    parentdir="$(dirname ${VIRTUAL_ENV})"
    if [[ "$PWD"/ != "$parentdir"/* ]]; then
      deactivate
      activate_venv
    fi
  fi
}

function activate_venv() {
  local d n
  d=$PWD
  until false; do
    if [[ -f $d/.venv/bin/activate ]]; then
      source $d/.venv/bin/activate && echo "\e[32mActivated Python virtual environment: $d/.venv"
      break
    fi
    d=${d%/*}
    [[ $d = *\/* ]] || break
  done
}

# dotnetup: begin
# if [ -x '/home/leo/.dotnetup/dotnetup' ]; then
#     eval "$('/home/leo/.dotnetup/dotnetup' env script --shell zsh --dotnet --dotnetup)"
# fi
# dotnetup: end
