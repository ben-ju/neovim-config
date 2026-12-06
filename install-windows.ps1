$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $HOME

foreach ($command in @("nvim", "git", "python")) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Commande requise absente : $command"
    }
}
& nvim --clean --headless "+lua if vim.fn.has('nvim-0.12') == 0 then vim.cmd.cquit() end" +qa
if ($LASTEXITCODE -ne 0) {
    throw "Installer Neovim stable 0.12 ou plus recent."
}
. (Join-Path $PSScriptRoot "scripts\developer.ps1")
Remove-Item Env:NVIM_APPNAME -ErrorAction SilentlyContinue

$destination = Join-Path $env:LOCALAPPDATA "nvim"
if ([IO.Path]::GetFullPath($PSScriptRoot).TrimEnd("\") -ne [IO.Path]::GetFullPath($destination).TrimEnd("\")) {
    if (Test-Path -LiteralPath $destination) {
        $backup = "$destination-backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Move-Item -LiteralPath $destination -Destination $backup
        Write-Host "Ancienne configuration : $backup"
    }
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Get-ChildItem -LiteralPath $PSScriptRoot -Force |
        Where-Object { $_.Name -notin @(".git", "local.lua") } |
        Copy-Item -Destination $destination -Recurse -Force
}

& nvim --headless "+Lazy! restore" +qa
if ($LASTEXITCODE -ne 0) { throw "Installation des plugins impossible." }
& nvim --headless "+ToolsInstall clangd clang-format tree-sitter-cli" +qa
if ($LASTEXITCODE -ne 0) { throw "Installation des outils C impossible." }
& nvim --headless "+lua require('nvim-treesitter').install({'c','cpp','lua','luadoc','markdown','markdown_inline'},{max_jobs=2}):wait(300000)" +qa
if ($LASTEXITCODE -ne 0) { throw "Installation des parseurs impossible." }

$project = Join-Path $HOME "source\nvim-c-test"
if (-not (Test-Path -LiteralPath $project)) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $project) -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $destination "examples\c-winapi") -Destination $project -Recurse
}
& (Join-Path $project "build.ps1")
& nvim --headless (Join-Path $project "main.c") "+lua dofile([[$destination/tests/c.lua]])"
if ($LASTEXITCODE -ne 0) { throw "La verification de l'assistance C/WinAPI a echoue." }
Write-Host "Projet pret : $project"
Write-Host "Double-cliquer sur $project\edit.cmd pour ouvrir Neovim."
