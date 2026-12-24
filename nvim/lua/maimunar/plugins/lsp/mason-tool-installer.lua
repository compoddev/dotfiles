return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  event = "VeryLazy",
  config = function(_, opts)
    local installer = require("mason-tool-installer")
    installer.setup(opts)
    installer.run_on_start() -- its own VimEnter trigger has already passed by now
  end,
  opts = {

    ensure_installed = {
      "prettier", -- prettier formatter
      "stylua", -- lua formatter
      "isort", -- python formatter
      "gopls", -- go formatter
      "black", -- python formatter
      "pylint", -- python linter
      "eslint_d", -- js linter
      "eslint", -- js linter
    },
  },
}
