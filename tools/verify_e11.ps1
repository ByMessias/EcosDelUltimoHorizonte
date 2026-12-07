param([switch]$Export, [switch]$Render)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$godotExe = (Get-Content -LiteralPath (Join-Path $projectRoot 'tool_versions.json') -Raw | ConvertFrom-Json).godot_executable
$previousAppData = $env:APPDATA
function Run-Checked([string]$Program, [string[]]$Arguments, [string]$Log) {
    & $Program @Arguments 2>&1 | Tee-Object -FilePath $Log | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falló $Program. Ver $Log" }
    if (Select-String -LiteralPath $Log -Pattern 'SCRIPT ERROR:|^ERROR:|GUT ERROR' -Quiet) { throw "Godot informó errores. Ver $Log" }
    Write-Output "OK: $Log"
}
Push-Location $projectRoot
try {
    $env:APPDATA = Join-Path $projectRoot '.tools/test-profile'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/E11_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/E11_tests.log'
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','1200','-s','tools/capture_e11.gd') 'docs/evidencias/E11_render.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-E11.exe') 'docs/evidencias/E11_export.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E11.exe') @('--headless','--quit-after','900','--','--menu-smoke') 'docs/evidencias/E11_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E11.exe') @('--headless','--quit-after','900','--','--e11-smoke') 'docs/evidencias/E11_campaign_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E11.exe') @('--headless','--quit-after','900','--','--final-smoke') 'docs/evidencias/E11_finales.log'
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
