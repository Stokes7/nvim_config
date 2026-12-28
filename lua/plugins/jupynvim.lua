return {
	"sheng-tse/jupynvim",
	build = function(plugin)
		local install = loadfile(plugin.dir .. "/lua/jupynvim/install.lua")()
		install.run(plugin)
	end,
	config = function()
		require("jupynvim").setup({
			log_level = "info",
			image_renderer = "placeholder", -- "placeholder", "kitty", or "text"
			explorer_keys = {}, -- Disable built-in explorer to avoid conflict with Neo-tree
		})

		-- j/k go line by line through the whole notebook, editing whichever cell they reach.
		-- jupynvim has no option for it: it selects whole cells, or stops at the edges of the edited one
		local cellmode = require("jupynvim.notebook.cellmode")
		local notebook = require("jupynvim.notebook")
		local function move_line(buf, dir)
			local count = vim.v.count1
			if cellmode.is_command(buf) then
				cellmode.enter_edit(buf)
			end
			local from = vim.api.nvim_win_get_cursor(0)[1]
			local to = from
			for _ = 1, count do
				local l = to + dir
				while vim.fn.getline(l) == notebook.CELL_SEP or vim.fn.getline(l) == notebook.OUT_SEP do
					l = l + dir
				end
				if l < 1 or l > vim.api.nvim_buf_line_count(buf) then
					break
				end
				to = l
			end
			if to ~= from then
				vim.cmd("normal! " .. math.abs(to - from) .. (dir > 0 and "j" or "k"))
				cellmode.clamp_to_cell(buf)
			end
		end
		local attach = cellmode.attach
		cellmode.attach = function(buf, api)
			attach(buf, api)
			for lhs, dir in pairs({ j = 1, k = -1, ["<Down>"] = 1, ["<Up>"] = -1 }) do
				vim.keymap.set("n", lhs, function()
					move_line(buf, dir)
				end, { buffer = buf, silent = true, nowait = true, desc = "Notebook: move by line" })
			end
		end

		-- jupynvim turns on cursorline while editing a cell; hide the underline meant for diffs (colortheme.lua)
		vim.api.nvim_create_autocmd("BufWinEnter", {
			callback = function(args)
				if args.file:match("%.ipynb$") then
					vim.wo[0][0].winhighlight = "CursorLine:None"
				elseif vim.bo[args.buf].buftype == "" and not vim.wo.diff then
					-- the plugin's cursorline stays on in the window for the next file
					vim.wo.cursorline = false
				end
			end,
		})
	end,
}
