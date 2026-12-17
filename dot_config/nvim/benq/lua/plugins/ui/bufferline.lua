return {
  "akinsho/bufferline.nvim",
  lazy = false,
  version = "*",
  dependencies = "nvim-tree/nvim-web-devicons",
  opts = {},
  keys = {
    { "<leader>bh", "<cmd>BufferLineMovePrev<cr>", desc = "Move buffer left" },
    { "<leader>bl", "<cmd>BufferLineMoveNext<cr>", desc = "Move buffer right" },
    {
      "<leader><Tab>r",
      function()
        vim.ui.input({ prompt = "Rename tab: " }, function(input)
          if input and input ~= "" then
            vim.cmd("BufferLineTabRename " .. input)
          end
        end)
      end,
      desc = "Rename current tab",
    },
  },
}
