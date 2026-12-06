$ErrorActionPreference = "Stop"
$compiler = Get-Command cl.exe -ErrorAction Stop
$build = Join-Path $PSScriptRoot "build"
$source = Join-Path $PSScriptRoot "main.c"
$exe = Join-Path $build "hello.exe"
$object = Join-Path $build "main.obj"
New-Item -ItemType Directory -Path $build -Force | Out-Null

$flags = @("/nologo", "/W4", "/TC", "/std:c17")
foreach ($include in ($env:INCLUDE -split ";" | Where-Object { $_ })) {
    $flags += "/I$include"
}
& $compiler.Source @flags $source "/Fo$object" "/Fe$exe"
if ($LASTEXITCODE -ne 0) {
    throw "La compilation C a echoue."
}

$database = ConvertTo-Json -InputObject @(@{
    directory = $PSScriptRoot
    file = $source
    arguments = @($compiler.Source) + $flags + @("/c", $source)
}) -Depth 4
[IO.File]::WriteAllText((Join-Path $build "compile_commands.json"), $database, [Text.UTF8Encoding]::new($false))
& $exe
if ($LASTEXITCODE -ne 0) {
    throw "Le programme de test a echoue."
}
