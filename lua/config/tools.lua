local tools = {
  servers = {
    clangd = { "clangd", "clangd" },
    gopls = { "gopls", "gopls" },
    pyright = { "pyright", "pyright-langserver" },
    ruff = { "ruff", "ruff" },
    intelephense = { "intelephense", "intelephense" },
    vtsls = { "vtsls", "vtsls" },
    vue_ls = { "vue-language-server", "vue-language-server" },
    html = { "html-lsp", "vscode-html-language-server" },
    cssls = { "css-lsp", "vscode-css-language-server" },
    jsonls = { "json-lsp", "vscode-json-language-server" },
    yamlls = { "yaml-language-server", "yaml-language-server" },
    eslint = { "eslint-lsp", "vscode-eslint-language-server" },
    tailwindcss = { "tailwindcss-language-server", "tailwindcss-language-server" },
    twiggy_language_server = { "twiggy-language-server", "twiggy-language-server" },
    lua_ls = { "lua-language-server", "lua-language-server" },
  },
  packages = {
    "clang-format",
    "goimports",
    "prettier",
    "blade-formatter",
    "stylua",
    "tree-sitter-cli",
  },
}

for _, server in pairs(tools.servers) do
  tools.packages[#tools.packages + 1] = server[1]
end
table.sort(tools.packages)

return tools
