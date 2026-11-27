# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git asdf ansible kubectx kubectl nvm yarn npm colored-man-pages zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

export PATH="/opt/homebrew/bin:$PATH"

alias vim=nvim

export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /opt/homebrew/bin/terraform terraform

show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi"

# ----- Bat (better cat) -----
export BAT_THEME=soshoku-washi
alias cat=bat

# ---- Eza (better ls) -----
export EZA_CONFIG_DIR="$HOME/.config/eza"
alias ls="eza --color=always --long --git --icons=always --no-time --no-user --no-permissions"

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"
alias cd="z"

# completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons -a --group-directories-first --git --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --icons -a --group-directories-first --git --color=always $realpath'

# ---- Prompt ----
[ -f /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme ] && source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

alias fetch="sh $HOME/.config/fetch.sh"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# Go
command -v go >/dev/null && export PATH="$PATH:$(go env GOPATH)/bin"

# Android
export ANDROID_SDK_ROOT=$HOME/Library/Android/sdk
export ANDROID_HOME=$ANDROID_SDK_ROOT
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH

# Ruby / Java / mise
export PATH="/opt/homebrew/opt/ruby/bin:$HOME/.rbenv/bin:$PATH"
command -v rbenv >/dev/null && eval "$(rbenv init -)"
/usr/libexec/java_home >/dev/null 2>&1 && export JAVA_HOME=$(/usr/libexec/java_home)
command -v mise >/dev/null && eval "$(mise activate zsh)"

export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
export PATH="$PATH:$HOME/.local/bin"

# Android Studio & XCode Opener
# Open folder in Xcode
xc() { open "${1:-.}"/*.xcworkspace 2>/dev/null || open "${1:-.}"/*.xcodeproj 2>/dev/null || echo "No Xcode project found"; }

# Open folder in Android Studio
ads() { open -a "Android Studio" "${1:-.}"; }


# Sim last session
# desc: Launch last booted iOS simulator
ios-sim() {
  local udid
  udid=$(xcrun simctl list devices available --json 2>/dev/null | python3 -c "
import json, sys
data = json.load(sys.stdin)
best = None
for devices in data['devices'].values():
    for d in devices:
        t = d.get('lastBootedAt', '')
        if t and (not best or t > best[0]):
            best = (t, d['udid'], d['name'])
if best:
    print(best[1])
" 2>/dev/null)
  if [[ -z "$udid" ]]; then
    echo "No previously booted simulators found."
    return 1
  fi
  local name
  name=$(xcrun simctl list devices available | grep "$udid" | sed 's/ (.*//;s/^  *//')
  echo "Launching: $name"
  open -a Simulator --args -CurrentDeviceUDID "$udid"
}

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


export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Machine-local overrides and secrets (not tracked)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
