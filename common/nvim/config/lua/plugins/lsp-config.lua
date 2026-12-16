return {
  "neovim/nvim-lspconfig",
  lazy = false,
  keys = {
    {
      "<leader>lsr",
      function() vim.cmd("lsp restart") end,
      desc = "[L]SP [R]estart",
    },
    {
      "<leader>lsh",
      function() vim.cmd("checkhealth vim.lsp") end,
      desc = "[L]SP [H]ealth",
    },
  },
  config = function()
    for _, server in ipairs({
      "lua_ls",
      "just",
      "harper_ls",
      "tinymist",
      "ruff",
      "nixd",
      "yamlls",
      "tsc",
      "pyright",
      "bashls",
      "marksman",
      "gopls",
      "biome",
      "taplo",
      "dockerls",
      "vue_ls",
      "sqruff",
      "postgres_lsp",
      "nushell",
    }) do
      vim.lsp.enable(server)
    end

    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function()
        vim.keymap.set("n", "<leader>lcr", vim.lsp.buf.rename, { buffer = 0, desc = "[L]SP [C]ode [R]ename" })
        vim.keymap.set("n", "<leader>lca", vim.lsp.buf.code_action, { buffer = 0, desc = "[L]SP [C]ode [A]ction" })
      end,
    })
  end,
}
