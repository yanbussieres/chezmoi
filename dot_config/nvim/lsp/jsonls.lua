---@diagnostic disable: undefined-doc-name
local ok, schemastore = pcall(require, "schemastore")
local schemas = ok and schemastore.json.schemas() or {}

---@type vim.lsp.Config
return {
	cmd = { "vscode-json-language-server", "--stdio" },
	filetypes = { "json", "jsonc" },
	root_markers = { ".git" },
	-- Vite+ owns JSON formatting; keep jsonls out of it.
	init_options = { provideFormatter = false },
	settings = {
		json = {
			schemas = schemas,
			validate = { enable = true },
		},
	},
}
