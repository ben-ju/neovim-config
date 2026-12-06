local tools = require("config.tools")

vim.lsp.inlay_hint.enable(true)

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

local clangd = {
  cmd = { "clangd", "--background-index", "--completion-style=detailed" },
}
if vim.fn.has("win32") == 1 and vim.env.INCLUDE then
  local flags = { "--driver-mode=cl" }
  for _, path in ipairs(vim.split(vim.env.INCLUDE, ";", { trimempty = true })) do
    flags[#flags + 1] = "/I" .. path
  end
  clangd.init_options = { fallbackFlags = flags }
end
vim.lsp.config("clangd", clangd)

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      completeUnimported = true,
      usePlaceholders = true,
      hints = { parameterNames = true, assignVariableTypes = true },
    },
  },
})

vim.lsp.config("pyright", {
  settings = { pyright = { disableOrganizeImports = true } },
  before_init = function(_, config)
    if not config.root_dir then
      return
    end
    local python =
      vim.fs.joinpath(config.root_dir, ".venv", vim.fn.has("win32") == 1 and "Scripts/python.exe" or "bin/python")
    if vim.fn.executable(python) == 1 then
      config.settings.python.pythonPath = python
    end
  end,
})

vim.lsp.config("ruff", {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

vim.lsp.config("intelephense", {
  filetypes = { "php", "blade" },
  root_markers = { "composer.json", ".git" },
  init_options = { licenceKey = vim.env.INTELEPHENSE_LICENSE_KEY },
})

vim.lsp.config("html", { filetypes = { "html", "blade" } })

local js_hints = {
  parameterNames = { enabled = "literals" },
  variableTypes = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
}
vim.lsp.config("vtsls", {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  settings = {
    typescript = { suggest = { completeFunctionCalls = true }, inlayHints = js_hints },
    javascript = { suggest = { completeFunctionCalls = true }, inlayHints = js_hints },
    vtsls = {
      autoUseWorkspaceTsdk = true,
      tsserver = {
        globalPlugins = {
          {
            name = "@vue/typescript-plugin",
            location = vim.fs.joinpath(
              vim.fn.stdpath("data"),
              "minimal",
              "mason",
              "packages",
              "vue-language-server",
              "node_modules",
              "@vue",
              "language-server"
            ),
            languages = { "vue" },
            configNamespace = "typescript",
          },
        },
      },
    },
  },
})

vim.lsp.config("eslint", { settings = { format = false } })
vim.lsp.config("lua_ls", { settings = { Lua = { diagnostics = { globals = { "vim" } } } } })

local local_config = vim.fs.joinpath(vim.fn.stdpath("config"), "local.lua")
if vim.uv.fs_stat(local_config) then
  dofile(local_config)
end

for name, server in pairs(tools.servers) do
  if vim.fn.executable(server[2]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("ConfigLspAttach", { clear = true }),
  callback = function(event)
    local map = function(key, action, desc)
      vim.keymap.set("n", key, action, { buffer = event.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Définition")
    map("gD", vim.lsp.buf.declaration, "Déclaration")
    map("gr", function()
      MiniExtra.pickers.lsp({ scope = "references" })
    end, "Références")
    map("gI", vim.lsp.buf.implementation, "Implémentation")
    map("gy", vim.lsp.buf.type_definition, "Définition du type")
    map("K", vim.lsp.buf.hover, "Documentation")
    map("<leader>cr", vim.lsp.buf.rename, "Renommer")
    map("<leader>ca", vim.lsp.buf.code_action, "Actions de code")
    map("<leader>cs", function()
      MiniExtra.pickers.lsp({ scope = "document_symbol" })
    end, "Symboles du fichier")
    map("<leader>ss", function()
      MiniExtra.pickers.lsp({ scope = "workspace_symbol_live" })
    end, "Symboles du projet")
    map("gK", vim.lsp.buf.signature_help, "Signature")
  end,
})
