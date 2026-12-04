-- Neovim 0.12+ config — uses vim.pack instead of lazy.nvim

-- ─────────────────────────────── Leader ─────────────────────────────────
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.keymap.set({ "n", "x" }, "<Space>", "<Nop>", { silent = true })

-- Disable netrw (neo-tree handles directory/file browsing)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Disable unused providers
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- GUI clients and terminals may not inherit the interactive shell's PATH.
require("vp_web").setup_path()

-- ─────────────────────────────── Options ────────────────────────────────
vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = "a"
vim.o.showmode = false
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)
vim.o.breakindent = true
vim.o.swapfile = false
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = vim.fn.stdpath("data") .. "/undodir"

vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.opt.guicursor = ""
vim.opt.isfname:append("@-@")
vim.opt.colorcolumn = "0"
vim.opt.clipboard:append("unnamedplus")
vim.opt.mouse = "a"
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.o.inccommand = "split"
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.opt.guifont = "Monaspace Neon NF:h11"

-- ──────────────────── Native search (:grep / :find) ─────────────────────
-- Goal: gitignored dotfiles (.env.local, .env.production, …) stay reachable
-- from the built-in commands, without a plugin.

-- 0.12 already defaults grepprg to `rg --vimgrep -uu` (-uu = --hidden
-- --no-ignore), so `:grep VITE_ .` reaches .env.local out of the box. Only
-- prune the two directories that make -uu unusable. Later globs win in rg, so
-- `:grep -g 'node_modules/**' foo` opts one back in for a single search.
vim.o.grepprg = "rg --vimgrep -uu --glob '!.git/' --glob '!node_modules/'"
vim.o.grepformat = "%f:%l:%c:%m"

-- 'findfunc' (0.11+) backs :find/:sfind and their <Tab> completion. The
-- default 'path' lookup ('.,,') is shallow and skips nothing, so back :find
-- with rg instead: --hidden --no-ignore-vcs makes `:find .env<Tab>` list every
-- env file in the tree, gitignored or not.
_G.rg_findfunc = function(cmdarg, _)
	local out = vim.system({ "rg", "--files", "--hidden", "--no-ignore-vcs", "--glob", "!.git/" }, { text = true })
		:wait()
	local files = vim.split(out.stdout or "", "\n", { trimempty = true })
	if cmdarg == "" then
		return files
	end
	return vim.tbl_filter(function(path)
		return path:find(cmdarg, 1, true) ~= nil
	end, files)
end
vim.o.findfunc = "v:lua.rg_findfunc"

-- `:EnvUnignore` — teach the *pickers* about env files for this project.
-- fff (and rg/telescope) honour .gitignore, and .env* is gitignored almost
-- everywhere, so it never reaches fff's index. An `.ignore` file outranks
-- .gitignore in the ignore crate, so a single `!.env*` whitelist re-includes
-- them; `.ignore` itself is parked in .git/info/exclude so the repo stays clean.
vim.api.nvim_create_user_command("EnvUnignore", function()
	local root = vim.fs.root(0, ".git") or vim.uv.cwd()
	local ignore_file = root .. "/.ignore"
	local lines = vim.fn.filereadable(ignore_file) == 1 and vim.fn.readfile(ignore_file) or {}
	if not vim.list_contains(lines, "!.env*") then
		table.insert(lines, "!.env*")
		vim.fn.writefile(lines, ignore_file)
	end

	local exclude = root .. "/.git/info/exclude"
	if vim.fn.filereadable(exclude) == 1 then
		local ex = vim.fn.readfile(exclude)
		if not vim.list_contains(ex, ".ignore") then
			table.insert(ex, ".ignore")
			vim.fn.writefile(ex, exclude)
		end
	end

	pcall(vim.cmd.FFFScan)
	vim.notify(".env* unignored for pickers via " .. ignore_file, vim.log.levels.INFO)
end, { desc = "Whitelist .env* in ./.ignore so fff/rg pickers index them" })

-- ────────────────────────────── Filetypes ───────────────────────────────
vim.filetype.add({ extension = { mdc = "markdown", jsonl = "json" } })

-- ─────────────────────────────── Keymaps ────────────────────────────────
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [L]ocation list" })
vim.keymap.set("n", "<C-g>", function()
	local path = vim.fn.expand("%:p")
	vim.fn.setreg("+", path)
	vim.notify("Copied: " .. path, vim.log.levels.INFO)
end, { desc = "Copy file path to clipboard" })
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- <C-h/j/k/l> multiplexer-aware split/pane navigation set up below
-- (nvim-tmux-navigation under tmux)

-- ─────────────────────────────── Autocmds ───────────────────────────────
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

if vim.g.vscode then
	return
end

-- ─────────────────────────────── Packages ───────────────────────────────
-- vim.pack manages plugins in $XDG_DATA_HOME/nvim/site/pack/core/opt
-- Update: :lua vim.pack.update()   Remove: :lua vim.pack.del({'name'})
-- Build native binaries for plugins that ship source (run on install/update).
-- telescope-fzf-native: compiled fzf sorter. fff: Rust file-picker binary.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("pack-build", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end
		if name == "telescope-fzf-native.nvim" then
			local result = vim.system({ "make" }, { cwd = ev.data.path }):wait()
			if result.code ~= 0 then
				vim.notify("telescope-fzf-native build failed:\n" .. (result.stderr or ""), vim.log.levels.ERROR)
			end
		elseif name == "fff" then
			if not ev.data.active then
				vim.cmd.packadd("fff")
			end
			require("fff.download").download_or_build_binary()
		end
	end,
})

vim.pack.add({
	-- Colorscheme
	{ src = "https://github.com/scottmckendry/cyberdream.nvim", name = "cyberdream" },

	-- Core editing
	{ src = "https://github.com/echasnovski/mini.nvim" },

	-- Git
	{ src = "https://github.com/lewis6991/gitsigns.nvim" },

	-- Fuzzy finder
	{ src = "https://github.com/nvim-tree/nvim-web-devicons" },
	{ src = "https://github.com/nvim-lua/plenary.nvim" },
	{ src = "https://github.com/nvim-telescope/telescope.nvim" },
	{ src = "https://github.com/nvim-telescope/telescope-fzf-native.nvim" },
	{ src = "https://github.com/dmtrKovalenko/fff" },

	-- LSP
	{ src = "https://github.com/b0o/SchemaStore.nvim" },

	-- Completion
	{ src = "https://github.com/saghen/blink.cmp", version = "v1.10.2" },

	-- Formatting
	{ src = "https://github.com/stevearc/conform.nvim" },

	-- Treesitter
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },

	-- Markdown rendering
	{ src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },

	-- File explorer
	{ src = "https://github.com/MunifTanjim/nui.nvim" },
	{ src = "https://github.com/nvim-neo-tree/neo-tree.nvim" },

	-- Tmux navigation
	{ src = "https://github.com/alexghergh/nvim-tmux-navigation" },

	-- Keymap hints (helix-style popup)
	{ src = "https://github.com/folke/which-key.nvim" },
}, { load = true, confirm = false })

-- nvim-treesitter installs parsers + queries to stdpath("data")/site,
-- which is not automatically in rtp in Neovim 0.12.
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/site")

-- ─────────────────────────── Plugin Setup ───────────────────────────────

-- Colorscheme — cyberdream (true-color palette). Requires termguicolors so
-- highlights resolve to 24-bit RGB rather than the terminal's 16 ANSI colors.
-- cyberdream styles supported plugins automatically via its integrations.
vim.opt.termguicolors = true
require("cyberdream").setup({
	-- variant = "auto" reads &background on load and follows it live. Neovim
	-- sets &background from the terminal's background (OSC 11), so nvim
	-- tracks the macOS light/dark switch through ghostty, like bat/delta/etc. do.
	variant = "auto",
})
vim.cmd.colorscheme("cyberdream")

-- Nvim only detects the terminal background at startup, so an instance that
-- was already running when macOS flips appearance keeps the old &background.
-- Re-read the system preference on focus (ghostty reports focus events) and
-- let the built-in 'background' option do the rest: setting it reloads the
-- colorscheme, and cyberdream's variant="auto" follows it.
if vim.fn.has("macunix") == 1 then
	vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
		desc = "Follow the macOS light/dark appearance",
		group = vim.api.nvim_create_augroup("system-appearance", { clear = true }),
		callback = function()
			vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }, function(res)
				-- The key is absent (exit 1) in light mode, "Dark" in dark mode.
				local want = res.code == 0 and res.stdout:match("Dark") and "dark" or "light"
				vim.schedule(function()
					if vim.o.background ~= want then
						vim.o.background = want
					end
				end)
			end)
		end,
	})
else
	vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
		desc = "Refresh the terminal background after a theme change",
		group = vim.api.nvim_create_augroup("system-appearance", { clear = true }),
		callback = function()
			vim.api.nvim_ui_send("\027]11;?\007")
		end,
	})
end

-- Mini statusline
local statusline = require("mini.statusline")
statusline.setup({})
statusline.section_location = function()
	return "%2l:%-2v"
end
statusline.section_git = function()
	local branch = vim.b.gitsigns_head
	if not branch or branch == "" then
		return ""
	end
	local d = vim.b.gitsigns_status_dict
	local dirty = d and ((d.added or 0) + (d.changed or 0) + (d.removed or 0) > 0)
	return " " .. branch .. (dirty and "  ●" or "")
end

-- Gitsigns
local gs = require("gitsigns")
gs.setup({
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
	},
})

-- Keymaps are global (not in on_attach) so which-key always lists them under
-- <leader>h / <leader>u and they work in every buffer. gitsigns no-ops safely
-- when the current buffer isn't attached.
local function gsmap(mode, l, r, desc)
	vim.keymap.set(mode, l, r, { desc = desc })
end
gsmap("n", "]c", function()
	if vim.wo.diff then
		vim.cmd.normal({ "]c", bang = true })
	else
		gs.nav_hunk("next")
	end
end, "Jump to next git [c]hange")
gsmap("n", "[c", function()
	if vim.wo.diff then
		vim.cmd.normal({ "[c", bang = true })
	else
		gs.nav_hunk("prev")
	end
end, "Jump to previous git [c]hange")
gsmap("v", "<leader>hs", function()
	gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, "git [s]tage hunk")
gsmap("v", "<leader>hr", function()
	gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, "git [r]eset hunk")
gsmap("n", "<leader>hs", gs.stage_hunk, "git [s]tage hunk")
gsmap("n", "<leader>hr", gs.reset_hunk, "git [r]eset hunk")
gsmap("n", "<leader>hS", gs.stage_buffer, "git [S]tage buffer")
gsmap("n", "<leader>hR", gs.reset_buffer, "git [R]eset buffer")
gsmap("n", "<leader>hp", gs.preview_hunk, "git [p]review hunk")
gsmap("n", "<leader>hb", gs.blame_line, "git [b]lame line")
gsmap("n", "<leader>hd", gs.diffthis, "git [d]iff against index")
gsmap("n", "<leader>hD", function()
	gs.diffthis("@")
end, "git [D]iff against last commit")
gsmap("n", "<leader>ub", gs.toggle_current_line_blame, "[U]I Toggle git [b]lame")
gsmap("n", "<leader>uD", gs.toggle_deleted, "[U]I Toggle git show [D]eleted")

-- Lazygit + gh CLI (no plugin — runs in a new tab terminal)
local function open_in_term(cmd, opts)
	vim.cmd.tabnew()
	vim.fn.jobstart(cmd, {
		term = true,
		cwd = opts and opts.cwd,
		on_exit = function()
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(0) then
					vim.cmd("silent! bdelete!")
				end
			end)
		end,
	})
	vim.cmd.startinsert()
end
vim.keymap.set("n", "<leader>gg", function()
	open_in_term("lazygit")
end, { desc = "Lazygit" })
vim.keymap.set("n", "<leader>gp", "<cmd>!gh pr view --web<CR>", { desc = "GitHub: open PR in browser" })
vim.keymap.set("n", "<leader>gl", function()
	open_in_term("gh pr list")
end, { desc = "GitHub: list PRs" })

-- New terminal tab rooted at the current buffer's directory.
vim.keymap.set("n", "<leader>tt", function()
	open_in_term(vim.o.shell, { cwd = vim.fn.expand("%:p:h") })
end, { desc = "Terminal at buffer's directory" })

-- Telescope — ancillary pickers (helptags/keymaps/buffers/blines/oldfiles/hidden files).
-- File find + live grep stay on fff.nvim below (faster Rust-backed indexer).
require("telescope").setup({
	defaults = {
		path_display = { "truncate" },
		sorting_strategy = "ascending",
		layout_config = { prompt_position = "top" },
		mappings = {
			i = {
				["<C-h>"] = "which_key",
				["<C-u>"] = false, -- let <C-u> clear the prompt instead of scrolling preview
			},
		},
	},
	pickers = {
		buffers = {
			sort_mru = true,
			ignore_current_buffer = true,
			mappings = { i = { ["<C-d>"] = "delete_buffer" } },
		},
	},
	extensions = {
		fzf = {}, -- defaults: fuzzy=true, override_generic_sorter=true, override_file_sorter=true
	},
})
pcall(require("telescope").load_extension, "fzf")

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "[H]elp" })
vim.keymap.set("n", "<leader>sk", builtin.keymaps, { desc = "[K]eymaps" })
vim.keymap.set("n", "<leader>s.", builtin.oldfiles, { desc = "[.] Recent files" })
vim.keymap.set("n", "<leader>/", builtin.current_buffer_fuzzy_find, { desc = "[/] Buffer fuzzy" })
vim.keymap.set("n", "<leader>sb", builtin.buffers, { desc = "[B]uffers" })
vim.keymap.set("n", "<leader>sf", function()
	builtin.find_files({ hidden = true, no_ignore = true, prompt_title = "All files" })
end, { desc = "HIDDEN-[F]iles" })
vim.keymap.set("n", "<leader>s$", function()
	builtin.find_files({
		hidden = true,
		no_ignore = true,
		find_command = { "rg", "--files", "--hidden", "--no-ignore", "--iglob", ".env*", "--glob", "!.git" },
		prompt_title = ".env* files",
	})
end, { desc = ".env* files" })
vim.keymap.set("n", "<leader>sr", builtin.resume, { desc = "[R]esume picker" })
vim.keymap.set("n", "<leader>sd", builtin.diagnostics, { desc = "[D]iagnostics" })

-- fff.nvim — file picker + live grep (Rust-backed; binary built via PackChanged above)
vim.g.fff = { lazy_sync = true }
vim.keymap.set("n", "<leader><leader>", function()
	require("fff").find_files()
end, { desc = "Find files (fff)" })
vim.keymap.set("n", "<leader>sg", function()
	require("fff").live_grep()
end, { desc = "[G]rep (fff)" })
vim.keymap.set("n", "<leader>sw", function()
	require("fff").live_grep({ query = vim.fn.expand("<cword>") })
end, { desc = "[W]ord (fff grep)" })
vim.keymap.set("n", "<leader>sn", function()
	require("fff").find_files_in_dir(vim.fn.stdpath("config"))
end, { desc = "[N]eovimConf" })

-- LSP attach keymaps & highlights
-- Document-highlight augroup is created once here so LspDetach (also registered
-- once below) can always clear it, even if no highlight-capable client attached.
local lsp_highlight = vim.api.nvim_create_augroup("lsp-highlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc, mode)
			vim.keymap.set(mode or "n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end
		-- gW = workspace symbols; gO (document symbols) and grt (type def) are built-in in 0.12
		map("gW", function()
			vim.lsp.buf.workspace_symbol("")
		end, "Workspace Symbols")
		-- grd/grD are NOT built-in defaults in 0.12 (only grn/gra/grr/gri/grt/gO are)
		map("grd", vim.lsp.buf.definition, "Goto Definition")
		map("grD", vim.lsp.buf.declaration, "Goto Declaration")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end
		if client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = event.buf,
				group = lsp_highlight,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				buffer = event.buf,
				group = lsp_highlight,
				callback = vim.lsp.buf.clear_references,
			})
		end
		if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
			map("<leader>uh", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
			end, "[U]I Toggle Inlay [H]ints")
		end
	end,
})

vim.api.nvim_create_autocmd("LspDetach", {
	group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
	callback = function(event)
		vim.lsp.buf.clear_references()
		vim.api.nvim_clear_autocmds({ group = lsp_highlight, buffer = event.buf })
	end,
})

vim.diagnostic.config({
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	underline = { severity = vim.diagnostic.severity.ERROR },
	virtual_text = { source = "if_many", spacing = 2 },
})

-- Conform (format on save)
require("conform").setup({
	notify_on_error = true,
	format_on_save = function(bufnr)
		local ft = vim.bo[bufnr].filetype
		if ft == "c" or ft == "cpp" then
			return nil
		end
		return { timeout_ms = 2500, lsp_format = "fallback" }
	end,
	formatters_by_ft = {
		lua = { "stylua" },
		toml = { "taplo" },
	},
})
vim.keymap.set("n", "<leader>ff", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[F]ormat buffer" })
-- Oxfmt supports whole-buffer formatting; leave Visual mode before invoking it.
vim.keymap.set(
	"v",
	"<leader>ff",
	"<Esc><Cmd>lua require('conform').format({ async = true, lsp_format = 'fallback' })<CR>",
	{ desc = "[F]ormat buffer" }
)
vim.keymap.set("n", "<leader>cf", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[C]ode [F]ormat buffer" })

-- Blink.cmp
require("blink.cmp").setup({
	keymap = { preset = "default" },
	appearance = { nerd_font_variant = "mono" },
	completion = { documentation = { auto_show = false, auto_show_delay_ms = 500 } },
	sources = {
		default = { "lsp", "path" },
	},
	fuzzy = { implementation = "prefer_rust" },
	signature = { enabled = true },
})

-- Global: merge blink capabilities into every server
vim.lsp.config("*", {
	capabilities = vim.tbl_deep_extend("force", require("blink.cmp").get_lsp_capabilities(), {
		general = { positionEncodings = { "utf-16" } },
	}),
})

-- Native LSP configs live in lsp/. JS tooling is installed with Vite+.
-- See CLAUDE.md for setup; unavailable optional servers stay disabled.
require("vp_web").setup_tools()
for name, binary in pairs({
	lua_ls = "lua-language-server",
	tailwindcss = "tailwindcss-language-server",
	taplo = "taplo",
	marksman = "marksman",
	jsonls = "vscode-json-language-server",
}) do
	if vim.fn.executable(binary) == 1 then
		vim.lsp.enable(name)
	end
end

-- Treesitter — only call install() when a parser is actually missing.
-- install() unconditionally reloads the parsers module on every call.
local ts_parsers = {
	"bash",
	"css",
	"diff",
	"dockerfile",
	"gitattributes",
	"gitcommit",
	"gitignore",
	"html",
	"javascript",
	"jsdoc",
	"json",
	"tsx",
	"typescript",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"printf",
	"query",
	"regex",
	"toml",
	"vim",
	"vimdoc",
	"yaml",
}
do
	local nvim_ts = require("nvim-treesitter")
	local installed = {}
	for _, p in ipairs(nvim_ts.get_installed("parsers")) do
		installed[p] = true
	end
	local missing = {}
	for _, p in ipairs(ts_parsers) do
		if not installed[p] then
			missing[#missing + 1] = p
		end
	end
	if #missing > 0 then
		nvim_ts.install(missing)
	end
end
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
	pattern = "*",
	callback = function()
		pcall(vim.treesitter.start)
	end,
})

-- Render-markdown
require("render-markdown").setup({
	preset = "obsidian",
	latex = { enabled = false },
	yaml = { enabled = false },
	code = { width = "block", border = "thick" },
	checkbox = {
		custom = {
			doing = { raw = "[~]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
			important = { raw = "[!]", rendered = " ", highlight = "DiagnosticWarn" },
		},
	},
	overrides = {
		buftype = {
			nofile = {
				padding = { highlight = "NormalFloat" },
				sign = { enabled = false },
			},
		},
	},
})

-- neo-tree — sidebar file explorer (tree view)
require("neo-tree").setup({
	close_if_last_window = true,
	filesystem = {
		follow_current_file = { enabled = true },
		use_libuv_file_watcher = true,
		filtered_items = {
			visible = true,
			hide_dotfiles = false,
			hide_gitignored = false,
		},
	},
	window = {
		position = "left",
		width = 32,
	},
})
vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle reveal<cr>", { desc = "Toggle Neo-tree (reveal current file)" })

-- Seamless <C-h/j/k/l> navigation across nvim splits and the outer
-- multiplexer's panes. The multiplexer is detected at startup:
--   * tmux  ($TMUX)        -> nvim-tmux-navigation (pairs with is_vim in tmux.conf)
--   * neither              -> plain window moves
if vim.env.TMUX then
	require("nvim-tmux-navigation").setup({
		disable_when_zoomed = true,
		keybindings = {
			left = "<C-h>",
			down = "<C-j>",
			up = "<C-k>",
			right = "<C-l>",
			last_active = "<C-\\>",
			next = "<C-Space>",
		},
	})
else
	vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "window left" })
	vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "window down" })
	vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "window up" })
	vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "window right" })
end

-- which-key (helix-style popup)
require("which-key").setup({
	preset = "helix",
	spec = {
		{ "<leader>g", group = "git / github" },
		{ "<leader>h", group = "git hunks" },
		{ "<leader>hs", desc = "stage hunk", mode = { "n", "v" } },
		{ "<leader>hr", desc = "reset hunk", mode = { "n", "v" } },
		{ "<leader>hS", desc = "stage buffer" },
		{ "<leader>hR", desc = "reset buffer" },
		{ "<leader>hp", desc = "preview hunk" },
		{ "<leader>hb", desc = "blame line" },
		{ "<leader>hd", desc = "diff against index" },
		{ "<leader>hD", desc = "diff against last commit" },
		{ "<leader>s", group = "search" },
		{ "<leader>t", group = "terminal" },
		{ "<leader>u", group = "UI toggles" },
		{ "<leader>ub", desc = "toggle line blame" },
		{ "<leader>uD", desc = "toggle show deleted" },
		{ "<leader>f", group = "format" },
	},
})

-- vim: ts=2 sts=2 sw=2 et
