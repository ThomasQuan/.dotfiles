# ☕ dots

<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/469e1785-5238-41b2-9b94-f2557ef10563" />

## Theme

[Soshoku](https://github.com/ThomasQuan/Soshoku) (ink on paper, in two flavors: Washi for daylight, Sumi for a dim room) is used across Zed, WezTerm, tmux, nvim, bat, delta, eza and borders. Zed follows the system appearance; the terminal stack (WezTerm, zsh prompt, tmux, bat, delta, eza) and window borders use Sumi. The theme repo lives in [extras/soshoku-washi](extras/soshoku-washi). Palette notes: [docs/soshoku-washi.md](docs/soshoku-washi.md).

## Windows (WSL2)

The `window` branch keeps the parts that work on WSL2. It removes AeroSpace, JankyBorders, and the macOS-only television channels. It changes the shell, Zed, WezTerm, and tmux paths from macOS Homebrew paths to Linux paths.
