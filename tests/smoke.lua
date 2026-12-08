local function check()
  assert(vim.fn.has("nvim-0.12") == 1)
  assert(vim.g.colors_name == "catppuccin-latte" and vim.o.background == "light")
  assert(vim.o.showtabline == 0)
  assert(vim.o.laststatus == 3)
  assert(vim.wo.wrap and vim.wo.linebreak and vim.wo.breakindent)
  assert(vim.diagnostic.config().virtual_text == false)
  assert(vim.diagnostic.config().virtual_lines == false)
  assert(vim.fn.exists(":Format") == 2)
  assert(vim.fn.exists(":FormatToggle") == 2)
  assert(vim.fn.exists(":ToolsInstall") == 2)
  assert(vim.fn.exists(":ParsersInstall") == 2)
  assert(vim.fn.exists(":AerialToggle") == 2)
  assert(vim.fn.exists(":AerialOpen") == 2)
  assert(vim.fn.exists(":DBUI") == 0)

  local plugins = require("lazy.core.config").plugins
  assert(plugins["which-key.nvim"])
  assert(plugins["aerial.nvim"])
  for _, name in ipairs({ "vim-dadbod", "noice.nvim", "nvim-dap", "bufferline.nvim" }) do
    assert(plugins[name] == nil, name)
  end
  assert(not require("lazy.core.config").options.checker.enabled)
  assert(not require("lazy.core.config").options.change_detection.enabled)

  local completion = require("blink.cmp.config")
  assert(completion.keymap.preset == "super-tab")
  assert(completion.completion.menu.auto_show({}) == true)
  assert(completion.completion.documentation.auto_show == true)
  assert(completion.signature.enabled == true)
  assert(not completion.completion.ghost_text.enabled({}))
  assert(completion.completion.trigger.show_in_snippet == false)
  assert(vim.deep_equal(completion.keymap["<Tab>"], { "snippet_forward", "select_and_accept", "fallback" }))
  assert(vim.deep_equal(completion.keymap["<C-y>"], { "select_and_accept", "fallback" }))
  assert(vim.deep_equal(completion.sources.default, { "lsp", "path", "snippets", "buffer" }))

  for _, key in ipairs({
    "<leader>?",
    "<leader>e",
    "<leader>j",
    "<leader>ff",
    "<leader>fg",
    "<leader>fb",
    "<leader>fh",
    "<leader>fr",
    "<leader>fp",
    "<leader>fs",
    "<leader>f/",
    "<leader>bd",
    "<leader>wv",
    "<leader>ws",
    "<leader>wd",
    "<leader>wo",
    "<leader>w=",
    "<leader>cf",
    "<leader>uf",
    "<leader>uh",
    "<leader>cd",
    "<leader>cy",
    "<leader>sd",
    "<leader>se",
    "<leader>so",
    "<leader>sf",
    "<leader>cm",
    "<leader>gp",
    "[h",
    "]h",
    "[d",
    "]d",
  }) do
    local mapping = vim.fn.maparg(key, "n", false, true)
    assert(mapping.desc and mapping.desc ~= "", key)
  end
  for key, direction in pairs({ h = "h", j = "j", k = "k", l = "l" }) do
    assert(vim.fn.maparg("<C-" .. key .. ">", "n") == "<C-W>" .. direction, key)
  end

  local registry =
    require("blink.cmp.sources.snippets.default.registry").new(completion.sources.providers.snippets.opts)
  for _, filetype in ipairs({
    "c",
    "cpp",
    "go",
    "python",
    "php",
    "blade",
    "twig",
    "vue",
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "html",
    "css",
    "lua",
  }) do
    assert(#registry:get_snippets_for_ft(filetype) > 0, filetype)
  end
  for filetype, inherited in pairs(completion.sources.providers.snippets.opts.extended_filetypes) do
    assert(#registry:get_extended_snippets(filetype) > 0, filetype)
    for _, parent in ipairs(inherited) do
      assert(#registry:get_snippets_for_ft(parent) > 0, filetype .. " -> " .. parent)
    end
  end
  local parser = require("blink.cmp.sources.snippets.utils")
  for _, filetype in ipairs({ "c", "python", "php", "blade", "twig", "vue", "typescriptreact" }) do
    local snippets = registry:get_snippets_for_ft(filetype)
    local valid = 0
    for _, snippet in ipairs(snippets) do
      local body = type(snippet.body) == "string" and snippet.body or table.concat(snippet.body, "\n")
      if parser.safe_parse(body) then
        valid = valid + 1
      end
    end
    assert(valid > 0, filetype)
  end

  vim.cmd.enew()
  vim.api.nvim_exec_autocmds("LspAttach", { group = "ConfigLspAttach", buffer = 0 })
  for _, key in ipairs({
    "gd",
    "gD",
    "gr",
    "gI",
    "gy",
    "K",
    "gK",
    "<leader>cr",
    "<leader>ca",
    "<leader>cs",
    "<leader>ss",
  }) do
    assert(vim.fn.maparg(key, "n", false, true).buffer == 1, key)
  end
  assert(vim.fn.maparg("<C-k>", "n") == "<C-W>k")
  assert(vim.fn.maparg("<C-k>", "i", false, true).buffer ~= 1)

  local removed = vim.api.nvim_get_current_buf()
  vim.cmd.vsplit()
  local windows = #vim.api.nvim_list_wins()
  vim.fn.maparg("<leader>bd", "n", false, true).callback()
  assert(#vim.api.nvim_list_wins() == windows)
  assert(not vim.bo[removed].buflisted)
  vim.cmd.only()

  local blink = require("blink.cmp")
  completion.snippets.expand("${1:first} ${2:second}$0")
  assert(blink.snippet_active({ direction = 1 }))
  local first = vim.api.nvim_win_get_cursor(0)
  assert(blink.snippet_forward())
  assert(vim.wait(1000, function()
    return vim.api.nvim_win_get_cursor(0)[2] > first[2]
  end))
  assert(blink.snippet_backward())
  assert(vim.wait(1000, function()
    return vim.deep_equal(vim.api.nvim_win_get_cursor(0), first)
  end))
  vim.snippet.stop()
  vim.cmd.stopinsert()
  vim.bo.modified = false

  assert(vim.filetype.match({ filename = "resources/views/index.blade.php" }) == "blade")
  assert(vim.filetype.match({ filename = "templates/index.html.twig" }) == "twig")
  assert(vim.filetype.match({ filename = "src/App.tsx" }) == "typescriptreact")
  assert(vim.filetype.match({ filename = "src/App.vue" }) == "vue")

  local tools = require("config.tools")
  local packages = {}
  for _, package in ipairs(tools.packages) do
    assert(not packages[package], package)
    packages[package] = true
  end
  for name, server in pairs(tools.servers) do
    assert(packages[server[1]], name)
    assert(vim.lsp.config[name], name)
  end
  assert(vim.lsp.config.intelephense.root_markers[1] == "composer.json")
  assert(vim.tbl_contains(vim.lsp.config.vtsls.filetypes, "vue"))
  local vue_plugin = vim.lsp.config.vtsls.settings.vtsls.tsserver.globalPlugins[1]
  assert(vue_plugin.name == "@vue/typescript-plugin")
  assert(vue_plugin.location:find("vue%-language%-server"))

  local format = require("conform")
  assert(format.formatters_by_ft.python[1] == "ruff_format")
  assert(format.formatters_by_ft.go[1] == "goimports")
  assert(format.formatters_by_ft.vue[1] == "prettier")
  vim.cmd.FormatToggle()
  assert(vim.b.disable_autoformat == true)
  vim.cmd.FormatToggle()
  assert(vim.b.disable_autoformat == false)

  vim.v.errmsg = ""
  local filetypes = { "c", "cpp", "go", "python", "php", "blade", "twig", "vue", "javascript", "typescriptreact" }
  for _, filetype in ipairs(filetypes) do
    vim.cmd.enew()
    vim.bo.filetype = filetype
    assert(vim.v.errmsg == "", vim.v.errmsg)
  end

  print("Smoke tests OK : thème, raccourcis, fenêtres, complétion, snippets, langages, formatage.")
end

local ok, err = pcall(check)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
vim.cmd.qa()
