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

`dot_config/nvim` is the canonical Neovim configuration, managed by chezmoi.
It imports `yanbussieres/nvim` at `708893f8ba47b91a8db46e9c522d19c43fc11cd3`
and preserves the Mac's previously uncommitted search, appearance, and navigation
changes. The previous chezmoi configuration remains in Git history at `f17db9d`.
The standalone `nvim`, `nvim11`, and `nvim12` repositories are retired archives;
make future editor changes here.

Install Neovim 0.12+, Git, Make, a C compiler, the `tree-sitter` CLI, and Vite+.
On macOS, optional non-web tools are available with
`brew install stylua lua-language-server taplo marksman ripgrep`.
Install JS/TS language servers through Vite+:

```sh
vp add -g @typescript/native-preview @tailwindcss/language-server vscode-langservers-extracted
```

The native `vim.pack` manager installs plugins from `nvim-pack-lock.json`.
The native `vim.lsp` client connects directly to TypeScript's `tsgo`,
`vp lint --lsp` (Oxlint), and `vp fmt --lsp` (Oxfmt). No separate package or
language-server installer is used inside Neovim. Existing editing plugins,
Cyberdream, search keymaps, and Markdown actions are retained. Cyberdream follows
macOS appearance or the terminal background on Linux.

Run `vp install` in each web project first. Neovim uses that project's Vite+
version and its `vite.config.*` lint and fmt settings. Formatting runs on save;
Oxlint publishes diagnostics while editing, alongside TypeScript diagnostics.
Project-local `tsgo` takes precedence over the global installation. Optional
non-web language servers are enabled only when installed.

| Neovim command | Action |
| --- | --- |
| `:Vp check` / `:VpCheck` | Project format, lint, and type checks |
| `:Vpr <task>` | Project script or Vite Task |
| `:Vpx ./script.ts` | Run a TypeScript or JavaScript script |
| `:Vp test` / `:Vp build` | Built-in Vite+ commands |
| `<leader>ff` / `<leader>cf` | Format the buffer |
| `gra` | Native LSP code actions, including Oxlint fixes |

Terminals use the current file's nearest Vite config, then its workspace or
package root. Commands take separate arguments rather than shell expressions.
For scripts with shell syntax, put the command in the project's task configuration.

Back up an existing standalone config before the first apply. On the Mac migrated
on 2026-12-04, snapshots and the original Git checkout are under
`~/.local/state/nvim-archive/20261204-101956/`.

```sh
chezmoi apply --exclude scripts --parent-dirs ~/.config/nvim
chezmoi verify --exclude scripts ~/.config/nvim
```

Update plugins with `:lua vim.pack.update()`, review and accept the revisions,
then restart. Save changed pins with
`chezmoi re-add ~/.config/nvim/nvim-pack-lock.json` and commit them here.
On another machine, pull chezmoi and apply Neovim. To align already installed
packages to the lockfile, use
`:lua vim.pack.update(nil, { target = 'lockfile' })`, review, and accept.
