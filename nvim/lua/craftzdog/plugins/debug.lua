-- Debugging (nvim-dap + vscode-js-debug from Mason)
local dap = require("dap")

dap.adapters["pwa-node"] = {
	type = "server",
	host = "127.0.0.1",
	port = "${port}",
	executable = {
		command = vim.fn.stdpath("data") .. "/mason/bin/js-debug-adapter",
		args = { "${port}" },
	},
}

local js_configs = {
	{
		type = "pwa-node",
		request = "launch",
		name = "Launch current file (node)",
		program = "${file}",
		cwd = "${workspaceFolder}",
		sourceMaps = true,
	},
	{
		type = "pwa-node",
		request = "attach",
		name = "Attach to process",
		processId = require("dap.utils").pick_process,
		cwd = "${workspaceFolder}",
		sourceMaps = true,
	},
}
for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
	dap.configurations[ft] = js_configs
end

-- Testing (neotest)
require("neotest").setup({
	adapters = {
		require("neotest-vitest"),
		require("neotest-jest")({
			cwd = function()
				return vim.fn.getcwd()
			end,
		}),
	},
})
