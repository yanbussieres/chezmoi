---@diagnostic disable: undefined-doc-name
---@type vim.lsp.Config
return {
	cmd = { "tailwindcss-language-server", "--stdio" },
	filetypes = {
		"html",
		"css",
		"scss",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	-- Tailwind-specific roots only. Deliberately excludes package.json/.git so the
	-- server starts only in projects that actually use Tailwind, not every repo.
	root_markers = {
		"tailwind.config.js",
		"tailwind.config.ts",
		"tailwind.config.cjs",
		"tailwind.config.mjs",
		"postcss.config.js",
		"postcss.config.cjs",
		"postcss.config.mjs",
	},
}
