return {
  "lewis6991/gitsigns.nvim",
  event = "VeryLazy",
  -- change base revision for diff picker

  opts = {},
  keys = {
    {
      "<leader>gb",
      function()
        require("gitsigns").blame_line()
      end,
      desc = "[G]it [B]lame line",
    },
    {
      "<leader>gh",
      function()
        require("gitsigns").preview_hunk()
      end,
      desc = "[G]it [H]unk preview diff",
    },
    {
      "<leader>gn",
      function()
        require("gitsigns").nav_hunk("next")
      end,
      desc = "[G]it [N]ext hunk",
    },
    {
      "<leader>gp",
      function()
        require("gitsigns").nav_hunk("prev")
      end,
      desc = "[G]it [P]revious hunk",
    },
  },
}
