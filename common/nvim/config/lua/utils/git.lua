local M = {}

function M.run(args)
  vim.system(vim.list_extend({ "git" }, args), { text = true }, function(res)
    vim.schedule(function()
      local out = vim.trim((res.code == 0 and res.stdout or res.stderr) or "")
      vim.notify(out ~= "" and out or "git " .. args[1] .. " done", res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
    end)
  end)
end

function M.commit(flag)
  vim.ui.input({ prompt = "Commit message: " }, function(msg)
    if not msg or vim.trim(msg) == "" then
      vim.notify("Commit aborted")
      return
    end
    M.run({ "commit", flag, msg })
  end)
end

return M
