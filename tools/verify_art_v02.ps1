param([switch]$Export, [switch]$Render)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$godotExe = (Get-Content -LiteralPath (Join-Path $projectRoot 'tool_versions.json') -Raw | ConvertFrom-Json).godot_executable
$previousAppData = $env:APPDATA
function Run-Checked([string]$Program, [string[]]$Arguments, [string]$Log) {
    & $Program @Arguments 2>&1 | Tee-Object -FilePath $Log | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falló $Program. Ver $Log" }
    if (Select-String -LiteralPath $Log -Pattern 'SCRIPT ERROR:|^ERROR:' -Quiet) { throw "Godot informó errores. Ver $Log" }
    Write-Output "OK: $Log"
}
Push-Location $projectRoot
try {
    $env:APPDATA = Join-Path $projectRoot '.tools/test-profile'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/ARTE_V02_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/ARTE_V02_tests.log'
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','900','-s','tools/capture_team_art.gd') 'docs/evidencias/ARTE_V02_render.log'
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','300','scenes/art_review/galeria_equipo.tscn','--','--gallery-capture') 'docs/evidencias/ARTE_V02_galeria.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-ARTE-V02.exe') 'docs/evidencias/ARTE_V02_export.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-ARTE-V02.exe') @('--headless','--quit-after','900','--','--e06-smoke') 'docs/evidencias/ARTE_V02_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-ARTE-V02.exe') @('--headless','--quit-after','30','--','--art-gallery') 'docs/evidencias/ARTE_V02_galeria_exportada.log'
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
