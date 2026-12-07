param([switch]$Export, [switch]$Render, [switch]$Walkthrough)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$godotExe = (Get-Content -LiteralPath (Join-Path $projectRoot 'tool_versions.json') -Raw | ConvertFrom-Json).godot_executable
$previousAppData = $env:APPDATA
function Run-Checked([string]$Program, [string[]]$Arguments, [string]$Log) {
    & $Program @Arguments 2>&1 | Tee-Object -FilePath $Log | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falló $Program. Ver $Log" }
    if (Select-String -LiteralPath $Log -Pattern 'SCRIPT ERROR:|^ERROR:|GUT ERROR|GUT WARNING' -Quiet) { throw "Godot informó errores. Ver $Log" }
    Write-Output "OK: $Log"
}
Push-Location $projectRoot
try {
    $env:APPDATA = Join-Path $projectRoot '.tools/test-profile'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    Run-Checked 'python' @('tools/audit_alpha.py','--check','--stage','E13') 'docs/evidencias/E13_catalogo.log'
    Run-Checked 'python' @('-m','unittest','discover','-s','tools','-p','test_audit_alpha.py','-v') 'docs/evidencias/E13_audit_tests.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/E13_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/E13_tests.log'
    if ($Walkthrough) {
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','tools/walkthrough_alpha.gd','--','--e13-route') 'docs/evidencias/E13_recorrido.log'
        if (-not (Select-String -LiteralPath 'docs/evidencias/E13_recorrido.log' -SimpleMatch 'E13_WALKTHROUGH: PASS' -Quiet)) { throw 'El recorrido físico no terminó.' }
    }
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','1500','-s','tools/capture_e13.gd') 'docs/evidencias/E13_render.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-Pruebas-E13.exe') 'docs/evidencias/E13_export.log'
        if (-not (Test-Path -LiteralPath 'entregas/Ecos-Pruebas-E13.pck')) { throw 'Falta el PCK de la alfa.' }
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Pruebas-E13.exe') @('--headless','--quit-after','900','--','--menu-smoke') 'docs/evidencias/E13_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Pruebas-E13.exe') @('--headless','--quit-after','900','--','--e11-smoke') 'docs/evidencias/E13_campaign_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Pruebas-E13.exe') @('--headless','--quit-after','900','--','--e13-smoke') 'docs/evidencias/E13_input_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-Pruebas-E13.exe') @('--headless','--quit-after','900','--','--final-smoke') 'docs/evidencias/E13_finales.log'
        foreach ($check in @(@('E13_input_executable.log','E13_EXPORT: PASS'),@('E13_executable.log','MENU_EXPORT: PASS'),@('E13_campaign_executable.log','E11_EXPORT: PASS'),@('E13_finales.log','E09_E10_EXPORT: PASS'))) {
            if (-not (Select-String -LiteralPath (Join-Path 'docs/evidencias' $check[0]) -SimpleMatch $check[1] -Quiet)) { throw "Comprobación incompleta: $($check[0])" }
        }
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
