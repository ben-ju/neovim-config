local M = {}

local function focus_source()
  if vim.bo.filetype == "aerial" then
    local window = vim.w.source_win
    if window and vim.api.nvim_win_is_valid(window) then
      vim.api.nvim_set_current_win(window)
    end
  end
end

vim.api.nvim_create_autocmd("DiagnosticChanged", {
  group = vim.api.nvim_create_augroup("SidebarDiagnostics", { clear = true }),
  callback = function()
    vim.cmd("redrawstatus!")
  end,
})

function M.summary()
  local buffer = vim.b.source_buffer
  if not buffer or not vim.api.nvim_buf_is_valid(buffer) then
    return ""
  end
  local counts = vim.diagnostic.count(buffer)
  return ("%%#DiagnosticError# E: %d %%#DiagnosticWarn# W: %d%%*"):format(
    counts[vim.diagnostic.severity.ERROR] or 0,
    counts[vim.diagnostic.severity.WARN] or 0
  )
end

function M.pick()
  focus_source()
  MiniExtra.pickers.diagnostic({
    scope = "current",
    get_opts = { severity = { min = vim.diagnostic.severity.WARN } },
  })
end

function M.jump(direction)
  focus_source()
  vim.diagnostic.jump({
    count = direction * vim.v.count1,
    severity = { min = vim.diagnostic.severity.WARN },
    wrap = true,
  })
end

return M
