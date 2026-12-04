---@type vim.lsp.Config
return {
	cmd = require("vp_web").command("fmt"),
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"json",
		"jsonc",
		"json5",
		"yaml",
		"html",
		"vue",
		"handlebars",
		"css",
		"scss",
		"less",
		"graphql",
		"markdown",
		"svelte",
		"astro",
	},
	root_dir = function(bufnr, on_dir)
		local root = require("vp_web").project_root(bufnr)
		if root and vim.fs.root(root, "node_modules/vite-plus/package.json") then
			on_dir(root)
		end
	end,
	init_options = { settings = { ["fmt.disableNestedConfig"] = true } },
}
