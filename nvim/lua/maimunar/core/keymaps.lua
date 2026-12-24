-- set leader key to space
vim.g.mapleader = " "

local keymap = vim.keymap

---------------------
-- General Keymaps -------------------

-- use jk to exit insert mode
keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

-- center screen on moving larger amounts of lines
keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Move down and center screen" })
keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Move up and center screen" })

-- clear search highlights and extra cursors (<C-l> does this by default, but tmux navigation uses it)
keymap.set("n", "<leader>nh", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear search highlights and cursors" })

-- delete single character without copying into register
keymap.set("n", "x", '"_x')

-- Open the tmux project picker without creating a shared temporary window.
vim.keymap.set("n", "<C-f>", function()
  if not vim.env.TMUX then
    vim.notify("Start Neovim inside tmux to use the project picker", vim.log.levels.WARN)
    return
  end
  vim.system({ vim.fn.expand("~/.local/scripts/tmux-sessionizer"), "--popup" }, { text = true }, function(result)
    if result.code ~= 0 then
      vim.schedule(function() vim.notify(result.stderr, vim.log.levels.ERROR) end)
    end
  end)
end, { desc = "Switch tmux project" })

-- window management
keymap.set("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" })
keymap.set("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" })
keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open new tab" })
keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close current tab" })
keymap.set("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Go to next tab" })
keymap.set("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Go to previous tab" })
keymap.set("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" })

-- Movement utility
keymap.set("n", "<CR>", "o<ESC>", { desc = "Newline in normal mode" })
keymap.set("n", "J", "5j", { desc = "Go 5 lines down" })
keymap.set("n", "K", "5k", { desc = "Gi 5 lines up" })
keymap.set("n", "H", "^", { desc = "Go to start of line" })
keymap.set("n", "L", "g_", { desc = "Go to end of line" })

-- Visual Mode utility
keymap.set("v", "<leader>s", ":sort<CR>", { desc = "Sort Selected Text" })
keymap.set("v", "J", "5j", { desc = "Go 5 lines down" })
keymap.set("v", "K", "5k", { desc = "Gi 5 lines up" })

-- Quickfix shortcuts
keymap.set("n", "<leader>qo", "<CMD>copen<CR>", { desc = "Open Quickfix List" })
keymap.set("n", "<leader>qq", "<CMD>cclose<CR>", { desc = "Close Quickfix List" })
keymap.set("n", "<leader>qn", "<CMD>cnext<CR>", { desc = "Go to Next Quickfix Item" })
keymap.set("n", "<leader>qp", "<CMD>cprevious<CR>", { desc = "Go To Previous Quickfix Item" })

-- Movement to specific places
-- Items
keymap.set("n", "[a", "<CMD>previous<CR>", { desc = "Go to previous" })
keymap.set("n", "]a", "<CMD>next<CR>", { desc = "Go to next" })
keymap.set("n", "[A", "<CMD>first<CR>", { desc = "Go to first" })
keymap.set("n", "]A", "<CMD>last<CR>", { desc = "Go to last" })
-- Quickfix
keymap.set("n", "[q", "<CMD>cprevious<CR>", { desc = "Go to previous quickfix item" })
keymap.set("n", "]q", "<CMD>cnext<CR>", { desc = "Go to next quickfix item" })
keymap.set("n", "[Q", "<CMD>cfirst<CR>", { desc = "Go to first quickfix item" })
keymap.set("n", "]Q", "<CMD>clast<CR>", { desc = "Go to last quickfix item" })
-- Tabs
keymap.set("n", "[T", "<CMD>tabfirst<CR>", { desc = "Go to first tab" })
keymap.set("n", "]T", "<CMD>tablast<CR>", { desc = "Go to last tab" })

keymap.set("n", "<leader>bq", "<CMD>bufdo bwipeout<CR>", { desc = "Close all buffers" })
