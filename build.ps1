$ErrorActionPreference = 'Stop'

$pluginName = 'NativeLibTemplates'
$root       = $PSScriptRoot
$pluginDir  = Join-Path $root 'plugin'
$binDir     = Join-Path $root 'bin'
$pluginXml  = [xml](Get-Content (Join-Path $pluginDir 'META-INF\plugin.xml') -Raw)
$version    = $pluginXml.'idea-plugin'.version
$zipPath    = Join-Path $binDir "$pluginName-$version.zip"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Add-ZipEntry {
    param($Zip, [string]$SourcePath, [string]$EntryName)
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($Zip, $SourcePath, $EntryName, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
}

New-Item -ItemType Directory -Force -Path $binDir | Out-Null
if (Test-Path $zipPath) { Remove-Item $zipPath }

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    $jarEntry  = $zip.CreateEntry("$pluginName/lib/$pluginName.jar", [System.IO.Compression.CompressionLevel]::Optimal)
    $jarStream = $jarEntry.Open()
    try {
        $jar = New-Object System.IO.Compression.ZipArchive -ArgumentList $jarStream, ([System.IO.Compression.ZipArchiveMode]::Create), $true
        try {
            $manifest = $jar.CreateEntry('META-INF/MANIFEST.MF')
            $stream   = $manifest.Open()
            $bytes    = [Text.Encoding]::ASCII.GetBytes("Manifest-Version: 1.0`r`n`r`n")
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Dispose()
            Add-ZipEntry $jar (Join-Path $pluginDir 'META-INF\plugin.xml') 'META-INF/plugin.xml'
        }
        finally { $jar.Dispose() }
    }
    finally { $jarStream.Dispose() }

    Get-ChildItem (Join-Path $pluginDir 'projectTemplates') -Recurse -File -Force | ForEach-Object {
        $relative = $_.FullName.Substring($pluginDir.Length + 1).Replace('\', '/')
        Add-ZipEntry $zip $_.FullName "$pluginName/$relative"
    }
}
finally { $zip.Dispose() }

Write-Host "Built $zipPath"
