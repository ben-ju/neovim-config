local root = vim.fs.joinpath(vim.fn.stdpath("data"), "minimal", "lazy")
local lazypath = vim.fs.joinpath(root, "lazy.nvim")
if not vim.uv.fs_stat(lazypath) then
  local result = vim
    .system({
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    }, { text = true })
    :wait()
  if result.code ~= 0 then
    error(result.stderr)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        custom_highlights = function(colors)
          return {
            ["@type.return"] = { fg = colors.yellow, style = { "bold" } },
            FunctionHeader = { bg = colors.surface0, style = { "bold" } },
            FunctionSeparator = { fg = colors.overlay1 },
          }
        end,
      })
      vim.cmd.colorscheme("catppuccin-latte")
    end,
  },
  {
    "nvim-mini/mini.nvim",
    config = function()
      require("mini.pick").setup()
      require("mini.extra").setup()
      require("mini.bufremove").setup()
      require("mini.icons").setup()
      require("mini.jump2d").setup({ mappings = { start_jumping = "" } })
      require("mini.files").setup({
        options = { permanent_delete = false },
        windows = { max_number = 2, preview = false },
      })
      require("mini.statusline").setup({ use_icons = true })
      require("mini.pairs").setup()
    end,
  },
  {
    "folke/which-key.nvim",
    opts = {
      preset = "classic",
      delay = 250,
      spec = {
        { "<leader>b", group = "Buffers" },
        { "<leader>c", group = "Code" },
        { "<leader>f", group = "Recherche" },
        { "<leader>g", group = "Git" },
        { "<leader>s", group = "Symboles et diagnostics" },
        { "<leader>u", group = "Réglages" },
        { "<leader>w", group = "Fenêtres" },
      },
    },
  },
  {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "super-tab",
        ["<Tab>"] = { "snippet_forward", "select_and_accept", "fallback" },
        ["<C-y>"] = { "select_and_accept", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        trigger = { show_in_snippet = false },
        list = { selection = { preselect = true, auto_insert = false } },
        menu = {
          auto_show = true,
          draw = {
            columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
            components = {
              label_description = {
                text = function(ctx)
                  if ctx.label_description ~= "" then
                    return ctx.label_description
                  end
                  return type(ctx.item.detail) == "string" and ctx.item.detail:match("[^\r\n]+") or ""
                end,
              },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 100,
          window = { max_width = 88, max_height = 22 },
        },
        ghost_text = { enabled = false },
      },
      signature = { enabled = true, window = { show_documentation = true, max_height = 16 } },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          snippets = {
            opts = {
              extended_filetypes = {
                c = { "cdoc" },
                cpp = { "cppdoc" },
                lua = { "luadoc" },
                python = { "pydoc" },
                php = { "phpdoc" },
                blade = { "php", "phpdoc" },
                twig = { "html" },
                javascript = { "jsdoc" },
                javascriptreact = { "jsdoc" },
                typescript = { "javascript", "tsdoc" },
                typescriptreact = { "javascript", "tsdoc" },
                vue = { "html", "css", "typescript", "jsdoc", "tsdoc" },
              },
            },
          },
        },
      },
      fuzzy = { implementation = "prefer_rust" },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = {
      install_root_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "minimal", "mason"),
      ui = { border = "single" },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      vim.api.nvim_create_user_command("ToolsInstall", function(args)
        local names = #args.fargs > 0 and args.fargs or require("config.tools").packages
        local ok, err = pcall(require("config.tool_releases").install, names)
        if not ok then
          vim.api.nvim_err_writeln(tostring(err))
          if #vim.api.nvim_list_uis() == 0 then
            vim.cmd("cquit 1")
          end
        end
      end, { nargs = "*", desc = "Installer ou mettre à jour les outils de développement" })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "mason.nvim", "blink.cmp" },
    config = function()
      require("config.lsp")
    end,
  },
  {
    "stevearc/conform.nvim",
    config = function()
      require("config.format")
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("config.treesitter")
    end,
  },
  {
    "stevearc/aerial.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      lazy_load = false,
      attach_mode = "global",
      close_automatic_events = { "unsupported" },
      open_automatic = function()
        return not require("aerial").was_closed()
      end,
      layout = {
        default_direction = "right",
        placement = "edge",
        min_width = 24,
        max_width = { 40, 0.3 },
        win_opts = { winbar = "%{%v:lua.require('config.diagnostics').summary()%}" },
      },
      filter_kind = { "Class", "Constructor", "Function", "Interface", "Method", "Struct" },
      post_add_all_symbols = function(buffer, symbols)
        return require("config.functions").update(buffer, symbols)
      end,
      keymaps = { ["<C-j>"] = false, ["<C-k>"] = false },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "-" },
        changedelete = { text = "~" },
      },
      current_line_blame = false,
    },
  },
}, {
  root = root,
  defaults = { lazy = false },
  checker = { enabled = false },
  change_detection = { enabled = false },
  ui = { border = "single" },
})
