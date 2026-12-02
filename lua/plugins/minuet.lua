return {
	"milanglacier/minuet-ai.nvim",
	event = { "BufReadPost", "BufNewFile" },
	cmd = "Minuet",
	opts = {
		provider = "gemini", -- reads GEMINI_API_KEY from the environment (exported in ~/.zshrc)
		provider_options = {
			gemini = {
				-- gemini-2.x is no longer offered to new API keys; list available ones with
				-- curl -H "x-goog-api-key: $GEMINI_API_KEY" https://generativelanguage.googleapis.com/v1beta/models
				model = "gemini-3.5-flash-lite",
				api_key = "GEMINI_API_KEY",
				stream = true,
				optional = {
					generationConfig = {
						maxOutputTokens = 256,
						-- thinking only adds latency for completions
						thinkingConfig = { thinkingLevel = "minimal" },
					},
				},
			},
		},
		n_completions = 1,
		context_window = 16000,
		request_timeout = 3,
		throttle = 1000,
		debounce = 400,
		notify = "warn",
		-- suggestions are shown as inline virtual text (same UX as the old Copilot setup)
		virtualtext = {
			auto_trigger_ft = { "*" },
			auto_trigger_ignore_ft = { "TelescopePrompt", "neo-tree", "alpha", "lazy", "mason" },
			show_on_completion_menu = true, -- keep the ghost text while the cmp menu is open
			keymap = {
				-- kitty owns alt+hjkl (neighboring_window), so <M-l> never reaches nvim
				accept = "<C-l>",
				accept_line = "<M-a>",
				accept_word = "<M-w>",
				next = "<M-]>", -- also triggers a completion manually
				prev = "<M-[>",
				dismiss = "<C-]>",
			},
		},
	},
	config = function(_, opts)
		require("minuet").setup(opts)
		vim.keymap.set(
			"n",
			"<leader>ai",
			"<cmd>Minuet virtualtext toggle<CR>",
			{ desc = "Toggle Minuet AI suggestions", silent = true }
		)
	end,
}
