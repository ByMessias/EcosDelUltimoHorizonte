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
    Run-Checked 'python' @('tools/audit_alpha.py','--check','--stage','E14') 'docs/evidencias/E14_catalogo.log'
    Run-Checked 'python' @('-m','unittest','discover','-s','tools','-p','test_audit_alpha.py','-v') 'docs/evidencias/E14_audit_tests.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'--import') 'docs/evidencias/E14_import.log'
    Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','addons/gut/gut_cmdln.gd','-gdir=res://tests','-gexit') 'docs/evidencias/E14_tests.log'
    if ($Walkthrough) {
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'-s','tools/walkthrough_alpha.gd','--','--e14-route') 'docs/evidencias/E14_recorrido.log'
        if (-not (Select-String -LiteralPath 'docs/evidencias/E14_recorrido.log' -SimpleMatch 'E14_WALKTHROUGH: PASS' -Quiet)) { throw 'El recorrido físico no terminó.' }
    }
    if ($Render) {
        Run-Checked $godotExe @('--path',$projectRoot,'--quit-after','1500','-s','tools/capture_e13.gd','--','--e14-capture') 'docs/evidencias/E14_render.log'
    }
    if ($Export) {
        New-Item -ItemType Directory -Force entregas | Out-Null
        Run-Checked $godotExe @('--headless','--path',$projectRoot,'--export-release','Windows Desktop','entregas/Ecos-RC1.exe') 'docs/evidencias/E14_export.log'
        if (-not (Test-Path -LiteralPath 'entregas/Ecos-RC1.pck')) { throw 'Falta el PCK de la alfa.' }
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-RC1.exe') @('--headless','--quit-after','900','--','--menu-smoke') 'docs/evidencias/E14_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-RC1.exe') @('--headless','--quit-after','900','--','--e11-smoke') 'docs/evidencias/E14_campaign_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-RC1.exe') @('--headless','--quit-after','900','--','--e13-smoke') 'docs/evidencias/E14_input_executable.log'
        Run-Checked (Join-Path $projectRoot 'entregas/Ecos-RC1.exe') @('--headless','--quit-after','900','--','--final-smoke') 'docs/evidencias/E14_finales.log'
        foreach ($check in @(@('E14_input_executable.log','E13_EXPORT: PASS'),@('E14_executable.log','MENU_EXPORT: PASS'),@('E14_campaign_executable.log','E11_EXPORT: PASS'),@('E14_finales.log','E09_E10_EXPORT: PASS'))) {
            if (-not (Select-String -LiteralPath (Join-Path 'docs/evidencias' $check[0]) -SimpleMatch $check[1] -Quiet)) { throw "Comprobación incompleta: $($check[0])" }
        }
    }
} finally {
    $env:APPDATA = $previousAppData
    Pop-Location
}
