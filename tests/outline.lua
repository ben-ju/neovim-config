local function check()
  local aerial = require("aerial")
  vim.lsp.enable("clangd", false)
  vim.cmd.enew()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "int first(void) { return 1; }",
    "",
    "int second(void) { return 2; }",
    "",
    "typedef struct Example { int value; } Example;",
    "int global_value = 42;",
  })
  vim.bo.filetype = "c"
  local source = vim.api.nvim_get_current_win()
  local buffer = vim.api.nvim_get_current_buf()
  assert(
    vim.wait(5000, function()
      return aerial.is_open() and aerial.num_symbols(buffer) == 3
    end),
    "Le panneau doit s'ouvrir automatiquement avec les deux fonctions"
  )
  assert(vim.api.nvim_get_current_win() == source)
  local namespace = vim.api.nvim_get_namespaces().FunctionSections
  local marks = vim.api.nvim_buf_get_extmarks(buffer, namespace, 0, -1, { details = true })
  assert(#marks == 2)
  assert(marks[1][4].line_hl_group == "FunctionHeader")
  assert(marks[1][4].virt_lines_above and #marks[1][4].virt_lines == 1)
  assert(vim.api.nvim_buf_line_count(buffer) == 6)
  assert(#vim.b[buffer].function_items == 2)
  vim.cmd.AerialOpen()
  assert(vim.bo.filetype == "aerial")
  local sidebar = vim.api.nvim_get_current_win()
  assert(vim.api.nvim_win_get_position(sidebar)[2] > vim.api.nvim_win_get_position(source)[2])
  assert(vim.wait(1000, function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    return #lines == 3 and lines[1]:find("first") and lines[2]:find("second")
  end))
  assert(vim.fn.maparg("<C-j>", "n") == "<C-W>j")
  assert(vim.fn.maparg("<C-k>", "n") == "<C-W>k")
  vim.cmd("normal! j")
  vim.fn.maparg("<CR>", "n", false, true).callback()
  assert(vim.api.nvim_get_current_win() == source)
  assert(vim.api.nvim_win_get_cursor(source)[1] == 3)
  assert(aerial.is_open())
  vim.api.nvim_win_set_cursor(source, { 1, 0 })
  vim.schedule(function()
    local keys = vim.api.nvim_replace_termcodes("second<CR>", true, false, true)
    vim.api.nvim_feedkeys(keys, "t", false)
  end)
  vim.fn.maparg("<leader>fs", "n", false, true).callback()
  assert(vim.api.nvim_get_current_win() == source)
  assert(vim.api.nvim_win_get_cursor(source)[1] == 3, "La recherche doit sauter à la fonction saisie")
  vim.cmd.enew()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "int third(void) { return 3; }" })
  vim.bo.filetype = "c"
  local next_buffer = vim.api.nvim_get_current_buf()
  assert(
    vim.wait(5000, function()
      local content = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(sidebar), 0, -1, false)
      return aerial.num_symbols(next_buffer) == 1 and content[1]:find("third")
    end),
    "Le panneau doit suivre le fichier actif"
  )
  assert(#vim.b[next_buffer].function_items == 1)
  assert(vim.b[next_buffer].function_items[1].text == "third")
  assert(vim.b[next_buffer].function_items[1].bufnr == next_buffer)
  vim.api.nvim_buf_set_lines(next_buffer, 0, -1, false, { "int renamed(void) { return 4; }" })
  vim.api.nvim_exec_autocmds("TextChanged", { buffer = next_buffer })
  assert(vim.wait(1000, function()
    return vim.b[next_buffer].function_items[1].text == "renamed"
  end))
  vim.api.nvim_buf_set_lines(next_buffer, 0, -1, false, { "int value = 4;" })
  vim.api.nvim_exec_autocmds("TextChanged", { buffer = next_buffer })
  assert(vim.wait(1000, function()
    return #vim.b[next_buffer].function_items == 0
  end))
  assert(#vim.api.nvim_buf_get_extmarks(next_buffer, namespace, 0, -1, {}) == 0)
  vim.cmd.AerialClose()
  assert(not aerial.is_open())
  vim.cmd.buffer(buffer)
  assert(vim.wait(1000, function()
    return aerial.num_symbols(buffer) == 3
  end))
  assert(not aerial.is_open(), "Une fermeture manuelle doit être conservée")
  vim.cmd.AerialOpen()
  assert(vim.bo.filetype == "aerial")
  vim.cmd.AerialClose()
  vim.bo[buffer].modified = false
  vim.bo[next_buffer].modified = false
  print("Outline tests OK : panneau, séparateurs, recherche des fonctions, navigation, suivi du fichier, fermeture.")
end

local ok, err = pcall(check)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
vim.cmd.qa()
