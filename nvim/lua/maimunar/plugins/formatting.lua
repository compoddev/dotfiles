return {
	"stevearc/conform.nvim",
	lazy = true,
	event = { "BufReadPre", "BufNewFile" }, -- to disable, comment this out
	config = function()
		local conform = require("conform")
		local util = require("conform.util")
		-- vite-plus projects format with `vp fmt` (config in vite.config.ts), others with prettier
		local web = { "vp", "prettier", stop_after_first = true }

		conform.setup({
			formatters = {
				vp = {
					command = util.from_node_modules("vp"),
					args = { "fmt", "--stdin-filepath", "$FILENAME" },
					cwd = util.root_file({ "vite.config.ts" }),
					condition = function(_, ctx)
						local root = vim.fs.root(ctx.dirname, "vite.config.ts")
						return root ~= nil and vim.uv.fs_stat(root .. "/node_modules/.bin/vp") ~= nil
					end,
				},
			},
			formatters_by_ft = {
				javascript = web,
				typescript = web,
				javascriptreact = web,
				typescriptreact = web,
				svelte = { "prettier" },
				css = web,
				html = { "prettier" },
				json = web,
				yaml = web,
				markdown = web,
				graphql = { "prettier" },
				vue = { "prettier" },
				mdx = { "prettier" },
				handlebars = { "prettier" },
				lua = { "stylua" },
				python = { "isort", "black" },
			},
			format_on_save = {
				lsp_fallback = true,
				async = false,
				timeout_ms = 1000,
			},
		})

		vim.keymap.set({ "n", "v" }, "<leader>mp", function()
			conform.format({
				lsp_fallback = true,
				async = false,
				timeout_ms = 1000,
			})
		end, { desc = "Format file or range (in visual mode)" })
	end,
}
