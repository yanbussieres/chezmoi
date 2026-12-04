---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local binary = vim.fs.find("node_modules/.bin/tsgo", { path = config.root_dir, upward = true })[1] or "tsgo"
		return vim.lsp.rpc.start({ binary, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
	end,
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
	root_dir = function(bufnr, on_dir)
		local root = require("vp_web").project_root(bufnr)
		if root and (vim.fn.executable("tsgo") == 1 or vim.fs.root(root, "node_modules/.bin/tsgo")) then
			on_dir(root)
		end
	end,
}
