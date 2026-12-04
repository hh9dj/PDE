return {
  "folke/todo-comments.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    keywords = {
      AI_REVIEW = { icon = "", color = "warning" },
    },
  },
  keys = {
    {
      "<leader>st",
      function()
        Snacks.picker.todo_comments({ keywords = { "TODO" } })
      end,
      desc = "Search Todo Comments",
    },
    {
      "<leader>sT",
      function()
        Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME", "NOTE" } })
      end,
      desc = "Search Todo/Fix/Fixme",
    },
    {
      "<leader>sa",
      function()
        Snacks.picker.todo_comments({ keywords = { "AI_REVIEW" } })
      end,
      desc = "Search AI Review Comments",
    },
  },
}
