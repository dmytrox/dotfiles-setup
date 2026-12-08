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
	command = "setlocal cursorline",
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
