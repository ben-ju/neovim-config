local M = {}
local namespace = vim.api.nvim_create_namespace("FunctionSections")
local function_kinds = { Function = true, Method = true, Constructor = true }

function M.update(buffer, symbols)
  vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  local items = {}
  local function collect(nodes)
    for _, symbol in ipairs(nodes) do
      if function_kinds[symbol.kind] then
        local position = symbol.selection_range or symbol
        table.insert(items, {
          text = symbol.name,
          bufnr = buffer,
          lnum = position.lnum,
          col = position.col + 1,
        })
        vim.api.nvim_buf_set_extmark(buffer, namespace, symbol.lnum - 1, 0, {
          line_hl_group = "FunctionHeader",
          virt_lines = { { { string.rep("─", 80), "FunctionSeparator" } } },
          virt_lines_above = true,
        })
      end
      collect(symbol.children or {})
    end
  end
  collect(symbols)
  vim.b[buffer].function_items = items
  return symbols
end

function M.pick()
  local items = vim.b.function_items or {}
  if #items == 0 then
    vim.notify("Aucune fonction détectée dans ce fichier ; vérifier le parseur ou le serveur de langage.")
    return
  end
  MiniPick.start({ source = { name = "Fonctions du fichier", items = items } })
end

return M
