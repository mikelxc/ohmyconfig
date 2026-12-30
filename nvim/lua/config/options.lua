-- Loaded before lazy.nvim starts. LazyVim's defaults already cover the rest.
vim.opt.scrolloff = 8
vim.opt.updatetime = 250
-- Prefer the nearest project root over the language server's idea of one.
vim.g.root_spec = { { ".git", "lua" }, "lsp", "cwd" }
