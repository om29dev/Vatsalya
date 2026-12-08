$ErrorActionPreference = "Stop"

$backendDir = Join-Path $PSScriptRoot "backend"

if (-not (Test-Path $backendDir)) {
    Write-Error "Backend directory not found at: $backendDir"
    exit 1
}

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-Error "npm is not installed or not in PATH."
    exit 1
}

$port = 3000
if (Get-Command adb -ErrorAction SilentlyContinue) {
    $adbDevices = adb devices | Select-String -Pattern "\tdevice$"
    if ($adbDevices) {
        Write-Host "ADB device detected. Forwarding port $port..."
        adb reverse "tcp:$port" "tcp:$port"
    }
}
$existingConnections = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
if ($existingConnections) {
    $pidsToStop = $existingConnections | Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($procId in $pidsToStop) {
        Write-Host "Stopping existing process on port $port (PID: $procId)..."
        Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Milliseconds 500
}

Push-Location $backendDir
try {
    Write-Host "Starting backend server..."
    npm start
}
finally {
    Pop-Location
}
