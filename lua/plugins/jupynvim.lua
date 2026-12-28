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
