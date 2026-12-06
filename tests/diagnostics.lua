local function check()
  vim.lsp.enable("clangd", false)
  vim.cmd.enew()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "int example(void) {",
    "  int first = 1;",
    "  int second = 2;",
    "  int third = 3;",
    "  return first + second + third;",
    "}",
  })
  vim.bo.filetype = "c"
  local buffer = vim.api.nvim_get_current_buf()
  local source = vim.api.nvim_get_current_win()
  local aerial = require("aerial")
  assert(vim.wait(5000, aerial.is_open))
  vim.cmd.AerialOpen()
  local sidebar = vim.api.nvim_get_current_win()
  assert(vim.wait(1000, function()
    return vim.api.nvim_win_get_width(sidebar) >= 14
  end))
  local function header()
    return vim.api.nvim_eval_statusline(vim.wo[sidebar].winbar, {
      winid = sidebar,
      use_winbar = true,
      maxwidth = vim.api.nvim_win_get_width(sidebar),
    }).str
  end
  assert(header():find("E: 0") and header():find("W: 0"), header())

  local namespace = vim.api.nvim_create_namespace("DiagnosticTests")
  local severity = vim.diagnostic.severity
  vim.diagnostic.set(namespace, buffer, {
    { lnum = 1, col = 2, severity = severity.ERROR, message = "First error" },
    { lnum = 2, col = 2, severity = severity.WARN, message = "Current warning" },
    { lnum = 3, col = 2, severity = severity.INFO, message = "Information" },
    { lnum = 4, col = 2, severity = severity.ERROR, message = "Last error" },
  })
  local other = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_lines(other, 0, -1, false, { "int other(void) { return 0; }" })
  vim.bo[other].filetype = "c"
  vim.diagnostic.set(namespace, other, {
    { lnum = 0, col = 0, severity = severity.WARN, message = "Other file warning" },
  })
  assert(header():find("E: 2") and header():find("W: 1"))

  vim.api.nvim_win_set_cursor(source, { 1, 0 })
  vim.fn.maparg("]d", "n", false, true).callback()
  assert(vim.api.nvim_get_current_win() == source)
  assert(vim.api.nvim_get_current_buf() == buffer)
  assert(vim.api.nvim_win_get_cursor(source)[1] == 2)
  vim.fn.maparg("]d", "n", false, true).callback()
  assert(vim.api.nvim_win_get_cursor(source)[1] == 3)
  vim.fn.maparg("]d", "n", false, true).callback()
  assert(vim.api.nvim_win_get_cursor(source)[1] == 5)
  vim.fn.maparg("]d", "n", false, true).callback()
  assert(vim.api.nvim_win_get_cursor(source)[1] == 2)
  vim.fn.maparg("[d", "n", false, true).callback()
  assert(vim.api.nvim_win_get_cursor(source)[1] == 5)
  local keys = vim.api.nvim_replace_termcodes("3]d", true, false, true)
  vim.api.nvim_feedkeys(keys, "xt", false)
  assert(vim.api.nvim_win_get_cursor(source)[1] == 5)

  vim.cmd.AerialOpen()
  local items
  vim.schedule(function()
    vim.wait(1000, function()
      items = MiniPick.get_picker_items()
      return items ~= nil
    end)
    local query = vim.api.nvim_replace_termcodes("Current warning<CR>", true, false, true)
    vim.api.nvim_feedkeys(query, "t", false)
  end)
  vim.fn.maparg("<leader>se", "n", false, true).callback()
  assert(#items == 3)
  for _, item in ipairs(items) do
    assert(item.bufnr == buffer and item.severity <= severity.WARN)
  end
  assert(vim.api.nvim_get_current_win() == source)
  assert(vim.api.nvim_win_get_cursor(source)[1] == 3)

  vim.cmd.buffer(other)
  assert(vim.wait(1000, function()
    return header():find("E: 0") and header():find("W: 1")
  end))
  vim.cmd.buffer(buffer)
  assert(vim.wait(1000, function()
    return header():find("E: 2") and header():find("W: 1")
  end))
  vim.diagnostic.reset(namespace, buffer)
  assert(header():find("E: 0") and header():find("W: 0"))
  vim.diagnostic.reset(namespace, other)
  vim.cmd.AerialClose()
  vim.bo[buffer].modified = false
  vim.bo[other].modified = false
  print("Diagnostic tests OK : compteurs, filtre du fichier, recherche, sauts, changement de fichier, remise à zéro.")
end

local ok, err = pcall(check)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
vim.cmd.qa()
