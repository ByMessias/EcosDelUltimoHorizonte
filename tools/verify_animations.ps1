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
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/ANIM_V01_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/ANIM_V01_tests.log'
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--fixed-fps','60','--quit-after','6000','-s','tools/capture_animations.gd') 'docs/evidencias/ANIM_V01_render.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-Animaciones.exe') 'docs/evidencias/ANIM_V01_export.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Animaciones.exe') @('--headless','--quit-after','900','--','--e08-smoke') 'docs/evidencias/ANIM_V01_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Animaciones.exe') @('--headless','--fixed-fps','60','--quit-after','2800','--','--animation-review') 'docs/evidencias/ANIM_V01_visor_exportado.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Animaciones.exe') @('--headless','--quit-after','30','--','--e08-review') 'docs/evidencias/ANIM_V01_juego_exportado.log'
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
