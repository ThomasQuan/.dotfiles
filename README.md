# ☕ dots

<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/469e1785-5238-41b2-9b94-f2557ef10563" />

This repository holds the dotfiles for a macOS laptop and a Windows WSL2 machine. Dotfiles are configuration files that start with a dot, such as `.zshrc`. The `main` branch serves macOS. The `window` branch serves WSL2. WSL2 (Windows Subsystem for Linux 2) is a Linux environment inside Windows.

## How it works

1. [Stow](install.sh) - creates symlinks from this repository into `$HOME`. A symlink is a file that points to another file.
2. [Submodules](.gitmodules) - `.config/nvim` and `extras/soshoku-washi` are git submodules. A submodule is a separate repository pinned inside this repository.
3. [install.sh](install.sh) - installs the packages for the branch: Homebrew on `main`, a minimal apt setup on `window` (zsh, powerlevel10k, Neovim, eza, and zoxide). It pulls the submodules, runs `stow .`, and reloads the shell. Homebrew is a package manager.
4. [.stow-local-ignore](.stow-local-ignore) - lists the paths that stow skips. The list differs by branch.

## Theme

1. [Soshoku](extras/soshoku-washi/) - the theme family. It has three flavors: Washi, Sumi, and Ryū.
2. [Soshoku Washi](extras/soshoku-washi/) - the warm parchment light theme for daylight.
3. [Soshoku Sumi](extras/soshoku-washi/) - the ash-gray light theme for a dim room.
4. [Soshoku Ryū](extras/soshoku-washi/) - the dark theme with a Kanagawa Dragon ground, a dark color scheme.
5. [Zed theme](.config/zed/themes/soshoku-washi.json) - defines Washi, Sumi, and Ryū for Zed. The Zed settings use Washi for light and Sumi for dark.
6. [bat themes](.config/bat/themes/) - holds the `soshoku-sumi` and `soshoku-washi` themes. The `main` branch also holds `soshoku-ryu`.
7. [delta themes](.config/delta/) - holds the git diff themes. `.gitconfig` selects `soshoku-sumi`. The `main` branch also holds `soshoku-ryu`.
8. [eza theme](.config/eza/theme.yml) - colors the `eza` file listing with the Sumi palette.
9. [nvim colors](.config/nvim/colors/) - holds `soshoku-ryu.lua` and `soshoku-washi.lua`.
10. [WezTerm palette](.config/wezterm/lua/appearance.lua) - defines the Washi, Sumi, and Ryū palettes. The `FLAVOR` variable selects the active palette; the current value is `ryu`.
11. [tmux theme](.config/tmux/tmux.conf) - sets the Sumi status bar, borders, and messages.
12. [Palette notes](https://github.com/ThomasQuan/Soshoku) - the Soshoku repository explains the pigments, the contrast, and the design. The `window` branch also holds `docs/soshoku-washi.md`.

## Terminal

1. [WezTerm](.config/wezterm/) - the terminal config, appearance, keymaps, and helpers. The font is FiraCode Nerd Font Mono, a font with icons, at size 18. The leader key is `Home`.
2. [tmux](.config/tmux/tmux.conf) - the terminal multiplexer config. A multiplexer runs several terminal sessions inside one window. The prefix key is `C-a`.
3. [sesh](.config/sesh/sesh.toml) - the session picker config. It defines a `dots` session that opens Neovim. The `main` branch points the session at `~/dots` and imports `spp.toml`; the `window` branch points it at `~/.dotfiles`.

## Shell

1. [zsh](.zshrc) - the shell config. It loads Oh My Zsh, a zsh framework, plus plugins, aliases, and tool paths. It aliases `ls` to `eza` and `cd` to `zoxide`. The `main` branch also aliases `cat` to `bat`. The `main` branch adds macOS helpers for Xcode, Android Studio, and the iOS simulator. The `window` branch adds an Android emulator helper.
2. [Powerlevel10k](.p10k.zsh) - the prompt config. It uses the lean style and the Ryū palette.
3. [fetch](.config/fetch.sh) - prints a small box with the user name and the host name.

## Editor

1. [Zed](.config/zed/) - the editor config. It holds `settings.json`, `keymap.json`, `tasks.json`, the Soshoku theme, and the search scopes.
2. [Zed search scopes](.config/zed/search-scopes/) - per-repo search scopes. `scripts/search-scopes.ts` writes the scopes into `keymap.json` as `pane::DeploySearch` bindings.
3. [Neovim](.config/nvim/) - a git submodule of `kickstart.nvim`. It adds the Soshoku colorscheme, LSP (Language Server Protocol) servers, treesitter syntax highlighting, fzf-lua search, and formatting.

## Git

1. [git](.gitconfig) - sets the user, the editor, the pager, and the merge style. The editor is `nvim`. The pager is `delta`. The merge style is `zdiff3`.
2. [delta](.config/delta/) - the diff themes for `git diff`.
3. [lazygit](.config/lazygit/config.yml) - the terminal git UI config.
4. [gh-dash](.config/gh-dash/config.yml) - the GitHub dashboard config. It lists pull requests and issues in three sections each.
5. [global ignore](.config/git/ignore) - lists the files that git ignores in every repository.

## CLI Tools

1. [bat](.config/bat/) - the `bat` config and themes. `bat` is a `cat` replacement with syntax highlighting. The `window` branch selects `soshoku-sumi`; the `main` branch selects `soshoku-ryu`.
2. [eza](.config/eza/theme.yml) - the `eza` colors. `eza` is an `ls` replacement.
3. [television](.config/television/) - the fuzzy finder config and channels. A fuzzy finder searches a list with approximate text matching. The `window` branch has 43 channels; the `main` branch has 46 (Source: `.config/television/cable/` on each branch).
4. [zoxide](.zshrc) - the smart `cd` tool. `.zshrc` enables it and aliases `cd` to `z`.
5. [fzf, fd, ripgrep](Brewfile) - the search tools that `Brewfile` installs.

## Desktop

1. AeroSpace (macOS only) - `~/.config/aerospace/aerospace.toml` tiles windows on macOS. It pins workspaces 1 to 5 to the main monitor and uses the `alt` key for window commands.
2. JankyBorders (macOS only) - `~/.config/borders/bordersrc` draws colored borders around windows. The active border is Bengara red, a traditional Japanese pigment; the inactive border is ash gray.
3. [Wallpapers](.config/) - `arctic-sunset.png` and `clouds.jpg` are image files. No config file references them (Source: grep of the repository).

## AI Agents

1. [opencode](.config/opencode/) - the agent config. It holds the `research` agent and the `research` and `code-review` commands.
2. [Agent skills](.agents/skills/) - the `research` and `code-review` skills. A skill is a set of instructions that an agent loads for a task.
3. [Claude](.claude/settings.json) - enables the Claude plugins: `code-review`, `code-simplifier`, `figma`, `frontend-design`, and `shopify-ai-toolkit`.

## Install and Bootstrap

1. [install.sh](install.sh) - the bootstrap script. It installs the packages for the branch: Homebrew on `main`, a minimal apt setup on `window` (zsh, powerlevel10k, Neovim, eza, and zoxide). It pulls the submodules, runs `stow .`, and reloads the shell. The `main` branch also sets two macOS defaults and starts JankyBorders.
2. [Brewfile](Brewfile) - lists the Homebrew packages. The `window` branch has 27 brews. The `main` branch has 28 brews, 2 taps, and 9 casks (Source: `Brewfile` on each branch).
3. [.gitmodules](.gitmodules) - lists the two submodules: `.config/nvim` and `extras/soshoku-washi`.
4. [.stow-local-ignore](.stow-local-ignore) - lists the paths that stow skips. The list differs by branch.
5. [.gitignore](.gitignore) - lists the local files that git does not track.

## Branches

1. `main` - the macOS branch. It includes AeroSpace, JankyBorders, the Ryū bat and delta theme files, and the macOS television channels.
2. `window` - the WSL2 branch. It removes AeroSpace, JankyBorders, the Ryū bat and delta theme files, and the macOS-only television channels. It changes the shell, Zed, WezTerm, and tmux paths from macOS Homebrew paths to Linux paths.
