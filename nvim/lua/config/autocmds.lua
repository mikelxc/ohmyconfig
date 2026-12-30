-- :W writes a file that needs root.
vim.api.nvim_create_user_command("W", function()
  vim.cmd("silent write !sudo tee % > /dev/null")
  vim.cmd("edit!")
end, { desc = "Write with sudo" })
