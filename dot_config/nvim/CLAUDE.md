# Neovim configuration

The canonical source is `yanbussieres/chezmoi`, under `dot_config/nvim`.
Edit the source, then apply only Neovim with:

```sh
chezmoi apply --exclude scripts --parent-dirs ~/.config/nvim
chezmoi verify --exclude scripts ~/.config/nvim
```

Use Neovim 0.12+ native `vim.pack` for packages and `vim.lsp` for language servers.
Keep `nvim-pack-lock.json` in chezmoi. Existing editing plugins are managed by
`vim.pack`; language-server binaries are installed with Vite+ or the OS package manager.

For JavaScript tooling, read `~/.agents/TOOLING.md` when present. Install with:

```sh
vp add -g @typescript/native-preview @tailwindcss/language-server vscode-langservers-extracted
```

`tsgo` supplies JS/TS intelligence, preferring the project's installed binary.
`vp lint --lsp` supplies Oxlint diagnostics and code actions. `vp fmt --lsp`
supplies Oxfmt formatting, including format on save. Vite+ resolves the project's
installed version and `vite.config.*`; keep lint/fmt policy in that project file.
Vite+ servers attach only where `vite-plus` is installed. Run `vp install` in
projects before opening files. Optional non-web servers are enabled when installed.

`:Vp check`, `:Vpr <task>`, and `:Vpx <script.ts>` open project terminals.
`:VpCheck` aliases `:Vp check`. `<leader>ff` and `<leader>cf` format the buffer.
Full-buffer formatting is required by Oxfmt. Lua uses StyLua; TOML uses Taplo.

After changes, run `stylua --check` on changed Lua files and start Neovim headlessly.
Verify TS diagnostics, Oxlint diagnostics, formatting from `vite.config.ts`, and
command working directories in a disposable Vite+ project. Check the lockfile
against every active installed plugin, then verify chezmoi reports no Neovim drift.
