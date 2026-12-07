#!/bin/zsh

# Install Homebrew
echo "Installing Homebrew..."
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew analytics off

# Install Homebrew packages using Brewfile
echo "Installing Homebrew packages..."
brew bundle --file=./Brewfile

# Start Services
echo "Starting Services (grant permissions)..."

# Macos defaults
echo "Setting MacOS defaults..."
defaults write -g NSWindowShouldDragOnGesture -bool true
defaults write -g NSAutomaticWindowAnimationsEnabled -bool false

# nvim config (submodule)
git submodule update --init --recursive

# Stow dotfiles (.zshrc and .gitconfig are machine-specific, see .stow-local-ignore)
echo "Stowing dotfiles..."
stow .

# Rebuild bat theme cache (soshoku-washi, soshoku-sumi, soshoku-ryu)
bat cache --build

# Window borders
brew services start felixkratz/formulae/borders

# Reload shell
echo "Reloading shell..."
source ~/.zshrc
