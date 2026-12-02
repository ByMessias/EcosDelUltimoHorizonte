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
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/E09_E10_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/E09_E10_tests.log'
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','2000','-s','tools/capture_final.gd') 'docs/evidencias/E09_E10_render.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-E09-E10.exe') 'docs/evidencias/E09_E10_export.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E09-E10.exe') @('--headless','--quit-after','900','--','--final-smoke') 'docs/evidencias/E09_E10_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E09-E10.exe') @('--headless','--quit-after','60','--','--final-review') 'docs/evidencias/E09_E10_review_exportado.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-E09-E10.exe') @('--headless','--quit-after','60','--','--ending-review') 'docs/evidencias/E09_E10_ending_exportado.log'
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
