require("conform").setup({
  default_format_opts = { lsp_format = "fallback", timeout_ms = 2000 },
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    return { lsp_format = "fallback", timeout_ms = 2000 }
  end,
  formatters_by_ft = {
    c = { "clang_format" },
    cpp = { "clang_format" },
    go = { "goimports", "gofmt" },
    python = { "ruff_format" },
    lua = { "stylua" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    vue = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    scss = { "prettier" },
    less = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
    yaml = { "prettier" },
    markdown = { "prettier" },
    blade = { "blade-formatter" },
    php = function(bufnr)
      if vim.fn.executable("php") == 1 then
        for _, name in ipairs({ "pint", "php_cs_fixer" }) do
          if require("conform").get_formatter_info(name, bufnr).available then
            return { name }
          end
        end
      end
      return {}
    end,
    twig = function()
      return vim.fn.executable("php") == 1 and { "twig-cs-fixer" } or {}
    end,
  },
})

vim.api.nvim_create_user_command("Format", function()
  require("conform").format()
end, { desc = "Formater le fichier" })

vim.api.nvim_create_user_command("FormatToggle", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify("Formatage automatique : " .. (vim.b.disable_autoformat and "désactivé" or "activé"))
end, { desc = "Activer ou désactiver le formatage à la sauvegarde" })
