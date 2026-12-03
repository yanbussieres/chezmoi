local M = {}

local web = { javascript = true, javascriptreact = true, typescript = true, typescriptreact = true }
local lint_ns = vim.api.nvim_create_namespace("vp-lint")
local pending = {}

local function project_root(path)
  return vim.fs.root(path, {
    "vite.config.ts", "vite.config.js", "vite.config.mts", "vite.config.mjs",
    ".oxlintrc.json", "package.json", "vp-workspace.yaml",
  })
end

function M.setup_lsp()
  -- Also find Vite+ when Neovim is launched outside an interactive shell.
  if vim.fn.executable("tsgo") == 0 or vim.fn.executable("vp") == 0 then
    local bin = vim.fs.joinpath(vim.env.VITE_PLUS_HOME or vim.fn.expand("~/.local/share/vite-plus"), "bin")
    if vim.fn.isdirectory(bin) == 1 then vim.env.PATH = bin .. ":" .. (vim.env.PATH or "") end
  end

  -- nvim-lspconfig prefers the project's tsgo, then falls back to PATH.
  vim.lsp.enable("tsgo")
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if client and client.name == "tsgo" and client:supports_method("textDocument/completion", ev.buf) then
        vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, { buffer = ev.buf, desc = "LSP completion" })
      end
    end,
  })
end

local function lint(buf, manual)
  local name = vim.api.nvim_buf_get_name(buf)
  local root = name ~= "" and project_root(name)
  if not root or not web[vim.bo[buf].filetype] or vim.fn.executable("vp") ~= 1 then
    if manual then vim.notify("VpLint needs Vite+ and a JS/TS buffer in a project", vim.log.levels.WARN) end
    return
  end
  if vim.bo[buf].modified then
    if manual then vim.notify("Save the buffer before running VpLint", vim.log.levels.WARN) end
    return
  end

  local previous = pending[buf]
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  vim.diagnostic.reset(lint_ns, buf)
  if previous then previous:kill(15) end
  local job
  job = vim.system({ "vp", "lint", "--format", "json", "--", name }, { cwd = root, text = true },
    vim.schedule_wrap(function(result)
      if pending[buf] ~= job then return end
      pending[buf] = nil
      if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_buf_get_changedtick(buf) ~= tick then return end
      local ok, report = pcall(vim.json.decode, result.stdout or "")
      if not ok or type(report) ~= "table" or type(report.diagnostics) ~= "table" then
        if result.code ~= 0 then
          vim.notify("vp lint failed: " .. vim.trim(result.stderr or ""), vim.log.levels.WARN)
        end
        return
      end
      local kinds = vim.diagnostic.severity
      local diagnostics = {}
      for _, item in ipairs(report.diagnostics) do
        local span = item.labels and item.labels[1] and item.labels[1].span
        if span and span.line and span.column then
          table.insert(diagnostics, {
            lnum = math.max(0, span.line - 1),
            col = math.max(0, span.column - 1),
            message = item.message,
            code = item.code,
            source = "vp lint",
            severity = item.severity == "error" and kinds.ERROR or kinds.WARN,
          })
        end
      end
      vim.diagnostic.set(lint_ns, buf, diagnostics)
    end))
  pending[buf] = job
end

function M.setup_tools()
  local conform = require("conform")
  conform.setup({
    formatters_by_ft = {
      javascript = { "vp_fmt" }, javascriptreact = { "vp_fmt" },
      typescript = { "vp_fmt" }, typescriptreact = { "vp_fmt" },
      json = { "vp_fmt" }, jsonc = { "vp_fmt" }, markdown = { "vp_fmt" },
      css = { "vp_fmt" }, html = { "vp_fmt" },
    },
    formatters = {
      vp_fmt = {
        command = "vp",
        args = { "fmt", "--stdin-filepath", "$FILENAME" },
        cwd = function(_, ctx) return project_root(ctx.filename) end,
        require_cwd = true,
      },
    },
    format_on_save = { timeout_ms = 2500, lsp_format = "fallback" },
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    callback = function(ev) lint(ev.buf, false) end,
  })
  vim.api.nvim_create_user_command("VpLint", function() lint(vim.api.nvim_get_current_buf(), true) end,
    { desc = "Lint the saved buffer with Vite+" })
  vim.api.nvim_create_user_command("VpCheck", function()
    local name = vim.api.nvim_buf_get_name(0)
    local root = project_root(name ~= "" and name or vim.uv.cwd())
    if not root or vim.fn.executable("vp") ~= 1 then
      vim.notify("VpCheck needs Vite+ and a project root", vim.log.levels.WARN)
      return
    end
    vim.cmd("botright new")
    vim.fn.jobstart({ "vp", "check" }, { cwd = root, term = true })
  end, { desc = "Run Vite+ format, lint and type checks" })
  vim.keymap.set("n", "<leader>cf", function() conform.format({ async = true, lsp_format = "fallback" }) end,
    { desc = "Format buffer" })
end

return M
