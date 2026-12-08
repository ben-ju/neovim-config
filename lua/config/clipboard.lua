local M = {}

function M.copy(text, label)
  vim.fn.setreg('"', text, "v")
  if vim.fn.has("clipboard") == 1 then
    vim.fn.setreg("+", text, "v")
    vim.notify(label .. " copié dans le presse-papiers.")
  else
    vim.notify(label .. " copié dans le registre Vim ; presse-papiers système indisponible.")
  end
end

function M.path()
  local buffer = vim.b.source_buffer or 0
  local path = vim.api.nvim_buf_get_name(buffer)
  if path == "" or vim.bo[buffer].buftype ~= "" then
    vim.notify("Aucun chemin de fichier à copier.")
    return
  end
  M.copy(path, "Chemin complet")
end

return M
