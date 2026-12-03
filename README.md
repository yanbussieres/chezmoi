# Dotfiles for Omarchy and macOS

Chezmoi detects macOS by OS and current Omarchy by the packaged Bash defaults under `/usr/share/omarchy`. No profile flag is needed.

| Target | Config |
| --- | --- |
| Omarchy | Bash loads Omarchy defaults. Ghostty and Alacritty follow the active theme. Hyprland keybindings, the shell bar, app defaults, and the UWSM desktop environment are managed here. |
| macOS | Zsh sets up Homebrew when needed and activates mise and Starship if installed. Terminals use native defaults instead of Omarchy theme imports. A portable `.bashrc` is also available. |
| Shared | Git, tmux, Starship, terminal preferences, and mise for Zig. JavaScript runtimes are managed separately by Vite+. |

Install chezmoi, then preview the files for this machine. A full apply installs the four Monaspace Neon NF font styles on Linux and macOS. Ghostty and Alacritty use the separately installed JetBrainsMono Nerd Font.

A full apply also ensures [Yazi](https://yazi-rs.github.io/) is installed on Arch Linux (including Omarchy) and macOS. On Arch, run the first apply from a terminal so the package manager can prompt for sudo if needed. On macOS, install [Homebrew](https://brew.sh/) first. Other Linux distributions skip Yazi installation.

```sh
chezmoi init https://github.com/yanbussieres/chezmoi.git
chezmoi diff
```

On an existing machine, merge or back up any dotfiles you want to keep. When the preview looks right, apply it and verify the managed files. Exclude scripts from verification because the Yazi check is scheduled on every apply. A successful verification exits silently.

```sh
chezmoi apply
chezmoi verify --exclude scripts
```

Keep machine-specific shell overrides in `~/.bashrc.local` or `~/.zshrc.local`. Chezmoi ignores both files.

Install Omarchy before applying its desktop settings. Super+H/J/K/L focuses windows and adding Shift swaps them. The transparent bar includes world clocks for Managua, Toronto, and London, the Tailscale widget, and the Superwhisper tray panel. Foot is the preferred terminal, Pi is the default coding agent, and UWSM loads the Vite+ environment when installed.

### Laptop display and workspace overview

To restore the laptop setup on another Omarchy machine, set `omarchyLaptopTweaks = true` under `[data]` in `~/.config/chezmoi/chezmoi.toml`. Review `chezmoi diff ~/.config/hypr` before applying. This opts in to the saved Hyprland startup file, 1× monitor and GDK scaling (including `eDP-1`), and the vertical workspace overview.

The overview requires a locally built plugin. For the recorded `hyprland 0.56.2-4` package, build [scrolloverview at the pinned revision](https://github.com/yayuuu/hyprland-scroll-overview/tree/07a944e4d16f11d2d9be6ce10bea74a6f1e5f2ae) with `make`. Install `scrolloverview.so` in `~/.local/lib/scrolloverview/` and save the output of `pacman -Q hyprland` to `hyprland-version` in that directory after a successful build. The Lua config skips the plugin when that version differs from the installed package. With the plugin loaded, Super+Alt+O toggles the overview and Super+Alt+Shift+O closes it.

## Neovim 0.12+

`~/.config/nvim` uses Neovim’s native `vim.pack` and builds on [nvim12](https://github.com/yanbussieres/nvim12). Install Neovim 0.12+, Git, a C compiler, and the `tree-sitter` CLI. If replacing an older config, move it aside before applying. The first launch installs the revisions from `nvim-pack-lock.json` and builds the configured Tree-sitter parsers.

Oxocarbon follows light and dark terminal backgrounds. When you return to Neovim after changing your terminal theme, it asks the terminal for the new background. Omarchy’s Foot terminal uses Monaspace Neon NF at 9 pt, and Neovim GUI clients that support `guifont` use it at 11 pt. Open a new Foot window to pick up the font. [Monaspace Neon NF](https://github.com/githubnext/monaspace/tree/v1.400/fonts/NerdFonts/Monaspace%20Neon)

- **Inspect** active plugins with `:lua =vim.pack.get(nil, { info = false })`.
- **Update** with `:lua vim.pack.update()`. Review the proposed revisions, use `:write` to accept them, and restart Neovim. Save the new pins with `chezmoi re-add ~/.config/nvim/nvim-pack-lock.json` and commit the revised lockfile.
- **Restore** the editor on another machine with `chezmoi apply --parent-dirs ~/.config/nvim` after updating the source. Restart Neovim to install missing plugins. To align existing checkouts, run `:lua vim.pack.update(nil, { target = 'lockfile' })`, review, and use `:write`.

With Vite+ installed, run `vp add -g @typescript/native-preview` for the `tsgo` language server, or install it per project with `vp add -D @typescript/native-preview`. Neovim uses native LSP completion and navigation for JS, JSX, TS and TSX. React projects still supply their own dependencies and types. In web projects, saving runs `vp fmt` and publishes `vp lint` diagnostics. Use `<leader>cf` to format manually, `:VpLint` to lint the saved file again, and `:VpCheck` for a project-wide check.
