# Dotfiles for Omarchy and macOS

Chezmoi detects macOS by OS and current Omarchy by the packaged Bash defaults under `/usr/share/omarchy`. No profile flag is needed.

| Target | Config |
| --- | --- |
| Omarchy | Bash loads Omarchy defaults. Ghostty and Alacritty follow the active theme. Hyprland keybindings, the shell bar, app defaults, and the UWSM desktop environment are managed here. |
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

Install Omarchy before applying its desktop settings. Super+H/J/K/L focuses windows and adding Shift swaps them. The transparent bar includes world clocks for Managua, Toronto, and London, the Tailscale widget, and the Superwhisper tray panel. Foot is the preferred terminal, Pi is the default coding agent, and UWSM loads the Vite+ environment when installed.

### Laptop display and workspace overview

To restore the laptop setup on another Omarchy machine, set `omarchyLaptopTweaks = true` under `[data]` in `~/.config/chezmoi/chezmoi.toml`. Review `chezmoi diff ~/.config/hypr` before applying. This opts in to the saved Hyprland startup file, 1× monitor and GDK scaling (including `eDP-1`), and the vertical workspace overview.

The overview requires a locally built plugin. For the recorded `hyprland 0.56.2-4` package, build [scrolloverview at the pinned revision](https://github.com/yayuuu/hyprland-scroll-overview/tree/07a944e4d16f11d2d9be6ce10bea74a6f1e5f2ae) with `make`. Install `scrolloverview.so` in `~/.local/lib/scrolloverview/` and save the output of `pacman -Q hyprland` to `hyprland-version` in that directory after a successful build. The Lua config skips the plugin when that version differs from the installed package. With the plugin loaded, Super+Alt+O toggles the overview and Super+Alt+Shift+O closes it.
