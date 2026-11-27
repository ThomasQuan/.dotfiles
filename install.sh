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

# Rebuild bat theme cache (soshoku-washi)
bat cache --build

# Bar + window borders (started by aerospace on launch too)
brew services start felixkratz/formulae/sketchybar
brew services start felixkratz/formulae/borders

# Fonts
echo "Installing sketchybar-app-font-bg..."
# Define variables
ZIP_URL="https://github.com/SoichiroYamane/sketchybar-app-font-bg/archive/refs/tags/v0.0.11.zip"
ZIP_FILE="$HOME/Downloads/sketchybar-app-font-bg.zip"
EXTRACT_DIR="$HOME/Downloads/sketchybar-app-font-bg-0.0.11"

# Download, unzip, install, and clean up
curl -L $ZIP_URL -o $ZIP_FILE && \
unzip $ZIP_FILE -d $HOME/Downloads && \
cd $EXTRACT_DIR && \
pnpm install && \
pnpm run build:install && \
rm -rf $ZIP_FILE $EXTRACT_DIR

# Reload shell
echo "Reloading shell..."
source ~/.zshrc
