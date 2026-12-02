$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot
$versions = Get-Content -LiteralPath (Join-Path $projectRoot 'tool_versions.json') -Raw | ConvertFrom-Json
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $projectRoot '.tools/art-review-profile'
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    & $versions.godot_executable --path $projectRoot 'res://scenes/art_review/sala_referencia.tscn'
} finally {
    $env:APPDATA = $previousAppData
}
