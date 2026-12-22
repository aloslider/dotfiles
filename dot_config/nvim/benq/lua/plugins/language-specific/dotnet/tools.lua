return {
  "GustavEikaas/easy-dotnet.nvim",
  enabled = true,
  lazy = false,
  dependencies = { "nvim-lua/plenary.nvim", "mfussenegger/nvim-dap", "ibhagwan/fzf-lua", },
  opts = {
    test_runner = {
      neotest_integration = true,
    },
  },
  keys = {
    { "<leader>dno", "<cmd>Dotnet<cr>", desc = "[easy-dotnet] Open menu" },
    {
      "<leader>dnc",
      function()
        require("easy-dotnet.current_solution").clear_selected_solution()
      end,
      desc = "[easy-dotnet] Clear selected soltion"
    },
    {
      "<leader>cl",
      function()
        vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
      end,
      desc = "Toggle CodeLens"
    }
  }
}
