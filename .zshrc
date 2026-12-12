# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git colored-man-pages)
source $ZSH/oh-my-zsh.sh

alias vim=nvim

autoload -U +X bashcompinit && bashcompinit
command -v terraform >/dev/null && complete -o nospace -C "$(command -v terraform)" terraform

show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else cat -n {} | head -500; fi"

# ---- Eza (better ls) -----
export EZA_CONFIG_DIR="$HOME/.config/eza"
alias ls="eza --color=always --long --git --icons=always --no-time --no-user --no-permissions"

# ---- Zoxide (better cd) ----
export PATH="$PATH:$HOME/.local/bin"
if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd="z"
fi

# completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no

# ---- Prompt ----
p10k_theme="$ZSH_CUSTOM/themes/powerlevel10k/powerlevel10k.zsh-theme"
[ -f "$p10k_theme" ] && source "$p10k_theme"
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

alias fetch="sh $HOME/.config/fetch.sh"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# Go
if [ -d /usr/local/go/bin ]; then
  export PATH="/usr/local/go/bin:$PATH"
fi
command -v go >/dev/null && export PATH="$PATH:$(go env GOPATH)/bin"

# Android
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

# Ruby / Java / mise
export PATH="$HOME/.rbenv/bin:$PATH"
command -v rbenv >/dev/null && eval "$(rbenv init -)"
command -v mise >/dev/null && eval "$(mise activate zsh)"

# desc: Launch last used Android emulator
android-sim() {
  local avd
  avd=$(command ls -dt ~/.android/avd/*.avd 2>/dev/null | head -1 | sed 's|.*/\(.*\)\.avd|\1|')
  if [[ -z "$avd" ]]; then
    echo "No AVDs found. Create one in Android Studio."
    return 1
  fi
  echo "Launching: $avd"
  emulator -avd "$avd" &>/dev/null &disown
}

# Machine-local overrides and secrets (not tracked)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
