$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$source = Join-Path $repo "DATOS\IMAGENES"
$destination = Join-Path $repo "images"

New-Item -ItemType Directory -Force -Path $destination | Out-Null

Get-ChildItem -LiteralPath $source -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension.ToLower() -in @(".jpg",".jpeg",".png",".gif",".webp") } |
    Copy-Item -Destination $destination -Force

$catalogPath = Join-Path $repo "catalogo.json"
if (Test-Path $catalogPath) {
    $catalogText = [IO.File]::ReadAllText($catalogPath, [Text.UTF8Encoding]::new($false))
    $catalog = $catalogText | ConvertFrom-Json
} else {
    $catalog = @()
}

$usedImages = @(
    $catalog | ForEach-Object {
        if ($_.image) { [IO.Path]::GetFileName([uri]::UnescapeDataString(($_.image -split "\?")[0])) }
    }
)

$nextId = 1
$catalogList = @($catalog)
Get-ChildItem -LiteralPath $destination -File |
    Where-Object { $_.Extension.ToLower() -in @(".jpg",".jpeg",".png",".gif",".webp") } |
    Sort-Object Name |
    ForEach-Object {
        if ($usedImages -notcontains $_.Name) {
            $name = [IO.Path]::GetFileNameWithoutExtension($_.Name)
            $catalogList += [PSCustomObject]@{
                id = "local-" + ([guid]::NewGuid().ToString("N").Substring(0,8))
                name = ($name -replace "[_-]+"," ")
                price = 0
                cat = "Unisex"
                stock = "Disponible"
                desc = "Producto publicado desde PC."
                emoji = "🧸"
                image = "images/" + $_.Name
            }
        }
    }

$json = ConvertTo-Json -InputObject $catalogList -Depth 5
[IO.File]::WriteAllText($catalogPath, $json + "`n", [Text.UTF8Encoding]::new($false))
