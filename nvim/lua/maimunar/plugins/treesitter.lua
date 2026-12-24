local parsers = {
  "json",
  "javascript",
  "typescript",
  "tsx",
  "yaml",
  "html",
  "css",
  "prisma",
  "markdown",
  "markdown_inline",
  "svelte",
  "graphql",
  "bash",
  "lua",
  "rust",
  "vim",
  "dockerfile",
  "gitignore",
  "query",
  "vimdoc",
  "c",
  "glimmer",
  "vue",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  dependencies = {
    "windwp/nvim-ts-autotag",
  },
  config = function()
    local treesitter = require("nvim-treesitter")

    treesitter.setup()
    if vim.fn.executable("tree-sitter") == 1 then
      treesitter.install(parsers)
    end

    require("nvim-ts-autotag").setup()

    local enabled = {}
    for _, lang in ipairs(parsers) do
      enabled[lang] = true
    end

    local group = vim.api.nvim_create_augroup("maimunar_treesitter", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if not lang or not enabled[lang] then
          return
        end

        -- Parsers install asynchronously on a fresh setup. Start supported
        -- features when the parser is already available; reopening the buffer
        -- after installation enables them on the first run.
        if not pcall(vim.treesitter.start, event.buf, lang) then
          return
        end

        vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

        local map_opts = { buffer = event.buf, silent = true }
        vim.keymap.set({ "n", "x" }, "<C-space>", function()
          vim.treesitter.select("parent")
        end, vim.tbl_extend("force", map_opts, { desc = "Increment selection" }))
        vim.keymap.set("x", "<BS>", function()
          vim.treesitter.select("child")
        end, vim.tbl_extend("force", map_opts, { desc = "Decrement selection" }))
      end,
    })
  end,
}
