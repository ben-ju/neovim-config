local function check()
  local bufnr = vim.api.nvim_get_current_buf()
  local original = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  assert(vim.bo.filetype == "c", "Ouvrir main.c avant de lancer ce test.")
  assert(
    vim.wait(30000, function()
      local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })
      return clients[1] and clients[1].initialized
    end, 50),
    "clangd ne demarre pas."
  )
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })[1]
  local row, column
  for index, line in ipairs(original) do
    local start = line:find("GetCurrentProcessId", 1, true)
    if start then
      row, column = index - 1, start - 1
      break
    end
  end
  assert(row, "Appel WinAPI absent de l'exemple.")
  local params = {
    textDocument = { uri = vim.uri_from_bufnr(bufnr) },
    position = { line = row, character = column + 3 },
  }
  local hover = client:request_sync("textDocument/hover", params, 30000, bufnr)
  assert(hover and hover.result and hover.result.contents, "Documentation WinAPI indisponible.")
  params.position.character = column + #"GetCurrentProcessId("
  local signature = client:request_sync("textDocument/signatureHelp", params, 10000, bufnr)
  assert(signature and signature.result and #signature.result.signatures > 0, "Signature WinAPI indisponible.")

  vim.api.nvim_buf_set_lines(bufnr, row, row + 1, false, { "  GetCurrentPro" })
  params.position.character = #"  GetCurrentPro"
  local completion
  assert(
    vim.wait(20000, function()
      completion = client:request_sync("textDocument/completion", params, 5000, bufnr)
      return completion
        and completion.result
        and vim.iter(completion.result.items or completion.result):any(function(item)
          return item.label:find("GetCurrentProcessId", 1, true) ~= nil
        end)
    end, 100),
    "GetCurrentProcessId absent des suggestions : " .. vim.inspect(completion)
  )
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, original)
  vim.bo.modified = false
  assert(require("conform").get_formatter_info("clang_format", bufnr).available, "clang-format absent.")

  local temporary = vim.fn.tempname() .. ".c"
  local unformatted = { "int main(void){return 0;}" }
  vim.fn.writefile(unformatted, temporary)
  vim.cmd.edit(temporary)
  vim.cmd.write()
  assert(not vim.deep_equal(vim.fn.readfile(temporary), unformatted), "Formatage a la sauvegarde absent.")
  vim.cmd.FormatToggle()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, unformatted)
  vim.cmd.write()
  assert(vim.deep_equal(vim.fn.readfile(temporary), unformatted), "FormatToggle ne fonctionne pas.")
  vim.cmd.Format()
  assert(not vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), unformatted), "Formatage manuel absent.")
  vim.bo.modified = false
  print("C/WinAPI OK : clangd, SDK Windows, completion, documentation, signature et formatage.")
end

local ok, err = pcall(check)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
vim.cmd.qa()
