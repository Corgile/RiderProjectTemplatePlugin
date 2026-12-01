param(
    [string]$RiderVersion = '2026.3',
    [switch]$NoBuild
)
$ErrorActionPreference = 'Stop'

$pluginName = 'NativeLibTemplates'
$root       = $PSScriptRoot

if (-not $NoBuild) { & (Join-Path $root 'build.ps1') }

$zip = Get-ChildItem (Join-Path $root 'bin') "$pluginName-*.zip" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $zip) { throw "No $pluginName-*.zip found under bin. Run build.ps1 first." }

Add-Type -AssemblyName System.IO.Compression.FileSystem

# idea.plugins.path: Rider loads plugins from unpacked directories here.
$pluginsDir = Join-Path $env:APPDATA "JetBrains\Rider$RiderVersion\plugins"
New-Item -ItemType Directory -Force -Path $pluginsDir | Out-Null

$target = Join-Path $pluginsDir $pluginName
if (Test-Path $target) { Remove-Item $target -Recurse -Force }
Get-ChildItem $pluginsDir "$pluginName*.zip" -ErrorAction SilentlyContinue | Remove-Item -Force

[System.IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, $pluginsDir)

Write-Host "Installed $target"
Write-Host "Restart Rider $RiderVersion to load the plugin."
