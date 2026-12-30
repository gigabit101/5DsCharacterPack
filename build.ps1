$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = $PSScriptRoot
$manifest = Get-Content -LiteralPath (Join-Path $root "mod.json") -Raw | ConvertFrom-Json
if ($manifest.version -notmatch '^\d+\.\d+\.\d+$') { throw "Invalid version" }
$files = @(Get-Content -LiteralPath (Join-Path $root "package-files.txt") | Where-Object { $_ })
if ($files.Count -ne ($files | Sort-Object -Unique).Count -or ($files | Where-Object { $_ -notmatch '^(?:mod\.json|achievements\.json|characters\.json|packs\.json|relics\.json|weights\.json|run\.json|README\.md|PORTRAIT-CREDITS\.md|RELIC-ART-CREDITS\.md|rules/starter\.py|code/main\.js|code/python/(?:hooks|deckdata)\.py|decks/five-ds-pack-[a-z]+-t[123]\.ydk|relics/five_ds_pack_[a-z]+_[abf]\.lua|assets/(?:opponents|opponents-thumb)/five-ds-pack/[a-z]+\.png|assets/packs/FIVE-DS-PACK-[A-Z]+\.jpg|assets/relics/five_ds_pack_[a-z]+_[abf]\.jpg)$' })) { throw "Invalid package allowlist" }
foreach ($name in $files) { if (-not (Test-Path -LiteralPath (Join-Path $root $name) -PathType Leaf)) { throw "Missing $name" } }
$dist = Join-Path $root "dist"
New-Item -ItemType Directory $dist -Force | Out-Null
$output = Join-Path $dist ("5DsCharacterPack-"+$manifest.version+".zip")
$temp = "$output.$([Guid]::NewGuid().ToString('N')).tmp"
$zip = [IO.Compression.ZipFile]::Open($temp,[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($name in $files) { [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,(Join-Path $root $name),$name,[IO.Compression.CompressionLevel]::Optimal) | Out-Null }
} finally { $zip.Dispose() }
Move-Item -LiteralPath $temp -Destination $output -Force
Write-Host "Created $output"
