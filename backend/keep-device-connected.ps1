# Keep ADB forwarding available when an emulator or USB device reconnects.
param([Parameter(Mandatory = $true)][string]$AdbPath)

$created = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\ConditionsBackendConnection', [ref]$created)
if (-not $created) {
    $mutex.Dispose()
    exit
}

try {
    while ($true) {
        $devices = & $AdbPath devices 2>$null
        foreach ($line in $devices) {
            if ($line -match '^(\S+)\s+device$') {
                $serial = $Matches[1]
                $forwarding = & $AdbPath -s $serial reverse --list 2>$null
                if (-not ($forwarding -match '\stcp:8000\s+tcp:8000\s*$')) {
                    & $AdbPath -s $serial reverse tcp:8000 tcp:8000 2>$null | Out-Null
                }
            }
        }
        Start-Sleep -Seconds 3
    }
} finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
