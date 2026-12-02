param([Parameter(Mandatory)][string]$Archive, [Parameter(Mandatory)][string]$Checksums)
$ErrorActionPreference = 'Stop'
$expected = (Select-String -LiteralPath $Checksums -Pattern 'Godot_v4.7.2-stable_export_templates.tpz$').Line.Split(' ')[0]
if ((Get-FileHash -LiteralPath $Archive -Algorithm SHA512).Hash.ToLower() -ne $expected) { throw 'SHA512 incorrecto' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$target = Join-Path (Split-Path $PSScriptRoot) '.tools/templates'
New-Item -ItemType Directory -Force $target | Out-Null
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Archive))
try {
    foreach ($name in @('windows_debug_x86_64.exe','windows_release_x86_64.exe','version.txt')) {
        [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry("templates/$name"), (Join-Path $target $name), $true)
    }
} finally { $zip.Dispose() }
if ((Get-Content (Join-Path $target 'version.txt')).Trim() -ne '4.7.2.stable') { throw 'Versión incorrecta' }
