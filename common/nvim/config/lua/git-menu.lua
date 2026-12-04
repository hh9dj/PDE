local git = require("utils.git")

local items = {
  {
    name = "Status",
    run = function()
      Snacks.picker.git_status()
    end,
  },
  {
    name = "Diff",
    run = function()
      Snacks.picker.git_diff()
    end,
  },
  {
    name = "Open file in remote repo",
    run = function()
      Snacks.gitbrowse()
    end,
  },
  {
    name = "Stage current file",
    run = function()
      require("gitsigns").stage_buffer()
    end,
  },
  {
    name = "Stage hunk",
    run = function()
      require("gitsigns").stage_hunk()
    end,
  },
  {
    name = "Stage all changes (git add -A)",
    run = function()
      git.run({ "add", "-A" })
    end,
  },
  {
    name = "Blame buffer",
    run = function()
      require("gitsigns").blame()
    end,
  },
  {
    name = "Commit staged changes (git commit -m)",
    run = function()
      git.commit("-m")
    end,
  },
  {
    name = "Stage tracked files and commit (git commit -am)",
    run = function()
      git.commit("-am")
    end,
  },
}

local function open_menu()
  vim.ui.select(items, {
    prompt = "Git",
    format_item = function(item)
      return item.name
    end,
  }, function(item)
    if item then
      item.run()
    end
  end)
end

vim.keymap.set("n", "<leader>gm", open_menu, { desc = "[G]it [M]enu" })
