local M = {}

local vite_configs = {
	"vite.config.ts",
	"vite.config.mts",
	"vite.config.cts",
	"vite.config.js",
	"vite.config.mjs",
	"vite.config.cjs",
}

function M.setup_path()
	local home = vim.env.VP_HOME
		or vim.env.VITE_PLUS_HOME
		or vim.fs.joinpath(vim.env.XDG_DATA_HOME or vim.fn.expand("~/.local/share"), "vite-plus")
	local bin = vim.fs.joinpath(home, "bin")
	if vim.fn.isdirectory(bin) == 1 then
		vim.env.PATH = bin .. ":" .. (vim.env.PATH or "")
	end
end

function M.project_root(bufnr)
	local path = vim.api.nvim_buf_get_name(bufnr or 0)
	path = path ~= "" and path or vim.uv.cwd()
	return vim.fs.root(path, {
		vite_configs,
		{ "pnpm-workspace.yaml", "vp-workspace.yaml", "pnpm-lock.yaml", "package-lock.json", "bun.lock", "yarn.lock" },
		"package.json",
	})
end

-- Vite+ loads each project's installed tools and its vite.config.* itself.
function M.command(tool)
	return function(dispatchers, config)
		return vim.lsp.rpc.start({ "vp", tool, "--lsp" }, dispatchers, { cwd = config.root_dir })
	end
end

function M.setup_tools()
	vim.lsp.enable({ "tsgo", "vp_lint", "vp_fmt" })
	for command, binary in pairs({ Vp = "vp", Vpr = "vpr", Vpx = "vpx" }) do
		vim.api.nvim_create_user_command(command, function(opts)
			local root = M.project_root(0) or vim.uv.cwd()
			local args = vim.list_extend({ binary }, opts.fargs)
			vim.cmd("botright new")
			vim.fn.jobstart(args, { cwd = root, term = true })
		end, { nargs = "+", desc = "Run " .. binary .. " in the current project" })
	end
	vim.api.nvim_create_user_command("VpCheck", function()
		vim.cmd("Vp check")
	end, { desc = "Run Vite+ format, lint, and type checks" })
end

return M
