# Dotfiles for Omarchy and macOS

Chezmoi detects macOS by OS and current Omarchy by the packaged Bash defaults under `/usr/share/omarchy`. No profile flag is needed.

| Target | Config |
| --- | --- |
| Omarchy | Bash loads Omarchy defaults, Ghostty and Alacritty follow the active Omarchy theme, and Hyprland gets personal Lua keybindings. |
| macOS | Zsh sets up Homebrew when needed and activates mise and Starship if installed. Terminals use native defaults instead of Omarchy theme imports. A portable `.bashrc` is also available. |
| Shared | Git, tmux, Starship, terminal preferences, and mise for Zig. JavaScript runtimes are managed separately by Vite+. |

Install chezmoi first. For terminal icons and font settings, install JetBrainsMono Nerd Font. Then initialize and review before applying:

```sh
chezmoi init https://github.com/yanbussieres/chezmoi.git
chezmoi status
chezmoi diff
chezmoi apply --dry-run --verbose
```

On an existing machine, merge or back up any dotfiles you want to keep before running `chezmoi apply`. Bash and Zsh support `~/.bashrc.local` and `~/.zshrc.local` for local overrides.

Install Omarchy first; this repo only manages `hypr/bindings.lua`. The main Hyprland config, monitor layout, optional overview plugin, generated themes, and Neovim remain outside chezmoi. The old Hyprland `.conf` files and Waybar setup are in Git history; they are no longer deployed.
