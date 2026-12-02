param(
    [string]$Godot = 'C:/Program Files/Godot/Godot_v4.7.2-stable_win64.exe',
    [switch]$CheckFailure,
    [switch]$Export,
    [ValidateSet('E08')][string]$Stage = 'E08'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
Push-Location $projectRoot
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $projectRoot '.tools/test-profile'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    & $Godot --headless --path $projectRoot --import | Write-Output
    if ($LASTEXITCODE -ne 0) { throw 'Importación fallida' }
    if ($CheckFailure) {
        $env:E01_EXPECT_FAILURE = '1'
        & $Godot --headless --path $projectRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit | Write-Output
        $failureExit = $LASTEXITCODE
        Remove-Item Env:E01_EXPECT_FAILURE
        if ($failureExit -ne 1) { throw "Detector inesperado: $failureExit" }
    }
    & $Godot --headless --path $projectRoot -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit | Write-Output
    if ($LASTEXITCODE -ne 0) { throw 'GUT falló' }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        & $Godot --headless --path $projectRoot --export-release 'Windows Desktop' "entregas/Ecos-$Stage.exe" | Write-Output
        if ($LASTEXITCODE -ne 0) { throw 'Exportación fallida' }
        & "./entregas/Ecos-$Stage.exe" --headless -- "--$($Stage.ToLower())-smoke" | Write-Output
        if ($LASTEXITCODE -ne 0) { throw 'Ejecutable fallido' }
    }
} finally {
    Remove-Item Env:E01_EXPECT_FAILURE -ErrorAction SilentlyContinue
    $env:APPDATA = $previousAppData
    Pop-Location
}
