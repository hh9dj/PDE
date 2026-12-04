return {
  "choplin/code-review.nvim",
  event = "VeryLazy",
  dependencies = { "ibhagwan/fzf-lua" },
  opts = {
    ui = {
      input_window = { width = 80, height = 10, max_height = 40, title = " Add Comment (C-Enter to submit) " },
      preview = { split = "float" },
      signs = { enabled = false },
    },
    output = { format = "detailed" },
    -- Comment settings
    comment = {
      storage = { backend = "file", file = { dir = ".code-review" } },
      -- TODO: check what this claude_code_author option does, maybe contribute
      claude_code_author = "AI-AGENT",
      status_management = true,
    },
    -- Keymaps (set to false to disable all keymaps)
    keymaps = {
      clear = "<leader>rx",
      add_comment = "<leader>rc",
      preview = "<leader>rp",
      save = "<leader>rw",
      copy = "<leader>ry",
      show_comment = "<leader>rs",
      list_comments = "<leader>rl",
      delete_comment = "<leader>rd",
    },
  },
}
