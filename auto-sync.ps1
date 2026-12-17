param(
    [string]$Repository = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
$git = "C:\Program Files\Git\cmd\git.exe"
$gh = "C:\Program Files\GitHub CLI\gh.exe"

Set-Location -LiteralPath $Repository

if (-not (Test-Path $git)) {
    throw "No se encontró Git en $git"
}

& $gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    throw "GitHub CLI no tiene una sesión activa. Ejecuta gh auth login."
}

$status = & $git --no-pager status --porcelain
if (-not $status) {
    exit 0
}

& $git add -A
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo preparar los cambios."
}

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
& $git commit -m "Actualizacion automatica desde PC - $timestamp"
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo crear el commit."
}

& $git push origin main
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo subir el cambio a GitHub."
}

Write-Output "Cambios sincronizados: $timestamp"
