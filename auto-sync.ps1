param(
    [string]$Repository = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
$git = "C:\Program Files\Git\cmd\git.exe"
$gh = "C:\Program Files\GitHub CLI\gh.exe"

Set-Location -LiteralPath $Repository

$syncImages = Join-Path $Repository "sync-images.ps1"
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $syncImages
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo sincronizar la carpeta de imágenes."
}

if (-not (Test-Path $git)) {
    throw "No se encontró Git en $git"
}

& $gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    throw "GitHub CLI no tiene una sesión activa. Ejecuta gh auth login."
}

& $git fetch origin
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo consultar GitHub."
}
& $git stash push -u -m "auto-sync-temporal" *> $null
$stashed = $LASTEXITCODE -eq 0
& $git pull --rebase origin main
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo integrar GitHub remoto. Revisa conflictos."
}
if ($stashed) {
    & $git stash pop
    if ($LASTEXITCODE -ne 0) {
        throw "Los cambios locales conflictuaron al integrar GitHub."
    }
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
