$Repository = $PSScriptRoot
$SyncScript = Join-Path $Repository "auto-sync.ps1"
$watcher = New-Object System.IO.FileSystemWatcher $Repository, "*"
$watcher.IncludeSubdirectories = $true
$watcher.EnableRaisingEvents = $true
$global:SyncPending = $false
$global:LastChangeUtc = [DateTime]::UtcNow

$handler = {
    $path = $Event.SourceEventArgs.FullPath
    if ($path -notmatch '[\\/]\.git([\\/]|$)' -and $path -notmatch '[\\/](ADMINISTRADOR|DATOS)([\\/]|$)') {
        $global:SyncPending = $true
        $global:LastChangeUtc = [DateTime]::UtcNow
    }
}

$events = @(
    Register-ObjectEvent -InputObject $watcher -EventName Changed -Action $handler
    Register-ObjectEvent -InputObject $watcher -EventName Created -Action $handler
    Register-ObjectEvent -InputObject $watcher -EventName Deleted -Action $handler
    Register-ObjectEvent -InputObject $watcher -EventName Renamed -Action $handler
)

try {
    while ($true) {
        if ($global:SyncPending -and ([DateTime]::UtcNow - $global:LastChangeUtc).TotalSeconds -ge 10) {
            $global:SyncPending = $false
            try {
                & "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $SyncScript -Repository $Repository
            } catch {
                $global:SyncPending = $true
            }
        }
        Start-Sleep -Seconds 2
    }
} finally {
    $events | ForEach-Object { Unregister-Event -SubscriptionId $_.Id -ErrorAction SilentlyContinue }
    $watcher.EnableRaisingEvents = $false
    $watcher.Dispose()
}
