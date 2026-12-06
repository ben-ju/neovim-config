local parsers = {
  "bash",
  "blade",
  "c",
  "cpp",
  "css",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "html",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "php",
  "php_only",
  "phpdoc",
  "python",
  "regex",
  "scss",
  "tsx",
  "twig",
  "typescript",
  "vue",
  "yaml",
}

require("nvim-treesitter").setup({
  install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "minimal", "site"),
})

vim.api.nvim_create_user_command("ParsersInstall", function()
  local task = require("nvim-treesitter").install(parsers, { max_jobs = 4 })
  if #vim.api.nvim_list_uis() == 0 then
    task:wait(300000)
  end
end, { desc = "Installer les parseurs des langages utilisés" })

vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(event.buf, lang)
    end
  end,
})
