-- Basic autocommands
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
	group = augroup,
	pattern = "*",
	command = "set nopaste",
})

-- Highlight the current line on only the active buffer
local cursorline_group = vim.api.nvim_create_augroup("CursorLine", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
	group = cursorline_group,
	pattern = "*",
	callback = function()
		-- terminals (e.g. Claude Code) redraw constantly; keep them lean
		if vim.bo.buftype ~= "terminal" then
			vim.wo.cursorline = true
		end
	end,
})

-- Lean terminal windows: line numbers / cursorline / signs make streaming
-- output (e.g. Claude Code) redraw far more than needed
vim.api.nvim_create_autocmd("TermOpen", {
	group = augroup,
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.opt_local.cursorline = false
		vim.opt_local.signcolumn = "no"
		vim.opt_local.foldcolumn = "0"
		vim.opt_local.spell = false
		vim.opt_local.scrolloff = 0
		vim.opt_local.sidescrolloff = 0
	end,
})
vim.api.nvim_create_autocmd("WinLeave", {
	group = cursorline_group,
	pattern = "*",
	command = "setlocal nocursorline",
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- PHP: 4-space indentation (PSR-12) instead of the global 2
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = "php",
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.expandtab = true
	end,
})

-- Custom filetypes
vim.filetype.add({
	extension = {
		mjml = "html",
	},
})

-- Make the opened project the working directory, so pickers (;f, ;r) search only inside it.
--   nvim some/dir          -> cd some/dir
--   nvim some/proj/file.py -> cd to that file's project root (.git, pyproject.toml, ...)
vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("cd_to_project", { clear = true }),
	callback = function()
		local arg = vim.fn.argv(0)
		if arg == "" then
			return
		end
		arg = arg:gsub("^oil://", "") -- oil.nvim rewrites directory args to oil:///path/
		local path = vim.fs.normalize(vim.fn.fnamemodify(arg, ":p"))
		if vim.fn.isdirectory(path) == 1 then
			vim.cmd.cd(vim.fn.fnameescape(path))
			return
		end
		local root = vim.fs.root(path, { ".git", "pyproject.toml", "package.json", "Cargo.toml", "go.mod", "Makefile" })
		if root then
			vim.cmd.cd(vim.fn.fnameescape(root))
		end
	end,
})
