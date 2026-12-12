local keymap = vim.keymap

local map = function(keymaps)
	for _, keymap_entry in ipairs(keymaps) do
		local lhs = keymap_entry[1]
		local rhs = keymap_entry[2]
		local mode = keymap_entry.mode or "n"
		local opts = {
			desc = keymap_entry.desc,
			silent = keymap_entry.silent ~= false,
			noremap = keymap_entry.noremap ~= false,
			expr = keymap_entry.expr,
			nowait = keymap_entry.nowait,
			buffer = keymap_entry.buffer,
		}
		keymap.set(mode, lhs, rhs, opts)
	end
end

-- Oil - File explorer
map({
	{
		"sf",
		function()
			require("oil").open_float(nil, { preview = {} })
		end,
		desc = "Toggle file explorer",
	},
})

-- LSP
local Snacks = require("snacks")
map({
	-- { "gd", vim.lsp.buf.definition, desc = "Goto Definition" },
	-- {
	-- 	"gr",
	-- 	vim.lsp.buf.references,
	-- 	desc = "References",
	-- 	nowait = true,
	-- },
	{
		"gI",
		function()
			local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
			if #clients > 0 then
				local params = vim.lsp.util.make_position_params(0, "utf-16")
				clients[1]:request("workspace/executeCommand", {
					command = "typescript.goToSourceDefinition",
					arguments = { params.textDocument.uri, params.position },
				}, function(err, result)
					if err then
						vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
						return
					end
					if result and #result > 0 then
						vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
					else
						vim.notify("No source definition found", vim.log.levels.INFO)
					end
				end, 0)
			else
				vim.lsp.buf.implementation()
			end
		end,
		desc = "Goto Source Definition / Implementation",
	},
	-- { "gy", vim.lsp.buf.type_definition, desc = "Goto T[y]pe Definition" },
	-- { "gD", vim.lsp.buf.declaration, desc = "Goto Declaration" },
	{
		"gd",
		function()
			Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
		end,
		desc = "LSP Goto Definition",
	},
	{ "gD", Snacks.picker.lsp_declarations, desc = "LSP Goto Declaration" },
	{ "gy", Snacks.picker.lsp_type_definitions, desc = "LSP Goto T[y]pe Definition" },
	{ "gr", Snacks.picker.lsp_references, desc = "LSP Goto Definition" },
	{ "K", vim.lsp.buf.hover, desc = "Hover" },
	{ "gK", vim.lsp.buf.signature_help, desc = "Signature Help" },
	{
		"<c-k>",
		vim.lsp.buf.signature_help,
		desc = "Signature Help",
		mode = "i",
	},
	{
		"<c-j>",
		function()
			vim.diagnostic.jump({ count = 1, float = true })
		end,
		desc = "Jump to next diagnostic",
		mode = "n",
	},
	{
		"<leader>ca",
		vim.lsp.buf.code_action,
		desc = "Code Action",
		mode = { "n", "x" },
	},
	{ "<leader>cr", vim.lsp.buf.rename, desc = "Rename" },
	{
		"<leader>f",
		function()
			require("conform").format()
		end,
		desc = "Format code",
		mode = { "n", "x" },
	},
})

-- Snacks
map({
	{ "<leader>cl", Snacks.picker.lsp_config, desc = "Lsp Info" },
	{ "<leader>cR", Snacks.rename.rename_file, desc = "Rename File" },
	{ ";f", Snacks.picker.files, desc = "Find files" },
	{ ";r", Snacks.picker.grep, desc = "Live grep" },
	{ ";;", Snacks.picker.resume, desc = "Resume picker" },
	{
		"\\\\",
		function()
			Snacks.picker.buffers({
				confirm = function(picker, item)
					picker:close()
					if not item then
						return
					end
					-- If the buffer is already shown in a window (any tab),
					-- jump to that window instead of opening it here.
					vim.schedule(function()
						for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
							for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
								if vim.api.nvim_win_get_buf(win) == item.buf then
									vim.api.nvim_set_current_tabpage(tab)
									vim.api.nvim_set_current_win(win)
									return
								end
							end
						end
						vim.api.nvim_set_current_buf(item.buf)
					end)
				end,
			})
		end,
		desc = "List buffers",
	},
	{ ";e", Snacks.picker.diagnostics, desc = "Diagnostics" },
	{ ";c", Snacks.picker.lsp_incoming_calls, desc = "LSP incoming calls" },
	{ ";n", Snacks.picker.notifications, desc = "Notifications" },
	{
		";g",
		function()
			require("craftzdog.utils.lazygit").open()
		end,
		desc = "Lazygit",
	},
	{
		";h",
		Snacks.picker.git_diff,
		desc = "Git Diff (Hunks)",
	},
	{
		"]]",
		function()
			Snacks.words.jump(vim.v.count1)
		end,
		desc = "Next Reference",
		mode = { "n", "t" },
	},
	{
		"[[",
		function()
			Snacks.words.jump(-vim.v.count1)
		end,
		desc = "Prev Reference",
		mode = { "n", "t" },
	},
})

-- Gitsigns
map({
	{
		"<leader>gb",
		function()
			require("gitsigns").blame_line()
		end,
		desc = "Blame current line",
	},
	{
		"<leader>gB",
		function()
			require("gitsigns").blame()
		end,
		desc = "Blame buffer",
	},
	{
		"<leader>go",
		function()
			local async = require("gitsigns.async")
			local cache = require("gitsigns.cache").cache

			async.run(function()
				local bufnr = vim.api.nvim_get_current_buf()
				local lnum = vim.api.nvim_win_get_cursor(0)[1]
				local bcache = cache[bufnr]
				if not bcache then
					return
				end

				bcache:get_blame(lnum)
				local blame = bcache.blame
				if not blame or not blame.entries or not blame.entries[lnum] then
					return
				end

				local info = blame.entries[lnum]
				local sha = info.commit.sha

				-- Check if uncommitted (sha is all zeros)
				if tonumber("0x" .. sha:sub(1, 8)) == 0 then
					vim.notify("Line not committed yet", vim.log.levels.WARN)
					return
				end

				vim.cmd.tabnew()
				require("gitsigns.actions.diffthis").show(bufnr, sha, info.filename)
				async.schedule()
				pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
			end)
		end,
		desc = "Open file from blamed commit",
	},
	{
		"<leader>gs",
		function()
			local gs = require("gitsigns")
			if #(gs.get_hunks() or {}) > 0 then
				gs.stage_buffer()
			else
				gs.reset_buffer_index()
			end
		end,
		desc = "Toggle stage buffer",
	},
	{
		"<leader>gh",
		function()
			require("gitsigns").stage_hunk()
		end,
		desc = "Toggle stage hunk",
	},
})

-- MiniDiff
map({
	{
		"<leader>gd",
		function()
			local MiniDiff = require("mini.diff")
			MiniDiff.toggle_overlay()
		end,
		desc = "Toggle MiniDiff overlay",
	},
})

-- CodeDiff
map({
	{ "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Toggle CodeDiff" },
	-- File history
	{ "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "File history (current file)" },
	{ "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "File history (repo)" },
})

-- Resize the Claude Code panel from any window (keys typed inside it go to Claude)
Craftzdog.resize_claude = function(delta)
	local buf = require("claudecode.terminal").get_active_terminal_bufnr()
	local win = buf and vim.fn.bufwinid(buf) or -1
	if win == -1 then
		vim.notify("Claude Code panel is not open", vim.log.levels.INFO)
		return
	end
	vim.api.nvim_win_set_width(win, math.max(20, vim.api.nvim_win_get_width(win) + delta))
end

-- Claude Code
map({
	{ "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
	{ "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
	{ "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
	{ "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
	{ "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
	{ "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
	{ "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
	{ "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
	{ "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
	{ "<leader>a+", function() Craftzdog.resize_claude(10) end, desc = "Widen Claude panel" },
	{ "<leader>a-", function() Craftzdog.resize_claude(-10) end, desc = "Narrow Claude panel" },
})

-- Tests (neotest)
map({
	{ "<leader>tt", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run file tests" },
	{ "<leader>tr", function() require("neotest").run.run() end, desc = "Run nearest test" },
	{ "<leader>tT", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run all tests" },
	{ "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run last test" },
	{ "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug nearest test" },
	{ "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop tests" },
	{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
	{ "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Show test output" },
	{ "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle output panel" },
	{ "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Toggle watch (file)" },
})

-- Debugger (nvim-dap); <leader>dv/dh/dH stay with CodeDiff
map({
	{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
	{ "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
	{ "<leader>dc", function() require("dap").continue() end, desc = "Start / continue" },
	{ "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
	{ "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
	{ "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
	{ "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
	{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
	{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
	{ "<leader>de", function() require("dap.ui.widgets").hover() end, mode = { "n", "v" }, desc = "Eval under cursor" },
})

-- PHP (phpactor.nvim), buffer-local
vim.api.nvim_create_autocmd("FileType", {
	pattern = "php",
	callback = function(ev)
		map({
			{ "<leader>pm", "<cmd>PhpActor context_menu<cr>", buffer = ev.buf, desc = "Phpactor menu" },
			{ "<leader>pi", "<cmd>PhpActor import_class<cr>", buffer = ev.buf, desc = "Import class" },
			{ "<leader>pI", "<cmd>PhpActor import_missing_classes<cr>", buffer = ev.buf, desc = "Import missing classes" },
			{ "<leader>pn", "<cmd>PhpActor new_class<cr>", buffer = ev.buf, desc = "New class" },
			{ "<leader>pt", "<cmd>PhpActor transform<cr>", buffer = ev.buf, desc = "Transform" },
			{ "<leader>pg", "<cmd>PhpActor generate_accessor<cr>", buffer = ev.buf, desc = "Generate accessor" },
		})
	end,
})
