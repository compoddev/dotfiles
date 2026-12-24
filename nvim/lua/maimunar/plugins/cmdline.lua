-- Floating command line on top of Neovim's own message UI
return {
	"rachartier/tiny-cmdline.nvim",
	lazy = false,
	init = function()
		vim.o.cmdheight = 0
		vim.opt.shortmess:append("Wu") -- shorter save message, no undo messages
		vim.o.report = 9999 -- hide "3 fewer lines"
		require("vim._core.ui2").enable({ msg = { targets = { default = "msg", confirm = "cmd" } } })
	end,
	config = function()
		local cmdline = require("tiny-cmdline")
		cmdline.setup({ on_reposition = cmdline.adapters.blink })
	end,
}
