#!/usr/bin/env bash
set -euo pipefail

# Install Homebrew on Linux if it is missing.
if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew on Linux..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Load Homebrew into this shell.
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

brew analytics off

# Install Homebrew packages using Brewfile
echo "Installing Homebrew packages..."
brew bundle --file=./Brewfile

# nvim config (submodule)
git submodule update --init --recursive

# Stow dotfiles (.zshrc and .gitconfig are machine-specific, see .stow-local-ignore)
echo "Stowing dotfiles..."
stow .

# Rebuild bat theme cache (soshoku-sumi, soshoku-washi)
bat cache --build

# Reload shell
echo "Reloading shell..."
exec zsh
