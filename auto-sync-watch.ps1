$Repository = $PSScriptRoot
$SyncScript = Join-Path $Repository "auto-sync.ps1"
$IntervalSeconds = 300

while ($true) {
    try {
        & "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $SyncScript -Repository $Repository
    } catch {
        # The next interval retries; this watcher must remain alive.
    }
    Start-Sleep -Seconds $IntervalSeconds
}
