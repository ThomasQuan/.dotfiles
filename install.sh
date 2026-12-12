#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Minimal dots installer for WSL2 (Debian and Ubuntu)
#
# This script installs only the tools that the window branch needs:
#   - zsh, oh-my-zsh, and powerlevel10k (the Ryū prompt)
#   - Neovim
#   - eza
#   - zoxide (the z command)
#
# The macOS branch uses Homebrew instead. The Brewfile is for macOS.
# ---------------------------------------------------------------------------

readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly RESET='\033[0m'

log()  { printf '%b==>%b %s\n' "$BLUE" "$RESET" "$*"; }
ok()   { printf '%b  ok%b %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%b warn%b %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die()  { printf '%b fail%b %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Preconditions
# ---------------------------------------------------------------------------

if [ "$EUID" -eq 0 ]; then
  die "Do not run this script as root. Run it as your normal user."
fi

if ! command -v sudo >/dev/null 2>&1; then
  die "sudo is required."
fi

if [ ! -r /etc/os-release ]; then
  die "Cannot read /etc/os-release."
fi

# shellcheck disable=SC1091
. /etc/os-release

case "${ID:-}" in
  ubuntu|debian) ;;
  *)
    case "${ID_LIKE:-}" in
      *debian*|*ubuntu*) ;;
      *) die "This script supports Debian and Ubuntu only. Found: ${ID:-unknown}" ;;
    esac
    ;;
esac

ARCH="$(dpkg --print-architecture)"
case "$ARCH" in
  amd64|arm64) ;;
  *) die "Unsupported architecture: $ARCH" ;;
esac

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

apt_update() {
  sudo apt-get update
}

apt_install() {
  sudo apt-get install -y "$@"
}

have() {
  command -v "$1" >/dev/null 2>&1
}

# ---------------------------------------------------------------------------
# Base packages
# ---------------------------------------------------------------------------

install_base_packages() {
  log "Installing zsh, zoxide, and the Neovim helpers"
  apt_update
  apt_install \
    ca-certificates \
    curl \
    wget \
    gnupg \
    software-properties-common \
    git \
    zsh \
    stow \
    zoxide \
    ripgrep \
    unzip
  ok "Base packages installed"
}

# ---------------------------------------------------------------------------
# zsh completion cache
# ---------------------------------------------------------------------------

clean_completions() {
  log "Removing broken zsh completion links"
  # Docker Desktop creates _docker symlinks that break when the integration is off.
  sudo find /usr/share/zsh/vendor-completions -xtype l -delete 2>/dev/null || true
  rm -f "$HOME/.zcompdump" "$HOME/.zcompdump-"*
}

# ---------------------------------------------------------------------------
# Neovim (apt PPA on Ubuntu, release tarball elsewhere)
# ---------------------------------------------------------------------------

neovim_is_new_enough() {
  have nvim || return 1
  # The config uses vim.lsp.config and vim.lsp.enable, which need 0.11+.
  nvim --version | grep -Eq '^NVIM v0\.(1[1-9]|[2-9][0-9])'
}

install_neovim_tarball() {
  local asset url tmp
  case "$ARCH" in
    amd64) asset="nvim-linux-x86_64.tar.gz" ;;
    arm64) asset="nvim-linux-arm64.tar.gz" ;;
  esac
  url="https://github.com/neovim/neovim/releases/latest/download/$asset"
  tmp="$(mktemp -d)"
  log "Downloading Neovim from $url"
  curl -fsSL "$url" -o "$tmp/nvim.tar.gz"
  sudo rm -rf /opt/nvim
  sudo mkdir -p /opt/nvim
  sudo tar -xzf "$tmp/nvim.tar.gz" -C /opt/nvim --strip-components=1
  sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm -rf "$tmp"
  ok "Neovim installed from the release tarball"
}

install_neovim() {
  if neovim_is_new_enough; then
    ok "Neovim is already installed"
    return
  fi

  if [ "${ID:-}" = "ubuntu" ]; then
    log "Installing Neovim from the unstable PPA"
    if sudo add-apt-repository -y ppa:neovim-ppa/unstable \
      && apt_update \
      && apt_install neovim; then
      return
    fi
    warn "The Neovim PPA failed; falling back to the release tarball"
  fi

  install_neovim_tarball
}

# ---------------------------------------------------------------------------
# eza (official apt repository)
# ---------------------------------------------------------------------------

install_eza() {
  if have eza; then
    ok "eza is already installed"
    return
  fi

  log "Installing eza from the official apt repository"
  sudo mkdir -p /etc/apt/keyrings
  wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc \
    | sudo gpg --batch --yes --dearmor -o /etc/apt/keyrings/gierens.gpg
  echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" \
    | sudo tee /etc/apt/sources.list.d/gierens.list >/dev/null
  apt_update
  apt_install eza
}

# ---------------------------------------------------------------------------
# zsh stack (oh-my-zsh and powerlevel10k)
# ---------------------------------------------------------------------------

install_zsh_stack() {
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "Installing oh-my-zsh"
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  else
    ok "oh-my-zsh is already installed"
  fi

  if [ ! -d "$custom/themes/powerlevel10k" ]; then
    log "Installing powerlevel10k"
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
      "$custom/themes/powerlevel10k"
  else
    ok "powerlevel10k is already installed"
  fi
}

# ---------------------------------------------------------------------------
# Dotfiles
# ---------------------------------------------------------------------------

install_dotfiles() {
  log "Pulling the git submodules"
  git submodule update --init --recursive

  log "Stowing dotfiles"
  if ! stow --restow .; then
    die "stow failed. Move the conflicting files in \$HOME, then run the script again."
  fi

  log "Linking the Neovim config"
  mkdir -p "$HOME/.config"
  if [ -e "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
    die "$HOME/.config/nvim exists and is not a symlink. Move it, then run the script again."
  fi
  ln -sfn "$PWD/.config/nvim" "$HOME/.config/nvim"
}

# ---------------------------------------------------------------------------
# Default shell
# ---------------------------------------------------------------------------

set_default_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [ "${SHELL:-}" = "$zsh_path" ]; then
    ok "zsh is already the default shell"
    return
  fi

  log "Setting zsh as the default shell"
  sudo chsh -s "$zsh_path" "$USER"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
  log "Starting the minimal dots installer for ${PRETTY_NAME:-$ID}"
  install_base_packages
  clean_completions
  install_neovim
  install_eza
  install_zsh_stack
  install_dotfiles
  set_default_shell
  log "Done. Starting zsh with the Ryū powerlevel10k prompt."
  exec zsh -l
}

main "$@"
