param([string]$Path = "$HOME\source\nvim-c-test\main.c")

$ErrorActionPreference = "Stop"
$target = (Resolve-Path -LiteralPath $Path).Path
. (Join-Path $PSScriptRoot "scripts\developer.ps1")
Remove-Item Env:NVIM_APPNAME -ErrorAction SilentlyContinue

if (Test-Path -LiteralPath $target -PathType Container) {
    Set-Location -LiteralPath $target
} else {
    Set-Location -LiteralPath (Split-Path -Parent $target)
}

& nvim $target
if ($LASTEXITCODE -ne 0) {
    throw "Neovim a quitte avec le code $LASTEXITCODE."
}
