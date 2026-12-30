-- Personal keys on top of LazyVim's. Shared by every machine, Omarchy included.
local map = vim.keymap.set

-- Files
map("n", "\\", function() Snacks.explorer.reveal() end, { desc = "Reveal in explorer" })
map("n", "<leader>fg", function() LazyVim.pick("live_grep")() end, { desc = "Grep (Root Dir)" })
map("n", "<leader>fh", function() Snacks.picker.help() end, { desc = "Help Pages" })

-- Keep the cursor centred while jumping
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Paste over a selection without losing the register
map("x", "p", "P")

-- Move the selected lines
map("x", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move down" })
map("x", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move up" })

map("n", "<leader><CR>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all" })
