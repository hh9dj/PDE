local items = {
  {
    name = "Add comment at cursor",
    run = function() require("code-review").add_comment() end,
  },
  {
    name = "Show comment at cursor",
    run = function() require("code-review").show_comment_at_cursor() end,
  },
  {
    name = "Reply to comment at cursor",
    run = function() require("code-review").reply_to_comment_at_cursor() end,
  },
  {
    name = "Resolve thread at cursor",
    run = function() require("code-review").resolve_thread_at_cursor() end,
  },
  {
    name = "Delete comment at cursor",
    run = function() require("code-review").delete_comment_at_cursor() end,
  },
  {
    name = "List comments",
    run = function() require("code-review").list_comments() end,
  },
  {
    name = "Preview review",
    run = function() require("code-review").preview() end,
  },
  {
    name = "Save review to file",
    run = function() require("code-review").save() end,
  },
  {
    name = "Copy review to clipboard",
    run = function() require("code-review").copy() end,
  },
  {
    name = "Clear all comments",
    run = function()
      if vim.fn.confirm("Clear all review comments?", "&Yes\n&No", 2) == 1 then
        require("code-review").clear()
      end
    end,
  },
}

local function open_menu()
  vim.ui.select(items, {
    prompt = "Review",
    format_item = function(item) return item.name end,
  }, function(item)
    if item then
      item.run()
    end
  end)
end

-- Submit comment input with CR in normal mode
local input_group = vim.api.nvim_create_augroup("CodeReviewInputKeys", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = input_group,
  pattern = "CodeReviewInputEnter",
  callback = function(ev)
    local funcs = require("code-review").get_input_buffer_functions(ev.data.buf)
    vim.keymap.set("n", "<CR>", funcs.submit, { buffer = ev.data.buf, nowait = true })
  end,
})

return {
  "choplin/code-review.nvim",
  event = "VeryLazy",
  dependencies = { "ibhagwan/fzf-lua" },
  keys = { { "<leader>rm", open_menu, desc = "[R]eview [M]enu" } },
  opts = {
    ui = {
      input_window = { width = 80, height = 10, max_height = 40, title = " Add Comment (C-Enter to submit) " },
      preview = { split = "float" },
      signs = { enabled = false },
    },
    output = { format = "detailed" },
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
