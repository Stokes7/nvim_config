return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	-- `main` does not support lazy-loading
	lazy = false,
	-- parsers must match the plugin's queries, so update them together
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")

		-- Parsers and queries go to stdpath("data")/site (the default install_dir)
		ts.setup({})

		-- Async and a no-op for parsers that are already installed
		ts.install({
			"bash",
			"bibtex",
			"c",
			"cmake",
			"cpp",
			"cuda",
			"diff",
			"fortran",
			"html",
			"json",
			"latex",
			"lua",
			"luadoc",
			"make",
			"markdown",
			"markdown_inline",
			"python",
			"query",
			"typst",
			"vim",
			"vimdoc",
		})

		-- `main` does not enable anything on its own.
		-- VimTeX owns tex highlighting/conceal, so treesitter stays out of it.
		local no_highlight = { tex = true, latex = true }

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
			callback = function(args)
				local ft = vim.bo[args.buf].filetype
				if no_highlight[ft] then
					return
				end
				local lang = vim.treesitter.language.get_lang(ft)
				if lang and pcall(vim.treesitter.language.add, lang) then
					pcall(vim.treesitter.start, args.buf, lang)
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
