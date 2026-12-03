---@diagnostic disable: missing-fields, undefined-global

local python_host = vim.fn.expand("~/.local/bin/pynvim-python")
if vim.fn.executable(python_host) == 1 then vim.g.python3_host_prog = python_host end
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.termguicolors = true
vim.opt.guifont = "Monaspace Neon NF:h11"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"

-- save undo history
vim.opt.undofile = true

-- keep signcolumn on by default
vim.opt.signcolumn = "yes"
-- sets how neovim will display certain whitespace characters in the editor.
--  see `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", }

-- enable live preview of substitutions
vim.opt.inccommand = "split"

-- show which line your cursor is on
vim.opt.cursorline = true

-- set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true

-- enable break indent
vim.opt.breakindent = true

-- enable line wrapping
vim.opt.wrap = true

-- formatting
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.textwidth = 80

vim.filetype.add({
  extension = {
    jsonl = "jsonl",
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "jsonl",
  callback = function()
    vim.bo.syntax = "json"
  end,
})

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = " ",
    },
  },
  virtual_text = true, -- show inline diagnostics
})

-- - clear search highlights with <Esc>
-- vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Neovim installs these plugins at the revisions in nvim-pack-lock.json.
vim.pack.add({
  "https://github.com/nyoom-engineering/oxocarbon.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/mikavilpas/yazi.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/nvim-neo-tree/neo-tree.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
}, { confirm = false })

-- INFO: colorscheme
vim.cmd.colorscheme("oxocarbon")
-- Ask the terminal for its current background again when returning to Neovim.
vim.api.nvim_create_autocmd("FocusGained", {
  callback = function() vim.api.nvim_ui_send("\027]11;?\007") end,
})

local parsers = { "yaml", "elixir", "heex", "html", "javascript", "typescript", "tsx" }
local highlight_filetypes = { "yaml", "elixir", "heex", "html", "javascript", "javascriptreact", "typescript", "typescriptreact" }
vim.api.nvim_create_autocmd("FileType", {
  pattern = highlight_filetypes,
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

require("nvim-treesitter").install(parsers):await(vim.schedule_wrap(function()
  -- On first launch Neovim can cache the runtime path before the parser directory exists.
  vim.o.runtimepath = vim.o.runtimepath
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and not vim.treesitter.highlighter.active[buf]
        and vim.tbl_contains(highlight_filetypes, vim.bo[buf].filetype) then
      pcall(vim.treesitter.start, buf)
    end
  end
end))

local function is_tmux()
  return os.getenv("TMUX") ~= nil
end

local function navigate(direction)
  local nvim_dir = ({ h = "h", j = "j", k = "k", l = "l" })[direction]
  local tmux_dir = ({ h = "L", j = "D", k = "U", l = "R" })[direction]

  local win = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. nvim_dir)

  if vim.api.nvim_get_current_win() == win and is_tmux() then
    vim.fn.system("tmux select-pane -" .. tmux_dir)
  end
end

for _, dir in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set("n", "<C-" .. dir .. ">", function() navigate(dir) end)
end

-- INFO: fuzzy finder
require("telescope").setup({})

local pickers = require("telescope.builtin")

vim.keymap.set("n", "<leader>sp", pickers.builtin, { desc = "[S]earch Builtin [P]ickers", })
vim.keymap.set("n", "<leader>sb", pickers.buffers, { desc = "[S]earch [B]uffers", })
vim.keymap.set("n", "<leader><leader>", pickers.find_files, { desc = "[S]earch [F]iles", })
vim.keymap.set("n", "<leader>sw", pickers.grep_string, { desc = "[S]earch Current [W]ord", })
vim.keymap.set("n", "<leader>sg", pickers.live_grep, { desc = "[S]earch by [G]rep", })
vim.keymap.set("n", "<leader>sr", pickers.resume, { desc = "[S]earch [R]esume", })
vim.keymap.set("n", "<leader>sk", pickers.keymaps, { desc = "[S]earch [K]eymaps", })

vim.keymap.set("n", "<leader>sh", pickers.help_tags, { desc = "[S]earch [H]elp", })
vim.keymap.set("n", "<leader>sm", pickers.man_pages, { desc = "[S]earch [M]anuals", })

-- INFO: keybinding helper
require("which-key").setup({
  spec = {
    { "<leader>s", group = "[S]earch", icon = { icon = "", color = "green", }, },
  }
})

-- INFO: LSP servers
require("vp_web").setup_lsp()
vim.lsp.config('jsonls', {
  filetypes = { 'json', 'jsonc', 'jsonl' },
})
if vim.fn.executable('vscode-json-language-server') == 1 then vim.lsp.enable('jsonls') end
if vim.fn.executable('marksman') == 1 then vim.lsp.enable('marksman') end
if vim.fn.executable('yaml-language-server') == 1 then vim.lsp.enable('yamlls') end
vim.lsp.config('expert', {
  cmd = { 'expert', '--stdio' },
  root_markers = { 'mix.exs', '.git' },
  filetypes = { 'elixir', 'eelixir', 'heex' },
})
if vim.fn.executable('expert') == 1 then vim.lsp.enable('expert') end

-- INFO: formatting
require("vp_web").setup_tools()

-- INFO: icons
require("mini.icons").setup()

-- INFO: file explorer
require("neo-tree").setup({})

vim.keymap.set("n", "-", "<cmd>Neotree float toggle<CR>", { desc = "Open file explorer (Neo-tree)" })

vim.keymap.set("n", "<C-g>", function()
  vim.fn.setreg("+", vim.fn.expand("%"))
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-g>", true, false, true), "n", false)
end, { desc = "Show file info and copy path to register" })

-- INFO: git signs
require("gitsigns").setup()
