local M = {}
local namespace = vim.api.nvim_create_namespace("DiagnosticMessages")
local group = vim.api.nvim_create_augroup("SidebarDiagnostics", { clear = true })

local function render(buffer)
  local windows = vim.fn.win_findbuf(buffer)
  if #windows == 0 then
    return
  end
  local width = vim.o.columns
  for _, window in ipairs(windows) do
    width = math.min(width, vim.api.nvim_win_get_width(window))
  end
  width = math.max(1, width - 4)
  local sections = {}
  for _, diagnostic in ipairs(vim.diagnostic.get(buffer, { severity = { min = vim.diagnostic.severity.WARN } })) do
    local lines = sections[diagnostic.lnum] or {}
    local kind = diagnostic.severity == vim.diagnostic.severity.ERROR and "Error" or "Warn"
    local prefix = kind == "Error" and "E │ " or "W │ "
    local highlight = "DiagnosticVirtualLines" .. kind
    for _, message in ipairs(vim.split(diagnostic.message:gsub("\t", "    "), "\n", { plain = true })) do
      local text = ""
      for _, character in ipairs(vim.fn.split(message, "\\zs")) do
        if vim.api.nvim_strwidth(text .. character) > width and text ~= "" then
          table.insert(lines, { { prefix .. text, highlight } })
          text = ""
          prefix = "  │ "
        end
        text = text .. character
      end
      table.insert(lines, { { prefix .. text, highlight } })
      prefix = "  │ "
    end
    sections[diagnostic.lnum] = lines
  end
  vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  for row, lines in pairs(sections) do
    vim.api.nvim_buf_set_extmark(buffer, namespace, math.min(row, vim.api.nvim_buf_line_count(buffer) - 1), 0, {
      virt_lines = lines,
      virt_lines_leftcol = true,
    })
  end
end

local function focus_source()
  if vim.bo.filetype == "aerial" then
    local window = vim.w.source_win
    if window and vim.api.nvim_win_is_valid(window) then
      vim.api.nvim_set_current_win(window)
    end
  end
end

vim.api.nvim_create_autocmd({ "DiagnosticChanged", "BufWinEnter" }, {
  group = group,
  callback = function(event)
    render(event.buf)
    vim.cmd("redrawstatus!")
  end,
})

vim.api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
  group = group,
  callback = function()
    for _, window in ipairs(vim.api.nvim_list_wins()) do
      render(vim.api.nvim_win_get_buf(window))
    end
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

function M.copy()
  focus_source()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local messages = {}
  for _, diagnostic in ipairs(vim.diagnostic.get(0, { severity = { min = vim.diagnostic.severity.WARN } })) do
    if diagnostic.lnum <= row and (diagnostic.end_lnum or diagnostic.lnum) >= row then
      table.insert(messages, diagnostic.message)
    end
  end
  if #messages == 0 then
    vim.notify("Aucune erreur ni avertissement sur cette ligne.")
    return
  end
  require("config.clipboard").copy(table.concat(messages, "\n\n"), "Diagnostic")
end

return M
