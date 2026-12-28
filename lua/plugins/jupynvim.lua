return {
	"sheng-tse/jupynvim",
	-- The prebuilt backend needs a newer GLIBC than the cluster has, so stay off over SSH
	cond = vim.env.SSH_CONNECTION == nil,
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
	end,
}
