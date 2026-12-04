return {
  "stevearc/conform.nvim",
  keys = {
    {
      "<leader>fi",
      function()
        vim.cmd("ConformInfo")
      end,
      desc = "[F]ormatters [I]nfo",
    },
    {
      "<leader>fm",
      function()
        require("conform").format()
      end,
      mode = { "n", "v" },
      desc = "[F]ormat buffer",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "ruff_format", "ruff_organize_imports", "ruff_fix" },
      go = { "gofumpt", "golines", "goimports" },
      nix = { "nixfmt" },
      c = { "clang_format" },
      asm = { "asmfmt" },
      javascript = { "biome" },
      typescript = { "biome" },
      html = { "biome" },
      css = { "biome" },
      json = { "biome" },
      jsonc = { "biome" },
      markdown = { "prettierd" },
      scss = { "prettierd" },
      vue = { "prettierd" },
      yaml = { "yamlfmt" },
      sh = { "shfmt" },
      zsh = { "beautysh" },
      bash = { "shfmt" },
      toml = { "taplo" },
      typst = { "prettypst" },
      rust = { "rustfmt" },
      kdl = { "kdlfmt" },
      dockerfile = { "dockerfmt" },
      just = { "just" },
      sql = { "sqruff" },
    },
    formatters = {
      rustfmt = { command = "rustfmt", stdin = true },
      kdlfmt = { args = { "format", "--kdl-version", "v1", "-" }, stdin = true },
      biome = { append_args = { "--html-formatter-enabled=true" } },
    },
    default_format_opts = {
      lsp_format = "fallback",
      timeout_ms = vim.g.is_win and 3000 or nil,
    },
  },
}
