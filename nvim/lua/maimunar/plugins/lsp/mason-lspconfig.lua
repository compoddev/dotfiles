return {
	"mason-org/mason-lspconfig.nvim",
	event = "VeryLazy",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} },
		"neovim/nvim-lspconfig",
	},
	opts = {
		automatic_enable = { exclude = { "rust_analyzer" } }, -- rustaceanvim starts it
		ensure_installed = {
			"astro",
			"bashls",
			"html",
			"cssls",
			"tailwindcss",
			"lua_ls",
			"emmet_ls",
			"prismals",
			"pyright",
			"sqlls",
			"rust_analyzer",
			"clangd",
			"zk",
			"vue_ls",
			"vtsls",
		},
	},
}
