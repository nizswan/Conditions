# Generate the database password once without displaying it.
$envPath = Join-Path $PSScriptRoot '.env'
if (-not (Test-Path -LiteralPath $envPath)) {
    $bytes = New-Object byte[] 32
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($bytes)
    $rng.Dispose()
    $password = [Convert]::ToBase64String($bytes)
    Set-Content -LiteralPath $envPath -Value "POSTGRES_PASSWORD=$password" -Encoding ascii
}
Write-Output 'Database configuration ready.'

$adbPath = Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
if (-not (Test-Path -LiteralPath $adbPath)) {
    $adbCommand = Get-Command adb -ErrorAction SilentlyContinue
    if (-not $adbCommand) {
        Write-Warning 'Install Android SDK Platform-Tools, then run setup.ps1 again to enable automatic device connections.'
        exit
    }
    $adbPath = $adbCommand.Source
}
$connectionScript = Join-Path $PSScriptRoot 'keep-device-connected.ps1'
Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @(
    '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $connectionScript + '"'),
    '-AdbPath', ('"' + $adbPath + '"'))
Write-Output 'Automatic backend connection enabled for this Windows session. Devices reconnect within a few seconds.'
