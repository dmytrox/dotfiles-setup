require("mason").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		"tree-sitter-cli",
		"lua-language-server",
		"prettier",
		"prettierd",
		"selene",
		"shellcheck",
		"shfmt",
		"stylua",
		"eslint-lsp",
		"oxlint",
		"oxfmt",
		"tailwindcss-language-server",
		"vtsls",
		"rust-analyzer",
		"phpactor",
		"js-debug-adapter",
	},
	auto_update = false,
	run_on_start = true,
})

local capabilities = {
	workspace = {
		fileOperations = {
			didRename = true,
			willRename = true,
		},
	},
}
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(capabilities),
})

vim.lsp.enable({
	"eslint",
	"oxlint",
	"lua_ls",
	"cssls",
	"vtsls",
	"tailwindcss",
	"glsl_analyzer",
	"rust_analyzer",
})

-- PHP: phpactor (binary installed by Mason, LSP configured by phpactor.nvim).
-- Set up lazily and only once the Mason binary exists, so phpactor.nvim never
-- offers to git-clone and composer-install its own copy.
local phpactor_bin = vim.fn.stdpath("data") .. "/mason/bin/phpactor"
vim.api.nvim_create_autocmd("FileType", {
	pattern = "php",
	once = true,
	callback = function()
		if vim.fn.executable("php") == 0 or vim.fn.executable(phpactor_bin) == 0 then
			vim.notify("phpactor needs `php` on PATH and the Mason `phpactor` package", vim.log.levels.WARN)
			return
		end
		require("phpactor").setup({
			install = {
				bin = phpactor_bin,
				check_on_startup = "none",
			},
			lspconfig = { enabled = true },
		})
		-- setup() runs after this buffer's FileType, so attach it now
		vim.lsp.enable("phpactor")
	end,
})
