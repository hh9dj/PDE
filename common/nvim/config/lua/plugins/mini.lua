return {
  "nvim-mini/mini.nvim",
  version = "*",
  event = "VeryLazy",
  config = function()
    require("mini.files").setup()
    require("mini.ai").setup()
    require("mini.move").setup({
      mappings = {
        left = "<leader>hh",
        right = "<leader>ll",
        down = "<leader>jj",
        up = "<leader>kk",
        line_left = "<leader>hh",
        line_right = "<leader>ll",
        line_down = "<leader>jj",
        line_up = "<leader>kk",
      },
    })

    local hipatterns = require("mini.hipatterns")
    hipatterns.setup({
      highlighters = {
        hex_color = hipatterns.gen_highlighter.hex_color(),
        -- shortcut: matches the word anywhere, not only in comments; anchor to a comment leader if it gets noisy
        todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
        note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
      },
    })

    require("mini.surround").setup({
      mappings = { add = "gsa", delete = "gsd", find = "gsf", find_left = "gsF", highlight = "gsh", replace = "gsr" },
      n_lines = 20,
    })
  end,
}
