-- Shared by every machine, Omarchy included. The colour scheme is in theme.lua.
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          files = { hidden = true },
          explorer = { hidden = true },
        },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false },
      servers = {
        bashls = {},
        cssls = {},
        html = {},
        -- Only where deno is installed; it attaches to deno.json projects.
        denols = { enabled = vim.fn.executable("deno") == 1, mason = false },
      },
    },
  },
}
