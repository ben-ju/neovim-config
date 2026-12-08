local function check()
  vim.opt.clipboard = ""
  local copied = {}
  vim.g.clipboard = {
    name = "Test clipboard",
    copy = {
      ["+"] = function(lines)
        copied = lines
      end,
      ["*"] = function() end,
    },
    paste = {
      ["+"] = function()
        return { copied, "v" }
      end,
      ["*"] = function()
        return { {}, "v" }
      end,
    },
  }
  vim.o.columns = 50
  vim.cmd.enew()
  local buffer = vim.api.nvim_get_current_buf()
  local source = vim.api.nvim_get_current_win()
  local path = vim.fn.tempname() .. " example.c"
  vim.api.nvim_buf_set_name(buffer, path)
  vim.api.nvim_buf_set_lines(buffer, 0, -1, false, {
    "int example(void) {",
    "  " .. string.rep("long_identifier_", 12) .. ";",
    "  return 0;",
    "}",
  })
  local message = "Long diagnostic: "
    .. string.rep("a very long explanation ", 12)
    .. "\nSecond line: café 東京 DONE"
  local warning = "Another warning on the same line"
  local namespace = vim.api.nvim_create_namespace("MessageTests")
  vim.diagnostic.set(namespace, buffer, {
    { lnum = 1, col = 150, severity = vim.diagnostic.severity.ERROR, message = message },
    { lnum = 1, col = 5, severity = vim.diagnostic.severity.WARN, message = warning },
    { lnum = 1, col = 2, severity = vim.diagnostic.severity.HINT, message = "Hidden hint" },
  })
  local render_namespace = vim.api.nvim_get_namespaces().DiagnosticMessages
  local function rendered()
    local chunks = {}
    local width = vim.api.nvim_win_get_width(source)
    for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buffer, render_namespace, 0, -1, { details = true })) do
      for _, line in ipairs(mark[4].virt_lines or {}) do
        local text = ""
        for _, chunk in ipairs(line) do
          table.insert(chunks, chunk[1])
          text = text .. chunk[1]
        end
        assert(vim.api.nvim_strwidth(text) <= width, "Le diagnostic ne doit pas déborder de la fenêtre")
      end
    end
    return table.concat(chunks)
  end
  assert(
    vim.wait(1000, function()
      local text = rendered()
      return text:find("Long diagnostic", 1, true) and text:find("DONE", 1, true)
    end),
    "Le message complet doit être affiché même sur une longue ligne"
  )
  vim.api.nvim_win_set_cursor(source, { 2, 0 })
  vim.api.nvim_exec_autocmds("CursorMoved", { buffer = buffer })
  assert(
    vim.wait(1000, function()
      return rendered():find("DONE", 1, true)
    end),
    "Le message doit rester affiché sur la ligne du curseur"
  )
  assert(not rendered():find("Hidden hint", 1, true))
  vim.o.columns = 35
  vim.api.nvim_exec_autocmds("VimResized", {})
  assert(
    vim.wait(1000, function()
      return rendered():find("DONE", 1, true)
    end),
    "Le message doit rester complet après réduction de la fenêtre"
  )

  vim.fn.maparg("<leader>cy", "n", false, true).callback()
  local expected = message .. "\n\n" .. warning
  assert(vim.fn.getreg('"') == expected)
  assert(table.concat(copied, "\n") == expected)
  local float_buffer, float_window = vim.fn.maparg("<leader>cd", "n", false, true).callback()
  assert(vim.wo[float_window].wrap)
  assert(table.concat(vim.api.nvim_buf_get_lines(float_buffer, 0, -1, false), "\n"):find("DONE", 1, true))
  vim.fn.maparg("<leader>cd", "n", false, true).callback()
  assert(vim.api.nvim_get_current_win() == float_window)
  vim.cmd.close()
  vim.api.nvim_win_set_cursor(source, { 1, 0 })
  vim.fn.maparg("<leader>cy", "n", false, true).callback()
  assert(vim.fn.getreg('"') == expected)

  vim.fn.maparg("<leader>fp", "n", false, true).callback()
  assert(vim.fn.getreg('"') == path and table.concat(copied, "\n") == path)
  local sidebar = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(sidebar)
  vim.b.source_buffer = buffer
  vim.fn.maparg("<leader>fp", "n", false, true).callback()
  assert(table.concat(copied, "\n") == path)
  vim.b.source_buffer = nil
  vim.fn.maparg("<leader>fp", "n", false, true).callback()
  assert(table.concat(copied, "\n") == path)
  vim.diagnostic.reset(namespace, buffer)
  vim.bo[buffer].modified = false
  print("Message tests OK : messages complets, fenêtre étroite, curseur, détails, copie et chemin absolu.")
end

local ok, err = pcall(check)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
vim.cmd.qa()
