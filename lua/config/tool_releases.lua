local M = {}

-- Mason fournit les recettes par plateforme ; l'éditeur du paquet fournit la version.
local feeds = {
  github = { "https://api.github.com/repos/%s/releases/latest", "tag_name" },
  npm = { "https://registry.npmjs.org/%s/latest", "version" },
  pypi = { "https://pypi.org/pypi/%s/json", "version" },
  golang = { "https://proxy.golang.org/%s/@latest", "Version" },
}

function M.plan(names)
  local registry = require("mason-registry")
  local pending, packages, targets = {}, {}, {}
  for _, name in ipairs(names) do
    local pkg = registry.get_package(name)
    local kind, project = pkg.spec.source.id:match("^pkg:([^/]+)/([^@]+)@")
    local feed = assert(feeds[kind], "Source de version inconnue : " .. pkg.spec.source.id)
    local url = feed[1]:format(project)
    if not pending[url] then
      pending[url] = vim.system({ "curl", "-fsSL", "--max-time", "25", "--retry", "1", url }, { text = true })
    end
    packages[#packages + 1] = { pkg = pkg, url = url, field = feed[2] }
  end
  for _, item in ipairs(packages) do
    local result = pending[item.url]:wait()
    assert(result.code == 0, item.url .. " : " .. result.stderr)
    local data = vim.json.decode(result.stdout)
    local version = (data.info or data)[item.field]
    assert(not data.prerelease and not data.draft and type(version) == "string"
      and version:match("^v?%d+%.%d+%.%d+$"), "Version stable non reconnue : " .. item.url)
    if item.pkg:get_installed_version() ~= version then
      targets[#targets + 1] = item.pkg.name .. "@" .. version
    end
  end
  return targets
end

function M.install(names)
  local refreshed
  require("mason-registry").update(function(ok) refreshed = ok end)
  assert(vim.wait(120000, function() return refreshed ~= nil end) and refreshed,
    "Impossible de mettre à jour le registre Mason")
  local targets = M.plan(names)
  if #targets == 0 then
    vim.notify("Les outils sont à jour.")
  else
    vim.cmd("MasonInstall " .. table.concat(targets, " "))
  end
end

return M
