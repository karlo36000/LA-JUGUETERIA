$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$source = Join-Path $repo "DATOS\IMAGENES"
$destination = Join-Path $repo "images"

New-Item -ItemType Directory -Force -Path $destination | Out-Null

Get-ChildItem -LiteralPath $source -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension.ToLower() -in @(".jpg",".jpeg",".png",".gif",".webp") } |
    Copy-Item -Destination $destination -Force
